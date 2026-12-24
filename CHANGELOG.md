# Changelog

## Unreleased

- OPTIONS has a CHALLENGE page (TRAINER AI, DIFFICULTY, TRAINER DEX, LEVEL SCALING, WILD SCALING, SCALE FROM, LEVEL CAP, EXP SHARE, EXP RATE), kept per save.
- TRAINER AI works: IMPROVED (the default) gives every trainer the AI scripts the game keeps for its leaders (avoid useless moves, go for the knock-out, weigh what a move does); SHARP adds set-up on the first turn; HARD and ULTRA play SHARP. Wild battles, the Battle Frontier, the Trainer Hill and Tower, link battles and tutorials keep the game's AI.
- SHARP switches like a player: out of a Pokemon the player's faster Pokemon is about to knock out, or one whose attacks barely scratch it, into a bench Pokemon that takes the hit well; and after a knock-out it sends the Pokemon with the best trade (damage dealt against damage taken), not only the best type match.
- The game's AI rules for the first turn of a battle (set-up moves, Baton Pass and a few others) now fire in single battles: the engine counted that turn as the second.
- Trainers no longer use Fake Out after their first turn, Rain Dance in rain, Disable or Encore on a Pokemon that already has one, or Taunt twice: the game's AI has those rules, but the engine read the first turn, the rain, Disable, Encore and Taunt wrong. Every TRAINER AI level, GAME too.
- Trainers use Attract, lay Spikes once, and count paralysis, weather, badges and items when they judge who moves first; they no longer repeat Imprison or Nightmare on top of themselves, and can value their own item for Trick and Recycle. The game's AI has those rules, but the engine read genders, statuses, Spikes, items and Speed wrong. Every TRAINER AI level, GAME too.
- SHARP judges Reflect, Light Screen and stat drops by the moves (the player's, and its own for Defense and Sp. Def drops), not by types, and keeps a healing item when the heal is wasted: when it could knock the player out first, or when a move the player has used knocks it out even healed.
- Trainers can use Sunny Day: the engine told the game's AI that it was always sunny, at every TRAINER AI level. SHARP also sets its weather first when two or more of its Pokemon gain from it and it has the turn to spend.
- LEVEL SCALING (OFF / BOSSES / ALL) raises trainers' teams to the player's level, evolving them and teaching up to two moves on the way; SCALE FROM picks the party alone or the party and the PC boxes. The first rival battle and the Frontier facilities are never raised.
- DIFFICULTY works on the bosses: on HARD their Pokemon get EVs and IVs that grow with your badges and a nature that fits; on ULTRA full EVs, IVs 31 and a fitting nature from the first boss. The rival's first battle stays as it is.
- On HARD and ULTRA the leaders, the Elite Four, the champion, the rival, Wally, Steven, Giovanni and the evil teams' leaders and admins have their own teams in the five games: more Pokemon as the badges grow (HARD) or six (ULTRA), with better moves held to what their badges allow.
- On HARD and ULTRA the bosses' Pokemon hold items that suit how they fight: more of them as the badges grow (HARD) or all (ULTRA), the strong ones from the third badge.
- On HARD and ULTRA the bosses carry healing items: one, two from the fifth badge, and one more on ULTRA, from Super Potion to Full Restore by the team's top level.
- On HARD and ULTRA the other trainers are harder too, from the first badge: their Pokemon evolve when they are past the level, have better moves (one by TM at most, from the second badge), hold an item and have EVs; and where the trainers of a map have very few Pokemon, some of them bring one more.
- TRAINER DEX: with NATIONAL, trainers on HARD and ULTRA have Pokemon of all three regions: a second team for every boss of the five games, each with a plan, and one in three of the other trainers' Pokemon changed for one that fits them. REGIONAL (the default) keeps the teams as they were.
- With adv_moves installed and its NEW MOVES on, the bosses use the new moves on HARD and ULTRA, as their level, their badges and its TMs and tutors allow. Many of their REGIONAL teams also have more varied Pokemon, with adv_moves or without.
- With adv_moves installed, the bosses' Pokemon also hold its items (Life Orb, Eviolite, Assault Vest...) from the third badge on HARD and ULTRA.
- Fixed: a battle stopped with an error when a Pokemon held an item, since EXP SHARE went in.
- WILD SCALING (ON) raises wild Pokemon so that each area tops at the player's level - 10, evolving rare ones on the way and common ones ten levels later; scripted wild battles go up to the same level, roamers and the Frontier stay as they are.
- LEVEL CAP (ON) stops battle EXP and Rare Candies at the level of the next gym leader's ace (the champion's with eight badges, none after the champion); the CHALLENGE page shows the cap.
- EXP SHARE pays the whole party: with GEN 6 those that fought get all of a battle's EXP each and the rest half, with REDUCED the rest get a quarter; one line speaks for the rest, and the held Exp. Share does nothing. GAME (the default) is the game's own.
- EXP RATE (100%, 75%, 50%, 25%) pays that share of a battle's EXP.
