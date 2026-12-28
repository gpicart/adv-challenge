# Advance Exp

A mod for gen1recomp. Based on the Pokemon Gen 1 Recompilation Project by BOIS CLUB GAMES, LLC (https://github.com/bryanthaboi/gen1recomp).

Who a battle's experience goes to, how much of it, and a level cap. For Ruby, Sapphire, Emerald, FireRed and LeafGreen, with gen1recomp 0.4.20 or later.

It works alone, and it is one of the parts of [Advance Challenge](https://github.com/gpicart/adv-challenge). Its options are on the CHALLENGE page of OPTIONS, after BATTLE OPTIONS, with those of the other parts you have. The values belong to the save; set before a new game, from the title screen, they go with that new game.

| Option | Values | Default |
| --- | --- | --- |
| LEVEL CAP | OFF / ON | OFF |
| EXP SHARE | GAME / GEN 6 / GEN 6 REDUCED | GAME |
| EXP RATE | 100% / 75% / 50% / 25% | 100% |
| CATCH EXP | OFF / ON | ON |

## Level cap

LEVEL CAP stops the party at the level of the next gym leader's ace, read from the game's own team (the page shows it: ON LV 15).

- With no badge, Roxanne's ace (Brock's in FireRed and LeafGreen); with each badge, the next leader's in the game's order. With eight badges, the champion's ace, for the whole League. After the champion, no cap.
- At the cap a battle pays no EXP (it stops at the cap's first point), and a Rare Candy has no effect. EVs are still earned; the Day-Care is not capped.

| Badges | Emerald | Ruby, Sapphire | FireRed, LeafGreen |
| --- | --- | --- | --- |
| 0 | 15 | 15 | 14 |
| 1 | 19 | 18 | 21 |
| 2 | 24 | 23 | 24 |
| 3 | 29 | 28 | 29 |
| 4 | 31 | 31 | 43 |
| 5 | 33 | 33 | 43 |
| 6 | 42 | 42 | 47 |
| 7 | 46 | 43 | 50 |
| 8 (League) | 58 | 58 | 63 |

With [A Tale Across the Sea](https://github.com/gpicart/adv-across-the-sea), where Kanto and Hoenn are one game, the badges of both count:

- Up to eight badges, and before any champion, the cap is the table's for that many badges, of the region you are in or have badges of, whichever is higher.
- From there it starts at the champion's level and goes up in even steps to 100, one for each badge past the eighth and one for the first champion. Arriving in Kanto after Hoenn's League it is LV 67; with all of Kanto's badges, LV 100.
- After both champions, no cap.

The levels are the ones in the ROMs; the game reads its own teams either way.

## Experience

EXP SHARE says who a battle pays:

| Value | Those that fought | The rest of the party |
| --- | --- | --- |
| GAME | the game's split | only with the held Exp. Share |
| GEN 6 | the whole amount each, no split | half |
| GEN 6 REDUCED | the whole amount each, no split | a quarter |

- With GEN 6 and GEN 6 REDUCED the held Exp. Share does nothing, one line speaks for all the rest ("The rest of your team gained EXP. Points!"), and everyone paid gets the EVs whole. Fainted Pokemon and Eggs get nothing.
- EXP RATE is the share of that EXP a battle pays, with EXP SHARE on GAME too. It is taken last (after the trainer, traded and Lucky Egg boosts), rounded down, never below 1.
- LEVEL CAP holds for the rest too.

With CATCH EXP a Pokemon you catch pays what it pays when it faints, EVs included, as in the games from X and Y on. EXP SHARE, EXP RATE and LEVEL CAP hold for it, and whoever grows enough evolves. The Safari Zone, where your Pokemon do not fight, and the catching lessons pay nothing.

A whole party earns much more than one fighter. With one fighter and a party of six, this many times what the game pays:

| | 100% | 75% | 50% | 25% |
| --- | --- | --- | --- | --- |
| GEN 6 | 3.5 | 2.63 | 1.75 | 0.88 |
| GEN 6 REDUCED | 2.25 | 1.69 | 1.13 | 0.56 |

With Advance Challenge, LEVEL SCALING follows the party up, so a lower EXP RATE or LEVEL CAP keeps the levels from running away. No option turns another on.

Other mods read them with `mod.find("adv_exp").exports.option(key)` (`levelCap`, `expShare`, `expRate`, `catchExp`); `exports.levelCap()` answers the cap now (nil for none).

## Credits

Made by [gpicart](https://github.com/gpicart), with Claude (Anthropic) as co-author.

## License

GPLv3 with gen1recomp's Additional Terms; see LICENSE.md. The Pokemon games, and the names, text, graphics and music read from them at runtime, belong to their owners and are not part of this mod.
