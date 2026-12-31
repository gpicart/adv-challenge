# Advance Difficulty

A mod for gen1recomp. Based on the Pokemon Gen 1 Recompilation Project by BOIS CLUB GAMES, LLC (https://github.com/bryanthaboi/gen1recomp).

Trainers who play better, and the Hard and Ultra difficulties. For Ruby, Sapphire, Emerald, FireRed and LeafGreen, with gen1recomp 0.4.20 or later.

It works alone, and it is one of the parts of [Advance Challenge](https://github.com/gpicart/adv-challenge). Its options are on the CHALLENGE page of OPTIONS, after BATTLE OPTIONS, with those of the other parts you have. The values belong to the save; set before a new game, from the title screen, they go with that new game.

| Option | Values | Default |
| --- | --- | --- |
| TRAINER AI | GAME / IMPROVED / SHARP | IMPROVED |
| DIFFICULTY | NORMAL / HARD / ULTRA | NORMAL |
| TRAINER DEX | REGIONAL / NATIONAL | REGIONAL |

## Trainer AI

TRAINER AI turns on more of the game's own AI scripts for every trainer:

- GAME: each trainer as the ROM has it. Three in four ordinary trainers only avoid useless moves.
- IMPROVED: every trainer also goes for the knock-out and weighs what each move does, as the game's leaders and Elite Four do.
- SHARP: IMPROVED, set-up moves on the first turn, and switches: out of a Pokemon that the player's faster Pokemon is about to knock out (or that can barely hurt it) into one that takes the hit well, at most twice against each of the player's Pokemon; after a knock-out, the Pokemon with the best trade of damage comes in. Reflect, Light Screen and stat drops only when the moves say they help (not the types), and no healing item when the heal is wasted. Its weather move first when two or more of its team gain from it and it has the turn to spend. It knows the player's Pokemon's types and the moves it has used, nothing more. HARD and ULTRA always play SHARP.

In double battles, from IMPROVED up, each foe weighs its moves against both of your Pokemon and takes a sure knock-out on either of them. On SHARP either of your two counts as the danger to switch out of, the one who comes in is the best against both, and your opponents never switch both in one turn. There the two also play as a team: the second one leaves a Pokemon that the first is sure to knock out, joins it when the two together can knock one out, does not repeat its status, weather or screen, and neither uses a move like Earthquake when it costs them more than you.

Whoever fights beside you (STEVEN in Emerald's Mossdeep, LANCE in A Tale Across the Sea's Johto) chooses in the same way from IMPROVED up, and goes along with the move you chose. Nobody across the field knows what you or your partner chose.

At every level the game's own AI rules read the battle right: no Fake Out after the first turn, no Rain Dance in rain, Sunny Day when it is not sunny, no Disable, Encore or Taunt on a Pokemon that already has one (the engine read those wrong).

Wild battles, the Battle Frontier and Battle Tents, the Trainer Hill, the Trainer Tower, link battles and the tutorial battles keep the game's AI at every level.

## Difficulty

DIFFICULTY changes the bosses: gym leaders, the Elite Four, the champion, the rival, the evil team's leaders and admins (and Wally and Steven in Hoenn).

- NORMAL: the game's teams.
- HARD: a boss's Pokemon get EVs that grow with your badges (a third of a full spread with none or one, two thirds with two, all of it from three on), IVs raised towards 31 by the same share, and a nature that fits how they fight.
- ULTRA: a full spread, IVs 31 and a fitting nature from the first boss.

A full spread is always legal: 510 EVs, at most 252 in a stat. A Pokemon gets 252 in the attack its hardest move uses (when both sides hit about as hard, the one with more moves), and 252 in Speed when it is fast or in HP when it is not; a slow wall gets HP and its better defence. The nature follows: Jolly or Timid when it is fast, Adamant or Modest when it is not, a defensive one for a wall. Gender stays the game's, and so does the ability but for what Advance Items adds below.

On HARD and ULTRA the bosses also have teams of their own, written for each game:

- HARD: a boss gets about one more Pokemon for each badge you have when you usually fight it, up to six.
- ULTRA: six Pokemon for every boss.
- With A Tale Across the Sea, Johto's leaders, SILVER, TEAM ROCKET's EXECUTIVES and Johto's League have teams of their own too, and so do Jessie and James.
- Better moves, only ones the Pokemon can learn in that game. How strong a taught move may be grows with the badges: 60 power before the fifth, 80 before the eighth, any from there. With A Tale Across the Sea, once you have the eight badges of one region there is no limit in any of them, for bosses and for every other trainer: you bring its TMs, and so do they. Level-up moves, the moves the Pokemon has in the game and the TM a leader gives are always fine.
- Held items: on HARD a third of the team holds one with no badge or one, two thirds with two, everyone from three on; on ULTRA everyone from the first boss. Before the third badge they are berries and the items that raise a type; from it on Leftovers, Choice Band, Scope Lens and the like too. An item that suits two of the team goes to both. No items of luck (Quick Claw, King's Rock, BrightPowder, Focus Band), but for Shedinja's BrightPowder.
- With Advance Items installed, from the third badge they also use its items: Life Orb, Eviolite, Assault Vest, Focus Sash, Expert Belt, Muscle Band, Wise Glasses and Rocky Helmet, one of each a team (two Life Orbs at most). With Advance Items 1.2.0 or later, also: Flame Orb for one with Guts, Air Balloon or a Berry for one that a type hits four times harder, Big Root for one that drains, Wide Lens for one whose attacks miss, and, for those left without Leftovers, the weather rocks when the weather is good for the rest of the team, Light Clay, Power Herb and Weakness Policy. Nobody holds the Toxic Orb: it cost its holder more than it gave.
- With an Advance Items that has the Ability Patch, bosses have abilities of the later games too: Drought, Multiscale, Protean, Speed Boost and others, some with moves and an item that go with them. On ULTRA one Pokemon a boss from three badges and every one that gains by it from six; on HARD one from six badges and every one after your first League. With A Tale Across the Sea the badges of all regions count. Bosses with nobody who gains by one stay as they are.
- Healing items in battle: on HARD one, and two from the fifth badge; on ULTRA one more. By the team's top level: Super Potion up to 19, Hyper Potion up to 39, Max Potion up to 54 and Full Restore from 55. What the game gives a boss never goes down: one with more or stronger potions keeps them, and Full Heals stay. Four items at most, and Wally in Mauville keeps the game's.
- With Advance Movesets installed and its NEW MOVES on, they use the new moves too (Close Combat, Stone Edge, Dark Pulse, Moonblast...): by level, or by its TMs and tutors from the first badge, under the same power limit. A new move takes the place of a weaker one of its type, or brings a type the Pokemon lacked.
- The teams work with [Advance Moves](https://github.com/gpicart/adv-moves), the pack those two belong to, whole or in part, and without it.

The other trainers change too, from your first badge on:

- A Pokemon that is past the level it evolves at evolves. In FireRed and LeafGreen, only into the first 151 until you have the National Dex.
- Where a map's trainers have very few Pokemon, some of them bring one more that fits them: one that trainers like them use in that game, or one of the gym's type. Enough for an average of one and a half each on HARD and two on ULTRA. Maps that already have that stay as they are, and so do rematches.
- Better moves: level-up moves, and from the second badge one TM or HM attack at most, with the same power limit as the bosses. A Pokemon the game gives its own moves keeps them.
- An item each: the one that raises its best attack's type, or a berry; from the fourth badge Leftovers for one that takes hits well. No items of luck.
- EVs: on HARD a third of a full spread up to three badges, two thirds with four or five, all of it from six; on ULTRA all of it.
- IVs: they rise toward 31 by the same thirds.
- A nature that fits its spread, like the bosses' ones.
- With A Tale Across the Sea, once you have the eight badges of one region they have all their EVs, IVs of 31 and that nature in every region, from its first route and with FRESH START on too.
- With an Advance Items that has the Ability Patch, one Pokemon of an ACE TRAINER may have an ability of the later games: on ULTRA from six badges, on HARD after your first League.

### TRAINER DEX

On HARD and ULTRA, which Pokemon the trainers may have. On NORMAL it does nothing.

- REGIONAL: the teams above, close to the game's own.
- NATIONAL: Pokemon of all three regions from the start of the game. Every boss has another team, built around a plan (rain, sun, sandstorm, set-up and sweep, walls that wear you down...), as many as on REGIONAL and at the same levels, and each Pokemon at the stage it can have at its level. One in three of the other trainers' Pokemon changes for one of another region that fits the trainer, never their last one, and always the gym's type in a gym; the ones some trainers bring besides come from there too.

The power limit by badges, the items, the EVs and the exceptions below are the same on both.

The rival's first battle is never changed. Wally in Mauville keeps his one Pokemon, and Maxie and Tabitha in Emerald's Mossdeep double battle their three each.

## With Advance Scaling

[Advance Scaling](https://github.com/gpicart/adv-challenge/blob/main/adv_scaling/README.md) raises the teams first, and the difficulty works on them at those levels. A gym leader's rematch gets EVs, IVs, natures, items and the bag on HARD and ULTRA; in the games other than Emerald, TRAINER DEX on NATIONAL gives them their NATIONAL six. Without it, every team stays at the game's levels.

## With A Tale Across the Sea

With [A Tale Across the Sea](https://github.com/gpicart/adv-across-the-sea), Kanto and Hoenn are one game and each keeps its own teams, classes and Pokedex: Brock has his FireRed teams, Roxanne her Emerald ones. What grows with the badges counts those of every region. With its FRESH START on, EVs and healing items go by the badges of the region you are in, and held items still by all of them, as the clerk who sells them to you.

The second region starts with your team at Lv 60 or so. If LEVEL SCALING raises a boss 20 levels or more over the game's, on HARD and ULTRA their Pokemon come evolved for that level and with moves to match, not with the ones written for the start of a game. From 10 levels over, in any game, their weak attacks give way to better ones they can have by then.

Other mods read the options with `mod.find("adv_difficulty").exports.option(key)` (`trainerAi`, `difficulty`, `trainerDex`).

## Credits

Made by [gpicart](https://github.com/gpicart), with Claude (Anthropic) as co-author.

## License

GPLv3 with gen1recomp's Additional Terms; see LICENSE.md. The Pokemon games, and the names, text, graphics and music read from them at runtime, belong to their owners and are not part of this mod.
