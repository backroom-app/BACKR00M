#!/bin/zsh
here=${0:A:h}/..
root=${0:A:h}/../..
t=$(mktemp -d); trap 'rm -rf $t' EXIT
pbx=$root/scripts/tests/release-strip/project.pbxproj
yml=$root/project.yml
fail=0

out=$(zsh $here/release-strip.sh $pbx $yml) || { print -r -- "FAIL the app's Release build is not fully stripped:"; print -r -- "$out"; fail=1 }
out=$(zsh $here/release-strip.sh) || { print -r -- "FAIL project.yml's Release build is not fully stripped:"; print -r -- "$out"; fail=1 }
cp $yml $t/yml-only.yml && perl -0pi -e 's/COPY_PHASE_STRIP: YES/COPY_PHASE_STRIP: NO/' $t/yml-only.yml
zsh $here/release-strip.sh "" $t/yml-only.yml >/dev/null && { print -r -- "FAIL not caught without a project file: project.yml Release without stripping copied frameworks"; fail=1 }

caught() {
  local what=$1 file=$2 change=$3 original=$pbx
  [[ $file == project.yml ]] && original=$yml
  cp $pbx $t/project.pbxproj
  cp $yml $t/project.yml
  perl -0pi -e "$change" $t/$file
  cmp -s $t/$file $original && { print -r -- "FAIL the test change did not apply: $what"; fail=1; return }
  zsh $here/release-strip.sh $t/project.pbxproj $t/project.yml >/dev/null && { print -r -- "FAIL not caught: $what"; fail=1 }
}

caught "Release without STRIP_STYLE" project.pbxproj 's/\t+STRIP_STYLE = all;\n//'
caught "Release without post-processing" project.pbxproj 's/DEPLOYMENT_POSTPROCESSING = YES;/DEPLOYMENT_POSTPROCESSING = NO;/'
caught "Release built without optimizing" project.pbxproj 's/(backroom\.backroom\.backroom;.*?)SWIFT_OPTIMIZATION_LEVEL = "-O";/$1SWIFT_OPTIMIZATION_LEVEL = "-Onone";/s'
caught "Release without a dSYM" project.pbxproj 's/(CODE_SIGN_IDENTITY = "iPhone Developer";\n\t+COPY_PHASE_STRIP = YES;\n\t+DEAD_CODE_STRIPPING = YES;\n\t+)DEBUG_INFORMATION_FORMAT = "dwarf-with-dsym";\n\t+/$1/'
caught "stripping set on the tests target, not the app" project.pbxproj 's/\t+STRIP_INSTALLED_PRODUCT = YES;\n//; s/(PRODUCT_BUNDLE_IDENTIFIER = com\.thirdparty\.musicreplica\.tests;\n)/$1\t\t\t\tSTRIP_INSTALLED_PRODUCT = YES;\n/'
caught "Debug stripped" project.pbxproj 's/(PRODUCT_BUNDLE_IDENTIFIER = com\.thirdparty\.musicreplica;\n)/$1\t\t\t\tSTRIP_STYLE = all;\n/'
caught "reflection metadata turned off" project.pbxproj 's/(STRIP_STYLE = all;\n)/$1\t\t\t\tSWIFT_REFLECTION_METADATA_LEVEL = none;\n/'
caught "project.yml Release without hidden symbols" project.yml 's/ +GCC_SYMBOLS_PRIVATE_EXTERN: YES\n//'
caught "project.yml Release without stripping copied frameworks" project.yml 's/COPY_PHASE_STRIP: YES/COPY_PHASE_STRIP: NO/'
caught "project.yml Debug post-processed" project.yml 's/(        Debug:\n)/$1          DEPLOYMENT_POSTPROCESSING: YES\n/'

[[ $fail -eq 0 ]] && echo "release-strip: ok"
exit $fail
