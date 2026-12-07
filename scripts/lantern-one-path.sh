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

scan='
sub scan {
  my ($line) = @_;
  return ($line, "") if !$long && index($line, q(")) < 0 && index($line, "//") < 0;
  my ($code, $text, $i, $n) = ("", "", 0, length $line);
  while ($i < $n) {
    if ($long) {
      my $end = index($line, q("""), $i);
      if ($end < 0) { $text .= substr($line, $i); last }
      $text .= substr($line, $i, $end - $i) . " ";
      $code .= q("");
      ($i, $long) = ($end + 3, 0);
      next;
    }
    if (substr($line, $i, 3) eq q(""")) { ($i, $long) = ($i + 3, 1); next }
    my $c = substr($line, $i, 1);
    if ($c eq q(")) {
      my $j = $i + 1;
      $j += substr($line, $j, 1) eq "\\" ? 2 : 1 while $j < $n && substr($line, $j, 1) ne q(");
      $text .= substr($line, $i + 1, $j - $i - 1) . " ";
      $code .= q("");
      $i = $j + 1;
      next;
    }
    last if substr($line, $i, 2) eq "//";
    $code .= $c;
    $i++;
  }
  return ($code, $text);
}
'

report "Only Lantern*.swift and CreateService name the Lantern server functions (no \"lantern\" in any other string, multi-line strings too):" "$(perl -ne "$scan"'
  $long = 0 if $. == 1;
  my ($code, $text) = scan($_);
  print "$ARGV:$.: $_" if $text =~ /lantern/i;
  close ARGV if eof;
' ${outside:#*/Backend/Create/CreateService.swift} /dev/null)"

report "Lantern.allows is asked fresh every time: never saved, stored or kept in a static, view state or a file (a kept answer outlives the pass and can be edited):" "$(perl -ne '
  print "$ARGV:$.: $_" if /\bLantern\s*\.\s*allows\b/
    && /FileDefaults|UserDefaults|\@FileStorage|\@AppStorage|\@SceneStorage|\@State\b|\@Published|forKey:|KeychainStore|SavedFile|SavedFolder|\.write\(|\bstatic\s+(?:var|let)\s+\w+[^={]*=|\blazy\s+var\b/;
  close ARGV if eof;
' $outside /dev/null)"

report "Lantern.allows is never the value of a stored property or global (also split over two lines, or in a closure run once; a closure handed to a type or a property observer that asks each time is fine), and a local holding it is never saved with .set( or the Keychain:" "$(perl -ne "$scan"'
  sub stored {
    my ($value) = @_;
    my ($before) = $value =~ /^([^{]*)/;
    if ($value =~ /^\s*$/) { $next = 1 }
    elsif ($before =~ /\bLantern\s*\.\s*allows\b/) { $hit = 1 }
    elsif ($value =~ /\bLantern\s*(?:\.\s*)?$/) { $tail = 1 }
  }
  if ($. == 1) { @scope = (); $long = 0; ($next, $tail, $declared) = (0, 0, 0); %held = () }
  my ($code) = scan($_);
  my $allows = qr/\bLantern\s*\.\s*allows\b/;
  $hit = ($next && $code =~ $allows) || ($tail && $code =~ /^\s*(?:\.\s*)?allows\b/) ? 1 : 0;
  my $after = $declared && $code =~ /^\s*=(?!=)(.*)$/s ? $1 : undef;
  ($next, $tail, $declared) = (0, 0, 0);
  stored($after) if defined $after;
  for my $name (keys %held) {
    $hit = 1 if $code =~ /\.set\(\s*\Q$name\E\s*[,)]|rawSave\([^)]*\b\Q$name\E\b/;
    delete $held{$name} if --$held{$name} <= 0;
  }
  my ($head, $pos) = ("", 0);
  for my $part (split /([{};])/, $code) {
    my $top = $scope[-1];
    if ($top && $top->{first} && $part =~ /\S/) {
      $top->{kind} = "code" if $part =~ /^\s*(?:didSet|willSet)\b/;
      $top->{first} = 0;
    }
    my $kind = @scope ? $scope[-1]{kind} : "file";
    if ($part eq "{") {
      if (($kind eq "type" || $kind eq "file") && $head =~ /\b(?:var|let)\s+\w+[^={]*=(.*)$/s) {
        my $value = $1;
        my $literal = $value =~ /^\s*$/ ? 1 : 0;
        my $handed = $value =~ /^\s*(?!Task\b)[A-Z]\w*(?:<[^{}]*>)?\s*(?:\([^{}]*)?$/ ? 1 : 0;
        push @scope, { kind => "keep", literal => $literal || $handed, seen => 0, first => !($literal || $handed) };
      } elsif ($head =~ /\b(?:class|struct|enum|actor|extension|protocol)\b/ && $head !~ /\b(?:func|init|var|let|case)\b|(?<![=!<>])=(?!=)/) {
        push @scope, { kind => "type" };
      } else {
        push @scope, { kind => "code" };
      }
      $head = "";
    } elsif ($part eq "}") {
      my $done = pop @scope;
      $hit = 1 if $done && $done->{kind} eq "keep" && $done->{seen} && (!$done->{literal} || substr($code, $pos + 1) =~ /^\s*\(/);
      $head = "";
    } elsif ($part eq ";") {
      $head = "";
    } else {
      if ($part =~ $allows) { $_->{seen} = 1 for grep { $_->{kind} eq "keep" } @scope }
      if ($kind eq "type" || $kind eq "file") {
        if ($part =~ /\b(?:var|let)\s+\w+[^={]*=(.*)$/s) {
          stored($1 . substr($code, $pos + length $part));
        } elsif ($part =~ /\b(?:var|let)\s+\w+\s*(?::[^={}]*)?$/ && substr($code, $pos + length $part) =~ /^\s*$/) {
          $declared = 1;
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

report "Lantern.allows is never assigned to an existing name (a property, view state, wrapper storage or a variable, also by way of a local holding it): only new let/var locals, if, guard, return and arguments ask it:" "$(perl -ne "$scan"'
  if ($. == 1) { $long = 0; ($next, $tail) = (0, 0); %held = () }
  my ($code) = scan($_);
  my $allows = qr/\bLantern\s*\.\s*allows\b/;
  my $hit = ($next && $code =~ $allows) || ($tail && $code =~ /^\s*(?:\.\s*)?allows\b/);
  ($next, $tail) = (0, 0);
  for my $name (keys %held) { delete $held{$name} if --$held{$name} < 0 }
  my @parts = split /([{};])/, $code;
  for my $i (0 .. $#parts) {
    my $part = $parts[$i];
    next if $part =~ /^[{};]$/;
    my $last = !grep { /\S/ } @parts[$i + 1 .. $#parts];
    $hit = 1 if $part =~ /\b(?:initialValue|wrappedValue)\s*:\s*(?:(?:try|await)\s+)*Lantern\s*\.\s*allows\b/;
    if ($part =~ /^(.*?)(?<![=!<>])=(?!=)(.*)$/s) {
      my ($left, $right) = ($1, $2);
      $left =~ s/^\s*(?:case\b[^:]*|default)\s*:\s*//;
      my $open = () = $left =~ /[(\[]/g;
      my $shut = () = $left =~ /[)\]]/g;
      if ($open <= $shut && $left =~ /[\w)\]]\s*[-+*\/%&|^]?\s*$/ && $left !~ /\b(?:let|var|case|typealias|associatedtype)\b/) {
        $hit = 1 if $right =~ $allows;
        $next = 1 if $last && $right =~ /^\s*$/;
        $tail = 1 if $last && $right =~ /\bLantern\s*(?:\.\s*)?$/;
        for my $name (keys %held) { $hit = 1 if $right =~ /^\s*(?:(?:try|await)\s+)*\Q$name\E\s*$/ }
      }
    }
    $held{$1} = 10 if $part =~ /\b(?:let|var)\s+(\w+)\s*(?::[^=]*)?=\s*(?:(?:try|await)\s+)*Lantern\s*\.\s*allows\b/;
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
