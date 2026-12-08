#!/bin/zsh
cd "${AMR_GUARD_ROOT:-${0:A:h}/..}" || exit 1
root=${1:-AppleMusicReplica}
fail=0
all=(${(f)"$(find "$root" -name '*.swift' | sort)"})
(( ${#all} )) || { print -r -- "lantern-one-path: no Swift files under $root"; exit 1 }
outside=(${all:#*/Backend/Support/Lantern*.swift})
swift=(${${all:#*/Views/MCUI/*}:#*/Views/Settings/Chroma/*})

only_lantern() {
  local hits
  hits=$(grep -nF -- "$1" ${outside:#${~2}} /dev/null)
  [[ -z $hits ]] && return
  print -r -- "$3"; print -r -- "$hits"; fail=1
}

only_lantern 'import StoreKit' '' "The App Store is used only in Backend/Support/Lantern*.swift:"
only_lantern 'functions/v1/lantern' '*/Backend/Create/CreateService.swift' "Only Lantern*.swift and CreateService call the Lantern server functions:"
only_lantern 'Curve25519.Signing' '' "Passes are checked only in Backend/Support/Lantern*.swift:"
only_lantern 'appAccountToken' '' "The App Store account token is set only in Backend/Support/Lantern*.swift:"
only_lantern '"lantern.' '' "Lantern Keychain items are named only in Backend/Support/Lantern*.swift:"

words=$(perl -ne '
  my $line = $_;
  $line =~ s/\bTransaction\.currentEntitlements\b//g;
  print "$ARGV:$.: $_" if $line =~ /(?<![A-Za-z0-9])(?i:is_?pro|is_?premium|has_?pro|pro_?until|is_?subscribed|is_?paid)(?![a-z])/ || $line =~ /(?i:premium|entitlement)/;
  close ARGV if eof;
' $swift)
if [[ -n $words ]]; then
  print -r -- "App code never names the paid plan (isPro, isPremium, premium, entitlement, hasPro, proUntil, isSubscribed, isPaid): the binary would show what to patch. Use Lantern.allows(.feature):"
  print -r -- "$words"; fail=1
fi

keys=$(perl -ne '
  print "$ARGV:$.: $_" if /(FileDefaults|UserDefaults|\@FileStorage|\@AppStorage|forKey:|[Kk]ey\s*(:\s*String)?\s*=)[^\n]*"[^"]*(?i:lantern|plan|tier|trial|paid|premium|subscri)[^"]*"/;
  close ARGV if eof;
' $all)
if [[ -n $keys ]]; then
  print -r -- "Plan state is never a setting (settings.json and UserDefaults can be edited): it lives only in the signed Lantern pass:"
  print -r -- "$keys"; fail=1
fi
exit $fail
