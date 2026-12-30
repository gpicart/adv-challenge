# Battle screen: plan

A battle screen of our own for the Gen 3 games on gen1recomp (Ruby, Sapphire, Emerald, FireRed, LeafGreen), SELECT to throw the last ball used, and that ball's catch chance.

**adv_battle** (Advance Battle) is one more mod of this repository, with the layout and version of the others (api 3, `"games": ["gen3"]`, `engine_internals`, gen1recomp v0.4.20). It works alone, inside A Tale Across the Sea, and with the other Advance mods.

Status: approved 2026-12-26. Done: the five pull requests are in, and the next Release carries `adv_battle`. Left: the Complete cartridge of A Tale Across the Sea, once that Release is out.

## Decisions taken in the brainstorm

- A mod of its own for the five games, not a part of A Tale Across the Sea (gpicart).
- It lives in this repository and comes out with its Releases (gpicart).
- The look of the POKéPAD: navy title bars, cream bodies, coloured buttons (gpicart, over dark see-through plates).
- **Not a part of the Advance Challenge pack** (proposed): the pack makes the game harder, and whoever wants that may not want another screen. It is installed by itself, and the Complete cartridge of A Tale Across the Sea brings it.

## Options

An ADVANCE BATTLE page in OPTION, values per save, apart from the CHALLENGE page.

| Row | Values | Default |
| --- | --- | --- |
| BATTLE HUD | OFF / ON | ON |
| LAST BALL | OFF / ON | ON |
| CATCH CHANCE | OFF / ON | ON |
| CRITICAL CATCH | OFF / ON | ON |
| EFFECTIVENESS | OFF / KNOWN / ALWAYS | KNOWN |

Each row works without the others. With BATTLE HUD off, the ball's chip is in the top left corner of the game's own screen, over the foe's box and without touching it (gpicart), and the picker hangs from the chip, over that box while SELECT is held. With LAST BALL off and CATCH CHANCE on, the chip shows the ball and its chance without the SELECT key.

## The HUD

- Boxes: name, gender, level, HP bar, status; caught mark for wild Pokemon, star for a shiny, an arrow when a stat is up or down. The player's also has HP in numbers and the EXP bar.
- The foe's team (added 2026-12-29): a tab with a ball for each Pokemon of a trainer comes out from behind the top of the first foe's box, or the other's once it is alone. In double battles the two boxes are 8 or 9 pixels lower to make room. `FoeTeam.lua` reads the team, `TeamTray.lua` draws it. A ball goes grey when the bar on the screen is empty, not before. Part of BATTLE HUD, with no row of its own; nothing against wild Pokemon.
- Panel: dark, because the engine writes the messages in white. FIGHT, BAG, POKéMON and RUN as coloured buttons.
- Moves: a button in the colour of its type with a thin PP bar, and a card with type, PP and adv_split's category mark when it is installed. Fairy comes from adv_fairy.
- Doubles: four short boxes. START goes on swapping bars and numbers.
- Safari Zone: Hoenn's and Kanto's four actions, and the balls left.
- What the engine animates (HP, EXP, boxes sliding in) is read from it, not timed again.

## The last ball

- Only on the action menu, in single wild battles and the Safari Zone. In the list of moves SELECT goes on swapping two moves. In trainer battles there is no chip and SELECT does nothing.
- A tap throws the ball shown, the same way as from the bag, with the same refusals (party and boxes full).
- SELECT held for a quarter of a second, or with left or right, opens the picker: the balls with the chance of each. Letting go only leaves that one chosen. In the Safari Zone, or with one kind of ball, there is nothing to pick. L and R are not used: they open Help in FireRed and LeafGreen.
- The last ball is kept in the save. A Master Ball becomes the last one when it is thrown; only picked, it is ready for that battle and no more. With none used yet, or none left, it is the first ball in the bag that is not a Master Ball; if there is no other, no chip.
- Off in the catching lessons, link battles and the Battle Pyramid, and against the Pokemon Tower's ghosts, which dodge every ball.

## The chance

- The engine's own formula (`Catching.catchOdds` and its four shakes), so ball, HP, status, level and turn count. A whole number, from 1% to 99%; 100% only when it cannot fail.
- A mod that changes the roll through `catch.rate` is not seen by it. No other Advance mod does; Critical Capture, below, is this mod's own and is counted.

## Where it goes in

- `Healthbox.draw`, `BattleChrome.drawPanel` and `Ui.drawMenuFrames` are replaced. The engine draws its menus inside `Ui.draw`, by `Ui._mode`: with the HUD on that draw runs with no mode, and ours come from the call for the menus' frames, so the bag, the party and the questions still go over them. With BATTLE HUD off each one calls the original.
- `StatGrowth.draw` is replaced for the card of a new level; its two pages and its keys are the engine's.
- The throw is the bag's own command (`Ui._pendingCommand`).

## Pull requests

| # | What |
| --- | --- |
| 1 | Mod skeleton in this repository's tests and release tooling, outside the pack; options page, the chance (pure, with tests), the last ball in the save |
| 2 | SELECT: chip, throw and picker on the game's own screen; Safari Zone |
| 3 | HUD: boxes for single and double battles, on the five games |
| 4 | HUD: panel, buttons, moves, messages, Safari; the chip in its place; adv_split and adv_fairy |
| 5 | Closing: with all the Advance mods and A Tale Across the Sea, README, index entry; a pull request in adv-across-the-sea for the Complete cartridge |

3 can go in parallel with 2. Every pull request with a screen goes with pictures of the five games.

## Checks

- Unit tests: chance against the engine's roll over many throws, which ball is chosen, options.
- Drivers: wild, trainer, double, Safari; tap, hold, full boxes, last ball spent, Master Ball only; each row off.
- Run on the five games alone and with every Advance mod, and on Emerald with A Tale Across the Sea.
- Not looked at: link battles, the catching lessons, the Battle Pyramid. The rules that turn the ball off there have unit tests only.

## Critical Capture (added 2026-12-26)

The later games' critical capture, with an animation of its own. Status: approved 2026-12-26, animation picked by gpicart; done in one pull request.

### The rule

- One more row on the ADVANCE BATTLE page: CRITICAL CATCH, OFF / ON, ON by default. (The whole "CRITICAL CAPTURE" runs into its value on Ruby and Sapphire.) It works with BATTLE HUD, LAST BALL and CATCH CHANCE on or off.
- Before the game's own roll, a critical one: `floor(odds * factor / 6)` out of 256, where `odds` is `Catching.catchOdds` (1 to 255: ball, HP, status, species). If it comes out, the ball catches, always; if not, the game's four shakes are rolled as ever.
- The factor grows with the species caught. The later games' steps, put on the 386 species of these games:

| Species caught | 0 | 5 | 89 | 178 | 268 | 357 |
| --- | --- | --- | --- | --- | --- | --- |
| Factor | none | x1 | x2 | x3 | x4 | x5 |

  These are twice the later games' own factors (x0.5 to x2.5), which this mod had until 1.2.0: critical captures were too rare to notice (changed 2026-12-30). The first step was 18 until then too: it is 5 so that a new player meets one early, when A Tale Across the Sea's professor calls to explain them.

- The count is the whole Pokedex of the save, so inside A Tale Across the Sea every region adds to it.
- It helps: an Ultra Ball at a species of catch rate 45 with a fifth of its HP goes from 31% to between 34% and 48%. A legendary of rate 3 hardly changes.
- A ball that cannot fail can still be a critical capture, for the show. Never with a Master Ball, in the catching lessons, or with a ball that catches on its own from another mod. In the Safari Zone, yes.

### The chance

CATCH CHANCE counts it: `c + (1 - c) * p`, with `c` the critical chance and `p` the four shakes'. Still 1% to 99%, and 100% only when it cannot fail. With the row off, the number is the one of today.

### What it looks like

1. The ball flies with a golden trail.
2. It takes the Pokemon in, shuts, and stays in the air. The battle goes dark behind it.
3. Three quick wiggles, each with more sparkles, then a flash.
4. It falls and bounces as always, and shakes once.
5. The click, with golden stars, and "A critical capture!" before "Gotcha!".

Everything is drawn pixel by pixel on the game's 240x160 screen; no new image files. Sounds are the game's own: the ball's on each wiggle, the shiny's on the flash. Ruby and Sapphire have no click sound or stars in their own capture; the golden stars are there too.

### Where it goes in

- The roll: the engine's hook `catch.rate`, which gives the odds and the session and takes `caught, shakes` back. The hook is only answered when the critical roll comes out; if not, the call goes on to the next mod and the game.
- The animation: the callbacks in `CatchSeq._cb` (`arcFlight`, `shrinkMon`, `initShake`, `doClick`), and `BallOpen.tick` and `BallOpen.draw` for the drawing. Each one calls the original when the throw is not critical.
- The line: `CatchSeq.begin`, whose `pushMsg` gets the extra one.
- Files: `CriticalCapture.lua` (the rule, pure), `CriticalShow.lua` (the ball's steps), `CriticalSparks.lua` (trail, sparkles, flash).

### Checks

- Unit tests: steps and odds; the number of CATCH CHANCE against many rolls, with the row on and off; a Master Ball and the lessons never critical.
- Driver on the five games: a critical throw caught with one shake, its line, pictures of each step; a normal throw unchanged; the row off; the Safari Zone. Then with every Advance mod, and on Emerald with A Tale Across the Sea.

## Effectiveness (added 2026-12-27)

How a move fares against the foe, before it is used. Status: approved 2026-12-27; gpicart picked the marks on the moves, with no tag under the foe, and no question mark for a foe not known. Done in one pull request.

### The rule

- One more row on the ADVANCE BATTLE page: EFFECTIVENESS, OFF / KNOWN / ALWAYS, KNOWN by default. It works with BATTLE HUD on or off.
- KNOWN: only against a species you have caught, or of which one has fainted in front of you in this save. The Pokedex tells the first; the second is a list of the mod's own in the save, so in a save from before it starts empty.
- Against a species not known yet, no mark (gpicart).
- Super effective, not very effective, no effect. Normal damage has a dash (gpicart, 2026-12-28), so that no mark means a foe not known or a status move. x4 and x1/4 have a double arrow.

### What counts

- The types as the battle has them now (Color Change, Conversion, Transform, Foresight) and the table the engine is using, so Fairy and any other mod's types count.
- Weather Ball by the weather. Hidden Power has no mark: the game calls it NORMAL, and a mark would tell its real type. Future Sight, Doom Desire, Beat Up and Bide have none, for their damage has no type.
- Fixed damage (Sonic Boom, Seismic Toss, Super Fang...), Counter, Mirror Coat and the one-hit knock-outs only have the cross or the dash.
- Abilities are not given away: Earthquake at a Levitate goes by the types until the battle names that Pokemon's ability. From then on, in that battle, Levitate, Wonder Guard, Water Absorb, Volt Absorb and Flash Fire count.
- An Air Balloon counts from the start: it is said as its holder comes in.
- Nothing against the Pokemon Tower's ghosts until they are unveiled.

### What it looks like

- A small mark on the corner of each of the four moves: an arrow up on green, down on red, a cross on grey. The shapes tell them apart without the colours.
- Double battles: every move has two marks, in the order the foes stand on the screen (gpicart, 2026-12-28), with an empty square for a foe not known; none when neither is. While the target is chosen the card says that foe's name and the words ("Super effective").
- BATTLE HUD off: the same marks, without a plate, after each name in the game's own window. In double battles only the chosen move's, while the target is chosen: there is no room for two.

### Where it goes in

- `Matchup.lua` (pure): move, foe's types, ability if known, weather: the answer.
- `KnownFoes.lua`: the Pokedex, the save's list (the adapter's `emitFaint`; the event `battle.fainted` has no species number), the abilities named in this battle (the `defAbility` of the adapter's `sayText`).
- `MoveMarks.lua`: which marks each move has. `MarkArt.lua`: their drawing and the target's card. Drawn from `MoveMenu` with the HUD on and after `Ui.drawMenuFrames` with it off.

### Checks

- Unit tests: each multiplier, fixed damage, Hidden Power, Weather Ball, Foresight, a type of another mod, an ability before and after it is named, the three values of the option.
- Driver on the five games: single, double, target, unknown and then known after it faints, BATTLE HUD off, each value; the mark against what the battle then says. Then with every Advance mod, and on Emerald with A Tale Across the Sea.

## Idle animations (added 2026-12-30)

gpicart asked for the Pokemon to repeat the animation of their entrance every few seconds in battle. One more row, IDLE ANIMS, OFF / ON, ON by default.

- Only while the player chooses (the menu with FIGHT and the moves), one Pokemon at a time, each every six real seconds whatever GAME SPEED is, without the cry.
- Not asleep, frozen, behind a Substitute, out of sight, or a ghost not unveiled.
- When the menu closes, whatever is still moving goes back to its place at once: the moves' animations use the same offsets.
- Only Emerald has these animations; in the other games the row is not shown.
- `IdleAnims.lua`, after `Ui.handleInput`, starts the engine's own `MonAnimBattle`.

## The background in a quake (added 2026-12-30)

gpicart found Earthquake's animation ugly. The games' battle background is 512 pixels wide (two screens) and goes round; gen1recomp (0.4.20 to 0.4.25) moves only the 240 it shows at rest, so a bar up to 13 pixels wide flashed at each side while the ground shook. `WideTerrain.lua` wraps `BattleBg.draw`: while the background is out of its place it draws both screens, with the second one that the engine already takes from the ROM for the page of a newly caught Pokemon. There is no option: it is how the games look.
