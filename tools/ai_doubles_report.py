#!/usr/bin/env python3
"""The numbers of double battle TSVs (tools/ai_audit.lua, AUDIT_DOUBLES=1).

    tools/ai_doubles_report.py FILE.tsv [FILE.tsv...] [--base BEFORE.tsv...]

One block per game and TRAINER AI level, over all the files.  With --base
every number reads "before -> after".
"""
import argparse
import csv
from collections import defaultdict

# Never a sure knock-out this turn, or one that costs the user.
NOT_NOW = set("""EXPLOSION SELFDESTRUCT FUTURE_SIGHT DOOM_DESIRE DREAM_EATER SOLARBEAM FOCUS_PUNCH FLY DIG DIVE
    BOUNCE SKY_ATTACK RAZOR_WIND SKULL_BASH SNORE FAKE_OUT COUNTER MIRROR_COAT FALSE_SWIPE SPIT_UP BIDE
    PHANTOMFORCE SUCKER_PUNCH""".split())
# Moves that reach the user's partner too, and those that reach both foes.
EVERYBODY = set("EARTHQUAKE MAGNITUDE EXPLOSION SELFDESTRUCT BULLDOZE DISCHARGE SLUDGE_WAVE BOOMBURST LAVA_PLUME".split())
BOTH = EVERYBODY | set("""SURF ROCK_SLIDE BLIZZARD HEAT_WAVE MUDDY_WATER ICY_WIND POWDER_SNOW TWISTER RAZOR_WIND
    SWIFT ACID BUBBLE RAZOR_LEAF ERUPTION WATER_SPOUT AIR_CUTTER HYPER_VOICE DAZZLING_GLEAM""".split())
STALLS = {"PROTECT", "DETECT", "ENDURE"}
SIDE = {"0": 0, "2": 1}


class Choice:
    """A foe's move: what it could take from each of the two, and what it did."""

    def __init__(self, row):
        self.row, self.name = row, row["chosen"]
        self.moves = row["moves"].split(",")
        self.grid = [tuple(map(int, c.split(":"))) for c in row["grid"].split(",") if c]
        self.at = SIDE.get(row["target"])
        slot = self.moves.index(self.name) if self.name in self.moves else None
        self.hit = self.grid[slot] if slot is not None else (0, 0)

    def offers(self):
        return any(max(g) >= 100 for m, g in zip(self.moves, self.grid) if m not in NOT_NOW)

    def takes(self):
        if self.name in BOTH:
            return max(self.hit) >= 100
        return self.at is not None and self.hit[self.at] >= 100

    def takes_side(self, side):
        return self.hit[side] >= 100 and (self.name in BOTH or self.at == side)

    def single(self):
        return self.name not in BOTH and self.at is not None and self.hit[self.at] > 0

    def best(self, side):
        return max(g[side] for g in self.grid)

    def both_there(self):
        return all(self.best(side) >= 0 for side in (0, 1))


def left_to(first, choice):
    """The only knock-outs on offer are of those the first foe takes."""
    return first is not None and all(first.takes_side(s) for s in (0, 1) if choice.best(s) >= 100)


def count_move(m, choice, last, first):
    m["moves"] += 1
    free = choice.row["target"] != ""  # else a locked move, or a turn to recharge
    if free and choice.offers():
        m["KO on offer"] += 1
        if not choice.takes() and left_to(first, choice):
            m["KO left to the first foe"] += 1
        elif not choice.takes() and choice.name not in NOT_NOW:
            m["KO not taken"] += 1
            m["of them, right move at the wrong one"] += max(choice.hit) >= 100
    if choice.name in STALLS:
        m["stalls"] += 1
        m["stalls right after another"] += last in STALLS
    partner = int(choice.row["partner"] or 0)
    if choice.name in EVERYBODY and partner > 0:
        m["hits its partner"] += 1
        m["knocks its partner out"] += partner >= 100


def count_pair(m, a, b):
    """Both foes attack one target each, with the player's two standing."""
    if not (a.single() and b.single() and a.both_there()):
        return
    m["both attack one"] += 1
    if a.at == b.at:
        m["both on the same"] += 1
        m["and either was enough"] += a.takes() and b.takes()
    alone = any(c.best(s) >= 100 for c in (a, b) for s in (0, 1))
    if not alone and any(a.best(s) + b.best(s) >= 100 for s in (0, 1)):
        m["KO between the two on offer"] += 1
        m["KO between the two not taken"] += not (a.at == b.at and a.hit[a.at] + b.hit[b.at] >= 100)


def count_end(m, row):
    m["battles"] += 1
    m["ai wins"] += row["result"] == "lose"
    m["player KOs"] += int(row["pFainted"] or 0)
    m["player HP lost"] += float(row["pHpLost"] or 0)


def measure(paths):
    out = defaultdict(lambda: defaultdict(float))
    for path in paths:
        with open(path, newline="") as f:
            read(out, csv.DictReader(f, delimiter="\t"))
    return out


def read(out, rows):
    last, first = {}, None
    for row in rows:
        m = out[(row["game"], row["ai"])]
        if row["act"] == "end":
            count_end(m, row)
            last, first = {}, None
            continue
        m["decisions"] += 1
        if row["act"] != "move":
            m[row["act"]] += 1
            continue
        choice, who = Choice(row), (row["id"], row["eSpecies"])
        second = row["id"] == "3" and first is not None and first.row["turn"] == row["turn"]
        count_move(m, choice, last.get(who), first if second else None)
        last[who] = choice.name
        if second:
            count_pair(m, first, choice)
        first = choice if row["id"] == "1" else None


LINES = [
    ("battles", None), ("ai wins", "battles"), ("player KOs", "battles"), ("player HP lost", "battles"),
    ("moves", None), ("switch", None), ("item", None),
    ("KO on offer", "moves"), ("KO not taken", "KO on offer"), ("of them, right move at the wrong one", None),
    ("KO left to the first foe", None),
    ("stalls", "moves"), ("stalls right after another", None),
    ("hits its partner", None), ("knocks its partner out", None),
    ("both attack one", None), ("both on the same", "both attack one"),
    ("and either was enough", "both attack one"),
    ("KO between the two on offer", None), ("KO between the two not taken", "KO between the two on offer"),
]


def cell(m, key, per):
    value = m.get(key, 0)
    if per == "battles" and key != "ai wins":
        return "{:.2f} a battle".format(value / max(1, m.get(per, 0)))
    if per:
        return "{:.0f} ({:.1f}%)".format(value, 100 * value / max(1, m.get(per, 0)))
    return "{:.0f}".format(value)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("tsv", nargs="+")
    ap.add_argument("--base", nargs="+")
    args = ap.parse_args()
    after = measure(args.tsv)
    before = measure(args.base) if args.base else None
    for key in after:
        print("== {} {} (doubles)".format(*key))
        for name, per in LINES:
            now = cell(after[key], name, per)
            was = cell(before.get(key, {}), name, per) if before is not None else now
            print("  {:<38}{}".format(name, now if was == now else was + " -> " + now))


if __name__ == "__main__":
    main()
