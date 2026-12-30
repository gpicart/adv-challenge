# Advance Battle

A mod for gen1recomp. Based on the Pokemon Gen 1 Recompilation Project by BOIS CLUB GAMES, LLC (https://github.com/bryanthaboi/gen1recomp).

A new battle screen, SELECT to throw the last ball you used, that ball's chance to catch, the later games' critical captures, and a mark on each move that says how it fares against the foe. For Ruby, Sapphire, Emerald, FireRed and LeafGreen, with gen1recomp 0.4.20 or later.

It works alone. CRITICAL CATCH is the only one of its options that changes a rule of the game: it makes catching a little easier. Its options are on the ADVANCE BATTLE page of OPTIONS and belong to the save. Each one works without the others.

| Option | Values | Default |
| --- | --- | --- |
| BATTLE HUD | OFF / ON | ON |
| LAST BALL | OFF / ON | ON |
| CATCH CHANCE | OFF / ON | ON |
| CRITICAL CATCH | OFF / ON | ON |
| EFFECTIVENESS | OFF / KNOWN / ALWAYS | KNOWN |
| IDLE ANIMS (Emerald) | OFF / ON | ON |

## Battle HUD

- The boxes show name, gender, level, HP and status, a star for a shiny Pokemon, a mark for a wild one you have already caught, and arrows when its stats are up or down.
- Against a trainer, a row of balls over the box shows the whole team during the battle: red can fight, yellow has a status, grey has fainted. With two trainers, each one's are apart.
- FIGHT, BAG, POKéMON and RUN are coloured buttons. So are the Safari Zone's four actions.
- Each move has its type's colour and a bar with the PP left. SELECT still swaps two moves.
- In double battles START still changes your HP bars into numbers.
- When a Pokemon grows a level, a card shows each stat with what it gained, then, with A, what it is now.

Off, the game's own screen comes back, and the ball goes to the top left corner, over the wild Pokemon's box.

## Last ball

In a wild battle or the Safari Zone, on the menu with FIGHT and BAG:

- Tap SELECT to throw the ball shown.
- Hold SELECT and press left or right to choose another ball. Letting go does not throw it.

The last ball is kept in the save. Before you throw one, or when you run out, it is the first ball in your bag. A Master Ball is never the first one chosen for you, but once you throw one it is the last ball, like any other.

It is off in trainer battles, link battles, the Battle Pyramid, the catching lessons, and against the ghosts of the Pokemon Tower.

## Catch chance

The number beside the ball is its chance to catch right now, by the game's own formula: the ball, the Pokemon's HP and status, its level and the turn all count. It says 100% only when the ball cannot fail.

With CRITICAL CATCH on, it counts that too.

## Critical capture

Any ball can make a critical capture, and one always catches. The ball flies with a golden trail, wiggles three times in the air and shakes only once on the ground.

It is likelier the higher the game's own odds are and the more species you have caught: never with fewer than 18, and then more often from 18, 89, 178, 268 and 357. With an Ultra Ball at a Pokemon as hard to catch as a starter and with a fifth of its HP, it happens from 2% to 12% of the time.

A Master Ball and the catching lessons never have one. The Safari Zone does.

## Effectiveness

A small mark on each move, before you use it: a green arrow up if it is super effective, a red arrow down if it is not very effective, a grey cross if it does nothing, a dash if the damage is normal. Two arrows are x4 or x1/4. Status moves have no mark, nor has any move against a foe you do not know yet.

- KNOWN shows them only against a species you have caught, or have seen faint in battle since you installed this version. ALWAYS shows them against every foe.
- They go by types. An ability like Levitate counts only once the battle has told you of it. Hidden Power has no mark.
- In double battles each move has two marks, in the order the foes stand: the left one is for the foe on the left. An empty square is a foe you do not know yet; if you know neither, there are none. While you choose the target the card says it in words.
- With BATTLE HUD off the marks are beside the names in the game's own window. There, in double battles, only while you choose the target.

## Idle animations

While you choose what to do, each Pokemon does the animation of its entrance again every six seconds, one at a time and without its cry. Yours do too, and the four of a double battle. A Pokemon that is asleep, frozen or behind a Substitute stays still.

Only Emerald has these animations, so the option is only there, A Tale Across the Sea included. With the game's BATTLE SCENE off there are none.

## Works with

These are optional:

- [Advance Moves](https://github.com/gpicart/adv-moves): with Advance Split, the move's card shows if it is physical, special or status. Advance Fairy's type has its colour.
- [A Tale Across the Sea](https://github.com/gpicart/adv-across-the-sea) and the other Advance mods.

Other mods read the options with `mod.find("adv_battle").exports.option(key)` (`hud`, `lastBall`, `catchChance`, `critical`, `effectiveness`, `idle`); `exports.catchChance(ball)` answers a ball's chance now, nil out of a battle, and `exports.critical:force()` makes the next ball a critical capture, for tests.

## Credits

Made by [gpicart](https://github.com/gpicart), with Claude (Anthropic) as co-author.

## License

GPLv3 with gen1recomp's Additional Terms; see LICENSE.md. The Pokemon games, and the names, text, graphics and music read from them at runtime, belong to their owners and are not part of this mod.
