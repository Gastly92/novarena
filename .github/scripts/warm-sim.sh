#!/usr/bin/env bash
# For a CI speed test (docs/CI-SPEED.md):
# boots a fresh simulator and waits until
# iOS's first-boot work is done (the
# runner's load settles), then shuts it
# down cleanly, so its folder can be saved
# and the test shards start from it.
#   warm-sim.sh <udid>
set -euo pipefail

udid="${1:?device}"
limit=1800
start=$SECONDS
since() { echo "$((SECONDS - start)) s"; }

xcrun simctl boot "$udid"
xcrun simctl bootstatus "$udid" > /dev/null
echo "Booted after $(since)"

# Settled: the 1-minute load under 6 in
# four samples in a row (a minute).
calm=0
while [ "$calm" -lt 4 ]; do
  sleep 15
  load=$(sysctl -n vm.loadavg \
    | awk '{ print int($2) }')
  echo "$(since): load $load"
  if [ "$load" -lt 6 ]; then
    calm=$((calm + 1))
  else
    calm=0
  fi
  if [ $((SECONDS - start)) -gt "$limit" ]
  then
    echo "::warning::Still busy after" \
      "$limit s; saving it anyway."
    break
  fi
done
echo "Settled after $(since)"

xcrun simctl shutdown "$udid"
sims=~/Library/Developer/CoreSimulator
du -sh "$sims/Devices/$udid"
