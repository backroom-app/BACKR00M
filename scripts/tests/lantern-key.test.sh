#!/bin/zsh
cd "${AMR_GUARD_ROOT:-${0:A:h}/../..}" || exit 1
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
app=AppleMusicReplica
support=$app/Backend/Support
shared=supabase/functions/_shared
fail=0

app_key() { sed -n 's/^    static let publicKey = "\(.*\)"$/\1/p' $1/$support/Lantern.swift }
server_key() { sed -n 's/^export const LANTERN_PUBLIC_KEY = "\(.*\)";$/\1/p' $1/$shared/lantern-pub.ts 2>/dev/null }

appKey=$(app_key .)
serverKey=$(server_key .)
[[ -n $appKey ]] || { echo "FAIL Lantern.publicKey was not found in $support/Lantern.swift"; fail=1 }
[[ -n $serverKey ]] || { echo "FAIL $shared/lantern-pub.ts is missing or does not hold LANTERN_PUBLIC_KEY"; fail=1 }
[[ $appKey == $serverKey ]] || { echo "FAIL the app's Lantern.publicKey ($appKey) is not $shared/lantern-pub.ts ($serverKey)"; fail=1 }
grep -qx 'import { LANTERN_PUBLIC_KEY } from "./lantern-pub.ts";' $shared/lantern.ts 2>/dev/null \
  || { echo "FAIL $shared/lantern.ts does not import its public key from lantern-pub.ts (a file read at run time is not deployed)"; fail=1 }
[[ ! -e $shared/lantern.pub ]] || { echo "FAIL $shared/lantern.pub is back; the functions take the public key only from lantern-pub.ts"; fail=1 }
python3 -c 'import base64, sys; sys.exit(len(base64.b64decode(sys.argv[1], validate=True)) != 32)' "$appKey" 2>/dev/null \
  || { echo "FAIL Lantern.publicKey is not 32 bytes of base64"; fail=1 }

expected=$'backroom.lantern.keep\nbackroom.lantern.month\nbackroom.lantern.year'
appIDs=$(grep -oE '"backroom\.lantern\.[A-Za-z0-9_.]+"' $support/Lantern+Store.swift | tr -d '"' | sort -u)
serverIDs=$(grep -oE '"backroom\.lantern\.[A-Za-z0-9_.]+"' $shared/lantern.ts 2>/dev/null | tr -d '"' | sort -u)
[[ $appIDs == $expected ]] || { echo "FAIL the app's product ids are not month, year and keep:"; print -r -- "$appIDs"; fail=1 }
[[ $appIDs == $serverIDs ]] || { echo "FAIL the app and the server ($shared/lantern.ts) list different product ids:"; print -r -- "app: ${appIDs//$'\n'/ }"; print -r -- "server: ${serverIDs//$'\n'/ }"; fail=1 }

testSeed=$(python3 -c 'import json, sys; print(json.load(open(sys.argv[1]))["test_seed_hex"])' scripts/tests/lantern/server-token.json 2>/dev/null)
[[ $testSeed =~ '^[0-9a-f]{64}$' ]] || { echo "FAIL the shared test key could not be read"; fail=1 }
testKey=$(python3 -c 'import base64, sys; print(base64.b64encode(bytes.fromhex("302e020100300506032b657004220420" + sys.argv[1])).decode())' "$testSeed" 2>/dev/null)
leaks() { python3 scripts/lantern-key-leaks.py $1 "$testSeed" ${appKey:+"$appKey"} ${serverKey:+"$serverKey"} }
found=$(leaks .) || { echo "FAIL the key scan did not run"; fail=1 }
[[ -z $found ]] || { echo "FAIL private key material is committed:"; print -r -- "$found"; fail=1 }

probe=$tmpdir/probe
git init -q $probe
python3 - $probe "$testKey" "$testSeed" <<'EOF'
import os, sys
probe, test_key, test_seed = sys.argv[1:]
prefix = "302e020100300506032b657004220420"
open(os.path.join(probe, "allowed.txt"), "w").write(
    f'ok = "{test_key}"\n'
    + "\n".join(test_key[i:i + 20] for i in range(0, 64, 20)) + "\n"
    + f'"test_seed_hex": "{test_seed}"\n'
    + f'const PKCS8_PREFIX = "{prefix}";\n'
    + "[" + ", ".join("0x" + prefix[i:i + 2] for i in range(0, 32, 2)) + "];\n"
    + 'private let oldHome = "/var/mobile/Containers/Data/Application/OLD"\n')
EOF
git -C $probe add allowed.txt
[[ -z $(leaks $probe) ]] || { echo "FAIL the throwaway test key or a harmless line is flagged:"; leaks $probe; fail=1 }
real=MC4CAQAwBQYDK2VwBCIEIB$(printf 'Q%.0s' {1..42})
filler=$(printf 'a%.0s' {1..30})
for planted in '-----BEGIN PRIV''ATE KEY-----' '-----BEGIN OPENSSH PRIV''ATE KEY-----' "LANTERN_SIGNING_KEY=$real" "key: \"$real\"" "LANTERN_SIGNING_KEY: '$filler'"; do
  print -r -- "$planted" > $probe/planted.txt
  git -C $probe add planted.txt
  [[ -n $(leaks $probe) ]] || { echo "FAIL not caught as key material: $planted"; fail=1 }
  git -C $probe rm -qf planted.txt
done
for form in binary hex hex-spaced hex-bytes seed seed-url jwk jwk-lines wrapped wrapped-url der-file key-file secret-env; do
  file=$(python3 - $probe $form <<'EOF'
import base64, json, os, sys
probe, form = sys.argv[1:]
seed = os.urandom(32)
der = bytes.fromhex("302e020100300506032b657004220420") + seed
b64 = base64.b64encode(der).decode()
url = lambda b: base64.urlsafe_b64encode(b).decode().rstrip("=")
jwk = {"kty": "OKP", "crv": "Ed25519", "d": url(seed), "x": url(os.urandom(32))}
name, body = {
    "binary": ("blob.bin", der),
    "hex": ("planted.txt", der.hex()),
    "hex-spaced": ("planted.txt", "\n".join(" ".join(f"{b:02X}" for b in der[i:i + 16]) for i in range(0, 48, 16))),
    "hex-bytes": ("planted.swift", "let k: [UInt8] = [" + ", ".join(f"0x{b:02x}" for b in der) + "]"),
    "seed": ("planted.txt", f'signing_seed = "{base64.b64encode(seed).decode()}"'),
    "seed-url": ("planted.yml", f"private: {url(seed)}"),
    "jwk": ("planted.json", json.dumps(jwk, separators=(",", ":"))),
    "jwk-lines": ("planted.json", json.dumps(jwk, indent=2)),
    "wrapped": ("planted.txt", "\n".join(b64[i:i + 20] for i in range(0, 64, 20))),
    "wrapped-url": ("planted.txt", "\n".join(url(der)[i:i + 16] for i in range(0, 64, 16))),
    "der-file": ("key.der", "nothing"),
    "key-file": ("signing.key", "nothing"),
    "secret-env": ("secret.env", "X=1"),
}[form]
open(os.path.join(probe, name), "wb").write(body if isinstance(body, bytes) else (body + "\n").encode())
print(name)
EOF
)
  git -C $probe add -f $file
  [[ -n $(leaks $probe) ]] || { echo "FAIL not caught as key material: $form ($file)"; fail=1 }
  git -C $probe rm -qf $file
done

ssl=
for candidate in ${OPENSSL:-} /opt/homebrew/opt/openssl@3/bin/openssl /usr/local/opt/openssl@3/bin/openssl $(command -v openssl); do
  [[ -x $candidate ]] && $candidate genpkey -algorithm ed25519 -out $tmpdir/probe.pem >/dev/null 2>&1 && { ssl=$candidate; break }
done
if [[ -z $ssl ]] || ! python3 -c 'import cryptography' 2>/dev/null; then
  echo "lantern-key: the key script dry run was skipped (needs an openssl that makes Ed25519 keys and python cryptography)"
else
  repo=$tmpdir/repo
  mkdir -p $repo/scripts $repo/$support $repo/$shared $tmpdir/bin
  cp scripts/lantern-key.sh $repo/scripts/
  print -r -- '    static let publicKey = "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA="' > $repo/$support/Lantern.swift
  print -r -- 'export const LANTERN_PUBLIC_KEY = "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA=";' > $repo/$shared/lantern-pub.ts
  cat > $tmpdir/bin/supabase <<EOF
#!/bin/sh
[ "\$1 \$2" = "secrets set" ] || exit 1
while [ \$# -gt 0 ]; do
  [ "\$1" = "--env-file" ] && cp "\$2" "$tmpdir/secret.env"
  [ "\$1" = "--project-ref" ] && printf '%s' "\$2" > "$tmpdir/project"
  shift
done
EOF
  chmod +x $tmpdir/bin/supabase
  if OPENSSL=$ssl PATH=$tmpdir/bin:$PATH zsh $repo/scripts/lantern-key.sh >$tmpdir/run.log 2>&1; then
    made=$(app_key $repo)
    [[ $made == $(server_key $repo) && $made != AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA= ]] \
      || { echo "FAIL the key script did not write one new public key into both places"; fail=1 }
    [[ $(cat $tmpdir/project 2>/dev/null) == vijczwrpucywnpjxfoex ]] || { echo "FAIL the key script did not name the project"; fail=1 }
    python3 - $tmpdir/secret.env "$made" <<'EOF' || fail=1
import base64, sys
from cryptography.hazmat.primitives import serialization
line = open(sys.argv[1]).read().strip()
name, _, value = line.partition("=")
der = base64.b64decode(value, validate=True)
key = serialization.load_der_private_key(der, password=None)
raw = key.public_key().public_bytes(serialization.Encoding.Raw, serialization.PublicFormat.Raw)
ok = name == "LANTERN_SIGNING_KEY" and len(der) == 48 and base64.b64encode(raw).decode() == sys.argv[2]
if not ok:
    print("FAIL the secret the key script set is not the private half of the public key it wrote")
sys.exit(0 if ok else 1)
EOF
    [[ $(cd $repo && find . -type f | sort) == $'./AppleMusicReplica/Backend/Support/Lantern.swift\n./scripts/lantern-key.sh\n./supabase/functions/_shared/lantern-pub.ts' ]] \
      || { echo "FAIL the key script left files in the repo"; fail=1 }
    OPENSSL=$ssl PATH=$tmpdir/bin:$PATH zsh $repo/scripts/lantern-key.sh >/dev/null 2>&1 \
      && { echo "FAIL the key script replaced a key without --rotate"; fail=1 }
  else
    echo "FAIL the key script dry run failed:"; cat $tmpdir/run.log; fail=1
  fi
fi
[[ $fail -eq 0 ]] && echo "lantern-key: ok"
exit $fail
