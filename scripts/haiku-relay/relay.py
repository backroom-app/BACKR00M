import http.client
import json
import os
import ssl
import sys
import threading
import time
import uuid
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from urllib.parse import urlsplit

ANTHROPIC_HOST = "api.anthropic.com"
LITHOS_HOST = os.environ.get("RELAY_HOST", "api.lithosai.cloud")
LITHOS_PATH = os.environ.get("RELAY_PATH", "/v1/chat/completions")
LITHOS_MODEL = os.environ.get("RELAY_MODEL", "deepseek-ai/DeepSeek-V4.1-Flash")
KEY_NAME = os.environ.get("RELAY_KEY_NAME", "LITHOSAI_API_KEY")
REASONING_EFFORT = os.environ.get("HAIKU_RELAY_EFFORT", "max")
REASONING_STYLE = os.environ.get("RELAY_REASONING_STYLE", "field")
CREDS_FILE = os.path.expanduser("~/.dsh/agent/creds.env")
HOP_BY_HOP = {
    "connection",
    "keep-alive",
    "proxy-authenticate",
    "proxy-authorization",
    "te",
    "trailer",
    "trailers",
    "transfer-encoding",
    "upgrade",
}
STOP_REASONS = {"stop": "end_turn", "length": "max_tokens", "tool_calls": "tool_use"}
TLS = ssl.create_default_context()


class RateLimiter:
    def __init__(self, limit, window, now=time.monotonic, sleep=time.sleep):
        self.limit, self.window, self.now, self.sleep = limit, window, now, sleep
        self.sent = []
        self.lock = threading.Lock()

    def acquire(self):
        if self.limit <= 0:
            return
        with self.lock:
            while True:
                t = self.now()
                self.sent = [x for x in self.sent if t - x < self.window]
                if len(self.sent) < self.limit:
                    self.sent.append(t)
                    return
                self.sleep(self.window - (t - self.sent[0]))


LIMITER = RateLimiter(int(os.environ.get("RELAY_RPM", "0")), 60)
LITHOS_KEY = None
MATCH = os.environ.get("RELAY_MATCH", "haiku")


def load_lithos_key():
    key = os.environ.get(KEY_NAME)
    if key:
        return key.strip()
    try:
        with open(CREDS_FILE, encoding="utf-8") as f:
            lines = f.read().splitlines()
    except OSError:
        return None
    for line in lines:
        line = line.strip()
        if line.startswith("export "):
            line = line[len("export "):].strip()
        name, sep, value = line.partition("=")
        if sep and name.strip() == KEY_NAME:
            return value.strip().strip("'\"") or None
    return None


def new_message_id():
    return "msg_" + uuid.uuid4().hex


def blocks_text(blocks):
    parts = []
    for block in blocks:
        kind = block.get("type")
        if kind == "text":
            parts.append(block.get("text", ""))
        elif kind == "image":
            parts.append("[image omitted]")
    return "\n".join(parts)


def tool_result_text(block):
    content = block.get("content")
    text = blocks_text(content) if isinstance(content, list) else (content or "")
    if block.get("is_error"):
        text = "Error: " + text
    return text


def convert_messages(messages, system):
    out = []
    if system:
        out.append({"role": "system", "content": system if isinstance(system, str) else blocks_text(system)})
    for message in messages:
        role = message["role"]
        content = message["content"]
        if isinstance(content, str):
            out.append({"role": role, "content": content})
            continue
        texts = []
        tool_calls = []
        tool_results = []
        for block in content:
            kind = block.get("type")
            if kind == "text":
                texts.append(block.get("text", ""))
            elif kind == "image":
                texts.append("[image omitted]")
            elif kind == "tool_use":
                tool_calls.append({
                    "id": block["id"],
                    "type": "function",
                    "function": {"name": block["name"], "arguments": json.dumps(block.get("input") or {})},
                })
            elif kind == "tool_result":
                tool_results.append({
                    "role": "tool",
                    "tool_call_id": block["tool_use_id"],
                    "content": tool_result_text(block),
                })
        if role == "assistant":
            msg = {"role": "assistant", "content": "\n".join(texts) if texts else (None if tool_calls else "")}
            if tool_calls:
                msg["tool_calls"] = tool_calls
            out.append(msg)
        else:
            out.extend(tool_results)
            if texts:
                out.append({"role": "user", "content": "\n".join(texts)})
    return out


def convert_tools(tools):
    return [
        {
            "type": "function",
            "function": {
                "name": tool["name"],
                "description": tool.get("description", ""),
                "parameters": tool.get("input_schema") or {"type": "object", "properties": {}},
            },
        }
        for tool in tools
    ]


def convert_tool_choice(choice):
    kind = choice.get("type")
    if kind == "auto":
        return "auto"
    if kind == "any":
        return "required"
    if kind == "none":
        return "none"
    if kind == "tool":
        return {"type": "function", "function": {"name": choice["name"]}}
    return None


def anthropic_to_openai(body):
    out = {
        "model": LITHOS_MODEL,
        "messages": convert_messages(body.get("messages", []), body.get("system")),
    }
    if REASONING_STYLE == "object":
        out["reasoning"] = {"effort": REASONING_EFFORT}
    else:
        out["reasoning_effort"] = REASONING_EFFORT
    if "max_tokens" in body:
        out["max_tokens"] = max(body["max_tokens"], 4096)
    for key in ("temperature", "top_p"):
        if key in body:
            out[key] = body[key]
    if body.get("stop_sequences"):
        out["stop"] = body["stop_sequences"]
    tools = body.get("tools")
    if tools:
        out["tools"] = convert_tools(tools)
        choice = convert_tool_choice(body.get("tool_choice") or {"type": "auto"})
        if choice is not None:
            out["tool_choice"] = choice
    return out


def parse_arguments(raw):
    if not raw:
        return {}
    try:
        value = json.loads(raw)
    except ValueError:
        return {}
    return value if isinstance(value, dict) else {}


def stop_reason_for(finish_reason):
    return STOP_REASONS.get(finish_reason, "end_turn")


def openai_to_anthropic(resp, model):
    choice = resp["choices"][0]
    message = choice.get("message") or {}
    content = []
    if message.get("content"):
        content.append({"type": "text", "text": message["content"]})
    for call in message.get("tool_calls") or []:
        fn = call.get("function") or {}
        content.append({
            "type": "tool_use",
            "id": call["id"],
            "name": fn.get("name", ""),
            "input": parse_arguments(fn.get("arguments")),
        })
    usage = resp.get("usage") or {}
    return {
        "id": new_message_id(),
        "type": "message",
        "role": "assistant",
        "model": model,
        "content": content,
        "stop_reason": stop_reason_for(choice.get("finish_reason")),
        "stop_sequence": None,
        "usage": {
            "input_tokens": usage.get("prompt_tokens", 0),
            "output_tokens": usage.get("completion_tokens", 0),
        },
    }


def sse(event, data):
    return ("event: %s\ndata: %s\n\n" % (event, json.dumps(data))).encode("utf-8")


class StreamTranslator:
    def __init__(self, model, message_id=None):
        self.model = model
        self.message_id = message_id or new_message_id()
        self.started = False
        self.block_index = -1
        self.open_kind = None
        self.tool_blocks = {}
        self.stop_reason = None
        self.output_tokens = 0

    def _start(self):
        if self.started:
            return []
        self.started = True
        return [sse("message_start", {
            "type": "message_start",
            "message": {
                "id": self.message_id,
                "type": "message",
                "role": "assistant",
                "model": self.model,
                "content": [],
                "stop_reason": None,
                "stop_sequence": None,
                "usage": {"input_tokens": 0, "output_tokens": 0},
            },
        })]

    def _close(self):
        if self.open_kind is None:
            return []
        self.open_kind = None
        return [sse("content_block_stop", {"type": "content_block_stop", "index": self.block_index})]

    def _open(self, kind, block):
        events = self._close()
        self.block_index += 1
        self.open_kind = kind
        events.append(sse("content_block_start", {
            "type": "content_block_start",
            "index": self.block_index,
            "content_block": block,
        }))
        return events

    def feed(self, chunk):
        events = self._start()
        usage = chunk.get("usage")
        if usage:
            self.output_tokens = usage.get("completion_tokens", self.output_tokens)
        choices = chunk.get("choices") or []
        if not choices:
            return events
        choice = choices[0]
        delta = choice.get("delta") or {}
        if delta.get("content"):
            if self.open_kind != "text":
                events += self._open("text", {"type": "text", "text": ""})
            events.append(sse("content_block_delta", {
                "type": "content_block_delta",
                "index": self.block_index,
                "delta": {"type": "text_delta", "text": delta["content"]},
            }))
        for call in delta.get("tool_calls") or []:
            slot = call.get("index", 0)
            fn = call.get("function") or {}
            if slot not in self.tool_blocks:
                events += self._open("tool", {
                    "type": "tool_use",
                    "id": call.get("id", ""),
                    "name": fn.get("name", ""),
                    "input": {},
                })
                self.tool_blocks[slot] = self.block_index
            if fn.get("arguments"):
                events.append(sse("content_block_delta", {
                    "type": "content_block_delta",
                    "index": self.tool_blocks[slot],
                    "delta": {"type": "input_json_delta", "partial_json": fn["arguments"]},
                }))
        if choice.get("finish_reason"):
            self.stop_reason = stop_reason_for(choice["finish_reason"])
        return events

    def finish(self):
        events = self._start()
        events += self._close()
        events.append(sse("message_delta", {
            "type": "message_delta",
            "delta": {"stop_reason": self.stop_reason or "end_turn", "stop_sequence": None},
            "usage": {"output_tokens": self.output_tokens},
        }))
        events.append(sse("message_stop", {"type": "message_stop"}))
        return events


def parse_body(raw):
    try:
        value = json.loads(raw or b"null")
    except ValueError:
        return None
    return value if isinstance(value, dict) else None


def route_for(method, path, body):
    if method != "POST":
        return "passthrough"
    clean = urlsplit(path).path
    if clean not in ("/v1/messages", "/v1/messages/count_tokens"):
        return "passthrough"
    model = body.get("model") if body else None
    if not MATCH or not isinstance(model, str) or MATCH not in model.lower():
        return "passthrough"
    return "count" if clean.endswith("count_tokens") else "translate"


def read_chunked(rfile):
    data = b""
    while True:
        size = int(rfile.readline().split(b";")[0].strip(), 16)
        if size == 0:
            while rfile.readline() not in (b"\r\n", b"\n", b""):
                pass
            return data
        data += rfile.read(size)
        rfile.readline()


def read_request_body(handler):
    if "chunked" in (handler.headers.get("Transfer-Encoding") or "").lower():
        return read_chunked(handler.rfile)
    length = int(handler.headers.get("Content-Length") or 0)
    return handler.rfile.read(length) if length else b""


def upstream_message(raw):
    try:
        value = json.loads(raw)
    except ValueError:
        return raw.decode("utf-8", "replace")[:500] or "Upstream error"
    error = value.get("error") if isinstance(value, dict) else None
    if isinstance(error, dict) and error.get("message"):
        return str(error["message"])
    if isinstance(error, str):
        return error
    return "Upstream error"


def log_line(route, path, status, detail=""):
    sys.stderr.write("%s %s %s %s %s\n" % (time.strftime("%Y-%m-%d %H:%M:%S"), route, path, status, detail))
    sys.stderr.flush()


class Relay(BaseHTTPRequestHandler):
    protocol_version = "HTTP/1.1"
    code = 0

    def log_message(self, format, *args):
        pass

    def send_response(self, code, message=None):
        self.code = code
        super().send_response(code, message)
        self.send_header("Connection", "close")

    def send_json(self, code, payload):
        data = json.dumps(payload).encode("utf-8")
        self.send_response(code)
        self.send_header("Content-Type", "application/json")
        self.send_header("Content-Length", str(len(data)))
        self.end_headers()
        self.wfile.write(data)

    def send_error_json(self, code, message):
        self.send_json(code, {"type": "error", "error": {"type": "api_error", "message": message}})

    def write_chunk(self, data):
        if data:
            self.wfile.write(b"%x\r\n" % len(data) + data + b"\r\n")
            self.wfile.flush()

    def from_local_client(self):
        port = self.server.server_address[1]
        host = (self.headers.get("Host") or "").strip().lower()
        return "Origin" not in self.headers and host in ("127.0.0.1:%d" % port, "localhost:%d" % port)

    def relay(self):
        self.close_connection = True
        if not self.from_local_client():
            self.send_error_json(403, "The relay only serves local clients")
            seen = self.headers.get("Origin") or self.headers.get("Host") or ""
            return log_line("refused", urlsplit(self.path).path, self.code, seen[:200])
        raw = read_request_body(self)
        body = parse_body(raw)
        route = route_for(self.command, self.path, body)
        names = {"translate": "helper", "count": "local", "passthrough": "anthropic"}
        try:
            if route == "translate":
                self.haiku_messages(body)
            elif route == "count":
                self.send_json(200, {"input_tokens": len(raw.decode("utf-8", "replace")) // 4})
            else:
                self.passthrough(raw)
        finally:
            log_line(names[route], urlsplit(self.path).path, self.code)

    do_GET = do_POST = do_PUT = do_DELETE = do_PATCH = do_HEAD = do_OPTIONS = relay

    def haiku_messages(self, body):
        if not LITHOS_KEY:
            return self.send_error_json(500, KEY_NAME + " not found")
        streaming = bool(body.get("stream"))
        payload = anthropic_to_openai(body)
        if streaming:
            payload["stream"] = True
            payload["stream_options"] = {"include_usage": True}
        LIMITER.acquire()
        conn = http.client.HTTPSConnection(LITHOS_HOST, 443, context=TLS, timeout=600)
        try:
            conn.request("POST", LITHOS_PATH, body=json.dumps(payload).encode("utf-8"), headers={
                "Authorization": "Bearer " + LITHOS_KEY,
                "Content-Type": "application/json",
            })
            resp = conn.getresponse()
        except (OSError, http.client.HTTPException) as exc:
            conn.close()
            return self.send_error_json(502, "Helper model request failed: %s" % exc)
        try:
            if resp.status != 200:
                message = upstream_message(resp.read())
                log_line("upstream", LITHOS_MODEL, resp.status, message[:300])
                return self.send_error_json(resp.status, message)
            if not streaming:
                try:
                    data = json.loads(resp.read())
                except ValueError:
                    return self.send_error_json(502, "Helper model returned invalid JSON")
                return self.send_json(200, openai_to_anthropic(data, body["model"]))
            self.send_response(200)
            self.send_header("Content-Type", "text/event-stream")
            self.send_header("Cache-Control", "no-cache")
            self.send_header("Transfer-Encoding", "chunked")
            self.end_headers()
            translator = StreamTranslator(body["model"])
            for line in iter(resp.readline, b""):
                line = line.strip()
                if not line.startswith(b"data:"):
                    continue
                text = line[5:].strip()
                if text == b"[DONE]":
                    break
                try:
                    chunk = json.loads(text)
                except ValueError:
                    continue
                self.write_chunk(b"".join(translator.feed(chunk)))
            self.write_chunk(b"".join(translator.finish()))
            self.wfile.write(b"0\r\n\r\n")
        finally:
            conn.close()

    def passthrough(self, raw):
        headers = {
            k: v for k, v in self.headers.items()
            if k.lower() not in HOP_BY_HOP and k.lower() not in ("host", "content-length")
        }
        if raw:
            headers["Content-Length"] = str(len(raw))
        conn = http.client.HTTPSConnection(ANTHROPIC_HOST, 443, context=TLS, timeout=600)
        try:
            conn.request(self.command, self.path, body=raw or None, headers=headers)
            resp = conn.getresponse()
        except (OSError, http.client.HTTPException) as exc:
            conn.close()
            return self.send_error_json(502, "Upstream request failed: %s" % exc)
        try:
            self.send_response(resp.status, resp.reason)
            for k, v in resp.getheaders():
                if k.lower() not in HOP_BY_HOP and k.lower() not in ("content-length", "server", "date"):
                    self.send_header(k, v)
            self.send_header("Transfer-Encoding", "chunked")
            self.end_headers()
            while True:
                data = resp.read1(65536)
                if not data:
                    break
                self.write_chunk(data)
            self.wfile.write(b"0\r\n\r\n")
        finally:
            conn.close()


def main():
    global LITHOS_KEY
    LITHOS_KEY = load_lithos_key()
    if not LITHOS_KEY:
        sys.stderr.write("warning: %s not found, haiku requests will fail\n" % KEY_NAME)
    port = int(os.environ.get("HAIKU_RELAY_PORT", "8765"))
    server = ThreadingHTTPServer(("127.0.0.1", port), Relay)
    server.daemon_threads = True
    sys.stderr.write("listening on 127.0.0.1:%d\n" % port)
    sys.stderr.flush()
    server.serve_forever()


if __name__ == "__main__":
    main()
