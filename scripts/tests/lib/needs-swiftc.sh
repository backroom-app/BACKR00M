if ! command -v swiftc >/dev/null 2>&1; then
  sh scripts/skip-step.sh "SKIP (no compiler): ${ZSH_ARGZERO:-$0} compiles Swift and this machine has no swiftc"
  exit $?
fi
