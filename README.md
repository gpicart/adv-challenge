# Advance Challenge

A mod for gen1recomp. Based on the Pokemon Gen 1 Recompilation Project by BOIS CLUB GAMES, LLC (https://github.com/bryanthaboi/gen1recomp).

A harder game for the Gen 3 games (Emerald, Ruby, Sapphire, FireRed, LeafGreen): a trainer AI that plays better, level scaling, and the Hard and Ultra difficulties.

Work in progress: the options and TRAINER AI work; scaling and the difficulties are next. The plan is [docs/dev/challenge-plan.md](docs/dev/challenge-plan.md); how to work on it, [CONTRIBUTING.md](CONTRIBUTING.md).

## Options

OPTIONS has a CHALLENGE page, right after BATTLE OPTIONS. Its values belong to the save: each playthrough keeps its own. Set before a new game (from the title screen's OPTIONS), they go with that new game.

| Option | Values | Default |
| --- | --- | --- |
| TRAINER AI | GAME / IMPROVED / SHARP | IMPROVED |
| DIFFICULTY | NORMAL / HARD / ULTRA | NORMAL |
| LEVEL SCALING | OFF / BOSSES / ALL | OFF |
| WILD SCALING | OFF / ON | OFF |
| SCALE FROM | PARTY / PARTY+BOX | PARTY |

TRAINER AI turns on more of the game's own AI scripts for every trainer:

- GAME: each trainer as the ROM has it. Three in four ordinary trainers only avoid useless moves.
- IMPROVED: every trainer also goes for the knock-out and weighs what each move does, as the game's leaders and Elite Four do.
- SHARP: IMPROVED, and set-up moves on the first turn. HARD and ULTRA always play SHARP.

Wild battles, the Battle Frontier and Battle Tents, the Trainer Hill, the Trainer Tower, link battles and the tutorial battles keep the game's AI at every level.

Other mods read them with `mod.find("adv_challenge").exports.option(key)` (`trainerAi`, `difficulty`, `levelScaling`, `wildScaling`, `scaleFrom`).

## What the license does not cover

The Pokemon games, and the names, text, graphics and music read from them at runtime, belong to their owners and are not part of this mod. This repository holds no ROM and nothing extracted from one; the player supplies their own.

## License

GPLv3 with gen1recomp's Additional Terms; see [LICENSE.md](LICENSE.md).
