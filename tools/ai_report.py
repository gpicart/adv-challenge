#!/usr/bin/env python3
"""The trainer AI report: the numbers of a tools/ai_audit.lua TSV.

    tools/ai_report.py FILE.tsv [--base BEFORE.tsv]

One block per game and TRAINER AI level, split into the trainers whose ROM
already gives them TRY_TO_FAINT and CHECK_VIABILITY ("smart in the ROM":
leaders, Elite Four and some others) and the rest ("plain").  With --base
every number reads "before -> after".
"""
import argparse
import csv
import sys
from collections import defaultdict

SACRIFICE = {"EXPLOSION", "SELFDESTRUCT", "MEMENTO"}


def group(row):
    # Bits 0-2 (CHECK_BAD_MOVE, TRY_TO_FAINT, CHECK_VIABILITY in both bit
    # layouts) all set in the ROM's own flags.
    return "smart" if int(row["romFlags"] or 0) & 7 == 7 else "plain"


def measure(path):
    out = defaultdict(lambda: defaultdict(float))
    with open(path, newline="") as f:
        rows = list(csv.DictReader(f, delimiter="\t"))
    # A switch whose Pokemon never got to choose a move in that battle.
    for i, row in enumerate(rows):
        if row["act"] != "switch" or not row.get("into"):
            continue
        acted = False
        for later in rows[i + 1:]:
            if later["trainer"] != row["trainer"] or later["ai"] != row["ai"] or later["act"] == "end":
                break
            if later["act"] == "move" and later["eSpecies"] == row["into"]:
                acted = True
                break
        if not acted:
            for g in (group(row), "all"):
                out[(row["game"], row["ai"], g)]["switched in, fell before acting"] += 1
    for row in rows:
        for g in (group(row), "all"):
            m = out[(row["game"], row["ai"], g)]
            act = row["act"]
            if act == "end":
                m["battles"] += 1
                m["ai wins"] += row["result"] == "lose"
                m["player KOs"] += int(row["pFainted"] or 0)
                m["player HP lost"] += float(row.get("pHpLost") or 0)
                m["turns"] += int(row["turn"] or 0)
                continue
            m["decisions"] += 1
            if act != "move":
                m[act + "es" if act == "switch" else act + "s"] += 1
                continue
            m["moves"] += 1
            # A knock-out that costs the user its own Pokemon is no offer.
            kos = [k for k in row["koMoves"].split(",") if k and k not in SACRIFICE]
            if kos:
                m["KO on offer"] += 1
                if row["chosen"] not in kos:
                    m["KO not taken"] += 1
            if (row["power"] or "0") == "0":
                m["status moves"] += 1
            outcome = row["outcome"]
            if outcome in ("failed", "noeffect"):
                m["did nothing"] += 1
                if row["chosen"] == "FAKE_OUT":
                    m["Fake Out failed"] += 1
            if outcome == "missed":
                m["missed"] += 1
            if row["chosen"] in SACRIFICE and int(row["eHp"] or 0) > 50:
                m["sacrifice above half HP"] += 1
    return out


LINES = [
    ("battles", None, "{:.0f}"),
    ("ai wins", "battles", "{:.0f} ({:.1f}%)"),
    ("player KOs", "battles", "{:.0f} ({:.2f}/battle)"),
    ("player HP lost", "battles", "{:.0f} mons ({:.3f}/battle)"),
    ("turns", "battles", "{:.0f} ({:.2f}/battle)"),
    ("moves", None, "{:.0f}"),
    ("switches", None, "{:.0f}"),
    ("switched in, fell before acting", None, "{:.0f}"),
    ("items", None, "{:.0f}"),
    ("KO on offer", "moves", "{:.0f} ({:.1f}% of moves)"),
    ("KO not taken", "KO on offer", "{:.0f} ({:.1f}% of offers)"),
    ("status moves", "moves", "{:.0f} ({:.1f}%)"),
    ("did nothing", "moves", "{:.0f} ({:.1f}%)"),
    ("Fake Out failed", None, "{:.0f}"),
    ("missed", "moves", "{:.0f} ({:.1f}%)"),
    ("sacrifice above half HP", None, "{:.0f}"),
]


def cell(m, key, per, fmt):
    v = m.get(key, 0)
    if per:
        d = m.get(per, 0)
        share = 100 * v / d if d and "%" in fmt else (v / d if d else 0)
        return fmt.format(v, share)
    return fmt.format(v)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("tsv")
    ap.add_argument("--base")
    args = ap.parse_args()
    after = measure(args.tsv)
    before = measure(args.base) if args.base else None
    keys = sorted(after, key=lambda k: (k[0], ["game", "improved", "sharp"].index(k[1])
                                        if k[1] in ("game", "improved", "sharp") else 9,
                                        ["all", "plain", "smart"].index(k[2])))
    for key in keys:
        print("== {} {} ({})".format(*key))
        for name, per, fmt in LINES:
            now = cell(after[key], name, per, fmt)
            if before is not None:
                was = cell(before.get(key, {}), name, per, fmt)
                if was != now:
                    now = was + " -> " + now
            print("  {:<34}{}".format(name, now))
    return 0


if __name__ == "__main__":
    sys.exit(main())
