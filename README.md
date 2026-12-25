# Advance Challenge

A mod for gen1recomp. Based on the Pokemon Gen 1 Recompilation Project by BOIS CLUB GAMES, LLC (https://github.com/bryanthaboi/gen1recomp).

A harder game for the Gen 3 games (Emerald, Ruby, Sapphire, FireRed, LeafGreen): a trainer AI that plays better, the Hard and Ultra difficulties, level scaling, rematches, and a level cap.

The plans: [the features](docs/dev/challenge-plan.md) and [the parts](docs/dev/split-plan.md). How to work on it: [CONTRIBUTING.md](CONTRIBUTING.md).

## The parts

Advance Challenge is a pack: it brings three mods, and each also works alone.

| Mod | What it does |
| --- | --- |
| [Advance Difficulty](adv_difficulty/README.md) | Trainers who play better, and the Hard and Ultra difficulties: trained bosses with teams of their own, better moves, items, and Pokemon of every region |
| [Advance Scaling](adv_scaling/README.md) | Trainers and wild Pokemon that keep up with your levels, and trainers and gym leaders who fight you again |
| [Advance Exp](adv_exp/README.md) | Who a battle's experience goes to and how much of it, and a level cap at the next gym leader's ace |

For the whole of it, install the pack, press "Check dependencies" in the launcher and then "Pull All Available". Or install only the parts you want.

## Options

OPTIONS has a CHALLENGE page, right after BATTLE OPTIONS, with the options of the parts you have. Its values belong to the save: each playthrough keeps its own. Set before a new game (from the title screen's OPTIONS), they go with that new game.

| Option | Values | Default | Part |
| --- | --- | --- | --- |
| TRAINER AI | GAME / IMPROVED / SHARP | IMPROVED | Advance Difficulty |
| DIFFICULTY | NORMAL / HARD / ULTRA | NORMAL | Advance Difficulty |
| TRAINER DEX | REGIONAL / NATIONAL | REGIONAL | Advance Difficulty |
| LEVEL SCALING | OFF / BOSSES / ALL | OFF | Advance Scaling |
| WILD SCALING | OFF / ON | OFF | Advance Scaling |
| SCALE FROM | PARTY / PARTY+BOX | PARTY | Advance Scaling |
| LEVEL CAP | OFF / ON | OFF | Advance Exp |
| EXP SHARE | GAME / GEN 6 / REDUCED | GAME | Advance Exp |
| EXP RATE | 100% / 75% / 50% / 25% | 100% | Advance Exp |
| REMATCH | OFF / TRAINERS / ALL | OFF | Advance Scaling |

## What the license does not cover

The Pokemon games, and the names, text, graphics and music read from them at runtime, belong to their owners and are not part of this mod. This repository holds no ROM and nothing extracted from one; the player supplies their own.

## Credits

Made by [gpicart](https://github.com/gpicart), with Claude (Anthropic) as co-author.

## License

GPLv3 with gen1recomp's Additional Terms; see [LICENSE.md](LICENSE.md).
