# Advance Challenge

A mod for gen1recomp. Based on the Pokemon Gen 1 Recompilation Project by BOIS CLUB GAMES, LLC (https://github.com/bryanthaboi/gen1recomp).

A harder game for the Gen 3 games (Emerald, Ruby, Sapphire, FireRed, LeafGreen): a trainer AI that plays better, level scaling, and the Hard and Ultra difficulties.

Work in progress: the options are in, nothing reads them yet. The plan is [docs/dev/challenge-plan.md](docs/dev/challenge-plan.md); how to work on it, [CONTRIBUTING.md](CONTRIBUTING.md).

## Options

OPTIONS has a CHALLENGE page, right after BATTLE OPTIONS. Its values belong to the save: each playthrough keeps its own. Set before a new game (from the title screen's OPTIONS), they go with that new game.

| Option | Values | Default |
| --- | --- | --- |
| TRAINER AI | GAME / IMPROVED / SHARP | IMPROVED |
| DIFFICULTY | NORMAL / HARD / ULTRA | NORMAL |
| LEVEL SCALING | OFF / BOSSES / ALL | OFF |
| WILD SCALING | OFF / ON | OFF |
| SCALE FROM | PARTY / PARTY+BOX | PARTY |

Other mods read them with `mod.find("adv_challenge").exports.option(key)` (`trainerAi`, `difficulty`, `levelScaling`, `wildScaling`, `scaleFrom`).

## Difficulty

DIFFICULTY changes the bosses: gym leaders, the Elite Four, the champion, the rival, the evil team's leaders and admins (and Wally and Steven in Hoenn).

- NORMAL: the game's teams.
- HARD: a boss's Pokemon get EVs that grow with your badges (a third of a full spread with none or one, two thirds with two, all of it from three on), IVs raised towards 31 by the same share, and a nature that fits how they fight.
- ULTRA: a full spread, IVs 31 and a fitting nature from the first boss.

A full spread is always legal: 510 EVs, at most 252 in a stat. A Pokemon gets 252 in the attack it uses (by its moves), and 252 in Speed when it is fast or in HP when it is not; a slow wall gets HP and its better defence. The nature follows: Jolly or Timid when it is fast, Adamant or Modest when it is not, a defensive one for a wall. Gender and ability stay the game's.

The rival's first battle is never changed. The bosses' own teams for each game (bigger teams, held items, better moves) come in the next versions.

## What the license does not cover

The Pokemon games, and the names, text, graphics and music read from them at runtime, belong to their owners and are not part of this mod. This repository holds no ROM and nothing extracted from one; the player supplies their own.

## License

GPLv3 with gen1recomp's Additional Terms; see [LICENSE.md](LICENSE.md).
