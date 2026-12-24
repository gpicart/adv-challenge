# Trainer AI baseline (adv_challenge PR 2)

What the TRAINER AI levels change, measured with `tools/ai_report.sh` on
Emerald and FireRed (gen1recomp v0.4.20). The plan is
[challenge-plan.md](challenge-plan.md), section "AI".

## How it is measured

`tools/ai_audit.lua` plays every single-battle trainer of the game (777 in
Emerald, 709 in FireRed; double battles are skipped: 77 and 33) against a
stock team at the trainer's top level, once per level (GAME, IMPROVED,
SHARP). The team is six Pokemon of a tier (Combusken line, Marshtomp line,
Electrike line, Taillow line, Geodude line, Shroomish or Gardevoir), with
the moves the game gives them at that level, always using the move with the
most expected damage. No badges, no items, 100 turns at most.

Every battle seeds the game's random numbers from the seed and the trainer,
so a trainer meets the same rolls at every level until the first decision
that differs. Three seeds per game; numbers below read seed 1 / 2 / 3.

"Plain" trainers are those the ROM gives only some of the three main
scripts (three in four of them only CHECK_BAD_MOVE); "smart" ones already
have CHECK_BAD_MOVE, TRY_TO_FAINT and CHECK_VIABILITY (leaders, Elite Four,
admins and some others): IMPROVED changes nothing for them, and their
numbers match GAME exactly, as they should.

- KO not taken: the AI had a move that knocks the player's Pokemon out at
  the lowest damage roll and used another. Self-Destruct, Explosion and
  Memento are not counted as an offer.
- Player KOs: the player's Pokemon knocked out per battle.
- Did nothing: the move failed or had no effect.

TSVs: project files `adv-challenge/ai-pr2/` (not in the repository).

## Results

Plain trainers:

| | Emerald GAME | Emerald IMPROVED | Emerald SHARP | FireRed GAME | FireRed IMPROVED | FireRed SHARP |
| --- | --- | --- | --- | --- | --- | --- |
| KO not taken | 58 / 54 / 54 % | 9 / 10 / 8 % | 10 / 9 / 7 % | 62 / 61 / 58 % | 4 / 7 / 6 % | 5 / 6 / 5 % |
| Player KOs per battle | 0.31 / 0.32 / 0.33 | 0.51 / 0.46 / 0.50 | 0.52 / 0.53 / 0.54 | 0.34 / 0.29 / 0.31 | 0.48 / 0.50 / 0.51 | 0.51 / 0.48 / 0.48 |
| Status moves | 41 / 40 / 39 % | 36 / 36 / 36 % | 38 / 39 / 38 % | 40 / 39 / 41 % | 34 / 35 / 35 % | 38 / 39 / 37 % |
| Did nothing | 1.5 / 1.4 / 1.4 % | 4.2 / 4.6 / 4.2 % | 4.3 / 4.3 / 3.8 % | 1.7 / 1.2 / 1.2 % | 2.3 / 2.4 / 1.9 % | 1.8 / 2.0 / 2.2 % |
| Fake Out that failed | 15 / 21 / 18 | 97 / 108 / 95 | 92 / 98 / 93 | 5 / 3 / 1 | 9 / 9 / 9 | 7 / 9 / 8 |

- IMPROVED is the big step: plain trainers stop leaving knock-outs on the
  table (from about 6 in 10 to under 1 in 10) and knock out about half
  again as many of the player's Pokemon.
- SHARP adds set-up on the first turn: a few more status moves, and player
  KOs equal or slightly up. Its real weight comes with the layers of PRs 3
  and 4 and with HARD's teams.
- AI wins stay near 1% at every level: the stock team is fully evolved at
  the trainer's top level, so it is not the measure; KOs and decisions are.

## The engine's first-turn count

pret's AI reads the battle's turn count as 0 while it picks its first move
(SETUP_FIRST_TURN, PREFER_BATON_PASS and a few CHECK_VIABILITY rules test
for it). gen1recomp v0.4.20 counts the turn up before it asks the AI in
single battles, so those rules never fired: before the fix, SHARP made the
same choice as IMPROVED in every one of 5273 Emerald decisions.
`src/TurnCount.lua` reads the count as pret does, at every level (GAME too:
it is the ROM's behaviour). Double battles already read 0 and are left
alone. It should go once the engine is fixed.

## What is left for PRs 3 and 4

What the native scripts still get wrong, from these runs:

- Fake Out after the first turn (Emerald: about 100 failed per run with
  IMPROVED): the scripts never discourage it. Protect and Detect used in a
  row, Rain Dance in rain, Teleport, Disable and Spite that fail, mostly in
  FireRed.
- Knock-outs the scripts can't see: fixed-damage moves (Night Shade,
  Seismic Toss, Psywave, SonicBoom) and Future Sight, which CHECK_VIABILITY
  scores above a knock-out move.
- Switching and items are unchanged by the flags (they are not script
  driven): PR 3's switch and replacement layers and PR 4's item rule.

Fake Out and the other "can't work" moves fit PR 4 next to the item rule
(a layer that zeroes a move that cannot work this turn), unless gpicart
prefers them in PR 3.

## PR 3: SHARP's switches

`src/Switches.lua`, SHARP only. The game's own switch code
(`ai_switch.lua`) switches for Perish Song, Wonder Guard, absorbing
abilities, Natural Cure and resisted last hits, each on a dice roll; its
pick after a knock-out (`Engine.mostSuitableMon`) already reads types, not
party order (the plan said otherwise), but counts every move as power 2.
SHARP adds a switch when the player's faster Pokemon knocks the enemy out
at the lowest roll (THREAT) or when the enemy's attacks do a quarter or
less (NO TOUCH), and picks every replacement by trade. It reads the player's
types (a power-80 move of each) and the moves it has used.

SHARP before (PR 2) and after, seeds 1 / 2 / 3, every trainer:

| | Emerald before | Emerald after | FireRed before | FireRed after |
| --- | --- | --- | --- | --- |
| Switches | 28 / 23 / 35 | 93 / 98 / 126 | 19 / 24 / 22 | 90 / 99 / 89 |
| of them THREAT / NO TOUCH | | 51-70 / 14-19 | | 53-68 / 5-9 |
| Replacements other than the game's pick | | 105 / 106 / 108 of ~600 | | 190 / 193 / 207 of ~800 |
| Switched in, fell before acting | | 1 / 1 / 1 | | 2 / 1 / 5 |
| AI wins | 9 / 6 / 7 | 12 / 8 / 10 | 10 / 7 / 10 | 10 / 11 / 13 |
| Player HP lost per battle (Pokemon) | 0.935 / 0.941 / 0.951 | 0.924 / 0.938 / 0.957 | 0.949 / 0.931 / 0.937 | 0.967 / 0.954 / 0.957 |
| Player KOs per battle | 0.65 / 0.67 / 0.67 | 0.64 / 0.66 / 0.68 | 0.67 / 0.67 / 0.67 | 0.69 / 0.69 / 0.69 |

AI wins go up in every run (22 -> 30 in Emerald, 27 -> 34 in FireRed);
the damage the player takes goes up about 2% in FireRed (most in the smart
trainers' longer battles) and stays level in Emerald. The stock player
only attacks, so a switch here mostly saves a Pokemon for later rather than
punishing a set-up; the gain is real but small, as expected.
