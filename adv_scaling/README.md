# Advance Scaling

A mod for gen1recomp. Based on the Pokemon Gen 1 Recompilation Project by BOIS CLUB GAMES, LLC (https://github.com/bryanthaboi/gen1recomp).

Trainers and wild Pokemon that keep up with your levels, and trainers and gym leaders who fight you again. For Ruby, Sapphire, Emerald, FireRed and LeafGreen, with gen1recomp 0.4.20 or later.

It works alone, and it is one of the parts of [Advance Challenge](https://github.com/gpicart/adv-challenge). Its options are on the CHALLENGE page of OPTIONS, after BATTLE OPTIONS, with those of the other parts you have. The values belong to the save; set before a new game, from the title screen, they go with that new game.

| Option | Values | Default |
| --- | --- | --- |
| LEVEL SCALING | OFF / BOSSES / ALL | OFF |
| WILD SCALING | OFF / ON | OFF |
| SCALE FROM | PARTY / PARTY+BOX | PARTY |
| REMATCH | OFF / TRAINERS / ALL | OFF |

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
- With [Vivid Worlds](https://github.com/poooooby/wilds-of-hoenn), the Pokemon on the map are raised when they appear, so the one you see is the one you fight.
- [Advance DexNav](https://github.com/gpicart/adv-dex/blob/main/adv_dexnav/README.md) shows them evolved and at their raised levels, and can call the one that lives on the map, raised but not evolved.

## Rematches

REMATCH on TRAINERS lets you fight the trainers you have already beaten again:

- Talk to one: they say their usual line, then "Battle again?". YES starts the battle; there is no limit and nothing to wait for.
- They bring the last of their teams that you have beaten, raised so that its highest level is the reference - 5 (see Level scaling) whatever LEVEL SCALING says. With Advance Challenge, DIFFICULTY works on it as on any battle.
- The money and the EXP are the usual ones. EXP RATE and LEVEL CAP ([Advance Exp](https://github.com/gpicart/adv-challenge/blob/main/adv_exp/README.md)) hold them back if you want that.
- When the game's own rematch is ready (the Vs. Seeker, the Match Call, the Trainer's Eyes), that one is fought and no question follows.
- Two trainers who fight together ask only when you have two Pokemon that can fight.

REMATCH on ALL adds the gym leaders, once you have beaten the champion:

- Each fights again in their gym once a day, by your computer's date. With Advance Day, sleeping to the next day counts as a day too. Losing does not use the day up. There is no second badge or TM.
- In Emerald they bring the game's own rematch teams, one further each time you win, and those are double battles: they ask only when you have two Pokemon that can fight. The Match Call's own rematches go on beside this.
- The other games have no rematch teams for them, so each brings one written for this mod: six Pokemon at Lv 55 to 58 in Ruby and Sapphire, 58 to 62 in FireRed and LeafGreen.
- LEVEL SCALING raises them as it does the bosses, when its row says so.
- Giovanni leaves his gym when beaten, so he has no rematch.

Not included: the other bosses, the Battle Frontier, the Battle Tents, the Trainer Hill and the Trainer Tower.

With [A Tale Across the Sea](https://github.com/gpicart/adv-across-the-sea), where Kanto and Hoenn are one game, all of this works in both. Each region's leaders fight again once you have beaten that region's champion: Hoenn's with Emerald's teams, Kanto's with the ones written for FireRed and LeafGreen. Its POKéPAD's TODAY says how many of each region's leaders are left to fight that day.

Other mods read them with `mod.find("adv_scaling").exports.option(key)` (`levelScaling`, `wildScaling`, `scaleFrom`, `rematch`).

## Credits

Made by [gpicart](https://github.com/gpicart), with Claude (Anthropic) as co-author.

## License

GPLv3 with gen1recomp's Additional Terms; see LICENSE.md. The Pokemon games, and the names, text, graphics and music read from them at runtime, belong to their owners and are not part of this mod.
