import Foundation

var failures: [String] = []

func page(_ image: String) -> String {
    #"<html><head><meta property="og:image" content="\#(image)"></head></html>"#
}

let apple = Cover.pageArtwork(in: page("https://is1-ssl.mzstatic.com/image/thumb/Music/v4/ab/cd/1200x630wp-60.jpg"))
if apple != "https://is1-ssl.mzstatic.com/image/thumb/Music/v4/ab/cd/1400x1400bb.jpg" {
    failures.append("Apple's own album cover is not picked up: \(apple ?? "nil")")
}

let refused = [
    "https://evil.example/mzstatic.com/1200x630wp-60.jpg",
    "https://evilmzstatic.com/a/1200x630wp-60.jpg",
    "https://is1-ssl.mzstatic.com.evil.example/a/1200x630wp-60.jpg",
    "http://is1-ssl.mzstatic.com/a/1200x630wp-60.jpg",
    "file:///var/mobile/Containers/mzstatic.com/1200x630wp-60.jpg",
]
for address in refused {
    if let picked = Cover.pageArtwork(in: page(address)) {
        failures.append("a page's cover at \(address) is kept as \(picked)")
    }
}

if failures.isEmpty {
    print("ok: album covers come only from Apple's artwork host")
} else {
    for failure in failures { print("FAIL \(failure)") }
    exit(1)
}
