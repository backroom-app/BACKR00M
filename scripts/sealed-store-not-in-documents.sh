#!/bin/zsh
cd "${0:A:h}/.."
root=${1:-AppleMusicReplica}
keychain=$root/Backend/Support/KeychainStore.swift
place=$root/Backend/Store/SealedPlace.swift
fail=0
[[ -f $keychain ]] || { print -r -- "sealed-store-not-in-documents: $keychain not found (moved?)"; exit 1 }
flat=$(tr '\n' ' ' < $keychain)
if print -r -- "$flat" | grep -qE 'SavedFile(<[^(]*>)?\([[:space:]]*CredentialsFile\.name'; then
  print -r -- "KeychainStore's sealed file is made with SavedFile(name:), which puts it in Documents, where the Files app shows it."; fail=1
fi
print -r -- "$flat" | grep -q 'SealedPlace\.live\.adopt(' || { print -r -- "KeychainStore's sealed file must live in SealedPlace.live (Application Support, kept out of backups)."; fail=1 }
inside=$(grep -nE 'DatabaseStore\.folder|documentDirectory' $keychain | grep -v 'movingFrom:')
if [[ -n $inside ]]; then
  print -r -- "KeychainStore may name Documents only as the place its old sealed file moves from (movingFrom:):"; print -r -- "$inside"; fail=1
fi
if [[ ! -f $place ]]; then
  print -r -- "sealed-store-not-in-documents: $place not found (moved?)"; fail=1
else
  inside=$(grep -nE 'DatabaseStore\.folder|documentDirectory' $place)
  [[ -z $inside ]] || { print -r -- "SealedPlace must not be in Documents:"; print -r -- "$inside"; fail=1 }
  grep -q 'applicationSupportDirectory' $place || { print -r -- "SealedPlace.live must be in Application Support."; fail=1 }
  grep -q 'isExcludedFromBackup = true' $place || { print -r -- "SealedPlace must keep its folder out of backups."; fail=1 }
fi
exit $fail
