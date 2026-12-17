#!/bin/zsh
set -u
cd "${0:A:h}/.." || exit 1
app=Backroom/Backend/Support/Lantern.swift
pub=supabase/functions/_shared/lantern-pub.ts
placeholder=AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA=
project=${SUPABASE_PROJECT_REF:-vijczwrpucywnpjxfoex}

usage="Usage: scripts/lantern-key.sh [--rotate] [--out FILE]
Makes a new Lantern signing key pair, sets the private half as the Supabase
secret LANTERN_SIGNING_KEY (project $project, or SUPABASE_PROJECT_REF), and
writes the public half into Lantern.publicKey and $pub.
With --out FILE the private half is written to FILE (outside the repo, readable
only by you, as LANTERN_SIGNING_KEY=...) instead of being set on Supabase."
rotate=0
out=
while (( $# )); do
  case $1 in
    --rotate) rotate=1 ;;
    --out) [[ $# -ge 2 && -n $2 ]] || { print -r -- "$usage"; exit 1 }; out=$2; shift ;;
    *) print -r -- "$usage"; exit 1 ;;
  esac
  shift
done
if [[ -n $out ]]; then
  outdir=${out:h}
  [[ -d $outdir ]] || { print -r -- "The folder for $out does not exist."; exit 1 }
  out=${outdir:A}/${out:t}
  case $out/ in
    $PWD/*) print -r -- "The private key never goes inside the repo; pick a file outside $PWD."; exit 1 ;;
  esac
fi

current=$(sed -n 's/^    static let publicKey = "\(.*\)"$/\1/p' $app)
[[ -n $current ]] || { print -r -- "Could not find Lantern.publicKey in $app."; exit 1 }
[[ -f $pub ]] || { print -r -- "Could not find $pub."; exit 1 }
if [[ $current != $placeholder && $rotate -eq 0 ]]; then
  print -r -- "A Lantern key is already set. A new one makes every app already installed refuse new passes until it is updated."
  print -r -- "Run again with --rotate to replace it anyway."
  exit 1
fi

[[ -n $out ]] || command -v supabase >/dev/null || { print -r -- "The supabase command is missing (brew install supabase/tap/supabase), then supabase login."; exit 1 }

tmpdir=$(mktemp -d) || exit 1
trap 'rm -rf "$tmpdir"' EXIT INT TERM
umask 077

ssl=
for candidate in ${OPENSSL:-} /opt/homebrew/opt/openssl@3/bin/openssl /usr/local/opt/openssl@3/bin/openssl $(command -v openssl); do
  [[ -x $candidate ]] || continue
  if $candidate genpkey -algorithm ed25519 -outform DER -out $tmpdir/probe.der >/dev/null 2>&1; then
    ssl=$candidate
    break
  fi
done
rm -f $tmpdir/probe.der
[[ -n $ssl ]] || { print -r -- "No openssl here can make Ed25519 keys (the one in macOS cannot): brew install openssl@3."; exit 1 }

hex() { od -An -v -tx1 | tr -d ' \n' }

$ssl genpkey -algorithm ed25519 -outform DER -out $tmpdir/key.der || { print -r -- "openssl could not make the key."; exit 1 }
[[ $(wc -c < $tmpdir/key.der | tr -d ' ') == 48 && $(head -c 16 $tmpdir/key.der | hex) == 302e020100300506032b657004220420 ]] \
  || { print -r -- "The new key is not a 48-byte Ed25519 PKCS8 key."; exit 1 }
$ssl pkey -inform DER -in $tmpdir/key.der -pubout -outform DER -out $tmpdir/public.der || { print -r -- "openssl could not read the public key."; exit 1 }
[[ $(wc -c < $tmpdir/public.der | tr -d ' ') == 44 && $(head -c 12 $tmpdir/public.der | hex) == 302a300506032b6570032100 ]] \
  || { print -r -- "The public key is not a 32-byte Ed25519 key."; exit 1 }
public=$(tail -c 32 $tmpdir/public.der | base64 | tr -d '\n')
[[ ${#public} -eq 44 && $public != $placeholder ]] || { print -r -- "Could not read the new public key."; exit 1 }

print -rn -- "LANTERN_SIGNING_KEY=" > $tmpdir/secret.env
base64 < $tmpdir/key.der | tr -d '\n' >> $tmpdir/secret.env
print >> $tmpdir/secret.env
rm -f $tmpdir/key.der

if [[ -n $out ]]; then
  rm -f $out
  if ! cp $tmpdir/secret.env $out || ! chmod 600 $out; then
    rm -f $out
    print -r -- "Writing $out failed. Nothing in the repo was changed."
    exit 1
  fi
elif ! supabase secrets set --project-ref "$project" --env-file $tmpdir/secret.env; then
  print -r -- "Setting the secret failed. Nothing in the repo was changed."
  exit 1
fi
rm -f $tmpdir/secret.env

perl -pi -e 's|^    static let publicKey = ".*"$|    static let publicKey = "'"$public"'"|' $app
print -r -- "export const LANTERN_PUBLIC_KEY = \"$public\";" > $pub
written=$(sed -n 's/^    static let publicKey = "\(.*\)"$/\1/p' $app)
if [[ $written != $public || $(sed -n 's/^export const LANTERN_PUBLIC_KEY = "\(.*\)";$/\1/p' $pub) != $public ]]; then
  print -r -- "The secret is set, but the public key could not be written. Put this in Lantern.publicKey and $pub by hand: $public"
  exit 1
fi

print -r -- "Made a new Lantern key pair."
if [[ -n $out ]]; then
  print -r -- "  Private key: written to $out (only you can read it). Set it as the Supabase secret LANTERN_SIGNING_KEY on project $project, then delete the file."
else
  print -r -- "  Private key: set as the Supabase secret LANTERN_SIGNING_KEY on project $project. It was never written into the repo."
fi
print -r -- "  Public key $public written to:"
print -r -- "    $app (Lantern.publicKey)"
print -r -- "    $pub (LANTERN_PUBLIC_KEY)"
print -r -- "Next: commit those two files, redeploy the lantern and lantern-claim functions"
print -r -- "(supabase functions deploy <name> --project-ref $project for each; the public key is part of their code),"
print -r -- "and build the app. Passes signed before now no longer check out."
