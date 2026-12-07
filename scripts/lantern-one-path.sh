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
  my $attribute = qr/\@\w+(?:\([^)]*\))?\s*/;
  print "$ARGV:$.: $_" if /(?:^|;)\s*(?:$attribute)*(?:(?:public|package|internal|fileprivate|private)\s+)?(?:$attribute)*import\s+(?:(?:class|struct|enum|protocol|func|var|let|typealias)\s+)?StoreKit/;
  close ARGV if eof;
' $outside /dev/null)"

report "Only Lantern*.swift and CreateService name the Lantern server functions (no \"lantern\" in any other string, multi-line strings too):" "$(perl -ne '
  BEGIN { $long = 0 }
  sub named { my $text = shift; for my $piece ($text =~ /"((?:[^"\\]|\\.)*)"/g) { return 1 if $piece =~ /lantern/i } return 0 }
  my ($rest, $hit) = ($_, 0);
  while (length $rest) {
    if ($long) {
      if ($rest =~ /^(.*?)"""(.*)$/s) { my ($inside, $after) = ($1, $2); $hit ||= $inside =~ /lantern/i; ($rest, $long) = ($after, 0) }
      else { $hit ||= $rest =~ /lantern/i; $rest = "" }
    } elsif ($rest =~ /^(.*?)"""(.*)$/s) { my ($before, $after) = ($1, $2); $hit ||= named($before); ($rest, $long) = ($after, 1) }
    else { $hit ||= named($rest); $rest = "" }
  }
  print "$ARGV:$.: $_" if $hit;
  if (eof) { $long = 0; close ARGV }
' ${outside:#*/Backend/Create/CreateService.swift} /dev/null)"

report "Lantern.allows is asked fresh every time: never saved, stored or kept in a static, view state or a file (a kept answer outlives the pass and can be edited):" "$(perl -ne '
  print "$ARGV:$.: $_" if /\bLantern\s*\.\s*allows\b/
    && /FileDefaults|UserDefaults|\@FileStorage|\@AppStorage|\@SceneStorage|\@State\b|\@Published|forKey:|KeychainStore|SavedFile|SavedFolder|\.write\(|\bstatic\s+(?:var|let)\s+\w+[^={]*=|\blazy\s+var\b/;
  close ARGV if eof;
' $outside /dev/null)"

report "Lantern.allows is never the value of a stored property or global (also on the next line, or in a closure run once), and a local holding it is never saved with .set( or the Keychain:" "$(perl -ne '
  if ($. == 1) { @scope = (); $long = 0; $next = 0; %held = () }
  my ($rest, $code) = ($_, "");
  while (length $rest) {
    if ($long) {
      if ($rest =~ /"""(.*)$/s) { ($rest, $long) = ($1, 0); $code .= q("") } else { $rest = "" }
    } elsif ($rest =~ /^(.*?)"""(.*)$/s) { my ($before, $after) = ($1, $2); $code .= $before; ($rest, $long) = ($after, 1) }
    else { $code .= $rest; $rest = "" }
  }
  $code =~ s/"(?:[^"\\]|\\.)*"/""/g;
  $code =~ s{//.*}{}s;
  my $allows = qr/\bLantern\s*\.\s*allows\b/;
  my $hit = $next && $code =~ $allows;
  $next = 0;
  for my $name (keys %held) {
    $hit = 1 if $code =~ /\.set\(\s*\Q$name\E\s*[,)]|rawSave\([^)]*\b\Q$name\E\b/;
    delete $held{$name} if --$held{$name} <= 0;
  }
  my ($head, $pos) = ("", 0);
  for my $part (split /([{};])/, $code) {
    my $kind = @scope ? $scope[-1]{kind} : "file";
    if ($part eq "{") {
      if (($kind eq "type" || $kind eq "file") && $head =~ /\b(?:var|let)\s+\w+[^={]*=(.*)$/s) {
        push @scope, { kind => "keep", literal => ($1 =~ /^\s*$/ ? 1 : 0), seen => 0 };
      } elsif ($head =~ /\b(?:class|struct|enum|actor|extension|protocol)\b/ && $head !~ /\b(?:func|init|var|let|case)\b|=/) {
        push @scope, { kind => "type" };
      } else {
        push @scope, { kind => "code" };
      }
      $head = "";
    } elsif ($part eq "}") {
      my $top = pop @scope;
      $hit = 1 if $top && $top->{kind} eq "keep" && $top->{seen} && (!$top->{literal} || substr($code, $pos + 1) =~ /^\s*\(/);
      $head = "";
    } elsif ($part eq ";") {
      $head = "";
    } else {
      if ($part =~ $allows) { $_->{seen} = 1 for grep { $_->{kind} eq "keep" } @scope }
      if ($kind eq "type" || $kind eq "file") {
        if ($part =~ /\b(?:var|let)\s+\w+[^={]*=(.*)$/s) {
          my $value = $1 . substr($code, $pos + length $part);
          if ($value =~ /^\s*$/) { $next = 1 }
          elsif ($value !~ /^\s*\{/ && $value =~ $allows) { $hit = 1 }
        }
      } elsif ($part =~ /\b(?:let|var)\s+(\w+)\s*(?::[^=]*)?=\s*(?:(?:try|await)\s+)*Lantern\s*\.\s*allows\b/) {
        $held{$1} = 10;
      }
      $head .= $part;
    }
    $pos += length $part;
  }
  print "$ARGV:$.: $_" if $hit;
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
    $line =~ s/\b(?:PurchaseIntent|purchaseDate|originalPurchaseDate)\b//g;
  }
  $line =~ s/\bAirPods Pro\b|\bProRes\b|\bProMotion\b//g;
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
report "App code never names the paid plan, not even as part of a name or in a string (pro, paid, premium, purchase, subscriber, subscribed, tier, trial, entitlement; StoreKit's own purchase names only in Lantern*.swift; the product names AirPods Pro, ProRes and ProMotion are fine):" "$pieces"

keys=$(perl -ne '
  print "$ARGV:$.: $_" if /(FileDefaults|UserDefaults|\@FileStorage|\@AppStorage|forKey:|[Kk]ey\s*(:\s*String)?\s*=)[^\n]*"[^"]*(?i:lantern|plan|tier|trial|paid|premium|subscri)[^"]*"/;
  close ARGV if eof;
' $all /dev/null)
report "Plan state is never a setting (settings.json and UserDefaults can be edited): it lives only in the signed Lantern pass:" "$keys"
exit $fail
