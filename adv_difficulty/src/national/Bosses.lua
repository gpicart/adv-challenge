-- The bosses' NATIONAL teams (src/National.lua): Pokemon of every region.
-- A team is its six in order of priority with the ace last, by their last
-- stage; the boss brings as many as on REGIONAL.  gpicart approved them as
-- tables (2026-12-24).
local Bosses = { teams = {}, of = {}, leaderTm = {} }

local function team(name, first, ace)
  local six = {}
  for species in first:gmatch("%S+") do six[#six + 1] = species end
  six[#six + 1] = ace
  Bosses.teams[name] = six
end

-- Rock Tomb lowers the player's Speed, and from there she moves first.
team("ROXANNE", "GOLEM STEELIX KABUTOPS TYRANITAR OMASTAR", "NOSEPASS")
-- her rematches: Aerodactyl hits first, the heavy ones close.
team("ROXANNE_REMATCH", "AERODACTYL STEELIX KABUTOPS OMASTAR TYRANITAR", "AGGRON")
-- Bulk Up; Machamp and Heracross welcome a status.
team("BRAWLY", "MACHAMP MEDICHAM PRIMEAPE HERACROSS HITMONTOP", "HARIYAMA")
-- paralysis everywhere, Electrode explodes, Magneton traps Steel.
team("WATTSON", "ELECTRODE AMPHAROS MAGNETON LANTURN ELECTABUZZ", "MANECTRIC")
-- sun from Ninetales or Torkoal, and everyone burns harder.
team("FLANNERY", "HOUNDOOM TYPHLOSION CAMERUPT NINETALES RAPIDASH", "TORKOAL")
-- Dunsparce paralyses and flinches, Miltank holds, Slaking finishes.
team("NORMAN", "DUNSPARCE TAUROS VIGOROTH MILTANK KANGASKHAN", "SLAKING")
-- Jumpluff's sleep and Leech Seed, Swellow hits, Altaria closes.
team("WINONA", "SWELLOW JUMPLUFF GYARADOS SKARMORY XATU", "ALTARIA")
-- double: Earthquake beside partners that float or fly.
team("TATE_AND_LIZA", "CLAYDOL XATU LUNATONE GENGAR CHIMECHO", "SOLROCK")
-- Ruby and Sapphire's Claydol has no Earthquake: nobody there needs to float.
team("TATE_AND_LIZA_RS", "CLAYDOL XATU LUNATONE STARMIE GARDEVOIR", "SOLROCK")
-- wears down: sleep, Yawn and recovery.
team("JUAN", "POLITOED VAPOREON LANTURN STARMIE QUAGSIRE", "KINGDRA")
-- Wallace as the eighth leader: wears down, as Juan.
team("WALLACE_GYM", "POLITOED VAPOREON LANTURN STARMIE QUAGSIRE", "MILOTIC")
-- the champion: Water with an answer to its weaknesses.
team("WALLACE", "STARMIE LANTURN LUDICOLO GYARADOS TENTACRUEL", "MILOTIC")
-- Tyranitar's sandstorm hurts none of them; Spikes, Toxic, and Choice Bands.
team("STEVEN", "TYRANITAR SKARMORY FORRETRESS CLAYDOL AGGRON", "METAGROSS")
-- Umbreon's Toxic, then Absol's Swords Dance.
team("SIDNEY", "HOUNDOOM SHIFTRY UMBREON CRAWDAUNT SNEASEL", "ABSOL")
-- sleep, burn and confusion; Misdreavus keeps the player in.
team("PHOEBE", "GENGAR SABLEYE MISDREAVUS BANETTE SHEDINJA", "DUSCLOPS")
-- Glalie's hail, Jynx's sleep, Lapras and Walrein hold.
team("GLACIA", "GLALIE JYNX CLOYSTER LAPRAS PILOSWINE", "WALREIN")
-- Dragon Dance behind Altaria.
team("DRAKE", "ALTARIA KINGDRA FLYGON DRAGONITE AERODACTYL", "SALAMENCE")
-- Breloom's powders open the way for Gardevoir.
team("WALLY", "ALTARIA BRELOOM STARMIE MAGNETON AZUMARILL", "GARDEVOIR")
-- burns for the physical ones, Marowak's Thick Club.
team("TABITHA", "HOUNDOOM MIGHTYENA MAROWAK WEEZING CROBAT", "CAMERUPT")
-- Ninetales' sun for Houndoom.
team("COURTNEY", "NINETALES HOUNDOOM MAROWAK CROBAT WEEZING", "CAMERUPT")
-- Ninetales' sun for Houndoom and Camerupt.
team("MAXIE", "CROBAT HOUNDOOM NINETALES MAROWAK WEEZING", "CAMERUPT")
-- Crobat in front, Qwilfish's status, Sharpedo finishes.
team("MATT", "CROBAT CRAWDAUNT QWILFISH MIGHTYENA TENTACRUEL", "SHARPEDO")
-- confusion and poison, then Sneasel and Kingler.
team("SHELLY", "MURKROW SNEASEL QWILFISH TENTACRUEL KINGLER", "SHARPEDO")
-- rain: Kingdra and Ludicolo at twice their Speed.
team("ARCHIE", "CROBAT KINGDRA LUDICOLO CRAWDAUNT GYARADOS", "SHARPEDO")
-- the rival's starter with two that cover it.
team("RIVAL_SCEPTILE", "ARCANINE AZUMARILL SWELLOW AMPHAROS URSARING", "SCEPTILE")
-- the rival's starter with two that cover it.
team("RIVAL_BLAZIKEN", "AZUMARILL VILEPLUME SWELLOW AMPHAROS URSARING", "BLAZIKEN")
-- the rival's starter with two that cover it.
team("RIVAL_SWAMPERT", "ARCANINE VILEPLUME SWELLOW AMPHAROS URSARING", "SWAMPERT")
-- Rock Tomb, and Tyranitar from a Larvitar.
team("BROCK", "GOLEM TYRANITAR KABUTOPS OMASTAR NOSEPASS", "STEELIX")
-- Azumarill's Huge Power; Lanturn takes the Electric moves.
team("MISTY", "AZUMARILL LANTURN POLITOED LUDICOLO KINGDRA", "STARMIE")
-- paralysis everywhere, Electrode explodes.
team("LT_SURGE", "ELECTRODE AMPHAROS MANECTRIC MAGNETON ELECTABUZZ", "RAICHU")
-- sleep, Leech Seed, and sun for the fast ones.
team("ERIKA", "VICTREEBEL TANGELA JUMPLUFF BRELOOM LUDICOLO", "VILEPLUME")
-- poison and burns while Muk and Weezing hold.
team("KOGA", "VENOMOTH MUK CROBAT TENTACRUEL QWILFISH", "WEEZING")
-- Calm Mind, and faster than the player.
team("SABRINA", "MR_MIME ESPEON STARMIE GARDEVOIR JYNX", "ALAKAZAM")
-- Ninetales' sun.
team("BLAINE", "NINETALES RAPIDASH HOUNDOOM TYPHLOSION MAGMAR", "ARCANINE")
-- Team Rocket: Giovanni at the Rocket Hideout.
team("GIOVANNI_ROCKET", "NIDOKING RHYDON PERSIAN HOUNDOOM CROBAT", "KANGASKHAN")
-- And at Silph Co.
team("GIOVANNI_SILPH", "NIDOKING KANGASKHAN PERSIAN HOUNDOOM CROBAT", "NIDOQUEEN")
-- Dugtrio traps, Marowak's Thick Club.
team("GIOVANNI", "DUGTRIO NIDOQUEEN NIDOKING MAROWAK FLYGON", "RHYDON")
-- Jynx's sleep, Cloyster's Explosion, Lapras and Walrein hold.
team("LORELEI", "CLOYSTER SLOWBRO WALREIN JYNX SNEASEL", "LAPRAS")
-- Steelix takes Flying and Psychic, the others Bulk Up.
team("BRUNO", "STEELIX HITMONLEE HERACROSS MEDICHAM HARIYAMA", "MACHAMP")
-- sleep, burn and confusion; Misdreavus keeps the player in.
team("AGATHA", "CROBAT MISDREAVUS DUSCLOPS BANETTE SABLEYE", "GENGAR")
-- Dragon Dance, and Aerodactyl's Choice Band.
team("LANCE", "GYARADOS KINGDRA SALAMENCE AERODACTYL FLYGON", "DRAGONITE")
-- the starter with two that cover it, and Tyranitar from a Larvitar.
team("BLUE_BLASTOISE", "PIDGEOT ARCANINE VICTREEBEL ALAKAZAM TYRANITAR", "BLASTOISE")
-- the starter with two that cover it, and Tyranitar from a Larvitar.
team("BLUE_VENUSAUR", "PIDGEOT HOUNDOOM LANTURN ALAKAZAM TYRANITAR", "VENUSAUR")
-- the starter with two that cover it, and Tyranitar from a Larvitar.
team("BLUE_CHARIZARD", "PIDGEOT LANTURN BRELOOM ALAKAZAM TYRANITAR", "CHARIZARD")

-- Which team each trainer has: { [table] = { [trainer id] = name } }, by
-- the tables of src/Teams.lua.
local function are(tableName, name, ids)
  Bosses.of[tableName] = Bosses.of[tableName] or {}
  for _, id in ipairs(ids) do Bosses.of[tableName][id] = name end
end

are("emerald", "ROXANNE", { 265 })
are("emerald", "RIVAL_BLAZIKEN", { 524, 525, 533, 534, 592, 662, 665, 768 })
are("emerald", "RIVAL_SCEPTILE", { 521, 522, 530, 531, 593, 600, 661, 664 })
are("emerald", "RIVAL_SWAMPERT", { 527, 528, 536, 537, 599, 663, 666, 769 })
are("emerald", "BRAWLY", { 266, 774, 775, 776, 777 })
are("emerald", "WATTSON", { 267, 778, 779, 780, 781 })
are("emerald", "TABITHA", { 514, 597, 732 })
are("emerald", "MAXIE", { 601, 602, 734 })
are("emerald", "FLANNERY", { 268, 782, 783, 784, 785 })
are("emerald", "NORMAN", { 269, 786, 787, 788, 789 })
are("emerald", "SHELLY", { 32, 33 })
are("emerald", "WINONA", { 270, 790, 791, 792, 793 })
are("emerald", "MATT", { 30 })
are("emerald", "TATE_AND_LIZA", { 271, 794, 795, 796, 797 })
are("emerald", "ARCHIE", { 34 })
are("emerald", "JUAN", { 272, 798, 799, 800, 801 })
are("emerald", "WALLY", { 519, 657, 658, 659, 660 })
are("emerald", "SIDNEY", { 261 })
are("emerald", "PHOEBE", { 262 })
are("emerald", "GLACIA", { 263 })
are("emerald", "DRAKE", { 264 })
are("emerald", "WALLACE", { 335 })
are("emerald", "ROXANNE_REMATCH", { 770, 771, 772, 773 })
are("emerald", "STEVEN", { 804 })

are("rs", "ROXANNE", { 265 })
are("rs", "BRAWLY", { 266 })
are("rs", "RIVAL_SCEPTILE", { 521, 522, 530, 531, 661, 664 })
are("rs", "RIVAL_BLAZIKEN", { 524, 525, 533, 534, 662, 665 })
are("rs", "RIVAL_SWAMPERT", { 527, 528, 536, 537, 663, 666 })
are("rs", "WATTSON", { 267 })
are("rs", "TABITHA", { 596, 597 })
are("rs", "MATT", { 30, 31 })
are("rs", "MAXIE", { 601, 602 })
are("rs", "ARCHIE", { 34, 35 })
are("rs", "FLANNERY", { 268 })
are("rs", "NORMAN", { 269 })
are("rs", "COURTNEY", { 599, 600 })
are("rs", "SHELLY", { 32, 33 })
are("rs", "WINONA", { 270 })
are("rs", "TATE_AND_LIZA_RS", { 271 })
are("rs", "WALLACE_GYM", { 272 })
are("rs", "WALLY", { 519, 657, 658, 659, 660 })
are("rs", "SIDNEY", { 261 })
are("rs", "PHOEBE", { 262 })
are("rs", "GLACIA", { 263 })
are("rs", "DRAKE", { 264 })
are("rs", "STEVEN", { 335 })

are("frlg", "BLUE_BLASTOISE", { 329, 332, 426, 429, 432, 435, 438, 739 })
are("frlg", "BLUE_VENUSAUR", { 330, 333, 427, 430, 433, 436, 439, 740 })
are("frlg", "BLUE_CHARIZARD", { 331, 334, 428, 431, 434, 437, 440, 741 })
are("frlg", "BROCK", { 414 })
are("frlg", "MISTY", { 415 })
are("frlg", "LT_SURGE", { 416 })
are("frlg", "GIOVANNI_ROCKET", { 348 })
are("frlg", "GIOVANNI_SILPH", { 349 })
are("frlg", "ERIKA", { 417 })
are("frlg", "KOGA", { 418 })
are("frlg", "SABRINA", { 420 })
are("frlg", "BLAINE", { 419 })
are("frlg", "GIOVANNI", { 350 })
are("frlg", "LORELEI", { 410, 735 })
are("frlg", "BRUNO", { 411, 736 })
are("frlg", "AGATHA", { 412, 737 })
are("frlg", "LANCE", { 413, 738 })

-- Whose last Pokemon is the REGIONAL team's: the rival on Route 22, whose
-- starter has softer moves there than its ladders give (gpicart, 2026-12-26).
Bosses.keepsAce = { frlg = { [329] = true, [330] = true, [331] = true } }

-- The TM each leader gives, which its Pokemon may know whatever its power.
Bosses.leaderTm.emerald = {
  [265] = "ROCK_TOMB", [266] = "BULK_UP", [267] = "SHOCK_WAVE", [268] = "OVERHEAT", [269] = "FACADE",
  [270] = "AERIAL_ACE", [271] = "CALM_MIND", [272] = "WATER_PULSE",
}
Bosses.leaderTm.rs = {
  [265] = "ROCK_TOMB", [266] = "BULK_UP", [267] = "SHOCK_WAVE", [268] = "OVERHEAT", [269] = "FACADE",
  [270] = "AERIAL_ACE", [271] = "CALM_MIND", [272] = "WATER_PULSE",
}
Bosses.leaderTm.frlg = {
  [350] = "EARTHQUAKE", [414] = "ROCK_TOMB", [415] = "WATER_PULSE", [416] = "SHOCK_WAVE", [417] = "GIGA_DRAIN",
  [418] = "TOXIC", [419] = "FIRE_BLAST", [420] = "CALM_MIND",
}

return Bosses
