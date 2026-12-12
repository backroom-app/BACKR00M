import Foundation

func mustNotCompileLogv(_ args: CVarArg...) { withVaList(args) { NSLogv("%@", $0) } }
