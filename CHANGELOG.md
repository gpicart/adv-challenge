# Changelog

## Unreleased

- With A Tale Across the Sea, Johto's eight gym leaders have teams of their own on HARD and ULTRA, as those of Hoenn and Kanto: six Pokemon on ULTRA, and on HARD more as the badges grow (Falkner three, Bugsy and Whitney four, the others six). On ULTRA Falkner had two. Bugsy has Butterfree and Beedrill in place of Metapod and Kakuna, and Jasmine Magneton and Skarmory in place of her two Magnemite. With LEVEL SCALING on, Johto's bosses reached late also evolve and have moves for their level.
- On HARD and ULTRA the bosses use the new items of Advance Items, when its version has them: Flame Orb for one with Guts, Air Balloon or a Berry against the type that hits them four times harder, Big Root, Wide Lens, weather rocks, Light Clay, Power Herb and Weakness Policy. They hold different things more often; they are about as hard as before.

## 1.1.0 (2026-12-27)

- Advance Battle has critical captures, with a CRITICAL CATCH option, on by default. The more species you have caught, the likelier one is; it always catches, the ball flies with a golden trail and wiggles in the air, and it shakes only once. CATCH CHANCE counts it.
- On HARD and ULTRA, the rival's Bulbasaur on Route 22 (FireRed and LeafGreen) has Vine Whip in place of Magical Leaf. With TRAINER DEX on NATIONAL his starter has the same moves there as on REGIONAL.
- With A Tale Across the Sea, Johto counts too: its leaders, its League, SILVER and TEAM ROCKET's EXECUTIVES are bosses, SILVER's first battle is never touched, and LEVEL CAP goes by its leaders and by the badges of the three regions.
- Trainers no longer see the item you use before they choose. The game's own trainers choose as the turn opens; gen1recomp asks them after your medicine or X item has worked, so one could put a Pokemon you had just woken back to sleep in the same turn. Fixed at every TRAINER AI level and in double battles.
- On HARD and ULTRA a Pokemon is trained for its hardest move. Those with one strong move and two weak ones of the other kind were trained for the weak ones: Lt. Surge's Electabuzz had its EVs in Attack and a nature that lowered its Shock Wave, and Flannery's Torkoal its Overheat.
- On HARD and ULTRA Lt. Surge has something for Ground types: Raichu has Thunderbolt and Dig, Pikachu Surf, and Electabuzz Ice Punch and Brick Break. Without Advance Moves Pikachu cannot learn Surf, and has Seismic Toss.
- New mod, Advance Battle (`adv_battle`), installed by itself and not a part of the pack. It has its own ADVANCE BATTLE page in OPTIONS, with three options that work apart, all on by default:
  - BATTLE HUD: a new battle screen, with boxes, coloured buttons, each move in its type's colour with its PP, and a card with the stats of a new level.
  - LAST BALL: SELECT throws the last ball you used; held, it lets you choose another.
  - CATCH CHANCE: that ball's chance to catch, now.
- With A Tale Across the Sea, the TODAY of its POKéPAD says how many GYM LEADERS of each region are left to fight that day, once that region's champion is beaten and with REMATCH on ALL.
- EXP SHARE's REDUCED is called GEN 6 REDUCED. It works the same, and saves keep it.
- In FireRed and LeafGreen the arrows of the CHALLENGE page are between the names and the values, and no longer cover a value.
- The row of balls before a trainer's battle shows as many as the trainer brings. On HARD and ULTRA it showed the game's own number: two for Brock, who has six on ULTRA.

## 1.0.0 (2026-12-25)

The first release.

- Advance Challenge is a pack of three mods that also work alone: Advance Difficulty (TRAINER AI, DIFFICULTY, TRAINER DEX), Advance Scaling (LEVEL SCALING, WILD SCALING, SCALE FROM, REMATCH) and Advance Exp (LEVEL CAP, EXP SHARE, EXP RATE). Their options stay on the CHALLENGE page.
- OPTIONS has a CHALLENGE page (TRAINER AI, DIFFICULTY, TRAINER DEX, LEVEL SCALING, WILD SCALING, SCALE FROM, LEVEL CAP, EXP SHARE, EXP RATE, REMATCH), kept per save.
- TRAINER AI works: IMPROVED (the default) gives every trainer the AI scripts the game keeps for its leaders (avoid useless moves, go for the knock-out, weigh what a move does); SHARP adds set-up on the first turn; HARD and ULTRA play SHARP. Wild battles, the Battle Frontier, the Trainer Hill and Tower, link battles and tutorials keep the game's AI.
- SHARP switches like a player: out of a Pokemon the player's faster Pokemon is about to knock out, or one whose attacks barely scratch it, into a bench Pokemon that takes the hit well; and after a knock-out it sends the Pokemon with the best trade (damage dealt against damage taken), not only the best type match.
- The game's AI rules for the first turn of a battle (set-up moves, Baton Pass and a few others) now fire in single battles: the engine counted that turn as the second.
- Trainers no longer use Fake Out after their first turn, Rain Dance in rain, Disable or Encore on a Pokemon that already has one, or Taunt twice: the game's AI has those rules, but the engine read the first turn, the rain, Disable, Encore and Taunt wrong. Every TRAINER AI level, GAME too.
- Trainers use Attract, lay Spikes once, and count paralysis, weather, badges and items when they judge who moves first; they no longer repeat Imprison or Nightmare on top of themselves, and can value their own item for Trick and Recycle. The game's AI has those rules, but the engine read genders, statuses, Spikes, items and Speed wrong. Every TRAINER AI level, GAME too.
- On IMPROVED and SHARP, in single battles, trainers no longer use a move that is sure to do nothing: Yawn on a drowsy Pokemon, Taunt twice, a second Wish or Future Sight, a screen that is already up, Toxic or a stat drop on a Substitute, Disable or Spite before you have moved, and others like them. They also use Protect only when the turn it passes helps them (poison, Leech Seed, Leftovers, a Wish on its way), and not twice in a row.
- On IMPROVED and SHARP, in single battles, trainers take a sure knock-out first: over Future Sight, Dig, Explosion or a status move, with fixed damage (Seismic Toss, Sonicboom) counted, and with the move that strikes first when they are slower. They use Focus Punch only behind a Substitute or on a Pokemon that can't act, and SolarBeam without sun only when nothing else does half its damage.
- SHARP's switches, and its other rules that count damage, now know the weather, Reflect, Light Screen, and the abilities that stop an attack (Levitate, Volt Absorb, Water Absorb, Flash Fire, Soundproof, Wonder Guard).
- SHARP switches out of a Pokemon with nothing to hurt yours with, a Choice Band's lock on a useless attack included, even when the one that comes in takes a hard hit, as long as it lives.
- With adv_moves installed, trainers on IMPROVED and SHARP know its moves better in single battles: Shell Smash and Hone Claws when they have a turn to spend, Roost when they are hurt, no Sucker Punch on a Pokemon that is not attacking, and, at every level, who strikes first under Trick Room.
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
- WILD SCALING (ON) raises wild Pokemon so that each area tops at the player's level - 10, evolving rare ones on the way and common ones ten levels later; scripted wild battles go up to the same level, roamers and the Frontier stay as they are.
- LEVEL CAP (ON) stops battle EXP and Rare Candies at the level of the next gym leader's ace (the champion's with eight badges, none after the champion); the CHALLENGE page shows the cap.
- EXP SHARE pays the whole party: with GEN 6 those that fought get all of a battle's EXP each and the rest half, with REDUCED the rest get a quarter; one line speaks for the rest, and the held Exp. Share does nothing. GAME (the default) is the game's own.
- EXP RATE (100%, 75%, 50%, 25%) pays that share of a battle's EXP.
- REMATCH (TRAINERS) lets you fight trainers you have already beaten: talk to one, hear their line, and answer "Battle again?". As often as you like, for the usual money and EXP, with their last team you beat raised towards your level. OFF by default; the League, the rival and the evil teams' bosses are not included.
- REMATCH on ALL adds the gym leaders: once you have beaten the champion, each fights again in their gym once a day. Emerald's bring the game's rematch teams; in the other games each has a new team of six.
- With A Tale Across the Sea (adv_across_the_sea), where Kanto and Hoenn are one game, every option works in both: Kanto's leaders, rival, Giovanni and League count as bosses with their own HARD, ULTRA and NATIONAL teams, the rival of both regions counts as one too, its trainers go by its own Pokedex and classes, and its trainers and leaders fight again (a leader once you have beaten the champion of their region). LEVEL CAP counts the badges of both regions, so the second one starts from the level the first one ended at. A boss that LEVEL SCALING raises 20 levels or more comes grown and with moves for that level on HARD and ULTRA. Without that mod nothing changes.
