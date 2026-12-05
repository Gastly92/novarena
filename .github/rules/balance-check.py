#!/usr/bin/env python3
"""Adds up the Balance shards' counts
(balance-*.json, from balance.sh with a
shard) and checks each unit's share of
wins in each arena: 33-66% one on one,
40-60% in teams, as BalanceTests does for
a whole run. Prints the table; fails on
any share out of bounds."""
import glob
import json
import sys

BOUNDS = {
    1: (33, 66),
    2: (40, 60),
    3: (40, 60),
}


def add_up():
    """(arena, size) -> (wins, fought),
    summed over the shards, and the
    units' names."""
    totals = {}
    names = []
    paths = glob.glob(
        "**/balance-*.json",
        recursive=True,
    )
    for path in sorted(paths):
        with open(
            path, encoding="utf-8"
        ) as file:
            shard = json.load(file)
        names = shard["names"]
        empty = [0] * len(names)
        for counts in shard["sizes"]:
            key = (
                shard["arena"],
                counts["size"],
            )
            fresh = (empty[:], empty[:])
            wins, fought = totals.setdefault(
                key, fresh
            )
            pairs = zip(
                counts["wins"],
                counts["fought"],
            )
            for i, pair in enumerate(pairs):
                wins[i] += pair[0]
                fought[i] += pair[1]
    return totals, names


def main() -> int:
    """Adds up, prints and checks."""
    totals, names = add_up()
    if not totals:
        print("::error::No balance counts.")
        return 1
    failed = False
    for key in sorted(totals):
        arena, size = key
        wins, fought = totals[key]
        low, high = BOUNDS[size]
        print(f"{arena}, teams of {size}:")
        rows = zip(names, wins, fought)
        for name, won, of in rows:
            rate = won * 100 // max(of, 1)
            bad = not low <= rate <= high
            failed = failed or bad
            mark = "  OUT" if bad else ""
            print(f"  {name}: {rate}%{mark}")
    if failed:
        print("::error::A unit's share of"
              " wins is out of bounds.")
    return 1 if failed else 0


if __name__ == "__main__":
    sys.exit(main())
