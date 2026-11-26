#!/bin/zsh
cd "${0:A:h}/.."
hits=$(grep -rnE 'KeychainStore\.(rawSave|rawDelete|save|delete)\([^)]*"create\.(session|email|password)"|CreateService\.shared\.(store|remember|signOut|handleCallback|deleteAccount|purgeLocalCreateData)' AppleMusicReplicaTests)
[[ -z "$hits" ]] || { print -r -- "Tests use their own CreateService(keychainPrefix:), never the signed-in one:"; print -r -- "$hits"; exit 1; }
