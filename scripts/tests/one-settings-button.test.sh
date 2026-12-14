#!/bin/zsh
here=${0:A:h}
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
mkdir -p "$tmpdir"/App/Views/{Shared,Stats}
print -r -- 'struct SettingsTopBarButton: View {
    var body: some View { TopBarButton(systemName: "gearshape", label: "Settings", action: action) }
}' > "$tmpdir/App/Views/Shared/ToolbarChrome.swift"
print -r -- 'SettingsTopBarButton(action: openSettings)' > "$tmpdir/App/Views/Stats/RadioView.swift"
AMR_GUARD_ROOT=$tmpdir "$here/../one-settings-button.sh" App >/dev/null || { print "FAIL: the shared gear was flagged"; exit 1 }
print -r -- 'TopBarButton(systemName: "ellipsis", label: "Settings", action: openSettings)' > "$tmpdir/App/Views/Stats/RadioView.swift"
AMR_GUARD_ROOT=$tmpdir "$here/../one-settings-button.sh" App >/dev/null && { print "FAIL: a ••• Settings button got through"; exit 1 }
print -r -- 'TopBarButton(systemName: "gearshape", label: "Open Settings") { show = true }' > "$tmpdir/App/Views/Stats/RadioView.swift"
AMR_GUARD_ROOT=$tmpdir "$here/../one-settings-button.sh" App >/dev/null && { print "FAIL: a hand-made gear got through"; exit 1 }
"$here/../one-settings-button.sh" || { print "FAIL: a top-bar Settings button in the app is not the shared gear (owner, Dec 14)"; exit 1 }
print "one-settings-button: ok"
