-- A bare Knight whose Squire's numbers can be worked out by hand (tests/squire.lua does).
Start("Duelist", "Knight", 90)
Ascend{ "Esteemed Mentor" }
Skill{ "Summon Squire", "Earthquake", "Boneshatter", "Infernal Cry", "Heavy Swing", level = 20 }
Put("Helmet", "Rarity: UNIQUE\nThe Hallowed Monarch\nLavish Crown\nGrants Skill: Level 20 Holyflame Link")
SquireGear{ ["Weapon 1"] = "Rarity: RARE\nTest\nWooden Club\nAdds 100 to 100 Physical Damage",
	Helmet = "Rarity: UNIQUE\nCrown of Eyes\nVermeil Circlet\nIncreases and Reductions to Spell damage also apply to Attacks",
	["Body Armour"] = "Rarity: UNIQUE\nIrongrasp\nKnight Armour\n+100 to Strength\nIron Grip\nIron Will" }
Main("Summon Squire")
CONFIG = { enemyIsBoss = "None", enemyArmour = 0, enemyFireResist = 0 }
