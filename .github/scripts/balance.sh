#!/bin/bash
# Balance: BalanceTests, every team of one
# to three against every other, with an
# optimised build (a debug one takes
# several times as long), in the arena
# named as the argument (open, pillars,
# fen, ramparts), else in all of them.
# CI's Balance jobs run this, an arena
# each; rules-tests.sh skips them. Runs
# in Docker like rules-tests.sh.
set -euo pipefail

root="$(git rev-parse --show-toplevel)"
pin="$root/.github/swift/Dockerfile"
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
