#!/bin/zsh
here=${0:A:h}/..
$here/website-asset-version.sh || exit 1
tmp=$(mktemp -d)
mkdir $tmp/img
print 'a' > $tmp/styles.css; print 'b' > $tmp/site.js; print 'c' > $tmp/img/icons.svg
print '<link href="styles.css"><use href="img/icons.svg#x"/><script src="site.js"></script>' > $tmp/index.html
$here/website-asset-version.sh $tmp >/dev/null && { print 'FAIL: unversioned links passed'; exit 1 }
$here/website-asset-version.sh $tmp --stamp >/dev/null
$here/website-asset-version.sh $tmp >/dev/null || { print 'FAIL: stamped links rejected'; exit 1 }
grep -q 'img/icons.svg?v=[0-9a-f]\{8\}#x' $tmp/index.html || { print 'FAIL: icon link broken'; exit 1 }
print 'changed' > $tmp/styles.css
$here/website-asset-version.sh $tmp >/dev/null && { print 'FAIL: old version passed after a change'; exit 1 }
rm -rf $tmp
print 'OK: website-asset-version'
