#!/bin/zsh
cd "${0:A:h}/../.."
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
app=$PWD/AppleMusicReplica
fail=0

needs_reason() {
  local root=$1 readers
  readers=$(grep -rlE 'systemUptime|clock_gettime|mach_absolute_time|mach_continuous_time|KERN_BOOTTIME|kern\.boottime' \
    --include='*.swift' --include='*.m' --include='*.mm' --include='*.c' --include='*.h' $root)
  [[ -z $readers ]] && return 0
  perl -0777 -ne '
    my $entry = qr{<dict>(?:(?!</dict>).)*?<string>NSPrivacyAccessedAPICategorySystemBootTime</string>(?:(?!</dict>).)*?<string>35F9\.1</string>(?:(?!</dict>).)*</dict>}s;
    exit(/$entry/ ? 0 : 1);
  ' $root/PrivacyInfo.xcprivacy 2>/dev/null && return 0
  print -r -- "These read the system boot time, a required-reason API, but $root/PrivacyInfo.xcprivacy does not declare NSPrivacyAccessedAPICategorySystemBootTime with reason 35F9.1 (time between events in the app; the boot time never leaves the phone):"
  print -r -- "$readers"
  return 1
}

needs_reason $app || fail=1

plant() {
  local name=$1 code=$2 reason=$3
  local root=$tmpdir/$name
  mkdir -p $root/Backend/Support
  print -r -- "$code" > $root/Backend/Support/Lantern+Device.swift
  {
    print -r -- '<plist version="1.0"><dict><key>NSPrivacyAccessedAPITypes</key><array>'
    print -r -- '<dict><key>NSPrivacyAccessedAPIType</key><string>NSPrivacyAccessedAPICategoryUserDefaults</string><key>NSPrivacyAccessedAPITypeReasons</key><array><string>35F9.1</string></array></dict>'
    [[ -n $reason ]] && print -r -- "<dict><key>NSPrivacyAccessedAPIType</key><string>NSPrivacyAccessedAPICategorySystemBootTime</string><key>NSPrivacyAccessedAPITypeReasons</key><array><string>$reason</string></array></dict>"
    print -r -- '</array></dict></plist>'
  } > $root/PrivacyInfo.xcprivacy
  print -r -- $root
}

caught() {
  needs_reason $(plant $1 $2 $3) >/dev/null && { print -r -- "FAIL not caught: $4"; fail=1 }
}
passes() {
  needs_reason $(plant $1 $2 $3) >/dev/null || { print -r -- "FAIL flagged: $4"; fail=1 }
}

caught uptime 'let up = ProcessInfo.processInfo.systemUptime' '' "systemUptime with no boot-time entry"
caught clock 'let t = clock_gettime_nsec_np(CLOCK_MONOTONIC_RAW)' '' "clock_gettime with no boot-time entry"
caught mach 'let t = mach_absolute_time()' '' "mach_absolute_time with no boot-time entry"
caught boottime 'var mib: [Int32] = [CTL_KERN, KERN_BOOTTIME]' '' "sysctl KERN_BOOTTIME with no boot-time entry"
caught byname 'sysctlbyname("kern.boottime", &t, &size, nil, 0)' '' "sysctlbyname kern.boottime with no boot-time entry"
caught other 'let up = ProcessInfo.processInfo.systemUptime' '8FFB.1' "a boot-time entry with another reason (35F9.1 only in another entry)"
passes declared 'let up = ProcessInfo.processInfo.systemUptime' '35F9.1' "systemUptime with the boot-time entry and 35F9.1"
passes none 'let now = Date()' '' "no boot-time API and no entry"

[[ $fail -eq 0 ]] && echo "boot-time-reason: ok"
exit $fail
