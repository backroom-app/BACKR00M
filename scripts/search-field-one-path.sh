#!/bin/zsh
cd "${0:A:h}/.."
hits=$(grep -rnE 'TextField\("(Find|Search)' Backroom --include='*.swift' | grep -v -e 'Views/MCUI' -e 'Views/Search/SearchView.swift')
if [[ -n "$hits" ]]; then
  print -r -- "Search fields use the system .searchable(text:prompt:), the glass bar in SearchView or the shared GlassSearchField (ToolbarChrome.swift), not another hand-built TextField:"; print -r -- "$hits"; exit 1
fi
