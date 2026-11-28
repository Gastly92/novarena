#!/usr/bin/env bash
# For a CI speed test (docs/CI-SPEED.md):
# pauses the simulator's first-boot work
# that the tests don't need (widget and
# wallpaper extensions, and a few
# background services), so it stops
# competing with them for the 3 cores.
# It sends them SIGSTOP from the runner's
# side (they are runner processes too),
# every 2 s in the background, as new ones
# start. The app and test runner live in
# the device's folder, not the runtime's,
# so they never match.
set -euo pipefail

runtime='simruntime/.*'
names='(\.appex/|/sociallayerd'
names+='|/BackgroundShortcutRunner'
names+='|/parsecd|/amsengagementd'
names+='|/accountsd)'
match="$runtime$names"
mkdir -p build/watch
log=build/watch/quiet.log

# Pauses each match once, and logs when.
quiet() {
  local start=$SECONDS seen=" " pid
  while :; do
    for pid in $(pgrep -f "$match"); do
      case "$seen" in *" $pid "*) continue ;;
      esac
      seen+="$pid "
      kill -STOP "$pid" 2>/dev/null || true
      echo "$((SECONDS - start)) s: paused" \
        "$(ps -o comm= -p "$pid" \
          | awk -F/ '{ print $NF }')"
    done
    sleep 2
  done
}

quiet > "$log" 2>&1 &
