#!/bin/zsh
cd "${AMR_GUARD_ROOT:-${0:A:h}/..}" || exit 1
root=${1:-AppleMusicReplica}
fail=0
all=(${(f)"$(find "$root" -name '*.swift' | sort)"})
(( ${#all} )) || { print -r -- "lantern-one-path: no Swift files under $root"; exit 1 }
outside=(${all:#*/Backend/Support/Lantern*.swift})
swift=(${${all:#*/Views/MCUI/*}:#*/Views/Settings/Chroma/*})

report() {
  [[ -z $2 ]] && return
  print -r -- "$1"; print -r -- "$2"; fail=1
}

only_lantern() {
  report "$3" "$(grep -nF -- "$1" ${outside:#${~2}} /dev/null)"
}

only_lantern 'functions/v1/lantern' '*/Backend/Create/CreateService.swift' "Only Lantern*.swift and CreateService call the Lantern server functions:"
only_lantern 'Curve25519.Signing' '' "Passes are checked only in Backend/Support/Lantern*.swift:"
only_lantern 'appAccountToken' '' "The App Store account token is set only in Backend/Support/Lantern*.swift:"
only_lantern '"lantern.' '' "Lantern Keychain items are named only in Backend/Support/Lantern*.swift:"

report "The App Store is used only in Backend/Support/Lantern*.swift (any import of StoreKit, in any spelling):" "$(perl -ne '
  print "$ARGV:$.: $_" if /^\s*(?:\@\w+\s+)*import\s+(?:(?:class|struct|enum|protocol|func|var|let|typealias)\s+)?StoreKit/;
  close ARGV if eof;
' $outside /dev/null)"

report "Only Lantern*.swift and CreateService name the Lantern server functions (no \"lantern\" in any other string):" "$(perl -ne '
  for my $text (/"((?:[^"\\]|\\.)*)"/g) {
    if ($text =~ /lantern/i) { print "$ARGV:$.: $_"; last }
  }
  close ARGV if eof;
' ${outside:#*/Backend/Create/CreateService.swift} /dev/null)"

report "Lantern.allows is asked fresh every time: never saved, stored or kept in a static, view state or a file (a kept answer outlives the pass and can be edited):" "$(perl -ne '
  print "$ARGV:$.: $_" if /\bLantern\s*\.\s*allows\b/
    && /FileDefaults|UserDefaults|\@FileStorage|\@AppStorage|\@SceneStorage|\@State\b|\@Published|forKey:|KeychainStore|SavedFile|SavedFolder|\.write\(|\bstatic\s+(?:var|let)\b|\blazy\s+var\b/;
  close ARGV if eof;
' $outside /dev/null)"

words=$(perl -ne '
  my $line = $_;
  $line =~ s/\bTransaction\.currentEntitlements\b//g;
  print "$ARGV:$.: $_" if $line =~ /(?<![A-Za-z0-9])(?i:is_?pro|is_?premium|has_?pro|pro_?until|is_?subscribed|is_?paid)(?![a-z])/ || $line =~ /(?i:premium|entitlement)/;
  close ARGV if eof;
' $swift /dev/null)
report "App code never names the paid plan (isPro, isPremium, premium, entitlement, hasPro, proUntil, isSubscribed, isPaid): the binary would show what to patch. Use Lantern.allows(.feature):" "$words"

pieces=$(perl -ne '
  my $line = $_;
  $line =~ s/\bTransaction\.currentEntitlements\b//g;
  if ($ARGV =~ m{/Backend/Support/Lantern[^/]*\.swift$}) {
    $line =~ s/\.purchase\(options:/(/g;
    $line =~ s/\bProduct\.Purchase(?:Option|Result)\b//g;
  }
  $line =~ s{(?<!:)//.*}{};
  my $hit = 0;
  for my $word ($line =~ /[A-Za-z0-9_]+/g) {
    for my $piece (map { /[A-Z]+(?![a-z])|[A-Z]?[a-z]+|\d+/g } split /_/, $word) {
      $hit = 1 if $piece =~ /^(?:pro|paid|premium|purchase[ds]?|subscribers?|subscribed|tiers?|trials?|entitlements?)$/i;
    }
  }
  print "$ARGV:$.: $_" if $hit;
  close ARGV if eof;
' $swift /dev/null)
report "App code never names the paid plan, not even as part of a name or in a string (pro, paid, premium, purchase, subscriber, subscribed, tier, trial, entitlement; StoreKit's own purchase calls only in Lantern*.swift):" "$pieces"

keys=$(perl -ne '
  print "$ARGV:$.: $_" if /(FileDefaults|UserDefaults|\@FileStorage|\@AppStorage|forKey:|[Kk]ey\s*(:\s*String)?\s*=)[^\n]*"[^"]*(?i:lantern|plan|tier|trial|paid|premium|subscri)[^"]*"/;
  close ARGV if eof;
' $all /dev/null)
report "Plan state is never a setting (settings.json and UserDefaults can be edited): it lives only in the signed Lantern pass:" "$keys"
exit $fail
