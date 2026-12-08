import http.client
import io
import json
import os
import sys
import threading
import unittest
from unittest import mock

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
for name in ("RELAY_HOST", "RELAY_PATH", "RELAY_MODEL", "RELAY_KEY_NAME", "HAIKU_RELAY_EFFORT",
             "RELAY_REASONING_STYLE", "RELAY_RPM", "RELAY_MATCH", "HAIKU_RELAY_PORT"):
    os.environ.pop(name, None)

import relay


def parse_sse(chunks):
    events = []
    for chunk in chunks:
        for block in chunk.decode("utf-8").split("\n\n"):
            if not block:
                continue
            lines = block.split("\n")
            events.append((lines[0][len("event: "):], json.loads(lines[1][len("data: "):])))
    return events


class TranslateRequestTests(unittest.TestCase):
    def test_reasoning_effort_max(self):
        out = relay.anthropic_to_openai({"model": "claude-haiku-5-5", "max_tokens": 10, "messages": [{"role": "user", "content": "x"}]})
        self.assertEqual(out["reasoning_effort"], "max")

    def test_reasoning_object_style(self):
        with mock.patch.object(relay, "REASONING_STYLE", "object"), mock.patch.object(relay, "REASONING_EFFORT", "high"):
            out = relay.anthropic_to_openai({"model": "claude-haiku-5-5", "max_tokens": 10, "messages": [{"role": "user", "content": "x"}]})
        self.assertEqual(out["reasoning"], {"effort": "high"})
        self.assertNotIn("reasoning_effort", out)

    def test_upstream_error_body_logged(self):
        with mock.patch.object(relay.sys, "stderr") as err:
            relay.log_line("lithos", "/v1/messages", 503, "no capacity")
        self.assertIn("no capacity", "".join(c.args[0] for c in err.write.call_args_list))

    def test_rate_limit_waits_instead_of_exceeding(self):
        clock = [0.0]
        slept = []
        def sleep(s):
            slept.append(s)
            clock[0] += s
        limiter = relay.RateLimiter(3, 60, now=lambda: clock[0], sleep=sleep)
        for _ in range(3):
            limiter.acquire()
        self.assertEqual(slept, [])
        limiter.acquire()
        self.assertEqual(slept, [60.0])

    def test_match_off_passes_haiku_through(self):
        with mock.patch.object(relay, "MATCH", ""):
            self.assertEqual(relay.route_for("POST", "/v1/messages", {"model": "claude-haiku-5-5"}), "passthrough")

    def test_large_max_tokens_kept(self):
        out = relay.anthropic_to_openai({"model": "claude-haiku-5-5", "max_tokens": 32000, "messages": [{"role": "user", "content": "x"}]})
        self.assertEqual(out["max_tokens"], 32000)

    def test_text_and_system_list(self):
        body = {
            "model": "claude-haiku-5-5",
            "max_tokens": 16,
            "system": [
                {"type": "text", "text": "Be brief.", "cache_control": {"type": "ephemeral"}},
                {"type": "text", "text": "No emoji."},
            ],
            "messages": [
                {"role": "user", "content": "Say OK"},
                {"role": "assistant", "content": [{"type": "text", "text": "OK"}]},
            ],
            "thinking": {"type": "enabled", "budget_tokens": 1024},
        }
        out = relay.anthropic_to_openai(body)
        self.assertEqual(out["model"], "deepseek-ai/DeepSeek-V4.1-Flash")
        self.assertEqual(out["messages"], [
            {"role": "system", "content": "Be brief.\nNo emoji."},
            {"role": "user", "content": "Say OK"},
            {"role": "assistant", "content": "OK"},
        ])
        self.assertEqual(out["max_tokens"], 4096)
        self.assertNotIn("thinking", out)
        self.assertNotIn("tools", out)

    def test_system_string(self):
        out = relay.anthropic_to_openai({"system": "Be brief.", "messages": [{"role": "user", "content": "hi"}]})
        self.assertEqual(out["messages"][0], {"role": "system", "content": "Be brief."})

    def test_tool_use_and_tool_result_round_trip(self):
        body = {
            "messages": [
                {"role": "user", "content": "Weather in Paris?"},
                {"role": "assistant", "content": [
                    {"type": "text", "text": "Checking."},
                    {"type": "tool_use", "id": "toolu_1", "name": "get_weather", "input": {"city": "Paris"}},
                ]},
                {"role": "user", "content": [
                    {"type": "tool_result", "tool_use_id": "toolu_1", "content": [{"type": "text", "text": "18C"}]},
                    {"type": "tool_result", "tool_use_id": "toolu_2", "content": "boom", "is_error": True},
                    {"type": "text", "text": "Thanks"},
                ]},
            ],
        }
        out = relay.anthropic_to_openai(body)
        self.assertEqual(out["messages"], [
            {"role": "user", "content": "Weather in Paris?"},
            {
                "role": "assistant",
                "content": "Checking.",
                "tool_calls": [{
                    "id": "toolu_1",
                    "type": "function",
                    "function": {"name": "get_weather", "arguments": "{\"city\": \"Paris\"}"},
                }],
            },
            {"role": "tool", "tool_call_id": "toolu_1", "content": "18C"},
            {"role": "tool", "tool_call_id": "toolu_2", "content": "Error: boom"},
            {"role": "user", "content": "Thanks"},
        ])

    def test_assistant_tool_only_has_null_content(self):
        body = {"messages": [
            {"role": "assistant", "content": [
                {"type": "tool_use", "id": "toolu_9", "name": "ping", "input": {}},
            ]},
        ]}
        msg = relay.anthropic_to_openai(body)["messages"][0]
        self.assertIsNone(msg["content"])
        self.assertEqual(msg["tool_calls"][0]["function"]["arguments"], "{}")

    def test_tools_and_tool_choice(self):
        tools = [{
            "name": "get_weather",
            "description": "Get weather",
            "input_schema": {"type": "object", "properties": {"city": {"type": "string"}}},
        }]
        expected_tools = [{
            "type": "function",
            "function": {
                "name": "get_weather",
                "description": "Get weather",
                "parameters": {"type": "object", "properties": {"city": {"type": "string"}}},
            },
        }]
        cases = [
            ({"type": "auto"}, "auto"),
            ({"type": "any"}, "required"),
            ({"type": "none"}, "none"),
            ({"type": "tool", "name": "get_weather"},
             {"type": "function", "function": {"name": "get_weather"}}),
        ]
        for choice, expected in cases:
            with self.subTest(choice=choice):
                out = relay.anthropic_to_openai({
                    "messages": [{"role": "user", "content": "x"}],
                    "tools": tools,
                    "tool_choice": choice,
                })
                self.assertEqual(out["tools"], expected_tools)
                self.assertEqual(out["tool_choice"], expected)

    def test_tool_choice_dropped_without_tools(self):
        out = relay.anthropic_to_openai({
            "messages": [{"role": "user", "content": "x"}],
            "tool_choice": {"type": "any"},
        })
        self.assertNotIn("tool_choice", out)

    def test_image_is_replaced_with_placeholder(self):
        body = {"messages": [{"role": "user", "content": [
            {"type": "image", "source": {"type": "base64", "media_type": "image/png", "data": "AAAA"}},
            {"type": "text", "text": "What is this?"},
        ]}]}
        out = relay.anthropic_to_openai(body)
        self.assertEqual(out["messages"], [{"role": "user", "content": "[image omitted]\nWhat is this?"}])

    def test_sampling_parameters(self):
        out = relay.anthropic_to_openai({
            "messages": [{"role": "user", "content": "x"}],
            "temperature": 0.2,
            "top_p": 0.9,
            "stop_sequences": ["END"],
        })
        self.assertEqual(out["temperature"], 0.2)
        self.assertEqual(out["top_p"], 0.9)
        self.assertEqual(out["stop"], ["END"])
        self.assertNotIn("stop_sequences", out)


class TranslateResponseTests(unittest.TestCase):
    def test_text(self):
        resp = {
            "choices": [{"message": {"role": "assistant", "content": "OK"}, "finish_reason": "stop"}],
            "usage": {"prompt_tokens": 12, "completion_tokens": 2},
        }
        out = relay.openai_to_anthropic(resp, "claude-haiku-5-5")
        self.assertTrue(out["id"].startswith("msg_"))
        self.assertEqual(out["type"], "message")
        self.assertEqual(out["role"], "assistant")
        self.assertEqual(out["model"], "claude-haiku-5-5")
        self.assertEqual(out["content"], [{"type": "text", "text": "OK"}])
        self.assertEqual(out["stop_reason"], "end_turn")
        self.assertIsNone(out["stop_sequence"])
        self.assertEqual(out["usage"], {"input_tokens": 12, "output_tokens": 2})

    def test_tool_calls(self):
        resp = {
            "choices": [{
                "message": {
                    "role": "assistant",
                    "content": None,
                    "tool_calls": [{
                        "id": "call_1",
                        "type": "function",
                        "function": {"name": "get_weather", "arguments": "{\"city\": \"Paris\"}"},
                    }],
                },
                "finish_reason": "tool_calls",
            }],
            "usage": {"prompt_tokens": 20, "completion_tokens": 9},
        }
        out = relay.openai_to_anthropic(resp, "claude-haiku-5-5")
        self.assertEqual(out["content"], [
            {"type": "tool_use", "id": "call_1", "name": "get_weather", "input": {"city": "Paris"}},
        ])
        self.assertEqual(out["stop_reason"], "tool_use")

    def test_empty_tool_arguments_and_length_stop(self):
        resp = {
            "choices": [{
                "message": {"role": "assistant", "content": "cut", "tool_calls": [
                    {"id": "call_2", "type": "function", "function": {"name": "ping", "arguments": ""}},
                ]},
                "finish_reason": "length",
            }],
        }
        out = relay.openai_to_anthropic(resp, "claude-haiku-5-5")
        self.assertEqual(out["content"][1]["input"], {})
        self.assertEqual(out["stop_reason"], "max_tokens")


class StreamTranslationTests(unittest.TestCase):
    def test_text_then_tool_call_split_in_three_chunks(self):
        chunks = [
            {"choices": [{"index": 0, "delta": {"role": "assistant", "content": "Hel"}, "finish_reason": None}]},
            {"choices": [{"index": 0, "delta": {"content": "lo"}, "finish_reason": None}]},
            {"choices": [{"index": 0, "delta": {"tool_calls": [
                {"index": 0, "id": "call_1", "type": "function",
                 "function": {"name": "get_weather", "arguments": "{\"ci"}},
            ]}, "finish_reason": None}]},
            {"choices": [{"index": 0, "delta": {"tool_calls": [
                {"index": 0, "function": {"arguments": "ty\": \"Par"}},
            ]}, "finish_reason": None}]},
            {"choices": [{"index": 0, "delta": {"tool_calls": [
                {"index": 0, "function": {"arguments": "is\"}"}},
            ]}, "finish_reason": None}]},
            {"choices": [{"index": 0, "delta": {}, "finish_reason": "tool_calls"}]},
            {"choices": [], "usage": {"prompt_tokens": 10, "completion_tokens": 7}},
        ]
        translator = relay.StreamTranslator("claude-haiku-5-5", message_id="msg_test")
        outputs = []
        for chunk in chunks:
            outputs += translator.feed(chunk)
        outputs += translator.finish()

        expected = [
            ("message_start", {"type": "message_start", "message": {
                "id": "msg_test", "type": "message", "role": "assistant", "model": "claude-haiku-5-5",
                "content": [], "stop_reason": None, "stop_sequence": None,
                "usage": {"input_tokens": 0, "output_tokens": 0},
            }}),
            ("content_block_start", {"type": "content_block_start", "index": 0,
                                     "content_block": {"type": "text", "text": ""}}),
            ("content_block_delta", {"type": "content_block_delta", "index": 0,
                                     "delta": {"type": "text_delta", "text": "Hel"}}),
            ("content_block_delta", {"type": "content_block_delta", "index": 0,
                                     "delta": {"type": "text_delta", "text": "lo"}}),
            ("content_block_stop", {"type": "content_block_stop", "index": 0}),
            ("content_block_start", {"type": "content_block_start", "index": 1,
                                     "content_block": {"type": "tool_use", "id": "call_1",
                                                       "name": "get_weather", "input": {}}}),
            ("content_block_delta", {"type": "content_block_delta", "index": 1,
                                     "delta": {"type": "input_json_delta", "partial_json": "{\"ci"}}),
            ("content_block_delta", {"type": "content_block_delta", "index": 1,
                                     "delta": {"type": "input_json_delta", "partial_json": "ty\": \"Par"}}),
            ("content_block_delta", {"type": "content_block_delta", "index": 1,
                                     "delta": {"type": "input_json_delta", "partial_json": "is\"}"}}),
            ("content_block_stop", {"type": "content_block_stop", "index": 1}),
            ("message_delta", {"type": "message_delta",
                               "delta": {"stop_reason": "tool_use", "stop_sequence": None},
                               "usage": {"output_tokens": 7}}),
            ("message_stop", {"type": "message_stop"}),
        ]
        self.assertEqual(parse_sse(outputs), expected)

        arguments = "".join(data["delta"]["partial_json"] for name, data in parse_sse(outputs)
                            if name == "content_block_delta" and data["delta"]["type"] == "input_json_delta")
        self.assertEqual(json.loads(arguments), {"city": "Paris"})

    def test_empty_stream_still_closes_message(self):
        translator = relay.StreamTranslator("claude-haiku-5-5", message_id="msg_empty")
        events = parse_sse(translator.finish())
        self.assertEqual([name for name, _ in events], ["message_start", "message_delta", "message_stop"])
        self.assertEqual(events[1][1]["delta"]["stop_reason"], "end_turn")
        self.assertEqual(events[1][1]["usage"], {"output_tokens": 0})

    def test_reasoning_content_is_ignored(self):
        translator = relay.StreamTranslator("claude-haiku-5-5", message_id="msg_r")
        out = translator.feed({"choices": [{"index": 0, "delta": {"reasoning_content": "hmm"}}]})
        names = [name for name, _ in parse_sse(out)]
        self.assertEqual(names, ["message_start"])


class RoutingTests(unittest.TestCase):
    def test_route_for(self):
        haiku = {"model": "claude-haiku-5-5"}
        opus = {"model": "claude-opus-4-1"}
        self.assertEqual(relay.route_for("POST", "/v1/messages", haiku), "translate")
        self.assertEqual(relay.route_for("POST", "/v1/messages?beta=true", haiku), "translate")
        self.assertEqual(relay.route_for("POST", "/v1/messages/count_tokens", haiku), "count")
        self.assertEqual(relay.route_for("POST", "/v1/messages", opus), "passthrough")
        self.assertEqual(relay.route_for("GET", "/v1/messages", haiku), "passthrough")
        self.assertEqual(relay.route_for("POST", "/v1/models", haiku), "passthrough")
        self.assertEqual(relay.route_for("POST", "/v1/messages", None), "passthrough")

    def test_parse_body(self):
        self.assertEqual(relay.parse_body(b"{\"model\": \"x\"}"), {"model": "x"})
        self.assertIsNone(relay.parse_body(b"not json"))
        self.assertIsNone(relay.parse_body(b"[1, 2]"))

    def test_chunked_request_body_is_decoded(self):
        self.assertEqual(relay.read_chunked(io.BytesIO(b"5\r\nhello\r\n6\r\n world\r\n0\r\n\r\n")), b"hello world")


class KeyTests(unittest.TestCase):
    def test_key_from_environment(self):
        with mock.patch.dict(os.environ, {"LITHOSAI_API_KEY": "from-env"}):
            self.assertEqual(relay.load_lithos_key(), "from-env")


class RequestGuardTests(unittest.TestCase):
    def setUp(self):
        self.forwarded = []

        def forward(handler, *args):
            self.forwarded.append(handler.path)
            handler.send_json(200, {"forwarded": True})

        patches = [
            mock.patch.object(relay.Relay, "passthrough", forward),
            mock.patch.object(relay.Relay, "haiku_messages", forward),
            mock.patch.object(relay, "LITHOS_KEY", "test-key"),
            mock.patch.object(relay, "log_line"),
        ]
        for p in patches:
            p.start()
            self.addCleanup(p.stop)
        self.server = relay.ThreadingHTTPServer(("127.0.0.1", 0), relay.Relay)
        self.server.daemon_threads = True
        self.port = self.server.server_address[1]
        thread = threading.Thread(target=self.server.serve_forever, kwargs={"poll_interval": 0.05}, daemon=True)
        thread.start()
        self.addCleanup(self.server.server_close)
        self.addCleanup(self.server.shutdown)

    def send(self, headers):
        body = json.dumps({"model": "claude-haiku-5-5", "max_tokens": 10,
                           "messages": [{"role": "user", "content": "x"}]}).encode("utf-8")
        conn = http.client.HTTPConnection("127.0.0.1", self.port, timeout=10)
        try:
            conn.request("POST", "/v1/messages", body=body,
                         headers=dict({"Content-Type": "text/plain"}, **headers))
            resp = conn.getresponse()
            return resp.status, resp.read()
        finally:
            conn.close()

    def test_local_client_is_served(self):
        status, _ = self.send({"Host": "127.0.0.1:%d" % self.port})
        self.assertEqual(status, 200)
        self.assertEqual(self.forwarded, ["/v1/messages"])

    def test_localhost_name_is_served(self):
        status, _ = self.send({"Host": "localhost:%d" % self.port})
        self.assertEqual(status, 200)

    def test_web_page_post_is_refused(self):
        status, _ = self.send({"Host": "127.0.0.1:%d" % self.port, "Origin": "https://evil.example"})
        self.assertEqual(status, 403)
        self.assertEqual(self.forwarded, [])

    def test_null_origin_is_refused(self):
        status, _ = self.send({"Host": "127.0.0.1:%d" % self.port, "Origin": "null"})
        self.assertEqual(status, 403)
        self.assertEqual(self.forwarded, [])

    def test_rebound_host_is_refused(self):
        status, _ = self.send({"Host": "evil.example:%d" % self.port})
        self.assertEqual(status, 403)
        self.assertEqual(self.forwarded, [])

    def test_other_port_is_refused(self):
        status, _ = self.send({"Host": "127.0.0.1:%d" % (self.port + 1)})
        self.assertEqual(status, 403)
        self.assertEqual(self.forwarded, [])


if __name__ == "__main__":
    unittest.main()
