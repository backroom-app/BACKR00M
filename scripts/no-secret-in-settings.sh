#!/bin/zsh
cd "${0:A:h}/.."
root=${1:-AppleMusicReplica}
hits=$(find "$root" -name '*.swift' ! -path '*/Views/MCUI/*' ! -path '*/Views/Settings/Chroma/*' -exec awk '
  function secret(text) { return tolower(text) ~ /token|secret|password|apikey|api_key|session|cookie|bearer|refresh|credential/ }
  FNR == 1 { prev = "" }
  {
    line = $0
    store = (line ~ /\.set\(|[Dd]efaults/ || prev ~ /\.set\(|[Dd]efaults/)
    if (store && match(line, /forKey:[ \t]*[^)]*/) && secret(substr(line, RSTART + 7, RLENGTH - 7))) {
      print FILENAME ":" FNR ": " line
    } else if (match(line, /@(FileStorage|AppStorage)\([ \t]*"[^"]*"/) && secret(substr(line, RSTART, RLENGTH))) {
      print FILENAME ":" FNR ": " line
    }
    prev = line
  }
' {} +)
if [[ -n $hits ]]; then
  print -r -- "Secrets (tokens, passwords, API keys, sessions, cookies) go through KeychainStore.save or rawSave, never settings.json (FileDefaults, @FileStorage) or UserDefaults:"
  print -r -- "$hits"; exit 1
fi
