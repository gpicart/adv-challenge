# The GRUNTS' teams on HARD and ULTRA: plan

TEAM ROCKET's, TEAM MAGMA's and TEAM AQUA's GRUNTS get written teams on HARD
and ULTRA, many of them with a theme that shows in battle.  Asked for by
gpicart after meeting one with four RATICATE; the themes, the sizes and "HARD
and ULTRA only" were picked in the brainstorm of 2026-12-30.  Leaders, admins
and executives have theirs already and stay as they are.

## What was checked

Every GRUNT with a person on a map, on HARD with six badges in each region
(gen1recomp v0.4.20, A Tale Across the Sea's `johto`):

| GRUNTS | How many | With one Pokemon | With a species twice | Species |
| --- | --- | --- | --- | --- |
| ROCKET, Kanto | 42 | 3 | 22 | 21 |
| ROCKET, Johto | 28 | 5 | 12 | 15 |
| MAGMA, Emerald | 23 | 11 | 4 | 6 |
| AQUA, Emerald | 24 | 9 | 1 | 7 |

- `src/OrdinaryStep.lua` evolves, adds one where a map has little, and gives
  moves, items and EVs, but never changes a species: five RATTATA become five
  RATICATE.
- 43 of the 65 Pokemon of Johto's GRUNTS know Sludge Bomb: it is the best
  attack that most of them can be taught.
- A trainer read from no game (Johto) never gets the one more of
  `src/Extras.lua`.
- About fifteen more GRUNTS have no person whose script starts the battle:
  some come in scenes, some are never fought.  PRs 2 and 3 sort them out.

## The rules

- NORMAL keeps the games' own teams.
- HARD: two Pokemon for the first GRUNTS of a story, three from there on.
  ULTRA: one more, four at most.
- In a double battle each brings three at most, and both as many.
- The last GRUNT before a boss is the hardest one of the place.
- Levels stay: a written Pokemon takes the level of its slot, and those past
  the game's team the level of the last one.  LEVEL SCALING goes first, as for
  bosses, and a written Pokemon evolves for the level it is raised to.
- They are still ordinary trainers: ordinary items, no healing items in the
  bag, from the first badge, and the ordinary training: EVs and IVs by the
  badges of the region, and a nature that fits.
- Moves are written, legal with Advance Moves and without it, and within the
  power that the badges allow (`Sets.CAPS`).  `better` gives an Advance Moves
  move where it can be known.
- Species are of the region's own dex until the National Dex, but for those
  that the game or A Tale Across the Sea already gives its GRUNTS and bosses.
- With TRAINER DEX on NATIONAL the written team stays: a theme with one in
  three changed is no theme.
- What a GRUNT says goes with the team where it can (the one who boasts of
  gas brings KOFFING), and two GRUNTS in a row never share a theme.  Some have
  no theme, so that the others stand out.

## Themes

| Team | Theme | How it plays |
| --- | --- | --- |
| ROCKET | The pack | HOUNDOOM, MIGHTYENA, one RATICATE: Howl, then they bite |
| ROCKET | The bombers | KOFFING, ELECTRODE, GRIMER: wear you down and blow up |
| ROCKET | The hypnotists | HYPNO, GLOOM: sleep and Dream Eater |
| ROCKET | The gambler | MEOWTH with Pay Day, DROWZEE with Metronome |
| ROCKET | The cave | GOLBAT and company: confusion and Swagger |
| ROCKET | The ring | MACHOKE, PRIMEAPE |
| ROCKET | The bones | MAROWAK, SANDSLASH: ground and rock |
| ROCKET | The choir | LOUDRED, WIGGLYTUFF, MURKROW, in the RADIO TOWER |
| MAGMA | Sun | VULPIX, TORKOAL, NUMEL with Sunny Day |
| MAGMA | Earthquake | NUMEL shakes the ground under BALTOY and GOLBAT, who float |
| MAGMA | Smoke | KOFFING, TORKOAL, SLUGMA: burns and smog |
| AQUA | Rain | LOMBRE brings it, LANTURN's Thunder never misses in it |
| AQUA | The teeth | SHARPEDO, MIGHTYENA, CRAWDAUNT |
| AQUA | Poison sea | TENTACRUEL, GOLBAT: Toxic and wait |
| AQUA | Ice | SEALEO, WAILMER with Hail |

## Code

- `src/teams/grunts_johto.lua`, `grunts_frlg.lua`, `grunts_emerald.lua` and
  `grunts_rs.lua`, written with `src/shared/Rows.lua` as the bosses' and
  registered in the same tables: a trainer's number (or key) is one person,
  boss or not.  `teams` is the HARD team, `extras` what ULTRA adds.
- `src/GruntStep.lua`: writes the team of an ordinary trainer who has one.
  `OrdinaryStep.apply` calls it first; then no evolving, no NATIONAL swap and
  no one more, only items and EVs.  Without a written team nothing changes.
- When A Tale Across the Sea lends a GRUNT more Pokemon to make a pair even
  (its `src/EvenTeams.lua`), the written team brings its next row of `extras`.
- Johto's GRUNTS all have the same name, so a name is no key.  A Tale Across
  the Sea says which fight it is: `trainer(id)` of its `src/DrawnRegion.lua`
  gets `key`, the fight's id ("guard1"), and `src/shared/Regions.lua` hands it
  on.  With an older version of that mod they keep today's teams.

## Pull requests

| PR | What |
| --- | --- |
| 1 | This plan |
| 2 | `GruntStep`, the key (with a small PR in A Tale Across the Sea) and Johto's GRUNTS |
| 3 | Kanto's: FireRed, LeafGreen and Kanto inside Emerald |
| 4 | MAGMA's and AQUA's in Emerald |
| 5 | MAGMA's and AQUA's in Ruby and Sapphire; review of the docs |

PRs 3 to 5 only add data, so they go in parallel once 2 is in.  Each one shows
its teams as a table, before and after.

## Tests

- Unit: a GRUNT with rows, without them, on NORMAL, with no badge, raised by
  LEVEL SCALING, lent one more; HARD's and ULTRA's sizes; both of a pair even.
- Driver `grunts_report.lua`, on the five games and in the three regions of A
  Tale Across the Sea: every written team as the battle gets it, legal with
  Advance Moves and without, within the badges' power, no species twice.
- The battle simulator on each place, before and after: harder, but a GRUNT
  is never harder than the boss of the place.

## As it was built

All five are in: Johto's 28, Kanto's 50 (and the two ADMINS of the ROCKET
WAREHOUSE, who are ordinary trainers for the game), Emerald's 51, and Ruby's
and Sapphire's 20 each.  What changed on the way:

- The crowds, four or five Pokemon of a lower level in the game, bring four on
  HARD and on ULTRA.
- The first ones of the story bring two on HARD, and so do the three of
  Emerald's SPACE CENTER who battle one after the other.
- The GRUNT of PETALBURG WOODS keeps the game's team: there is no badge yet.
- The themes are more than the ones above; the comment over each team in
  `src/teams/grunts_*.lua` says its own.  Ruby and Sapphire have no move
  tutors, so theirs have other moves than Emerald's.
- Ordinary trainers got IVs and natures by the badges while this was built, and
  the GRUNTS have them in full, so on ULTRA some are about as hard as the boss
  of their place.
