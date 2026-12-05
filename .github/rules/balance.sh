#!/bin/bash
# Balance: every team of one to three
# against every other, with an optimised
# build (a debug one takes several times
# as long). Runs in Docker like
# rules-tests.sh, which skips these.
#   balance.sh             BalanceTests in
#                          every arena
#   balance.sh fen         in the fen
# Not in CI while the battle system
# changes (from 0.0.32): run by hand.
set -euo pipefail

root="$(git rev-parse --show-toplevel)"
pin="$root/docker/swift/Dockerfile"
image="$(sed -n 's/^FROM //p' "$pin")"

if ! docker info >/dev/null 2>&1; then
  (dockerd >/tmp/dockerd.log 2>&1 &)
  for _ in $(seq 1 30); do
    docker info >/dev/null 2>&1 && break
    sleep 1
  done
fi

arena="${1:-}"
echo "Balancing ${arena:-every arena}" \
  "with $image"
docker run --rm -v "$root:/work" \
  -e BALANCE_ARENA="$arena" \
  -w /work/Packages/RuleSteward \
  "$image" \
  swift test -c release \
  --scratch-path /tmp/build \
  --filter BalanceTests
