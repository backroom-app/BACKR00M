#!/bin/zsh
cd "${0:A:h}/../.."
app=$PWD/Backroom
keychain=$app/Backend/Support/KeychainStore.swift
fail=0
awk '/static func sealedFile\(/,/^    }$/' $keychain | grep -q 'SealedPlace\.live\.adopt(' || { echo "FAIL KeychainStore moves its sealed file out of Documents before the first read"; fail=1 }
awk '/static func sealedFile\(/,/^    }$/' $keychain | grep -q 'SavedFile(url: place\.url, backupURL: place\.backupURL' || { echo "FAIL KeychainStore reads its sealed file where SealedPlace put it"; fail=1 }
grep -q 'static let file = sealedFile()' $keychain || { echo "FAIL KeychainStore's sealed file comes from sealedFile()"; fail=1 }
grep -nE 'CredentialsFile\.name|Credentials\.json' $app/Backend/SavedData/AppDataRegistry.swift && { echo "FAIL the sealed file is not one of the app's tracked Documents files"; fail=1 }
exit $fail
