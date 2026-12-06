probe_root=$(mktemp -d "${TMPDIR:-/tmp}/amr-probe.XXXXXX") || exit 1
trap 'rm -rf "$probe_root"' EXIT
mkdir -p "$probe_root/AppleMusicReplica"
rsync -a --include='*/' --include='*.swift' --exclude='*' AppleMusicReplica/ "$probe_root/AppleMusicReplica/" || exit 1

probe_run() {
  local script=$1 name=$2 body=$3 f="$probe_root/AppleMusicReplica/Views/$2"
  mkdir -p "${f:h}"
  rm -f "$probe_root/kept"
  [[ -f $f ]] && cp "$f" "$probe_root/kept"
  print -r -- "$body" > "$f"
  AMR_GUARD_ROOT=$probe_root "$script" >/dev/null; code=$?
  if [[ -f $probe_root/kept ]]; then mv "$probe_root/kept" "$f"; else rm -f "$f"; fi
}
