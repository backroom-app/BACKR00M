import Foundation

var failures: [String] = []

func expect(_ ok: Bool, _ what: String) {
    if !ok { failures.append(what) }
}

expect(AddressCheck.isWithin("rr3---sn-p5qlsn7s.googlevideo.com", "googlevideo.com"), "a real stream host is not matched")
expect(AddressCheck.isWithin("googlevideo.com", "googlevideo.com"), "the bare stream domain is not matched")
expect(AddressCheck.isWithin("RR3---SN-P5QLSN7S.GOOGLEVIDEO.COM", "googlevideo.com"), "an upper-case stream host is not matched")
expect(!AddressCheck.isWithin("evilgooglevideo.com", "googlevideo.com"), "evilgooglevideo.com is matched")
expect(!AddressCheck.isWithin("googlevideo.com.evil.example", "googlevideo.com"), "a look-alike host is matched")
expect(!AddressCheck.isWithin("", "googlevideo.com"), "an empty host is matched")
expect(!AddressCheck.isWithin(nil, "googlevideo.com"), "no host is matched")

if failures.isEmpty {
    print("ok: gated stream hosts match only the domain and its subdomains")
} else {
    for failure in failures { print("FAIL \(failure)") }
    exit(1)
}
