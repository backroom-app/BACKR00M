import { md5Hex } from "./md5.ts";

export type Params = Record<string, string>;
export type Format = "xml" | "json";
export type Answer = Record<string, unknown>;

export const ERRORS: Readonly<Record<number, { message: string; status: number }>> = Object.freeze({
  2: { message: "Invalid service - This service does not exist", status: 400 },
  3: { message: "Invalid Method - No method with that name in this package", status: 400 },
  4: { message: "Authentication Failed - You do not have permissions to access the service", status: 403 },
  5: { message: "Invalid format - This service doesn't exist in that format", status: 400 },
  6: { message: "Invalid parameters - Your request is missing a required parameter", status: 400 },
  7: { message: "Invalid resource specified", status: 400 },
  8: { message: "Operation failed - Most likely the backend service failed. Please try again.", status: 500 },
  9: { message: "Invalid session key - Please re-authenticate", status: 403 },
  10: { message: "Invalid API key - You must be granted a valid key by Backroom", status: 403 },
  11: { message: "Service Offline - This service is temporarily offline. Try again later.", status: 503 },
  13: { message: "Invalid method signature supplied", status: 403 },
  14: { message: "Unauthorized Token - This token has not been authorized", status: 403 },
  15: { message: "This token has expired", status: 403 },
  16: { message: "The service is temporarily unavailable, please try again.", status: 503 },
  17: { message: "Login: User requires to be logged in", status: 403 },
  26: { message: "Suspended API key - Access for your account has been suspended, please contact Backroom", status: 403 },
  29: { message: "Rate limit exceeded - Your IP has made too many requests in a short period", status: 429 },
});

export class ApiError extends Error {
  constructor(readonly code: number, message?: string) {
    super(message ?? ERRORS[code]?.message ?? "Operation failed");
  }
}

export function signature(params: Params, secret: string): string {
  const keys = Object.keys(params).filter((k) => k !== "format" && k !== "callback" && k !== "api_sig").sort();
  return md5Hex(keys.map((k) => k + params[k]).join("") + secret);
}

export function signedBy(params: Params, secret: string): boolean {
  const given = (params.api_sig ?? "").toLowerCase();
  const wanted = signature(params, secret);
  if (given.length !== wanted.length) return false;
  let diff = 0;
  for (let i = 0; i < wanted.length; i++) diff |= given.charCodeAt(i) ^ wanted.charCodeAt(i);
  return diff === 0;
}

export function formatOf(params: Params): Format {
  return params.format?.toLowerCase() === "json" ? "json" : "xml";
}

const XML_HEAD = '<?xml version="1.0" encoding="UTF-8"?>\n';

function escapeXml(text: string): string {
  return text.replace(/&/g, "&amp;").replace(/</g, "&lt;").replace(/>/g, "&gt;").replace(/"/g, "&quot;").replace(/'/g, "&apos;");
}

function scalar(value: unknown): boolean {
  return value === null || ["string", "number", "boolean"].includes(typeof value);
}

function attributes(entries: [string, unknown][]): string {
  return entries.map(([k, v]) => ` ${k}="${escapeXml(String(v ?? ""))}"`).join("");
}

function element(name: string, value: unknown): string {
  if (Array.isArray(value)) return value.map((item) => element(name, item)).join("");
  if (scalar(value)) return `<${name}>${escapeXml(String(value ?? ""))}</${name}>`;
  const object = value as Record<string, unknown>;
  const attr = object["@attr"] && typeof object["@attr"] === "object"
    ? Object.entries(object["@attr"] as Record<string, unknown>)
    : [];
  const rest = Object.entries(object).filter(([k]) => k !== "@attr");
  if ("#text" in object) {
    const extra = rest.filter(([k, v]) => k !== "#text" && scalar(v));
    return `<${name}${attributes([...extra, ...attr])}>${escapeXml(String(object["#text"] ?? ""))}</${name}>`;
  }
  return `<${name}${attributes(attr)}>${rest.map(([k, v]) => element(k, v)).join("")}</${name}>`;
}

export function xml(answer: Answer): string {
  return `${XML_HEAD}<lfm status="ok">${Object.entries(answer).map(([k, v]) => element(k, v)).join("")}</lfm>`;
}

export function render(answer: Answer, format: Format): Response {
  if (format === "json") {
    return new Response(JSON.stringify(answer), { headers: { "content-type": "application/json; charset=utf-8" } });
  }
  return new Response(xml(answer), { headers: { "content-type": "text/xml; charset=utf-8" } });
}

export function renderError(error: ApiError, format: Format): Response {
  const status = ERRORS[error.code]?.status ?? 400;
  if (format === "json") {
    return new Response(JSON.stringify({ error: error.code, message: error.message }), {
      status,
      headers: { "content-type": "application/json; charset=utf-8" },
    });
  }
  const body = `${XML_HEAD}<lfm status="failed"><error code="${error.code}">${escapeXml(error.message)}</error></lfm>`;
  return new Response(body, { status, headers: { "content-type": "text/xml; charset=utf-8" } });
}

export async function readParams(req: Request, maxBytes: number): Promise<Params | null> {
  const params: Params = {};
  for (const [k, v] of new URL(req.url).searchParams) params[k] = v;
  if (req.method === "POST") {
    const declared = req.headers.get("content-length");
    if (declared !== null && (!/^\d+$/.test(declared) || Number(declared) > maxBytes)) return null;
    const raw = await req.text();
    if (raw.length > maxBytes) return null;
    const type = (req.headers.get("content-type") ?? "").toLowerCase();
    if (raw && (type.includes("application/x-www-form-urlencoded") || type === "" || type.startsWith("text/plain"))) {
      for (const [k, v] of new URLSearchParams(raw)) params[k] = v;
    }
  }
  return params;
}

export function dateText(seconds: number): string {
  const d = new Date(seconds * 1000);
  const months = ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"];
  const two = (n: number) => String(n).padStart(2, "0");
  return `${two(d.getUTCDate())} ${months[d.getUTCMonth()]} ${d.getUTCFullYear()}, ${two(d.getUTCHours())}:${two(d.getUTCMinutes())}`;
}

export function profileCode(id: string): string {
  const hex = id.replace(/-/g, "");
  if (!/^[0-9a-f]{32}$/i.test(hex)) return "";
  const bytes = new Uint8Array(16);
  for (let i = 0; i < 16; i++) bytes[i] = parseInt(hex.slice(i * 2, i * 2 + 2), 16);
  return btoa(String.fromCharCode(...bytes)).replace(/\+/g, "-").replace(/\//g, "_").replace(/=+$/, "");
}
