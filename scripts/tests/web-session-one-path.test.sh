#!/bin/zsh
here=${0:A:h}
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
mkdir -p "$tmpdir/App/Backend/Import/WebSessionImport" "$tmpdir/App/Views"
guard() { AMR_GUARD_ROOT=$tmpdir "$here/../web-session-one-path.sh" App >/dev/null }
print -r -- 'try? await view.callAsyncJavaScript(script, arguments: [:], in: nil, contentWorld: .page)' > "$tmpdir/App/Backend/Import/WebSessionImport/A.swift"
guard || { print "FAIL: the session reader's own folder flagged"; exit 1 }
print -r -- 'view.evaluateJavaScript("document.cookie")' > "$tmpdir/App/Views/B.swift"
guard && { print "FAIL: a script run in a view not caught"; exit 1 }
print -r -- 'config.userContentController.addUserScript(x)' > "$tmpdir/App/Views/B.swift"
guard && { print "FAIL: an injected user script not caught"; exit 1 }
print -r -- 'final class Tap: NSObject, WKScriptMessageHandler {}' > "$tmpdir/App/Views/B.swift"
guard && { print "FAIL: a script message handler outside the folder not caught"; exit 1 }
rm "$tmpdir/App/Views/B.swift"
"$here/../web-session-one-path.sh" || { print "FAIL: the app runs page scripts outside WebSessionImport"; exit 1 }
print "web-session-one-path: ok"
