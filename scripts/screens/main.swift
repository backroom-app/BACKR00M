import Foundation

let words = Array(CommandLine.arguments.dropFirst())
switch words.first {
case "names":
    for screen in NamedScreen.allCases {
        print(screen.rawValue)
    }
case "ready" where words.count == 4:
    guard let top = Double(words[2]), let scale = Double(words[3]) else { exit(2) }
    print(NamedScreen.readyLine(name: words[1], top: top, scale: scale))
case "fail" where words.count >= 3:
    print(NamedScreen.failLine(name: words[1], reason: words[2], facts: words.count > 3 ? words[3] : ""))
default:
    FileHandle.standardError.write(Data("usage: names | ready <name> <top> <scale> | fail <name> <reason> [facts]\n".utf8))
    exit(2)
}
