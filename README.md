# Advance Challenge

A mod for gen1recomp. Based on the Pokemon Gen 1 Recompilation Project by BOIS CLUB GAMES, LLC (https://github.com/bryanthaboi/gen1recomp).

Difficulty options for Ruby, Sapphire, Emerald, FireRed and LeafGreen.

[Pictures](https://github.com/gpicart/adv-challenge/releases/latest/download/advance-challenge-pictures.png)

## Features

- Better trainer AI. Trainers go for the knock-out when they have it. On SHARP they also use setup moves and switch out of bad matchups.
- Hard and Ultra modes. Gym leaders, the League, your rival and the evil team bosses have new teams, with better moves, held items, EVs, IVs and natures. On Hard the teams grow with your badges. On Ultra they have six Pokemon from the first gym. The other trainers are harder too.
- Trainers can use Pokemon from every region.
- Level scaling for bosses, other trainers and wild Pokemon, based on your party. They evolve when they should.
- Rematches with any trainer you have beaten, as many times as you want. After you become champion you can also rematch the gym leaders, once a day.
- Exp. Share for the whole party, a lower experience rate, and a level cap set by the next gym leader. Catching a Pokemon gives experience too.

Only the better AI and the experience for catching are on by default. You turn on the rest on the CHALLENGE page of OPTIONS, and each save has its own settings.

## The mods

Advance Challenge is a pack of three mods. You can also install them one by one. Each page has the details:

| Mod | What it does |
| --- | --- |
| [Advance Difficulty](https://github.com/gpicart/adv-challenge/blob/main/adv_difficulty/README.md) | Trainer AI, Hard and Ultra, and the trainers' Pokemon |
| [Advance Scaling](https://github.com/gpicart/adv-challenge/blob/main/adv_scaling/README.md) | Level scaling and rematches |
| [Advance Exp](https://github.com/gpicart/adv-challenge/blob/main/adv_exp/README.md) | Exp. Share, experience rate and level cap |

## Also here: Advance Battle

[Advance Battle](https://github.com/gpicart/adv-challenge/blob/main/adv_battle/README.md) is a separate mod, not a part of the pack. It works with or without the rest.

- A new battle screen, with each move in its type's colour and its PP in sight.
- A mark on each move says if it is super effective, not very effective or useless against the foe. By default it only shows against Pokemon you have caught or seen faint.
- SELECT throws the last ball you used, and you see its chance to catch before you throw it.
- Critical captures, as in the later games. The more species you have caught, the likelier they are. This is the only part that changes a rule: it makes catching easier, and you can turn it off.

Download `adv_battle-<version>.zip` from the same Release.

## Installing

You need gen1recomp 0.4.20 or later and your own ROM of the game.

- **By hand**: download `adv_challenge-<version>.zip` from the [latest Release](https://github.com/gpicart/adv-challenge/releases/latest) and drop it on gen1recomp's launcher. It opens a window with the three mods missing: press **Pull All Available** and leave it open until the downloads finish.
- **From the mod index**: install the pack, press **Check dependencies** on it in the mod manager, then **Pull All Available**.

Want only one part? Download that mod's zip and leave the pack out.

## Works with

These are optional:

- [Advance Moves](https://github.com/gpicart/adv-moves): the bosses use its new moves and held items.
- [Advance Dex](https://github.com/gpicart/adv-dex): more wild Pokemon. Level scaling works on them too.
- [A Tale Across the Sea](https://github.com/gpicart/adv-across-the-sea): Kanto, Hoenn and Johto in the same save. The options work in the three.

What changed: [CHANGELOG.md](CHANGELOG.md). How to work on it: [CONTRIBUTING.md](CONTRIBUTING.md).

## Credits

- Made by [gpicart](https://github.com/gpicart), with Claude (Anthropic) as co-author.
- [gen1recomp](https://github.com/bryanthaboi/gen1recomp), by BOIS CLUB GAMES, LLC and its contributors: the engine all of this runs on.
- [pret](https://github.com/pret)'s disassemblies and decompilations, the reference for how the original games work.
- Pokemon belongs to Nintendo, Creatures Inc. and GAME FREAK inc. This is an unofficial fan project, not affiliated with them or with BOIS CLUB GAMES.

## What the license does not cover

The Pokemon games, and the names, text, graphics and music read from them at runtime, belong to their owners and are not part of these mods. This repository holds no ROM and nothing extracted from one; the player supplies their own.

## License

GPLv3 with gen1recomp's Additional Terms; see [LICENSE.md](LICENSE.md).
