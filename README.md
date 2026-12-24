# Advance Challenge

A mod for gen1recomp. Based on the Pokemon Gen 1 Recompilation Project by BOIS CLUB GAMES, LLC (https://github.com/bryanthaboi/gen1recomp).

A harder game for the Gen 3 games (Emerald, Ruby, Sapphire, FireRed, LeafGreen): a trainer AI that plays better, level scaling, and the Hard and Ultra difficulties.

Work in progress: TRAINER AI, LEVEL SCALING and SCALE FROM work; the other options are in, nothing reads them yet. The plan is [docs/dev/challenge-plan.md](docs/dev/challenge-plan.md); how to work on it, [CONTRIBUTING.md](CONTRIBUTING.md).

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
- SHARP: IMPROVED, set-up moves on the first turn, and switches: out of a Pokemon that the player's faster Pokemon is about to knock out (or that can barely hurt it) into one that takes the hit well, at most twice against each of the player's Pokemon; after a knock-out, the Pokemon with the best trade of damage comes in. Reflect, Light Screen and stat drops only when the moves say they help (not the types), and no healing item when the heal is wasted. It knows the player's Pokemon's types and the moves it has used, nothing more. HARD and ULTRA always play SHARP.

At every level the game's own AI rules read the battle right: no Fake Out after the first turn, no Rain Dance in rain, no Disable, Encore or Taunt on a Pokemon that already has one (the engine read those wrong).

Wild battles, the Battle Frontier and Battle Tents, the Trainer Hill, the Trainer Tower, link battles and the tutorial battles keep the game's AI at every level.

## Level scaling

LEVEL SCALING raises a trainer's team when the battle starts, from the player's reference level: the mean of the three highest levels in the party (SCALE FROM PARTY) or in the party and the PC boxes (PARTY+BOX), eggs left out.

- BOSSES: a boss's team goes up so that its highest is the reference + 2. Bosses are the gym leaders, the Elite Four, the champion, the rival (May or Brendan, or the FireRed/LeafGreen rival), Wally, Steven, Giovanni, and Team Aqua's and Team Magma's leaders and admins.
- ALL: and every other trainer's so that its highest is the reference - 5.
- Every Pokemon of a team goes up by the same amount, at most to 100. Levels never go down.
- A raised Pokemon evolves on the way: level evolutions at their level; stones and friendship from level 30, trades and Feebas from 37, babies from 15, never two stages within ten levels; Wurmple by its personality, Tyrogue by its stats, Nincada into Ninjask; never with an Everstone. A species with several stone or trade targets takes a fixed one (Gloom Vileplume, Poliwhirl Poliwrath, Clamperl and Eevee one per trainer).
- A Pokemon the ROM gives moves keeps them and learns up to two level moves met on the way (a stronger attack replaces the weakest one); any other takes its new species' moves at its new level. An Oran Berry becomes a Sitrus Berry from level 30.
- Never raised: the first rival battle (Route 103, Oak's lab), the Battle Frontier, the Battle Tents, the Trainer Hill and the Trainer Tower.
- Nothing is stored: changing the option changes the next battle.

Other mods read them with `mod.find("adv_challenge").exports.option(key)` (`trainerAi`, `difficulty`, `levelScaling`, `wildScaling`, `scaleFrom`).

## What the license does not cover

The Pokemon games, and the names, text, graphics and music read from them at runtime, belong to their owners and are not part of this mod. This repository holds no ROM and nothing extracted from one; the player supplies their own.

## License

GPLv3 with gen1recomp's Additional Terms; see [LICENSE.md](LICENSE.md).
