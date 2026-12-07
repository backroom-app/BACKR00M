#!/bin/zsh
cd "${0:A:h}/../.."
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
app=$PWD/AppleMusicReplica
engine=$app/Backend/Modules/ModuleEngine.swift
keychain=$app/Backend/Support/KeychainStore.swift
fail=0
out=$tmpdir/module-settings-sealed-test
if swiftc -o "$out" AppleMusicReplica/Backend/Modules/ModuleMoves.swift scripts/tests/module-settings-sealed/main.swift >$tmpdir/build.log 2>&1; then
  "$out" || fail=1
else
  echo "FAIL the sealed module settings test does not build:"; grep -m3 'error:' $tmpdir/build.log; fail=1
fi
awk '/static func setSettingValue\(/,/^    }$/' $engine | grep -q 'FileDefaults' && { echo "FAIL a module setting typed in Settings is still written to settings.json"; fail=1 }
awk '/static func setSettingValue\(/,/^    }$/' $engine | grep -q 'KeychainStore\.' || { echo "FAIL a module setting typed in Settings is saved in the sealed store"; fail=1 }
awk '/static func (saved|settingValue)\(/,/^    }$/' $engine | grep -q 'FileDefaults' && { echo "FAIL module settings are still read from settings.json"; fail=1 }
awk '/static func (saved|settingValue)\(/,/^    }$/' $engine | grep -q 'KeychainStore\.' || { echo "FAIL module settings are read from the sealed store"; fail=1 }
awk '/func callContext\(/,/^    }$/' $engine | grep -q 'FileDefaults' && { echo "FAIL a module call gets its settings from settings.json"; fail=1 }
awk '/static func quality\(in/,/^    }$/' $engine | grep -q 'FileDefaults' && { echo "FAIL the quality choice is read from somewhere Settings no longer writes it"; fail=1 }
awk '/static func forgetSettings\(/,/^    }$/' $engine | grep -q 'KeychainStore\.' || { echo "FAIL removing a module deletes its sealed settings"; fail=1 }
awk '/static func moveSettings\(/,/^    }$/' $engine | grep -q 'moveSealed(' || { echo "FAIL a module moved to a new address keeps its sealed settings"; fail=1 }
awk '/static func adoptLegacySettings\(/,/^    }$/' $engine | grep -q 'sealPlainSettings(' || { echo "FAIL module settings saved in plain text before are sealed at load"; fail=1 }
grep -q 'static func fileValue(account:' $keychain || { echo "FAIL the sealed store can be read without asking the Keychain"; fail=1 }
grep -q 'static func updateFileValues(prefix:' $keychain || { echo "FAIL the sealed store can change a group of values at once"; fail=1 }
awk '/static func fileValue\(/,/^    }$/' $keychain | grep -q 'rawRead' && { echo "FAIL reading a module setting asks the Keychain on every module call"; fail=1 }
exit $fail
