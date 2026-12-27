# The improved AI in double battles: plan

Advance Difficulty's own AI rules only play single battles. This plan takes them to double battles, makes two foes play as a team on SHARP, and gives the same AI to whoever fights beside the player.

Status: approved 2026-12-27. All five pull requests coded. Engine: gen1recomp v0.4.20. The single battle rules are in [challenge-plan.md](challenge-plan.md), section "AI", and [ai-baseline.md](ai-baseline.md).

## Decisions taken in the brainstorm (gpicart)

- The rules of single battles play in doubles at the level they have today. Teamwork is SHARP's, so HARD and ULTRA's too: common pairs on NORMAL do not work together.
- The ally (STEVEN in Emerald, LANCE in A Tale Across the Sea) uses the new AI, at the level of the foes, and goes along with what the player chose that turn.
- The foes never know what the player chose that turn.
- Set combos (Protect beside an Explosion, Follow Me beside a set-up) stay out until this has been played.

| | GAME | IMPROVED | SHARP, HARD, ULTRA |
| --- | --- | --- | --- |
| Sure knock-out first, no useless moves, new moves | no | yes | yes |
| Screens and stat drops, weather, switches, heals | no | no | yes |
| Two foes as a team | no | no | yes |
| The ally | the game's | the same rules, and with the player | the same rules, and with the player |

## What happens today

TRAINER AI already raises the game's AI scripts in doubles. Every rule of ours stops at `st.double`, and reads only `st.player`.

- **Emerald** (and Kanto and Johto in A Tale Across the Sea) scores the four moves against each of the other three, the partner included, and takes the best (`Ai.chooseDoubles`). It never calls `ModBattle.applyLayers`, where our rules hang.
- **FireRed, LeafGreen, Ruby and Sapphire** pick one of the player's two at random, then the move for it.
- The first foe chooses, then the second, both after the player. The ally chooses right after the player's own Pokemon, with the foes' AI flags.
- A move whose target fell before it goes to the other one, so two on the same foe is a worse turn, not a lost one.

Measured in the simulator with the stock team: Emerald on HARD, seeds 1 to 4, 308 battles; FireRed on SHARP, seeds 1 to 4, 132 battles. No badges set.

| | Emerald HARD | FireRed SHARP |
| --- | --- | --- |
| Sure knock-out not taken | 157 of 784 (20%) | 20 of 41, 15 of them aimed at the wrong one |
| Protect | 470 uses, 202 right after another | |
| Both attack one, and either alone knocked it out | 61 of 158 (39%) | 1 of 14 |
| Spread move that knocks out its own partner | 10 of 29 that hit it | 0 |

The worst with Protect are ROXANNE, BRAWLY and WATTSON in their rematches, which are double battles.

## How

**Scores for each target.** A new `src/DoubleChoice.lua` makes the choice in doubles from IMPROVED up. For each of the player's Pokemon it runs the game's scripts through the engine's `AiVm`, hands those scores to our rules, and keeps the best move and target. On Emerald it scores the partner too, as the game does (Skill Swap, a Fire move into Flash Fire). FireRed, LeafGreen, Ruby and Sapphire have no scripts for that and score only the player's two. A locked move, a recharge, a switch or an item stays as the engine decides it. If anything fails, the game's own choice plays, and the error is kept for the simulator to report.

**Rules that take a target.** Finish, Spent, Screens, Weather, NewMovesAi, Heals and Switches get the target and the sides as arguments, in place of `st.player` and `st.enemySide`. That is also what lets the ally use them.

**Teamwork**, for the second foe to choose, who knows what the first chose:

- It leaves a Pokemon that the first one surely knocks out before it moves, if it has something useful for the other.
- It joins the first one's target when the two together knock it out and neither can alone.
- It does not repeat a status, a weather or a screen the first one is already using.
- Either of them drops a move that also hits its partner when it would knock it out, or when it takes more from the partner than from the player's two together.
- Both never send the same Pokemon, and they do not both switch in one turn unless one is forced to.

**Switches and heals.** A Pokemon is in danger from the two of the player, and its attacks count against the better of the two targets. The replacement is the best trade against both. Each trainer of a pair only sends their own.

**The ally** plays the same rules from the player's side, with the player as the first one of the team: the player's choice is known by then. It never sees the foes' choice. It does not switch more than the game lets it, nor use items.

## Pull requests

1. **Simulator and targets.** `tools/ai_report.sh --doubles` plays the double battles and prints the measures above. The rules that score moves, and the one for heals, take a target; those of the switches do in pull request 3. No change in play: single battles must come out identical, row by row, with the same seeds.
2. **Each foe by itself.** `DoubleChoice.lua`, with the sure knock-out, useless moves and new moves from IMPROVED, and screens and weather on SHARP. All five games.
3. **Switches, replacements and heals** in doubles, on SHARP.
4. **Teamwork**, on SHARP.
5. **The ally**, README, CHANGELOG and closing.

Each one after the one before: they touch the same files.

## Tests

- Unit tests for each rule with stand-ins, as in single battles.
- The simulator before and after each pull request, same seeds, three or more, with and without Advance Moves. Goal on Emerald HARD: sure knock-outs not taken from 20% to 8% or less, and no Protect right after one that worked.
- Early pairs: the player's knock-outs for each count of badges, before and after. If pairs before the second badge get clearly harder on HARD, gpicart decides before that pull request is merged.
- Real battles through drivers: TATE and LIZA, MAXIE and TABITHA beside STEVEN, a common pair in Kanto, and ARIANA and her GRUNT beside LANCE with A Tale Across the Sea.
- No AI error caught in any run: the engine hides them and plays the first usable move.

## Results

The simulator now halves a move that reaches both of a side, as the game does: the 20% above was 12% counted that way. Emerald on HARD, seeds 1 to 4, 308 battles, no badges:

| | Before | Pull request 2 |
| --- | --- | --- |
| Sure knock-out not taken | 83 of 672 (12%) | 17 of 656 (3%) |
| Protect, Detect and Endure | 442, 176 right after another | 9, none |
| Battles the AI wins | 85 | 90 |
| The player's knock-outs in battles up to level 20, no badge and one | 0.19 and 0.12 | 0.03 and 0.09 |
| Spread move that knocks out its own partner | 4 | 15, for pull request 4 |

Pull request 3, the same battles: it switches 64 times in place of 14 (the game's own switches included), 197 of 368 replacements are not the game's pick, it keeps 32 heals to take a knock-out, and the AI wins 95. The battles up to level 30 come out as they were.

Pull request 4, the same battles, before and after:

| | Before | After |
| --- | --- | --- |
| Both attack one, and either alone knocked it out | 78 of 186 (42%) | 31 of 189 (16%) |
| Knock-out between the two not taken | 11 of 18 | 4 of 25 |
| A foe knocks out its own partner | 28 | 4 |
| Sure knock-out not taken, but for those left to the first foe | 17 of 658 (3%) | 31 of 605 (5%) |
| Battles the AI wins | 95 | 96 |

A Pokemon is left to the first foe only when that one is also faster than it: without that, the second gave up knock-outs that the first one did not live to take.

Pull request 5: `tests/drivers/doubles.lua` plays whole battles on screen on HARD: a common pair in Emerald, FireRed and Ruby, TATE and LIZA, and MAXIE and TABITHA with STEVEN. A Tale Across the Sea's own driver played ARIANA and her GRUNT with LANCE beside the player. Every choice was one its Pokemon could make, and no rule failed. The simulator has no battle with an ally, so how much stronger the ally is has not been measured.

The simulator also found that gen1recomp stops with an error when a move at several Pokemon goes on after an ability absorbed it (Surf at a Water Absorb with another beside it). `src/SpreadAbsorb.lua` fixes it.

## Out of this plan

- Set combos between two Pokemon.
- The Battle Frontier, link battles and the others that keep the game's AI (`AiFlags.KEEP_KINDS`).
- New teams made for doubles.

After a report by gpicart (2026-12-27): with nobody about to fall, the scripts give nothing for a super effective move, so both targets tied and a die chose: a Bellsprout hit Aron with Mudkip beside it. `hurtsMore` in `src/DoubleChoice.lua` breaks the tie by the share of HP the attack takes. Attacks that would have hurt the other one more, before and after: 319 of 1,275 -> 121 of 1,305 in Emerald on HARD (seeds 1 to 4), 104 of 304 -> 8 of 297 in FireRed. What is left is spread moves, a Pokemon the partner is about to knock out, and a better score.
