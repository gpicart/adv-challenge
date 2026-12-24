# Changelog

## Unreleased

- OPTIONS has a CHALLENGE page (TRAINER AI, DIFFICULTY, LEVEL SCALING, WILD SCALING, SCALE FROM), kept per save.
- TRAINER AI works: IMPROVED (the default) gives every trainer the AI scripts the game keeps for its leaders (avoid useless moves, go for the knock-out, weigh what a move does); SHARP adds set-up on the first turn; HARD and ULTRA play SHARP. Wild battles, the Battle Frontier, the Trainer Hill and Tower, link battles and tutorials keep the game's AI.
- SHARP switches like a player: out of a Pokemon the player's faster Pokemon is about to knock out, or one whose attacks barely scratch it, into a bench Pokemon that takes the hit well; and after a knock-out it sends the Pokemon with the best trade (damage dealt against damage taken), not only the best type match.
- The game's AI rules for the first turn of a battle (set-up moves, Baton Pass and a few others) now fire in single battles: the engine counted that turn as the second.
- Trainers no longer use Fake Out after their first turn, Rain Dance in rain, Disable or Encore on a Pokemon that already has one, or Taunt twice: the game's AI has those rules, but the engine read the first turn, the rain, Disable, Encore and Taunt wrong. Every TRAINER AI level, GAME too.
- SHARP judges Reflect, Light Screen and stat drops by the moves (the player's, and its own for Defense and Sp. Def drops), not by types, and keeps a healing item when the heal is wasted: when it could knock the player out first, or when a move the player has used knocks it out even healed.
- LEVEL SCALING (OFF / BOSSES / ALL) raises trainers' teams to the player's level, evolving them and teaching up to two moves on the way; SCALE FROM picks the party alone or the party and the PC boxes. The first rival battle and the Frontier facilities are never raised.
