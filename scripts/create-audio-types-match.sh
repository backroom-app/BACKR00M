#!/bin/zsh
cd "${0:A:h}/.."
app=$(grep -o '"audio/[^"]*"' AppleMusicReplica/Backend/Create/CreateService.swift | sort -u)
server=$(grep -o '"audio/[^"]*"' supabase/functions/sign-upload/handler.ts | sort -u)
[[ -n $app && -n $server ]] || { print -r -- "create-audio-types-match: no audio/ types read from CreateService.swift or sign-upload/handler.ts (moved?)"; exit 1 }
missing=$(comm -23 <(print -rl -- ${(f)app}) <(print -rl -- ${(f)server}))
if [[ -n "$missing" ]]; then
  print -r -- "Every audio type the app uploads must also be accepted by sign-upload TYPES:"; print -r -- "$missing"; exit 1
fi
