#!/bin/bash
DEVICE=FF21BA15-09C3-540F-83CC-702FA21B0F90
BUNDLE=com.thirdparty.musicreplica
if [ "${AMR_OK_TO_RELAUNCH:-0}" != "1" ]; then
  echo "refused: this closes the app on the phone. Tell the owner first, then run with AMR_OK_TO_RELAUNCH=1." >&2
  exit 2
fi
declare -a envs
for v in AMR_TAB AMR_HOME_PAGE AMR_AUTOALBUM AMR_PLAYTEST AMR_SEARCHTEST AMR_STALLS; do
  [ -n "${!v:-}" ] && export "DEVICECTL_CHILD_$v=${!v}"
done
xcrun devicectl device process launch --device "$DEVICE" --terminate-existing "$BUNDLE"
