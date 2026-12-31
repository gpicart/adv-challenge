# Later abilities for bosses, trainers and the AI: plan

Advance Items has 62 abilities of the later games, the hidden ability of each
species and the second one that some got later (its
[abilities-plan.md](https://github.com/gpicart/adv-moves/blob/main/docs/dev/abilities-plan.md)).
No trainer has any of them. On HARD and ULTRA the bosses get them, and the AI
learns to use them and to play against the player's.

Status: done. The base, the AI, the bosses of Kanto, Hoenn and Johto, and ACE TRAINERS
are in. `BossAbilities.TABLES` has the tables of bosses that are approved.

## What gpicart picked (2026-12-30)

They come little by little, by the badges:

| | HARD | ULTRA |
| --- | --- | --- |
| Up to 2 badges | none | none |
| 3 to 5 badges | none | the boss's signature Pokemon |
| 6 badges to the League | the signature | every Pokemon that gains by it |
| After the first League | every Pokemon that gains by it | the same |

- NORMAL does not change. The Ability Capsule goes on sale at 6 badges and the
  Ability Patch after the first League, hence the steps.
- With A Tale Across the Sea the badges are those of all regions, as for what
  bosses hold, and a League is any region's: what the player can buy goes by
  the same count.
- The battles the difficulty leaves alone stay so: the rival's first, the
  Battle Frontier and the others.

## What was measured

Bosses of Emerald and FireRed, single battles, with the later ability on some
55 species that seemed to gain by it; same moves, same items, same AI. The
player always uses its strongest attack.

| | Battles a side | Boss wins today | With them |
| --- | --- | --- | --- |
| HARD, player at the boss's level | 340 | 72% | 74% |
| ULTRA, the same | 255 | 87% | 89% |
| HARD, player 25% higher | 255 | 18% | 20% |

- The ability alone does close to nothing: two points are within the noise.
  The set around it and the AI are the work, and the AI goes first.
- FLANNERY with Drought was the clearest exception: 1.8 to 4.2 knock-outs a
  battle on HARD, in only 4 battles a side. The weather that abilities bring
  never ends in Gen 3. Drought and Drizzle are measured one boss at a time.
- Not measured then: double battles, Ruby, Sapphire, LeafGreen and Johto.

## The rules

- **Signature.** One Pokemon a boss, in the boss's table with its ability and,
  when it needs them, its moves and item for it.
- **Every Pokemon that gains by it.** One list by species, for all bosses and
  both values of TRAINER DEX, with a short one of what Johto's have instead. On NATIONAL a boss without its signature uses the
  last Pokemon of its team that is in the list.
- A change that costs more than it gives is left out: Azumarill keeps Huge
  Power. Intimidate for Moxie (Gyarados, Salamence) is compared in the
  simulator first.
- Moody is out: it is luck, not difficulty.
- An ability must be one the species has in Advance Items. `src/Legal.lua`
  checks it, and the sets stay legal with Advance Moves and without it.
- Without Advance Items the boss has its written set and its Gen 3 ability, as
  today.
- A signature whose Pokemon LEVEL SCALING evolves has the ability its new
  species has, if it is in the list; else its ordinary one.
- Ordinary trainers: only ACE TRAINERS (COOLTRAINERS), one Pokemon a team at
  most, on ULTRA from 6 badges and on HARD after the first League.

### Kanto, approved (2026-12-30)

The species each boss is known by is in `src/teams/frlg.lua` (`signature`), and
the abilities, with the moves and items that go with them, in
`src/abilities/Worth.lua`. BROCK, MISTY and LT. SURGE have nobody who gains.

| Boss | Signature | Others that gain |
| --- | --- | --- |
| GIOVANNI, hideout | Meowth, Technician | |
| ERIKA | Tangela, Regenerator | |
| Rival, POKEMON TOWER | Kadabra, Magic Guard | |
| KOGA | Venomoth, Tinted Lens | Muk, Poison Touch; Golbat, Infiltrator |
| GIOVANNI, SILPH CO. | Nidoqueen, Sheer Force | Nidoking, Sheer Force |
| Rival, SILPH CO. and Route 22 | Alakazam, Magic Guard | Charizard, Solar Power |
| SABRINA | Alakazam, Magic Guard | Venomoth, Tinted Lens; Slowbro, Regenerator |
| BLAINE | Ninetales, Drought | Charizard, Solar Power |
| GIOVANNI, gym | Nidoking, Sheer Force | Nidoqueen, Sheer Force |
| LORELEI | Cloyster, Skill Link | Slowbro, Regenerator |
| BRUNO | Hitmonchan, Iron Fist; in the rematch Heracross, Moxie | Hitmonchan |
| AGATHA | Golbat or Crobat, Infiltrator | |
| LANCE | the last Dragonite, Multiscale | the other Dragonite; Charizard, Solar Power |
| Champion | Alakazam, Magic Guard; in the rematch Heracross, Moxie | Alakazam; Charizard, Solar Power |

Measured in FireRed on HARD with all of them, each boss against itself with the
same seeds, 12 battles a side, the player's level set so that the fight is even:

| Boss | Wins before | Wins with them |
| --- | --- | --- |
| GIOVANNI, hideout | 8% | 33% |
| KOGA | 42% | 75% |
| GIOVANNI, SILPH CO. | 8% | 75% |
| BLAINE | 25% | 42% |
| GIOVANNI, gym | 8% | 75% |
| LANCE, first time and rematch | 42% | 71% |
| Champion, rematch | 44% | 86% |

The others won the same. That player only attacks, so what Magic Guard and
Infiltrator stop never came up. Left out, measured: Moxie for Gyarados (the same
as Intimidate, 96 battles a side), Reckless Hitmonlee, Technician Persian and Mr. Mime,
Sheer Force Steelix, Harvest Exeggutor, Dry Skin Jynx, Chlorophyll Venusaur, and
Life Orb for Alakazam's Focus Sash.

### Hoenn, approved (2026-12-30)

In `src/teams/emerald.lua` and `src/teams/rs.lua`. For the three games where
none is named; RS is Ruby and Sapphire.

| Boss | Signature | Others that gain |
| --- | --- | --- |
| TABITHA, Mt. Chimney | Torkoal, Drought | Golbat, Infiltrator (Emerald) |
| MAXIE, Mt. Chimney | Golbat, Infiltrator | |
| ARCHIE, Mt. Chimney (RS) | Sharpedo, Speed Boost | Golbat, Infiltrator |
| FLANNERY | Torkoal, Drought | |
| NORMAN | Kecleon, Protean | |
| SHELLY, Weather Institute; COURTNEY (RS) | Golbat, Infiltrator | |
| Rival, from Route 119 | Combusken, Speed Boost; without it Pelipper, Drizzle (Emerald) or Breloom, Technician (RS), when the team has it | Pelipper or Breloom beside Combusken |
| WINONA | Xatu, Magic Bounce | Pelipper, Drizzle |
| TABITHA, hideout and Space Center | Golbat, Infiltrator | |
| MAXIE, hideout (Emerald), Seafloor Cavern (RS) | Torkoal, Drought | Crobat, Infiltrator |
| MATT | Sharpedo, Speed Boost | Crawdaunt, Adaptability; Golbat, Infiltrator (Emerald) |
| TATE and LIZA | Xatu, Magic Bounce | |
| MAXIE, Space Center | Crobat, Infiltrator | |
| SHELLY, Seafloor Cavern | Crawdaunt, Adaptability | Sharpedo, Speed Boost |
| ARCHIE, Seafloor Cavern | Sharpedo, Speed Boost | Crawdaunt, Adaptability; Crobat, Infiltrator |
| JUAN | Kingdra, Sniper | Crawdaunt, Adaptability |
| SIDNEY | Crawdaunt, Adaptability | Sharpedo, Speed Boost |
| DRAKE | Salamence, Moxie | Dragonite, Multiscale; Kingdra, Sniper |
| STEVEN | Cradily, Storm Drain | |
| BRAWLY, rematches | Hariyama, Sheer Force | Breloom, Technician; Heracross, Moxie; Hitmonchan, Iron Fist |
| FLANNERY, rematches | Torkoal, Drought | Ninetales, Drought |
| WINONA, rematches | Pelipper, Drizzle | Dragonite, Multiscale |
| TATE and LIZA, rematches | Xatu, Magic Bounce | Slowbro or Slowking, Regenerator |
| JUAN, rematches | Kingdra, Sniper | Politoed, Drizzle; Crawdaunt, Adaptability |

Boss wins, each boss against itself with the same seeds, before and with all of
them. The player's level is set for each boss on HARD and 5 higher on ULTRA:

| | Battles a side | Before | With them |
| --- | --- | --- | --- |
| Emerald, HARD, single | 200 | 42% | 60% |
| Emerald, HARD, double | 168 | 54% | 61% |
| Emerald, ULTRA, single | 160 | 8% | 14% |
| Emerald, ULTRA, double | 126 | 21% | 21% |
| Ruby, HARD | 200 | 57% | 54% |
| Ruby, ULTRA | 160 | 4% | 8% |

- With the final code, Emerald HARD single +17 points (168 a side) and Ruby HARD
  the same as before (126).
- Sharpedo's moves are for Emerald only. In Ruby it already has a good physical
  set and won 8 to 13 points less with the new ones (60 a side). SHELLY is known
  by Crawdaunt because Sharpedo is the one that weighs most.
- Sapphire has Ruby's teams and was not measured apart. NATIONAL was not measured.
- The list is one for all regions, so in Kanto LANCE's Kingdra has Sniper in his
  rematch, and on NATIONAL he, BRUNO and the rival gain a few more.
- Left out, measured: Prankster Sableye with Will-O-Wisp, Cursed Body Banette, Ice
  Body Walrein with Hail, Moxie Mightyena, Toxic Boost Zangoose (worse in double
  battles), Super Luck Absol, Sheer Force Tauros, Technician Hitmontop, Speed Boost
  Carvanha.

### Johto, approved (2026-12-31)

With A Tale Across the Sea. In `src/teams/johto.lua`, by the trainer's name, and what is
not as in the common list in `src/abilities/WorthJohto.lua`.

| Boss | Signature | Others that gain |
| --- | --- | --- |
| SILVER, level 26 to 48 | Kadabra, Magic Guard | Golbat, Infiltrator |
| PETREL, level 34 | Raticate, Hustle | Golbat, Infiltrator |
| PRYCE | Cloyster, Skill Link | |
| PROTON, level 40 | Raticate, Hustle | Muk, Poison Touch; Golbat, Infiltrator |
| PETREL, level 39 | Persian, Technician | |
| WILL | Xatu, Magic Bounce | Alakazam, Magic Guard; Slowbro, Regenerator; Espeon, Magic Bounce |
| KOGA | Venomoth, Tinted Lens | Muk, Poison Touch; Crobat, Infiltrator |
| BRUNO | Heracross, Moxie | Hitmonchan, Iron Fist |
| LANCE | the last Dragonite, Multiscale | the other Dragonite; Kingdra, Sniper; Charizard, Solar Power |
| SILVER, level 58 and 62 | Alakazam, Magic Guard | Golbat or Crobat, Infiltrator |
| RED and LEAF | Espeon, Magic Bounce | Charizard, Solar Power |

Boss wins, each boss against itself with the same seeds, before and with all of them,
in single battles (none of these is a double one). The player's level is the same on
both difficulties:

| | Battles a side | Before | With them |
| --- | --- | --- | --- |
| HARD, 15 bosses | 480 | 58% | 67% |
| ULTRA, the same | 480 | 64% | 71% |

- With the final code, 16 bosses, 256 a side: HARD +9 points, ULTRA +8.
- WILL, PROTON, PETREL, LANCE and PRYCE are the ones that win more. SILVER, BRUNO,
  KOGA, RED and LEAF stay within the noise.
- CLAIR has none: Sniper costs her Kingdra the Swift Swim it uses with Rain Dance (54%
  to 29%, 24 battles a side). Neither has PETREL's Nidoking (29% to 0%).
- Heracross keeps its Swords Dance: BRUNO wins 87% with it and 58% with the Choice Band
  of the other regions.
- Left out, measured: Sheer Force Steelix, Technician Scizor and Hitmontop, Reckless
  Hitmonlee, Super Luck and Prankster Murkrow, Tinted Lens Noctowl, Sniper Octillery,
  Analytic Magneton, and Life Orb for SILVER's Kadabra.
- NATIONAL was not measured.

### ACE TRAINERS

`src/AceAbility.lua` gives it and `src/abilities/Aces.lua` has the species: the last
Pokemon of the team that is there, with the moves and item of any ordinary trainer's.
COOL COUPLES are two ACE TRAINERS and have one between them. With all of them out, 31
of Emerald's trainers have one, 21 of Ruby's and 16 of FireRed's.

47 abilities were tried on ACE TRAINERS' teams with eight badges in FireRed and Emerald.
Slowbro, Ninetales, Persian, Raticate, Cloyster, Starmie, Venomoth, Torkoal and Pelipper
knock out more. The rest of the list loses nothing and is there because a player meets
it: Kecleon, Sableye, Swellow, Alakazam. Those that no team has today (Breloom, Xatu,
Heracross and others, for NATIONAL and LEVEL SCALING) come from the bosses' list and were
not measured here.

With the list, on HARD after the League, the same seeds with and without it:

| | Battles a side | Knock-outs a battle | Wins |
| --- | --- | --- | --- |
| Emerald | 324 | 2.02 to 2.08 | 14% to 15% |
| Ruby | 216 | 2.12 to 2.20 | 17% to 19% |
| FireRed | 192 | 3.09 to 3.08 | 13% to 12% |

So it is variety, not difficulty. Left out: Sheer Force Nidoking, Nidoqueen, Kingler and
Tauros, Marowak and Clefable (worse with these moves), Analytic Magneton, Speed Boost
Sharpedo without Protect, and those that do nothing, as Minus Manectric and Sand Rush
Sandslash.

## The AI

On IMPROVED and SHARP, in single and double battles.

**Against the player's.** The AI knows an ability once the battle has shown it,
the rule Advance Items has for the nine that stop a move
(its `AiEyes.lua`). One that says nothing counts as shown after it has acted
once. The damage the AI works out counts the player's Multiscale, Unaware and
others from the first turn today: until shown, it will not.

| Shown | The AI does not |
| --- | --- |
| Unaware | raise its stats against it |
| Magic Guard | use Toxic, Leech Seed or a weather for its damage |
| Quick Feet, Toxic Boost | give it the status that helps it |
| Infiltrator | put up Reflect, Light Screen or a Substitute |
| Justified | hit it with Dark, unless that knocks it out |

In the code (`src/FoeAbilities.lua`) the whole choice, the scripts and the
damage too, is made with the unseen ability as the ordinary one. In a double
battle each target is judged apart. Two more rules came out of looking at
double battles: an Electric move is not aimed past a Lightning Rod that takes
nothing from it, and the moves of its partner do not hurt one with Telepathy.
A Lightning Rod that is hurt by the move is left as it was: not attacking lost
battles (2.95 to 2.80 knock-outs a battle, 231 battles a side).

Measured on HARD, before and after, with a player's team of these abilities:
double battles in Emerald 3.16 to 3.17 knock-outs a battle (231 a side), single
ones 2.29 to 2.31 (150 a side). Against a Rhydon with Lightning Rod, 3.01 to
3.09 (154 a side).

**With its own.**

| Ability | What the AI learns |
| --- | --- |
| Regenerator | to leave between a fifth and half of its HP, if another loses under a third to the hit |
| Speed Boost | Protect on its first turn while it is the slower one and will not be after it |
| Prankster | that its status move fails against a Dark type |
| Solar Power, Dry Skin, Hydration, Harvest, Sand Rush, Sand Force | that they gain from a weather (`src/Weather.lua` knows Chlorophyll and Swift Swim) |

Each rule stays only if the simulator shows it does not lose battles. Two of
the first draft went out: raising stats at full HP with Multiscale (95% to 94%
of the battles won, 100 a side; the scripts do it enough) and a status before
falling with Prankster (2.41 to 2.37 knock-outs). Looser limits for
Regenerator won less.

Measured in Emerald on HARD with a made-up team of each ability (AUDIT_FOES of
`tools/ai_audit.lua`), battles won before and after:

| Team | Battles | Won |
| --- | --- | --- |
| Regenerator, single, against six fast attackers | 180 a side | 11% to 49% |
| Regenerator, single, against the stock team | 100 | 27% to 26% |
| Speed Boost, double, against six fast attackers | 80 | 55% to 76% |
| Speed Boost, single, the same | 80 | 97.5%, the same |
| Three of four with Sunny Day for nothing, single | 80 | 11% to 22% |

In double battles Regenerator hardly ever leaves: few Pokemon stay between a
fifth and half of their HP there. The teams of today do not change: single
battles the same in 300 of 300, double ones in 152 of 154.

The weather rule counted Sunny Day itself, a Fire move, as an attack that gains
from the sun, so any two that knew it set it for nothing. Only attacks count now.

## The code

- A trainer's Pokemon is built by the engine (`battle/init.lua`), which copies
  only the fields it knows, so a mark on the trainer's row is lost. Advance
  Items gets exports: the later abilities of a species, and giving one to a
  row. It carries the mark from the row to the battle's Pokemon.
- `adv_difficulty/src/BossAbilities.lua`: who gets one, by difficulty, badges
  and League, after the team is written and before items, which look at the
  ability (`BossItems`). `src/abilities/Worth.lua`: the list by species.
- `src/FoeAbilities.lua` and `src/OwnAbilities.lua`: the two halves of the
  AI, as wraps of the engine's layer step like `src/Spent.lua`.
- Functions of 40 lines at most, one job each.

## Pull requests

1. The base: the exports in adv-moves; here who gets one, the check of
   `Legal.lua` and the reports. No boss has one yet.
2. The AI against the player's abilities.
3. The AI with its own.
4. Kanto's bosses, with their table approved first.
5. Hoenn's, for Emerald, Ruby and Sapphire.
6. Johto's, with A Tale Across the Sea.
7. ACE TRAINERS, the last measures, README and changelog.

2 and 3 can go at the same time after 1; 4, 5 and 6 at the same time after 3.
The tables of 4 to 6 are made after #107, which changes bosses' final moves.

## Tests

- Unit: each step of the badges table, the League, no Advance Items, an
  ability the species does not have, a Pokemon that evolves, each AI rule
  before and after the ability is shown.
- Drivers: `boss_report` prints the ability of every boss's Pokemon in the five
  games, with Advance Items and without it; one real battle a region. For Johto,
  `boss_abilities_johto`, run from A Tale Across the Sea.
- Simulator: bosses before and after each pull request, 400 battles a side
  where a number decides, double battles too. With nobody using a later
  ability, 2 and 3 change no result.
