#!/usr/bin/env bash
# For a CI speed test (docs/CI-SPEED.md):
# what keeps the runner busy while the
# simulator boots, and for how long.
#   watch-boot.sh start
#     in the background, from the boot on:
#     the load and busiest processes every
#     15 s, and when the device finishes
#     booting;
#   watch-boot.sh show
#     prints both, and the simulator
#     caches' sizes.
set -euo pipefail

logs=build/watch
mode="${1:?start or show}"

# The busiest processes, by name only (the
# simulator's paths are long).
top() {
  ps -Ao pcpu=,comm= -r 2>/dev/null \
    | head -n 5 \
    | awk '{ cpu = $1; $1 = ""
      n = split($0, part, "/")
      printf "%6s %s\n", cpu, part[n] }'
}

cpu() {
  local start=$SECONDS
  while :; do
    echo "--- $(date +%T)," \
      "$((SECONDS - start)) s," \
      "load $(sysctl -n vm.loadavg)"
    top || true
    sleep 15
  done
}

boot() {
  local start=$SECONDS
  xcrun simctl bootstatus "$1" > /dev/null
  echo "Booted after $((SECONDS - start)) s"
}

if [ "$mode" = start ]; then
  mkdir -p "$logs"
  udid=$(cat build/device)
  cpu > "$logs/cpu.log" 2>&1 &
  boot "$udid" > "$logs/boot.log" 2>&1 &
  exit 0
fi

echo "::group::Boot"
cat "$logs/boot.log" || true
echo "::endgroup::"
echo "::group::Paused (quiet-boot.sh)"
cat "$logs/quiet.log" 2>/dev/null || true
echo "::endgroup::"
echo "::group::Load and busiest processes"
cat "$logs/cpu.log" || true
echo "::endgroup::"
