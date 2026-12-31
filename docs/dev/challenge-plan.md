# adv_challenge: plan

One mod for the Gen 3 games on gen1recomp (Ruby, Sapphire, Emerald,
FireRed, LeafGreen) with what the Challenge pack does on Crystal: a trainer
AI that plays better, level scaling, and the Hard and Ultra difficulties.
It lives in its own repository, `gpicart/adv-challenge`, as
`adv_challenge/` at its root (same layout as adv-moves: the mod folder, `tools/`, `docs/dev/`) (prefix `adv_`, gpicart's pick; no clash in the mod
index). It is new code, not a port: every mod of `gleaming-crystal-mods`
requires Gen 2 engine modules, so the rules and the data come over and the
code is written again.

Status: proposed. Merging this pull request is gpicart's OK to start coding.

The split into three mods and a pack is in [split-plan.md](split-plan.md).

## What was checked

gen1recomp v0.4.20 (`ed201a9`, 2026-12-21, the newest release). Gen 3 is
"beta" in its README.

| Engine piece | Where | What it means here |
| --- | --- | --- |
| Gen 3 mod API | `docs/mod-api-gen3-compat.md` | Hooks with a real Gen 3 call site: `trainer.party`, `trainer.before_battle`, `battle.damage`, `battle.enemy_switch_or_item`, `encounter.roll`, `encounter.species`, `ui.options.rows`, `save.writing`, `save.loading`. |
| Module access | `src/mods/Loader.lua` `crossGenerationDenial` | With `engine_internals` a mod may require `src.*.game3.*` on a Gen 3 boot. |
| Trainer party | `src/core/game3/battle_bridge.lua` `hooked_trainer_party` | The hook gets named party rows with species, level, IVs, EVs, held item, moves and personality (nature = personality mod 25). Teams, levels, EVs and natures all fit there. |
| Trainer AI | `src/core/game3/battle/ai.lua`, `ai_switch.lua`, `ai_items.lua` | pret's AI scripts, picked per trainer by `aiFlags`. Switching and item use are the cart's own code. |
| AI flags per trainer | `src/core/game3/scripting/trainers.lua` | Each trainer row carries `aiFlags`, `aiClass` and `aiMods`. |
| AI registry | `ai_classes` (doc section "AI classes") | A `layer` rescores moves after the scripts; a `class` runs before the cart's switch and item logic. |
| Badges | `battle_bridge.lua` `count_badges` | `FLAG_BADGE01_GET`..`FLAG_BADGE08_GET` = flags `0x820`..`0x827`, in every Gen 3 game. |
| Mod save | `src/mods/UnifiedWorld.lua` | `save.modData[modId]`. |

AI flags in the ROMs (pret `src/data/trainers.h`):

| Game | Trainers | Only `CHECK_BAD_MOVE` | `BAD_MOVE + TRY_TO_FAINT + CHECK_VIABILITY` | Other |
| --- | --- | --- | --- | --- |
| Emerald | 855 | 640 | 173 | 42 |
| FireRed | 742 | 657 | 85 | 0 |

Three trainers in four only avoid useless moves. They never look for the
KO and never weigh what a move does. That is the cheapest and biggest gain.

## Decisions taken in the brainstorm

- The Gen 3 Challenge pack goes first. The physical/special split is done
  in parallel in its own thread (`adv_moves`).
- No run rules (Nuzlocke, challenges, randomizer) for Gen 3.
- No EV mod: Gen 3 already has modern EVs (510 total, 255 per stat).
- The AI is cut down: the native AI is pret's and is far better than
  Crystal's, so `gleaming_ai` is not ported whole. Hard and Ultra turn on the
  good native scripts for every trainer, and the mod only adds the layers
  Gen 3 lacks.
- Boss teams for all five games: three tables (Emerald, Ruby/Sapphire,
  FireRed/LeafGreen).
- One mod, `adv_challenge`, not three plus a pack (gpicart), in its own
  repository; it claims `"games": ["gen3"]`. Split into three
  and a pack since 2026-12-25 ([split-plan.md](split-plan.md)): a `src/` file
  named below is in the mod that has the feature, or in `shared/`.

## Shared with the split mod

Agreed with the `adv_moves` thread (repository `gpicart/adv-moves`):

- Manifest: `"api": 3`, `"games": ["gen3"]`, permission `engine_internals`.
- Engine pin v0.4.20 (`ed201a9`) in `.upstream/` with `tools/upstream.sh`,
  and `tools/driver.sh` (`VERSION=emerald|ruby|sapphire|firered|leafgreen`).
  adv-moves writes them in its PR 1; this repository copies them as they
  are. Whoever changes one tells the other.
- adv_moves (its SPLIT option) exports `category(moveId)` (`"physical"`, `"special"`,
  `"status"`) and `enabled()`. The AI and the EV spreads read the category
  from there when the split is installed and on, else from the move's type.

## The mod

| Part | Options | Default |
| --- | --- | --- |
| AI | TRAINER AI: GAME / IMPROVED / SHARP | IMPROVED |
| Scaling | LEVEL SCALING: OFF / BOSSES / ALL, WILD SCALING: OFF / ON, SCALE FROM: PARTY / PARTY+BOX | OFF |
| Difficulty | DIFFICULTY: NORMAL / HARD / ULTRA (Hard and Ultra force SHARP), TRAINER DEX: REGIONAL / NATIONAL | NORMAL, REGIONAL |
| Level cap | LEVEL CAP: OFF / ON | OFF |
| Experience | EXP SHARE: GAME / GEN 6 / GEN 6 REDUCED, EXP RATE: 100% / 75% / 50% / 25%, CATCH EXP: OFF / ON | GAME, 100%, ON |
| Rematches | REMATCH: OFF / TRAINERS / ALL | OFF |

Each part works alone; with every row at its first value the game plays as
the ROM. Optional dependency: `adv_moves`.

The rows go in the game's own OPTIONS screen through `ui.options.rows`
(two screens: Ruby/Sapphire/Emerald and FireRed/LeafGreen). A picture of
both is sent before the first row is coded.

## AI

- IMPROVED (default): every trainer gets
  `CHECK_BAD_MOVE | TRY_TO_FAINT | CHECK_VIABILITY`, what the ROM gives
  only to leaders and some trainers. Flags are raised, never lowered.
- SHARP: IMPROVED plus `SETUP_FIRST_TURN` and the layers below. Hard and
  Ultra ask for SHARP, as on Gen 2.
- Layers (only what the native AI lacks, each measured first):
  - Switch out of a lost matchup, and pick the replacement after a faint
    by matchup (native code sends the next healthy member).
  - Healing items: no heal when the player's shown damage would KO anyway
    (Gen 2's SHARP rule).
  - Reflect, Light Screen and stat drops read the foe's moves, not its
    types (the native scripts use type lists; with the split on that is
    wrong more often).
- Measuring: a Gen 3 version of `tools/ai_report.sh` (battles between
  stock teams, TSV out) gives the baseline before any layer, and every
  layer PR shows before/after numbers.

## Scaling

The Gen 2 rules, unchanged:

- Reference = mean of the player's three highest levels. Bosses go to
  reference + 2, everyone else (ALL) to reference - 5, wild Pokemon to
  reference - 10. Levels only rise, never drop.
- Evolve on the way (level evolutions; stone, trade and friendship lines at
  Gen 2's fixed levels) and learn up to two level moves met on the way.
- SCALE FROM: PARTY / PARTY+BOX, where the three highest levels come from (the party alone, or the party and the PC boxes), as on Crystal.
- Nothing is stored; it is computed when the battle starts.
- Where (found in PR 5): API 3's `trainer.party` records cannot take a new
  move, EVs, IVs or a personality for a Gen 3 ROM trainer, so the team is
  changed where the engine builds it, `Trainers.foeFromId`
  (`src/core/game3/scripting/trainers.lua`), wrapped once by the mod:
  scaling first, then the difficulty on the raised team. The Frontier,
  Tents, Trainer Hill and Trainer Tower build their teams elsewhere.
- Bosses per game come from the difficulty tables, else from a short list of trainer classes (leaders, Elite Four,
  champion, rival, team bosses and admins).

## Level cap

Asked by gpicart (2026-12-24), as Crystal's `gleaming_exp` LEVEL CAP:

- The cap is the level of the next leader's ace (the highest level of the
  leader's team) as the ROM has it, not the scaled team: a scaled cap would
  follow the player's own level. After the eighth badge the cap is the
  Elite Four's ace, then the champion's; after the champion there is none.
- At the cap a Pokemon gains no EXP (EVs still come), and "<name> is at the
  level cap!" shows once a battle. A Rare Candy can't be used on it.
- Three tables of aces (Emerald, Ruby/Sapphire, FireRed/LeafGreen), taken
  from pret's trainer data and sent to gpicart as a table before they are
  coded. Badges as the difficulty reads them (flags `0x820`..`0x827`).
- Seams: `exp.gain` for the EXP; the Rare Candy has no hook in Gen 3, so
  its use is wrapped in `src/core/game3/item_use.lua` (engine_internals).

## Experience

Asked by gpicart (2026-12-24), as Crystal's `gleaming_exp`. Two rows after
LEVEL CAP; no EXP scaling by level.

**EXP SHARE**

| Value | Those that fought | The rest of the party |
| --- | --- | --- |
| GAME | the ROM's split | only with the held Exp. Share |
| GEN 6 | the whole amount each, no split | half |
| GEN 6 REDUCED | the whole amount each, no split | a quarter |

With GEN 6 and GEN 6 REDUCED:

- Fainted Pokemon and Eggs are not paid. The held Exp. Share does nothing.
- One line for all the rest ("The rest of your team gained EXP. Points!");
  their level-ups and new moves show as always. No line when none of the
  rest can grow (level 100, or all at the cap).
- Everyone paid gets the foe's EVs whole, as in Gen 6.

**EXP RATE**: the share of the amount a battle pays, taken last (after the
trainer, traded and Lucky Egg boosts and the half or quarter), rounded
down, never below 1. It applies with EXP SHARE on GAME too. The owner wants
it so that the party's levels, which LEVEL SCALING follows, don't run away.

With one fighter and a party of six, all that can grow, the party earns in
all this many times what the game pays:

| | 100% | 75% | 50% | 25% |
| --- | --- | --- | --- | --- |
| GEN 6 | 3.5 | 2.63 | 1.75 | 0.88 |
| GEN 6 REDUCED | 2.25 | 1.69 | 1.13 | 0.56 |

LEVEL CAP applies after both, to the rest too. No row turns another on;
the README says they go well together.

Seams (`src/core/game3/battle/experience.lua`, `Experience.awardFoe`,
which singles and doubles both use):

- `awardFoe` is wrapped: with GEN 6 or GEN 6 REDUCED it runs once for each
  Pokemon, the fighters first, as if that one had fought alone. The held
  Exp. Share reads as no effect meanwhile (with a living holder the engine
  halves the pool).
- `exp.gain` takes the half or quarter, then EXP RATE.
- The rest's line has no hook: `begin` of `battle/exp_seq.lua` is wrapped to
  add it before the first of the rest that gained something.
- Battles that pay nothing (`Kinds.noExp`) stay so. The Day-Care does not
  go through `awardFoe` and is left alone.

New files: `src/ExpShare.lua` and `src/ExpRate.lua`, pure logic with their
unit tests, and one step in `main.lua`. The page then has ten lines with
CANCEL (TRAINER DEX included); the three OPTIONS screens show seven and scroll.

Checks: unit tests; a driver on Emerald, Ruby and FireRed with a wild and a
trainer battle, one and two fighters, a double battle, an Exp. Share holder,
a Lucky Egg, a fainted Pokemon, an Egg, and LEVEL CAP on.

## Weather and the AI

- `ScriptFixes`: `get_weather` answered 0 with no weather, the sun's own
  number, so Sunny Day always scored as already on. Every TRAINER AI level.
- `ScriptFixes`, second round (AI audit, 2026-12-24): `get_gender` answered
  male for all; infatuation, Nightmare, Imprison and Spikes were never seen by
  the status and side commands; the user's own item and the used-up one read as
  none; `if_would_go_first` compared bare Speeds instead of `Engine.speedOf`.
  Every TRAINER AI level. The foe's item stays unknown: the port keeps no item
  history. The ROM's rule for Spikes is one layer.
- `src/Weather.lua` (SHARP): a weather move goes first when
  two or more of the enemy's standing Pokemon gain from it, another weather
  or none is on, the user has half its HP, and no knock-out is on offer to it
  or, from a faster Pokemon, against it.
- `src/Spent.lua` (IMPROVED and SHARP): a move that is sure
  to fail by what the trainer can see scores 0 (the ROM's scripts only check
  some of the reasons). Protect, Detect and Endure score 0 right after one
  that worked; Protect and Detect lose 10 when the turn they pass brings
  nothing. A sixteenth from weather does not count as something. Simulated
  on SHARP: useless moves 685 to 268 in 2,134 battles; the hail team's wins
  46% to 65%, the stall team's 51% to 60%, the other twelve within 5 points.
- `src/SetUps.lua` (IMPROVED and SHARP): SETUP_FIRST_TURN adds 2 to any
  set-up on the first turn, so on HARD, against a Ralts, 11 of the 13
  Pokemon with Focus Energy that moved opened with it. It loses 10 while
  the user has an attack that hurts; so does a one-stage rise of Attack or
  Sp. Atk, or a drop of Defense or Sp. Def, that does not make the target
  fall in fewer turns, itself counted. Simulated on Emerald, HARD, 777
  battles before and after: Focus Energy 11 to 0 first turns, set-ups on the
  first turn 95 to 64 against a Ralts line and 115 to 87 against the stock
  team; wins stay level (528 to 527, 48 to 49).
  Any rise of the user's own stats (Curse, Bulk Up, Dragon Dance, Amnesia,
  Double Team...) also loses 10 while the user has an attack that hurts and
  one of those stats is at +2, it is under half its HP, or a move it has
  seen would knock it out: the scripts add up to 3 points to Curse until
  Defense is at +4 and never take any, so a Slowpoke did nothing else.
  Simulated on Emerald, HARD: a Slowpoke with Curse against an Exeggcute, 40
  battles, Curse 137 to 75 and Tackle 35 to 94; all 777 trainers, rises 102
  to 73, three or more in a row 2 to 0, wins level (56 to 58); the set-up
  team of the tactics 95% before and after, the Baton Pass one 92.5% to 93%.
- `src/Finish.lua` (IMPROVED and SHARP), the last rule to
  score: a sure knock-out this turn goes first; Focus Punch in the open and
  attacks that charge in the open lose 10. `src/Field.lua` gives
  `Switches.damage` the weather, the screens and the abilities that stop an
  attack. Simulated on SHARP: knock-outs passed up 232 to 21 in 2,134
  battles; the 14 tactics together win 87% (83% before).
- `Switches`, STUCK (SHARP, single battles): when no attack the Pokemon may
  use now (`Engine.moveLimitations`: PP, Choice Band, Taunt, Disable) does a
  twentieth of the player's HP, a bench Pokemon that takes a quarter and
  lives through the hit comes in. Simulated: turns stuck that way 254 to 160
  in 3,254 battles (70 of the 160 are one Pokemon held by Ingrain), and 43
  to 12 in 255 boss battles on ULTRA. Wins stay level.
- `src/NewMovesAi.lua` (IMPROVED and SHARP): adv_moves' moves
  all have battle effect 0, so the scripts can't judge them; Shell Smash,
  Hone Claws, Roost and Sucker Punch get a rule. `Switches.speed` and
  `if_would_go_first` turn around under Trick Room (`st.advTrickRoom`).
  Simulated on SHARP, the same 400 battles a team: the Trick Room team wins
  76% to 82%, the set-up team stays at 95%. Holding Close Combat and Draco Meteor back for a weaker attack
  was tried and won no more, so it stayed out.
- NATIONAL's Steven is the sand team, from Tyranitar's Sand Stream.

## Difficulty

Same rules as Crystal's `gleaming_difficulty`, with Gen 3's data:

- HARD: bosses get their table team (bigger as badges grow, up to six),
  natures, abilities from the species' two slots, held items, and EVs by
  badge share (0-1 badges 1/3, 2 badges 2/3, 3 on full).
- Ordinary trainers on HARD and ULTRA, from the first badge (gpicart's
  pick; `src/OrdinaryStep.lua`):
  - One more Pokemon by map, not for everyone, so that the routes do not
    get long: a map's trainers must average 1.5 Pokemon on HARD and 2 on
    ULTRA; where they already do nothing is added, else some get one more,
    the ones with a single Pokemon first. Rematches get none. Emerald's 830
    Pokemon on maps get 42 and 156 more, Ruby's 688 get 12 and 49,
    FireRed's 1023 get 5 and 17. The new one is what a trainer of that
    class uses in that game at that level or before (of the trainer's type
    first), in a gym one of the gym's type, and never from out of the
    game's own dex until the player has the National Dex.
  - A Pokemon past its evolution level evolves (LEVEL SCALING's rules).
  - Moves: the best by level, and from the second badge one TM or HM attack
    at most, under the bosses' power cap (60, 80 from five badges, any from
    eight). Rows with the ROM's own moves keep them. No cap in any region
    once the player has the eight badges of one (gpicart, 2026-12-30), and
    then the moves come before the first badge of a new one too.
  - Items: its best type's or a berry; Leftovers for a bulky one, once a
    team, from the fourth badge. None of luck.
  - EVs: HARD a third up to three badges, two thirds with four or five, all
    from six; ULTRA all. IVs rise from the ROM's toward 31 by the same
    thirds, and the nature fits the spread (`Difficulty.trainMon`, the
    bosses' own). With the eight badges of one region all of it in every
    region, before the first badge of a new one too, as the moves (gpicart,
    2026-12-31). The extra Pokemon, the evolutions and the items still wait
    for that first badge.
- The GRUNTS of TEAM ROCKET, TEAM MAGMA and TEAM AQUA have written teams
  instead, with the items and the training of the rest
  (`src/GruntStep.lua`, [their plan](grunts-plan.md)).
- ULTRA: six Pokemon for every boss, full EVs, IVs 31.
- EVs always legal: 510 total, 252 per stat, never 252 in all six.
  Attack side by the move categories (the split's when it is on).
- Untouched: the first rival battle, the Battle Frontier, Battle Tents,
  Trainer Hill and Trainer Tower (they have their own rules).
- Teams use only moves the species can learn in that game (level, TM, HM,
  tutor, egg), checked by a test like Gen 2's `src/Legal.lua`.
- Bosses use their bag on HARD and ULTRA (the native item code), filled by
  Crystal's rule (gpicart's pick; `src/BossBag.lua`, after the team's step,
  on `foe.items`): HARD one heal and two from five badges, ULTRA one more;
  Super Potion up to level 19 by the team's top, Hyper to 39, Max to 54,
  Full Restore from 55. The ROM's heals are lifted to that and never taken;
  its Full Heals stay; no X items; four at most, the engine's limit. The
  untouched battles and Wally in Mauville keep the ROM's.
- IVs on HARD go up towards 31 by the same badge share (Crystal raised
  the DVs the same way); the nature is the one that fits the spread, as
  on Crystal, from the first boss.
- Seam (found in PRs 5 and 7): the `trainer.party` hook hands API 3 mods
  portable records that cannot write EVs, IVs, a personality or a move a
  ROM trainer lacks. Scaling and difficulty both work on
  `Trainers.foeFromId` (`engine_internals`), which builds the team from
  the ROM: scaling first (levels, evolutions, moves), then the difficulty
  (written team at the raised levels, then EVs, IVs, natures). A written
  ability is the slot in the personality's low bit.

Boss tables (each one sent to gpicart as a table before it is coded):

| Table | Bosses |
| --- | --- |
| Emerald | 8 leaders (Juan 8th), Elite Four, Wallace, May/Brendan (all battles, 3 starters), Wally, Maxie, Archie, admins (Tabitha, Matt, Shelly, Courtney), Steven at Meteor Falls |
| Ruby/Sapphire | 8 leaders (Wallace 8th), Elite Four, Steven, May/Brendan, Wally, Maxie or Archie and their admins |
| FireRed/LeafGreen | 8 leaders, Elite Four (both rounds), rival (all battles, 3 starters), Giovanni (3 battles) |

With A Tale Across the Sea, Johto's 8 leaders, SILVER, the EXECUTIVES and the
League have a table too (`src/teams/johto.lua`, approved by gpicart
2026-12-27). Johto comes from no game: its rows go by the trainer's name, with
the level of their best Pokemon for who is fought more than once
(`Teams.keyOf`), SILVER's starter is a `oneOf`, its bosses far above their levels grow
as Kanto's do (`src/Late.lua`), and on NATIONAL they keep these teams.

A boss of any game that LEVEL SCALING raises 10 levels or more (`Late.STALE`)
keeps its written set, but its weak attacks give way to the best it may have by
then (`Upgrade.team` with `all`); from 20 (`Late.GAP`) the whole set is new.

That mod's own trainers of no region, JESSIE, JAMES, BUTCH and CASSIDY
(`Bosses.OWN_NAMES`), are bosses too, in `src/teams/rocket.lua`. They always
battle two at a time, so each has three Pokemon at most. A row goes by the
name, the Pokemon they have there and the level of the best (`Teams.ownKey`):
they are met in every region, more than once at the same level. When their
team changes in A Tale Across the Sea, its key changes here;
`adv_difficulty/tests/drivers/rocket.lua` says which one is missing.

How the tables are written (approved by gpicart, 2026-12-24):

- HARD's size is the ROM's team plus the badges at that fight, up to six;
  Brock and Ruby/Sapphire's Roxanne get one more, Ruby/Sapphire's Tate and
  Liza stay at four. ULTRA has six.
- A TM, tutor or egg move has at most 60 power before the fifth badge, 80
  before the eighth, any from there (Crystal's cap; the higher of the ROM's
  and adv_moves' power counts). Level-up moves are free. Exceptions: the
  moves the ROM gives that Pokemon and the leader's own gym TM.
- Held items follow a rule, not the tables: as many as the EVs' share, the
  last Pokemon first; berries and type items before the third badge
  (gpicart's pick), the strong ones from it on; an item that suits two of the
  team goes to both, never to a third.
- Advance Items' things (`src/ModernItems.lua`) come in two lists, before and
  after the Leftovers, measured with the AI simulator item by item: 30
  battles each against three random Pokemon. The Leftovers beat Light Clay,
  the weather rocks, Weakness Policy and the Berries; the Air Balloon and the
  Flame Orb beat what was there. Toxic Orb is out: with it Milotic knocked out
  a quarter less. Whole ULTRA battles came out even (Emerald 112 wins of 215
  before, 114 after; FireRed 140 of 210 before, 139 after): the items bring
  variety, not difficulty.
- No extras for Wally in Mauville (his one Ralts) nor for Maxie and Tabitha
  in Mossdeep (a double battle takes three from each).

TRAINER DEX NATIONAL (gpicart's pick: an option of its own, not a change to
the teams there were; teams and lists approved as tables, 2026-12-24):

- Bosses (`src/National.lua`, data in `src/national/Bosses.lua` and
  `Sets.lua`): six species a boss in order, the ace last. The REGIONAL team
  is built first and gives the size and the levels; then each slot takes the
  NATIONAL species at the stage its level allows. Moves come from ladders by
  species, "best/next/next": the first one it can know in the game being
  played, with adv_moves or without, under the same power cap. A boss in
  `Bosses.keepsAce` keeps its REGIONAL ace: the rival on Route 22 (gpicart,
  2026-12-26).
- Ordinary trainers (`src/Foreign.lua`, `src/national/Classes.lua`): one in
  three of a trainer's Pokemon changes for one of the class's list from out
  of the game's dex, its own type first; never the last of two or more, nor
  one with the ROM's own moves; the gym's type in a gym. The one more some
  bring comes from the list too.
- Items: the same rule; a species may name the item that suits it. With
  adv_moves the bosses use its items on REGIONAL too, from the third badge.

New moves (adv_moves; Pokemon and moves approved by gpicart as tables,
2026-12-24):

- Swapped Pokemon: a table's `swap({trainers}, {{ "OLD", mon("NEW", {...}) }})`
  puts another species in the slot of one the ROM's team has
  (`Teams.swap`). A written set has only moves that are legal with adv_moves
  and without it; `boss_report` checks each row. The one exception is written
  in its row as `early`: the Vine Whip of the rival's Bulbasaur on Route 22, a
  level before the ROM's list (gpicart, 2026-12-26).
- The new moves are a rule (`src/Upgrade.lua`), not a table, so REGIONAL and
  NATIONAL share it and a set without adv_moves stays as written. A new move
  goes in as a status move for the species in `Upgrade.STATUS`, for an attack
  of its type worth 1.15 times less, or, up to two a set, for a move that does
  little or the weakest attack when it brings a type the set lacks. If the
  Pokemon may have an older attack of that type and side worth over 1.2 times
  the new one, with no drawback, that one goes in instead (`Upgrade.OLDER`;
  gpicart, 2026-12-30: KAREN's Gengar had Hex and not Shadow Ball).
- `src/NewMoves.lua` has the moves by name and what each is worth: the engine
  gives them all effect 0. `src/Known.lua` answers what a Pokemon may know:
  its level, the TMs (items 751-799) and tutors (from 101) of adv_moves, none
  of those with no badge, and the power cap (Dual Chop counts as 80, Triple
  Axel 120, Acrobatics 110).

Emerald's leader rematches keep their ROM teams on NORMAL and follow the
same rules on HARD and ULTRA.

## Rematches

Asked by gpicart (2026-12-25), as Crystal's `gleaming_rematch`. One row,
last on the CHALLENGE page:

| REMATCH | What it does |
| --- | --- |
| OFF (default) | the games' own rematches only |
| TRAINERS | ordinary trainers already beaten fight again when talked to |
| ALL | and the gym leaders, once a day, after the champion |

OFF by default, unlike Crystal: rematches with no limit are free money and
EXP, so the player asks for them.

Ordinary trainers:

- They say their usual line, then "Battle again?" with YES and NO. No limit;
  the money and the EXP are those of any trainer battle.
- The team is the last of that trainer's the player has beaten (Emerald's
  Calvin has five), raised by LEVEL SCALING's rule for an ordinary trainer
  (its highest to the reference - 5) whatever that row says, then the
  difficulty's step as in any battle.
- The game's own rematches go first and stay as they are: a trainer that the
  Vs. Seeker, the Match Call or the Trainer's Eyes has ready fights that
  battle, with no question after it.
- A pair, or a trainer with a double battle, asks only when the player has two
  Pokemon that can fight.
- Not offered: the bosses (`shared/Bosses.lua`), the battles in `UNTOUCHED`, the
  Frontier, the Tents, the Trainer Hill and the Trainer Tower.

Leaders (ALL):

- Open once the champion is beaten (`FLAG_SYS_GAME_CLEAR`), each in their own
  gym, once a day by the computer's date (FireRed and LeafGreen have no
  clock). The day each was last beaten is kept in the mod's save. Losing does
  not use the day up. No badge or TM again.
- Emerald: the ROM's four rematch teams, one further each time one is beaten,
  then the last again. The Match Call's own rematches go on beside it.
- Ruby, Sapphire, FireRed and LeafGreen have no rematch teams for the leaders:
  one is written for each, six Pokemon around the champion's levels, with no
  power cap, sent to gpicart as tables before they are coded. NORMAL plays
  them as written; HARD and ULTRA add EVs, IVs, natures, items and the bag.
  TRAINER DEX on NATIONAL uses the leader's NATIONAL six.
- LEVEL SCALING raises them as bosses when its row says so.
- The teams are in `adv_scaling/src/teams/leaders.lua`; the rules in
  `adv_scaling/src/LeaderRematch.lua`. Norman's battle is not in his own script but in
  one it jumps to, so a leader's is looked for through the jumps. Emerald's
  rematch teams fight double battles.
- Kanto's eighth leader, Giovanni, leaves his gym when beaten: he has no
  rematch.

Not covered: the Elite Four and the champion (the League can be played again),
the rival, and the teams' leaders and admins.

Seams (tried with a throwaway mod on Emerald, FireRed and Ruby v0.4.20: line,
question, battle and money, on a single trainer):

- The `world.talk` hook marks a talk to a beaten trainer
  (`TrainerSight.getTrainerId`, `isDefeated`); when that script ends
  (`script.ended`) with no battle fought, the mod starts its own script on
  the next frame, from `Game3.update`. Trainers that move or give something
  after their battle keep their whole script.
- The question is an engine script (`message`, `yesnobox`), and the battle a
  `trainerbattle` row of type 3, the one that does not look at the beaten
  flag. `Trainers.foeFromId` builds the team, so scaling and difficulty apply
  without a second path.
- `adv_scaling/src/Rematch.lua` (who, which team, the day; pure, with unit tests) and
  `adv_scaling/src/RematchTalk.lua` (the hook and the script).

## Pull requests

| # | Part | What |
| --- | --- | --- |
| 1 | base | Repository base, harness copied from adv-moves, mod skeleton, OPTIONS rows (picture first), mod save |
| 2 | AI | IMPROVED and SHARP flags, Gen 3 `ai_report` + baseline ([ai-baseline.md](ai-baseline.md)) |
| 3 | AI | Switch and replacement layers |
| 4 | AI | Item rule and screens/drops by moves |
| 5 | Scaling | Trainer levels, evolve and moves on the way, SCALE FROM for trainers |
| 6 | Scaling | WILD SCALING (SCALE FROM read as for trainers); where: a wrap of `BattleBridge.startWild` |
| 7 | Difficulty | Rules (EVs, natures, IVs, items, legality test), boss lists per game, `boss_report` |
| 8 | Difficulty | Emerald boss table (PRs 8, 9 and 10 went in one pull request) |
| 9 | Difficulty | Ruby/Sapphire boss table |
| 10 | Difficulty | FireRed/LeafGreen boss table |
| 10b | Difficulty | Held items for the bosses by rule (`src/BossItems.lua`); table to gpicart |
| 11 | Difficulty | Ordinary trainers (`src/OrdinaryStep.lua`), `ordinary_report` |
| 11a | Difficulty | TRAINER DEX: the NATIONAL teams and lists |
| 11c | AI, Difficulty | Weather: Sunny Day fixed, SHARP's rule, Steven's sand team |
| 11b | Difficulty | The bosses' bags (`src/BossBag.lua`) |
| 11d | Difficulty | The bosses' new moves (`src/Upgrade.lua`) and swapped Pokemon |
| 14 | all | Release, closing |
| 12 | Level cap | LEVEL CAP row, ace tables for the three games, EXP and Rare Candy; the champion's ace for the whole League (the owner's pick); where: wraps of `Experience.apply` (only inside `Experience.awardFoe`) and `ItemUse.useRareCandy` |
| 13 | Experience | EXP SHARE and EXP RATE rows, the award, the rest's line, driver, README |
| 15 | Rematches | REMATCH row, the ordinary trainers, driver on the five games |
| 16 | Rematches | The leaders: the day, Emerald's teams, the written ones for the other four games (tables to gpicart first) |
| 17 | Two regions | With A Tale Across the Sea: `shared/Regions.lua` asks it whose a trainer is; `Bosses.join`, one `Zones` per region, `src/Late.lua` for a boss raised 20 levels or more, LEVEL CAP over 16 badges (`LevelCap.capOver`), REMATCH by region; driver `shared/tests/drivers/regions.lua` |
| 18 | Johto | Read from no game: `Regions:drawn()` asks that mod for who its bosses are (`trainer(id)`) and its leaders' levels (`aces`); LEVEL CAP over 24 badges |
| 19 | Experience | CATCH EXP row: a caught Pokemon pays like a fainted one (`src/CatchExp.lua`), and the party evolves after a catch |

## Order

PR 1 first (after adv-moves's PR 1 has the harness). Then 2, 5 and 7 in
parallel; 3 and 4 after 2; 6 after 5; 8, 9 and 10 in parallel after 7;
12 after 5; 13 after 12; 11 and 11b last. 15 and then 16 before 14, the release.

## Tests

- Unit tests as in Gen 2 (`tests/`), run against `.upstream/` (v0.4.20).
- Drivers on Emerald and FireRed for every PR; Ruby or Sapphire for the
  tables and the OPTIONS row once their ROMs are uploaded. LeafGreen shares
  FireRed's code and tables: one boot driver is enough.
- `boss_report` for Gen 3: every boss team per difficulty and game, TSV.

## Out of this plan

Run rules, the physical/special split (`adv_moves`), new moves and
abilities, UI restyles, and the other packs.

Later, asked by gpicart (2026-12-24): EV and IV trainers for the player's
own Pokemon (Crystal's Hyper Trainer and Mr. Efficient), with a
brainstorm of their own.
