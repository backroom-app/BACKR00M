import { md5Hex } from "./md5.ts";
import { ApiError, dateText, profileCode, renderError, signature, signedBy, xml } from "./protocol.ts";

function equal(actual: unknown, expected: unknown, what: string) {
  if (JSON.stringify(actual) !== JSON.stringify(expected)) {
    throw new Error(`${what}: got ${JSON.stringify(actual)}, expected ${JSON.stringify(expected)}`);
  }
}

Deno.test("md5 gives RFC 1321's answers and reads text as UTF-8", () => {
  equal(md5Hex(""), "d41d8cd98f00b204e9800998ecf8427e", "empty");
  equal(md5Hex("abc"), "900150983cd24fb0d6963f7d28e17f72", "abc");
  equal(md5Hex("message digest"), "f96b697d7cb7938d525a2f31aaf161d0", "message digest");
  equal(md5Hex("1234567890".repeat(8)), "57edf4a22be3c955ac49da2e2107b67a", "80 digits");
  equal(md5Hex("a".repeat(1000)), "cabe45dcc9ae5b66ba86600cca6b8ba8", "a thousand letters, many blocks");
  equal(md5Hex("Beyoncé – Déjà Vu 🎵"), "ce728bcdb344cd1b4cc7b0e94f9b210b", "accents and emoji");
});

Deno.test("api_sig is Last.fm's: names sorted, name and value joined, the secret last, format and callback left out", () => {
  const params = { method: "auth.getSession", token: "yyyyyy", api_key: "xxxxxxxx" };
  equal(signature(params, "mysecret"), "f462da5c166769c6c6014860b36a02af", "the documented auth.getSession example");
  equal(signature({ ...params, format: "json", callback: "cb" }, "mysecret"), "f462da5c166769c6c6014860b36a02af", "format and callback");
  equal(signedBy({ ...params, api_sig: "F462DA5C166769C6C6014860B36A02AF" }, "mysecret"), true, "a signature in capitals");
  equal(signedBy({ ...params, api_sig: "f462da5c166769c6c6014860b36a02af" }, "othersecret"), false, "another secret");
  equal(signedBy({ ...params, token: "zzzzzz", api_sig: "f462da5c166769c6c6014860b36a02af" }, "mysecret"), false, "a changed value");
});

Deno.test("answers in XML are Last.fm's lfm envelope: @attr and #text become attributes and text", () => {
  const answer = {
    scrobbles: {
      scrobble: {
        artist: { corrected: "0", "#text": "Test Artist" },
        album: { corrected: "0", "#text": "" },
        track: { corrected: "0", "#text": "Test Track" },
        ignoredMessage: { code: "0", "#text": "" },
        albumArtist: { corrected: "0", "#text": "" },
        timestamp: "1287141093",
      },
      "@attr": { ignored: 0, accepted: 1 },
    },
  };
  equal(
    xml(answer),
    '<?xml version="1.0" encoding="UTF-8"?>\n<lfm status="ok"><scrobbles ignored="0" accepted="1"><scrobble>' +
      '<artist corrected="0">Test Artist</artist><album corrected="0"></album><track corrected="0">Test Track</track>' +
      '<ignoredMessage code="0"></ignoredMessage><albumArtist corrected="0"></albumArtist>' +
      "<timestamp>1287141093</timestamp></scrobble></scrobbles></lfm>",
    "the documented track.scrobble answer",
  );
  equal(xml({}), '<?xml version="1.0" encoding="UTF-8"?>\n<lfm status="ok"></lfm>', "track.love's empty answer");
  equal(
    xml({ session: { name: "MyLastFMUsername", key: "d580d57f32848f5dcf574d1ce18d78b2", subscriber: 0 } }),
    '<?xml version="1.0" encoding="UTF-8"?>\n<lfm status="ok"><session><name>MyLastFMUsername</name>' +
      "<key>d580d57f32848f5dcf574d1ce18d78b2</key><subscriber>0</subscriber></session></lfm>",
    "the documented auth.getSession answer",
  );
  equal(
    xml({ t: { track: [{ name: "A & <B>", "@attr": { nowplaying: "true" } }, { name: "C" }], image: [{ size: "small", "#text": "" }] } }),
    '<?xml version="1.0" encoding="UTF-8"?>\n<lfm status="ok"><t><track nowplaying="true"><name>A &amp; &lt;B&gt;</name></track>' +
      '<track><name>C</name></track><image size="small"></image></t></lfm>',
    "lists repeat the element and text is escaped",
  );
});

Deno.test("errors are Last.fm's: XML with the code attribute, JSON with error and message", async () => {
  const xmlError = renderError(new ApiError(10), "xml");
  equal(xmlError.status, 403, "invalid key status");
  equal(
    await xmlError.text(),
    '<?xml version="1.0" encoding="UTF-8"?>\n<lfm status="failed"><error code="10">Invalid API key - You must be granted a valid key by Backroom</error></lfm>',
    "XML error",
  );
  const jsonError = renderError(new ApiError(9), "json");
  equal(await jsonError.json(), { error: 9, message: "Invalid session key - Please re-authenticate" }, "JSON error");
  equal(renderError(new ApiError(29), "json").status, 429, "rate limit status");
});

Deno.test("dates read like Last.fm's and profile links use the app's 22-letter code", () => {
  equal(dateText(1287141093), "15 Oct 2010, 11:11", "a scrobble date");
  equal(profileCode("00000000-0000-0000-0000-000000000000"), "AAAAAAAAAAAAAAAAAAAAAA", "zero id");
  equal(profileCode("fbfbfbfb-ffff-4000-8000-000000000001").length, 22, "code length");
  equal(profileCode("not an id"), "", "a bad id");
});
