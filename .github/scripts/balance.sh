#!/bin/bash
# Balance: every team of one to three
# against every other, with an optimised
# build (a debug one takes several times
# as long). Runs in Docker like
# rules-tests.sh, which skips these.
#   balance.sh             BalanceTests in
#                          every arena
#   balance.sh fen         in the fen
#   balance.sh fen 1/4     the fen's
#     second shard of four
#     (BalanceShardTests), its counts
#     written to balance-fen-1of4.json
#     for balance-check.py
# CI's Balance jobs run shards, four an
# arena, side by side, then add them up.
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
shard="${2:-}"
tests=BalanceTests
out=""
if [ -n "$shard" ]; then
  tests=BalanceShardTests
  out="/work/balance-$arena-${shard/\//of}.json"
fi
echo "Balancing ${arena:-every arena}" \
  "${shard:+(shard $shard)} with $image"
docker run --rm -v "$root:/work" \
  -e BALANCE_ARENA="$arena" \
  -e BALANCE_SHARD="$shard" \
  -e BALANCE_OUT="$out" \
  -w /work/Packages/RuleSteward \
  "$image" \
  swift test -c release \
  --scratch-path /tmp/build \
  --filter "$tests"
