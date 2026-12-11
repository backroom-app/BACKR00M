#!/bin/zsh
cd "${0:A:h}/.."
root=${1:-Backroom}
dir=$root/Backend/Create
service=$dir/CreateService.swift
fail=0
[[ -f $service ]] || { print -r -- "create-own-session: $service not found (moved?)"; exit 1 }
shared=$(grep -rnE 'URLSession\.shared|URLCache\.shared|HTTPCookieStorage\.shared|URLSessionConfiguration\.default|configuration: *\.default' $dir $root/Core/Create --include='*.swift' 2>/dev/null)
if [[ -n $shared ]]; then
  print -r -- "Create and Social requests go through CreateService's own session (no URL cache, no cookies), never the shared one:"
  print -r -- "$shared"; fail=1
fi
for need in 'URLSessionConfiguration.ephemeral' 'urlCache = nil' 'httpCookieStorage = nil' 'httpShouldSetCookies = false' 'requestCachePolicy = .reloadIgnoringLocalAndRemoteCacheData'; do
  grep -qF -- "$need" $service || { print -r -- "CreateService's own session must set $need"; fail=1 }
done
exit $fail
