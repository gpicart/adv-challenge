# Advance Challenge

A mod for gen1recomp. Based on the Pokemon Gen 1 Recompilation Project by BOIS CLUB GAMES, LLC (https://github.com/bryanthaboi/gen1recomp).

A harder game for the Gen 3 games (Emerald, Ruby, Sapphire, FireRed, LeafGreen): a trainer AI that plays better, level scaling, and the Hard and Ultra difficulties.

Work in progress: TRAINER AI, LEVEL SCALING, WILD SCALING, SCALE FROM, LEVEL CAP, EXP SHARE, EXP RATE, DIFFICULTY, TRAINER DEX and REMATCH work. The plan is [docs/dev/challenge-plan.md](docs/dev/challenge-plan.md); how to work on it, [CONTRIBUTING.md](CONTRIBUTING.md).

## Options

OPTIONS has a CHALLENGE page, right after BATTLE OPTIONS. Its values belong to the save: each playthrough keeps its own. Set before a new game (from the title screen's OPTIONS), they go with that new game.

| Option | Values | Default |
| --- | --- | --- |
| TRAINER AI | GAME / IMPROVED / SHARP | IMPROVED |
| DIFFICULTY | NORMAL / HARD / ULTRA | NORMAL |
| TRAINER DEX | REGIONAL / NATIONAL | REGIONAL |
| LEVEL SCALING | OFF / BOSSES / ALL | OFF |
| WILD SCALING | OFF / ON | OFF |
| SCALE FROM | PARTY / PARTY+BOX | PARTY |
| LEVEL CAP | OFF / ON | OFF |
| EXP SHARE | GAME / GEN 6 / REDUCED | GAME |
| EXP RATE | 100% / 75% / 50% / 25% | 100% |
| REMATCH | OFF / TRAINERS / ALL | OFF |

TRAINER AI turns on more of the game's own AI scripts for every trainer:

- GAME: each trainer as the ROM has it. Three in four ordinary trainers only avoid useless moves.
- IMPROVED: every trainer also goes for the knock-out and weighs what each move does, as the game's leaders and Elite Four do.
- SHARP: IMPROVED, set-up moves on the first turn, and switches: out of a Pokemon that the player's faster Pokemon is about to knock out (or that can barely hurt it) into one that takes the hit well, at most twice against each of the player's Pokemon; after a knock-out, the Pokemon with the best trade of damage comes in. Reflect, Light Screen and stat drops only when the moves say they help (not the types), and no healing item when the heal is wasted. In single battles, its weather move first when two or more of its team gain from it and it has the turn to spend. It knows the player's Pokemon's types and the moves it has used, nothing more. HARD and ULTRA always play SHARP.

At every level the game's own AI rules read the battle right: no Fake Out after the first turn, no Rain Dance in rain, Sunny Day when it is not sunny, no Disable, Encore or Taunt on a Pokemon that already has one (the engine read those wrong).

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

WILD SCALING raises wild Pokemon when the battle starts, from the same reference:

- An area (a map's grass or cave, its water, its Rock Smash rocks, or each rod's part of its fishing) goes up so that its highest level is the reference - 10. Every Pokemon of the area goes up by the same amount, at most to 100; levels never go down.
- A rare slot evolves as a trainer's Pokemon does; a common one evolves ten levels later, so first stages still turn up in the middle of the game.
- A scripted wild battle (a legendary, Snorlax, Sudowoodo, the Electrode in item balls, Kecleon...) goes up to the reference - 10, never evolved. Roamers, the Battle Pyramid, the Battle Pike, the first battle and the catching tutorials are left alone.

Other mods read them with `mod.find("adv_challenge").exports.option(key)` (`trainerAi`, `difficulty`, `levelScaling`, `wildScaling`, `scaleFrom`, `levelCap`, `expShare`, `expRate`, `rematch`); `exports.levelCap()` answers the cap now (nil for none).

## Level cap

LEVEL CAP stops the party at the level of the next gym leader's ace, read from the game's own team (the page shows it: ON LV 15).

- With no badge, Roxanne's ace (Brock's in FireRed and LeafGreen); with each badge, the next leader's in the game's order. With eight badges, the champion's ace, for the whole League. After the champion, no cap.
- At the cap a battle pays no EXP (it stops at the cap's first point), and a Rare Candy has no effect. EVs are still earned; the Day-Care is not capped.

| Badges | Emerald | Ruby, Sapphire | FireRed, LeafGreen |
| --- | --- | --- | --- |
| 0 | 15 | 15 | 14 |
| 1 | 19 | 18 | 21 |
| 2 | 24 | 23 | 24 |
| 3 | 29 | 28 | 29 |
| 4 | 31 | 31 | 43 |
| 5 | 33 | 33 | 43 |
| 6 | 42 | 42 | 47 |
| 7 | 46 | 43 | 50 |
| 8 (League) | 58 | 58 | 63 |

The levels are the ones in the ROMs; the game reads its own teams either way.

## Experience

EXP SHARE says who a battle pays:

| Value | Those that fought | The rest of the party |
| --- | --- | --- |
| GAME | the game's split | only with the held Exp. Share |
| GEN 6 | the whole amount each, no split | half |
| REDUCED | the whole amount each, no split | a quarter |

- With GEN 6 and REDUCED the held Exp. Share does nothing, one line speaks for all the rest ("The rest of your team gained EXP. Points!"), and everyone paid gets the EVs whole. Fainted Pokemon and Eggs get nothing.
- EXP RATE is the share of that EXP a battle pays, with EXP SHARE on GAME too. It is taken last (after the trainer, traded and Lucky Egg boosts), rounded down, never below 1.
- LEVEL CAP holds for the rest too.

A whole party earns much more than one fighter. With one fighter and a party of six, this many times what the game pays:

| | 100% | 75% | 50% | 25% |
| --- | --- | --- | --- | --- |
| GEN 6 | 3.5 | 2.63 | 1.75 | 0.88 |
| REDUCED | 2.25 | 1.69 | 1.13 | 0.56 |

LEVEL SCALING follows the party up, so a lower EXP RATE or LEVEL CAP keeps the levels from running away. No option turns another on.

## Rematches

REMATCH on TRAINERS lets you fight the trainers you have already beaten again:

- Talk to one: they say their usual line, then "Battle again?". YES starts the battle; there is no limit and nothing to wait for.
- They bring the last of their teams that you have beaten, raised so that its highest level is the reference - 5 (see Level scaling) whatever LEVEL SCALING says. DIFFICULTY works on it as on any battle.
- The money and the EXP are the usual ones. EXP RATE and LEVEL CAP hold them back if you want that.
- When the game's own rematch is ready (the Vs. Seeker, the Match Call, the Trainer's Eyes), that one is fought and no question follows.
- Two trainers who fight together ask only when you have two Pokemon that can fight.

REMATCH on ALL adds the gym leaders, once you have beaten the champion:

- Each fights again in their gym once a day, by your computer's date. Losing does not use the day up. There is no second badge or TM.
- In Emerald they bring the game's own rematch teams, one further each time you win, and those are double battles: they ask only when you have two Pokemon that can fight. The Match Call's own rematches go on beside this.
- The other games have no rematch teams for them, so each brings one written for this mod: six Pokemon at Lv 55 to 58 in Ruby and Sapphire, 58 to 62 in FireRed and LeafGreen. HARD and ULTRA add EVs, IVs, natures, items and the bag; TRAINER DEX on NATIONAL gives them their NATIONAL six there.
- LEVEL SCALING raises them as it does the bosses, when its row says so.
- Giovanni leaves his gym when beaten, so he has no rematch.

Not included: the other bosses (see Difficulty), the Battle Frontier, the Battle Tents, the Trainer Hill and the Trainer Tower.

## Difficulty

DIFFICULTY changes the bosses: gym leaders, the Elite Four, the champion, the rival, the evil team's leaders and admins (and Wally and Steven in Hoenn).

- NORMAL: the game's teams.
- HARD: a boss's Pokemon get EVs that grow with your badges (a third of a full spread with none or one, two thirds with two, all of it from three on), IVs raised towards 31 by the same share, and a nature that fits how they fight.
- ULTRA: a full spread, IVs 31 and a fitting nature from the first boss.

A full spread is always legal: 510 EVs, at most 252 in a stat. A Pokemon gets 252 in the attack it uses (by its moves), and 252 in Speed when it is fast or in HP when it is not; a slow wall gets HP and its better defence. The nature follows: Jolly or Timid when it is fast, Adamant or Modest when it is not, a defensive one for a wall. Gender and ability stay the game's.

On HARD and ULTRA the bosses also have teams of their own, written for each game:

- HARD: a boss gets about one more Pokemon for each badge you have when you usually fight it, up to six.
- ULTRA: six Pokemon for every boss.
- Better moves, only ones the Pokemon can learn in that game. How strong a taught move may be grows with the badges: 60 power before the fifth, 80 before the eighth, any from there. Level-up moves, the moves the Pokemon has in the game and the TM a leader gives are always fine.
- Held items: on HARD a third of the team holds one with no badge or one, two thirds with two, everyone from three on; on ULTRA everyone from the first boss. Before the third badge they are berries and the items that raise a type; from it on Leftovers, Choice Band, Scope Lens and the like too. An item that suits two of the team goes to both. No items of luck (Quick Claw, King's Rock, BrightPowder, Focus Band), but for Shedinja's BrightPowder.
- With adv_moves installed, from the third badge they also use its items: Life Orb, Eviolite, Assault Vest, Focus Sash, Expert Belt, Muscle Band, Wise Glasses and Rocky Helmet, one of each a team (two Life Orbs at most).
- Healing items in battle: on HARD one, and two from the fifth badge; on ULTRA one more. By the team's top level: Super Potion up to 19, Hyper Potion up to 39, Max Potion up to 54 and Full Restore from 55. What the game gives a boss never goes down: one with more or stronger potions keeps them, and Full Heals stay. Four items at most, and Wally in Mauville keeps the game's.
- With adv_moves installed and its NEW MOVES on, they use the new moves too (Close Combat, Stone Edge, Dark Pulse, Moonblast...): by level, or by its TMs and tutors from the first badge, under the same power limit. A new move takes the place of a weaker one of its type, or brings a type the Pokemon lacked.
- The teams work with [adv_moves](https://github.com/gpicart/adv-moves) installed and without it.

The other trainers change too, from your first badge on:

- A Pokemon that is past the level it evolves at evolves. In FireRed and LeafGreen, only into the first 151 until you have the National Dex.
- Where a map's trainers have very few Pokemon, some of them bring one more that fits them: one that trainers like them use in that game, or one of the gym's type. Enough for an average of one and a half each on HARD and two on ULTRA. Maps that already have that stay as they are, and so do rematches.
- Better moves: level-up moves, and from the second badge one TM or HM attack at most, with the same power limit as the bosses. A Pokemon the game gives its own moves keeps them.
- An item each: the one that raises its best attack's type, or a berry; from the fourth badge Leftovers for one that takes hits well. No items of luck.
- EVs: on HARD a third of a full spread up to three badges, two thirds with four or five, all of it from six; on ULTRA all of it. Their IVs and natures stay the game's.

### TRAINER DEX

On HARD and ULTRA, which Pokemon the trainers may have. On NORMAL it does nothing.

- REGIONAL: the teams above, close to the game's own.
- NATIONAL: Pokemon of all three regions from the start of the game. Every boss has another team, built around a plan (rain, sun, sandstorm, set-up and sweep, walls that wear you down...), as many as on REGIONAL and at the same levels, and each Pokemon at the stage it can have at its level. One in three of the other trainers' Pokemon changes for one of another region that fits the trainer, never their last one, and always the gym's type in a gym; the ones some trainers bring besides come from there too.

The power limit by badges, the items, the EVs and the exceptions below are the same on both.

The rival's first battle is never changed. Wally in Mauville keeps his one Pokemon, and Maxie and Tabitha in Emerald's Mossdeep double battle their three each.

## What the license does not cover

The Pokemon games, and the names, text, graphics and music read from them at runtime, belong to their owners and are not part of this mod. This repository holds no ROM and nothing extracted from one; the player supplies their own.

## License

GPLv3 with gen1recomp's Additional Terms; see [LICENSE.md](LICENSE.md).
