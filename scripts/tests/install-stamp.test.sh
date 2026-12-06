#!/bin/zsh
cd ${0:A:h}/../.. || exit 1
tmpdir=$(mktemp -d)
trap 'rm -rf $tmpdir' EXIT
app=$tmpdir/dd/Build/Products/Debug-iphoneos/AppleMusicReplica.app
mkdir -p $app $tmpdir/bin
cat > $tmpdir/bin/xcrun <<EOF
#!/bin/sh
case "\$*" in *"info apps"*)
  [ -n "\$AMR_TEST_LIST_FAILS" ] && exit 1
  while [ \$# -gt 0 ]; do
    if [ "\$1" = --json-output ]; then
      printf '{"result":{"apps":[{"bundleIdentifier":"%s"}]}}' "\${AMR_TEST_ON_PHONE:-com.example.app}" > "\$2"
      exit 0
    fi
    shift
  done
  exit 1 ;;
esac
echo "\$*" >> $tmpdir/calls
EOF
chmod +x $tmpdir/bin/xcrun
fail=0
on_phone=
list_fails=

try() {
  rm -f $app/Info.plist $tmpdir/calls
  /usr/libexec/PlistBuddy -c "Add :CFBundleIdentifier string com.example.app" $app/Info.plist >/dev/null
  for pair in "${@:3}"; do
    /usr/libexec/PlistBuddy -c "Add :${pair%%=*} string ${pair#*=}" $app/Info.plist
  done
  AMR_INSTALL_TRIES=1 AMR_TEST_ON_PHONE=$on_phone AMR_TEST_LIST_FAILS=$list_fails AMR_PHONE_LOCKED=1 AMR_DD=$tmpdir/dd PATH=$tmpdir/bin:$PATH scripts/sign-install.sh --no-build >/dev/null 2>&1
  code=$?
  installed=no
  grep -q "install app" $tmpdir/calls 2>/dev/null && installed=yes
  if [[ $2 == refused && ($code -eq 0 || $installed == yes) ]]; then
    print "FAIL: $1 was installed (exit $code)"; fail=1
  elif [[ $2 == installed && ($code -ne 0 || $installed == no) ]]; then
    print "FAIL: $1 was refused (exit $code)"; fail=1
  fi
}

try "a build with no label" refused
try "a build with no build time" refused AMRCommit=abc1234
try "a build with no commit" refused "AMRBuiltAt=Nov 30"
try "a build with an unknown commit" refused AMRCommit=unknown "AMRBuiltAt=Nov 30"
try "a labelled build" installed AMRCommit=abc1234 "AMRBuiltAt=Nov 30"
on_phone=com.other.app
try "a build under an id the phone doesn't have" refused AMRCommit=abc1234 "AMRBuiltAt=Nov 30"
on_phone=
list_fails=1
try "a build when the phone can't list its apps" refused AMRCommit=abc1234 "AMRBuiltAt=Nov 30"
list_fails=

input='$(TARGET_BUILD_DIR)/$(INFOPLIST_PATH)'
if ! awk '/name: Stamp build commit and time/{on=1;next} on && /^    [a-zA-Z]/{on=0} on' project.yml | grep -qF -- "$input"; then
  print "FAIL: the label step does not wait for the app's Info.plist, so a later step can overwrite the label"; fail=1
fi

[[ $fail -eq 0 ]] && print "install-stamp: ok"
exit $fail
