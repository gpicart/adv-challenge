# Advance Challenge as a pack of three mods: plan

Today adv_challenge is one mod. This plan splits it into three that install, switch on and off and work alone, and leaves **Advance Challenge** as the pack that brings the three at once. With the three installed, nothing the player sees changes. It follows Advance Dex's plan (gpicart/adv-dex, `docs/dev/split-plan.md`), so that the packs work the same way.

It is done before 1.0.0, while there are no saves of other people to look after.

Status: approved 2026-12-25. PRs 2 and 3 are done.

## The mods

All in this repository, one version, one Release with a zip each.

| Mod (id) | What it has | Options |
| --- | --- | --- |
| Advance Difficulty (`adv_difficulty`) | The trainer AI, the HARD and ULTRA teams, items and bags, the Pokemon of every region | TRAINER AI, DIFFICULTY, TRAINER DEX |
| Advance Scaling (`adv_scaling`) | Trainers' and wild Pokemon's levels, and the rematches | LEVEL SCALING, WILD SCALING, SCALE FROM, REMATCH |
| Advance Exp (`adv_exp`) | Who a battle pays and how much, and the cap | EXP SHARE, EXP RATE, LEVEL CAP |
| **Advance Challenge** (`adv_challenge`) | The pack: no code, it asks for the three | none |

Why these cuts (the first two joins are gpicart's pick):

- **AI and difficulty together.** HARD and ULTRA always play SHARP. In one mod that stays true however it is installed.
- **Scaling and rematches together.** An ordinary trainer's rematch is always raised to the player's level, with the scaling's own code.
- **LEVEL CAP with the experience.** It stops EXP and Rare Candies, and reads the leaders' levels from the ROM: it uses nothing of the scaling.

## Each one alone

No member needs another. They find each other with `mod.find` when they need an answer, and list each other as optional dependencies, which also sets the load order.

| Mod | Without | What happens |
| --- | --- | --- |
| Difficulty | Scaling | The HARD and ULTRA teams at the game's own levels, as with LEVEL SCALING off today |
| Difficulty | Exp | Nothing changes |
| Scaling | Difficulty | The game's teams, raised, with the game's AI. A leader's rematch brings the team Emerald has, or the one written for it in the other games, untrained, as on NORMAL today |
| Scaling | Exp | Nothing holds back the EXP that rematches give |
| Exp | Scaling, Difficulty | Nothing changes |

## The order in a battle

Today one wrap of the engine's `Trainers.foeFromId` builds every trainer's team, in this order: a leader's written rematch, the levels, the difficulty. The first two steps are Advance Scaling's, the third Advance Difficulty's.

- The difficulty goes last: before the levels, moves, items and training would be chosen for levels and species that then change.
- Two wraps would run in the order the mods load, and one installed again could drop the other. So there is still one (`shared/FoeSteps.lua`): the first mod to load makes it, each leaves its step beside it, and the steps run in that file's order whichever loads first. A test installs the two, in both orders and twice.
- A leader whose rematch team is already written must not get the first battle's written team over it. Advance Scaling answers that in its exports, and Advance Difficulty asks.

## The options page

One CHALLENGE page for all, with the rows of the mods that are there, always in today's order. The first member to load makes the page and the rest add to it, as in Advance Dex. Its id stays `group.adv_challenge`, which Advance Dex's page looks for.

## What they share

Their source is `shared/`, at the root. `tools/sync_shared.sh` copies to each mod the files it uses, the copies are committed, and a test fails when one differs.

| Shared | Used by |
| --- | --- |
| Settings, the options page | all |
| How a species evolves at a level, a trainer's seed (from `Scaling.lua` and `TrainerLevels.lua`) | Scaling; Difficulty, for the ordinary trainers |
| Who is a boss (`Bosses.lua`) | Scaling, Difficulty |
| The wrap that builds a trainer's team (`FoeSteps.lua`) | Scaling, Difficulty |
| The game's data and the foe's rows (`GameData.lua`, `FoeParty.lua`, `Rows.lua`), which game's table to read (from `Teams.lua`), the search for a personality (from `Difficulty.lua`) | Difficulty; Scaling, for the leaders' written rematches |

The files that mix both (`Scaling.lua`, `TrainerLevels.lua`, `Teams.lua`, `Difficulty.lua`) are cut so that only the shared part is copied. The written teams, by far the biggest part of the code, are not shared: the bosses' go to Advance Difficulty and the leaders' rematches to Advance Scaling.

What one mod knows and another asks goes through exports:

- `adv_difficulty`: `option`, `aiLevel()` and the AI's counters.
- `adv_scaling`: `option`, and whether a trainer's team is a written rematch.
- `adv_exp`: `option`, `levelCap()`.

## The pack

`adv_challenge/` keeps a manifest, a README and a `main.lua` that does nothing. Its three hard dependencies name this repository (`adv_scaling@>=<version>#gpicart/adv-challenge`).

How the launcher treats it was checked for Advance Dex on gen1recomp v0.4.20: importing the pack's zip by hand opens the resolver, which pulls the members in one click; after an install from the mod index the player opens it with "Check dependencies". Switching one member off makes the loader report the pack as blocked, and the others still load. Before the first public Release there is nothing to pull from: test builds are the four zips.

## From today's adv_challenge

- The three declare a conflict with `adv_challenge@<0.2.0`, so that today's single mod and the new ones never run together. The version goes to 0.2.0 with the split.
- **Not carried over**, since options and marks live under each mod's id: the options go back to their defaults once, so a save on HARD plays on NORMAL until it is set again, and a leader already beaten today can be fought again that day.
- Pokemon, levels and progress are the game's own and stay.

## Other mods

- **adv_moves** is being split too. Its plan (gpicart/adv-moves, `docs/dev/pack-plan.md`) changes here where a move's category is asked (`src/Categories.lua`, `src/GameData.lua`), and the boss report. Whichever comes second is written on the other's files; the two never run at the same time.
- **adv_dex** lists adv_challenge so as to load after it. Its members need `adv_scaling` in that list, as WILD SCALING raises the guests too.
- **adv_debug** (in gpicart/adv-dex) keeps one Advance Challenge page, made of what is installed: the bosses and what the AI thought with Advance Difficulty, the level cap with Advance Exp. It has to work with today's mod and with the new ones, so it goes in first.

## Pull requests

adv_challenge keeps working after each one: a part leaves it, and it asks for that part as a dependency until only the pack is left. In order, one at a time, as each takes its part out of the same `main.lua`, which is split with it.

| # | What |
| --- | --- |
| 1 | In gpicart/adv-dex: adv_debug's page and the load order, for both |
| 2 | `shared/` with its tool and test, the shared options page, `adv_exp` |
| 3 | `adv_scaling`, with the rematches |
| 4 | `adv_difficulty`, with the AI report's tools; adv_challenge is now the pack |
| 5 | Closing: every combination below, a README for each, the index entries, the release tooling, CHANGELOG, test zips |

The three new ids are free in the mod index (looked up 2026-12-25).

## Tests

- The unit suites and drivers move with their mod and keep passing.
- **The same teams as before.** The boss and ordinary trainer reports, on NORMAL, HARD and ULTRA with scaling off and on, are the same with the three mods as with today's one. The AI report too, for the same seed.
- A new driver, on the five games, with 7 sets of mods: the three together, each one alone and each pair. It opens the options page and checks the table of "Each one alone" in a trainer battle, a wild battle and a rematch.
- The three beside adv_moves and Advance Dex, as they are by then.
- The pack through the launcher's own code, as gleaming-crystal-mods does (`tests/packs_launcher_test.lua` there).
- After the first public Release, the owner installs the pack once from the launcher: the real download cannot be tested before.

## Out of this plan

New features and changes to the balance.
