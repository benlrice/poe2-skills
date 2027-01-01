-- Comet Stormweaver, three stages from one plan:
--   pob.py new plan.lua -o 90.xml --level 90      (also 65 and 45)
-- It shows how to write a plan. It is not a recommended build.
Start("Sorceress", "Stormweaver")
Attribute("Int")
local L = B.characterLevel
local early, mid = L < 60, L >= 60 and L < 80

-- GEAR: ordinary rares. Pass mods for level 45, 65 and 90.
local function rare(slot, bases, a, b, c) Put(slot, "Rarity: RARE\nPlan " .. slot .. "\n" .. bases[early and 1 or mid and 2 or 3] .. "\nQuality: " .. (early and 0 or 20) .. "\nImplicits: 0\n" .. (early and a or mid and b or c)) end
rare("Weapon 1", { "Chiming Staff", "Chiming Staff", "Chiming Staff" },
	"+3 to Level of all Cold Spell Skills\nGain 38% of Damage as Extra Cold Damage\n25% increased Cast Speed\n60% increased Critical Hit Chance for Spells",
	"+4 to Level of all Cold Spell Skills\nGain 45% of Damage as Extra Cold Damage\n30% increased Cast Speed\n75% increased Critical Hit Chance for Spells\n38% increased Critical Spell Damage Bonus",
	"+4 to Level of all Cold Spell Skills\nGain 50% of Damage as Extra Cold Damage\n35% increased Cast Speed\n85% increased Critical Hit Chance for Spells\n47% increased Critical Spell Damage Bonus")
rare("Helmet", { "Gold Circlet", "Magus Tiara", "Kamasan Tiara" },
	"+37 to maximum Energy Shield\n+80 to maximum Life\n+22% to Fire Resistance\n+22% to Cold Resistance",
	"+48 to maximum Energy Shield\n60% increased Energy Shield\n+95 to maximum Life\n+27% to Fire Resistance\n+27% to Cold Resistance\n+22 to Intelligence",
	"+65 to maximum Energy Shield\n85% increased Energy Shield\n+110 to maximum Mana\n+32% to Fire Resistance\n+32% to Cold Resistance\n+26 to Intelligence")
rare("Body Armour", { "Elementalist Robe", "Ceremonial Robe", "Enlightened Robe" },
	"+37 to maximum Energy Shield\n60% increased Energy Shield\n+90 to maximum Life\n+22% to Lightning Resistance\n+22% to Fire Resistance",
	"+50 to maximum Energy Shield\n60% increased Energy Shield\n+44 to Spirit\n+27% to Lightning Resistance\n+27% to Fire Resistance\n+13% to Chaos Resistance",
	"+85 to maximum Energy Shield\n85% increased Energy Shield\n+52 to Spirit\n+32% to Lightning Resistance\n+32% to Cold Resistance\n+17% to Chaos Resistance")
rare("Gloves", { "Intricate Gloves", "Adorned Gloves", "Opulent Gloves" },
	"+60 to maximum Life\n+60 to maximum Mana\n+22% to Cold Resistance\n+22% to Lightning Resistance",
	"+33 to maximum Energy Shield\n60% increased Energy Shield\n+75 to maximum Mana\n+27% to Cold Resistance\n+27% to Lightning Resistance\n+22 to Intelligence",
	"+40 to maximum Energy Shield\n85% increased Energy Shield\n+110 to maximum Mana\n+32% to Cold Resistance\n+32% to Lightning Resistance\n+26 to Intelligence")
rare("Boots", { "Feathered Sandals", "Elegant Slippers", "Luxurious Slippers" },
	"+60 to maximum Life\n20% increased Movement Speed\n+22% to Fire Resistance\n+22% to Cold Resistance",
	"+33 to maximum Energy Shield\n60% increased Energy Shield\n25% increased Movement Speed\n+27% to Fire Resistance\n+27% to Cold Resistance\n+13% to Chaos Resistance",
	"+40 to maximum Energy Shield\n85% increased Energy Shield\n30% increased Movement Speed\n+32% to Fire Resistance\n+32% to Cold Resistance\n+17% to Chaos Resistance")
rare("Amulet", { "Stellar Amulet", "Stellar Amulet", "Stellar Amulet" },
	"+60 to maximum Mana\n+60 to maximum Life\n+2 to Level of all Spell Skills\n+18 to Intelligence",
	"+44 to Spirit\n+85 to maximum Mana\n+2 to Level of all Spell Skills\n+10% to all Elemental Resistances",
	"+44 to Spirit\n+110 to maximum Mana\n+2 to Level of all Spell Skills\n+13% to all Elemental Resistances\n18% increased Cast Speed")
rare("Ring 1", { "Sapphire Ring", "Sapphire Ring", "Sapphire Ring" },
	"+60 to maximum Mana\n+60 to maximum Life\n+22% to Fire Resistance\n+22% to Lightning Resistance",
	"+100 to maximum Mana\n+85 to maximum Life\n15% increased Cast Speed\n+27% to Fire Resistance\n+27% to Lightning Resistance",
	"+130 to maximum Mana\n+100 to maximum Life\n19% increased Cast Speed\n+32% to Fire Resistance\n+17% to Chaos Resistance")
rare("Ring 2", { "Sapphire Ring", "Sapphire Ring", "Sapphire Ring" },
	"+60 to maximum Mana\n+60 to maximum Life\n+22% to Cold Resistance\n+22% to Lightning Resistance",
	"+100 to maximum Mana\n+85 to maximum Life\n15% increased Cast Speed\n+27% to Cold Resistance\n+27% to Lightning Resistance",
	"+130 to maximum Mana\n+100 to maximum Life\n19% increased Cast Speed\n+32% to Lightning Resistance\n+17% to Chaos Resistance")
rare("Belt", { "Mail Belt", "Utility Belt", "Utility Belt" },
	"+80 to maximum Life\n+60 to maximum Mana\n+22% to Fire Resistance\n+22% to Lightning Resistance",
	"+100 to maximum Life\n+85 to maximum Mana\n+27% to Fire Resistance\n+27% to Lightning Resistance\n+13% to Chaos Resistance",
	"+120 to maximum Life\n+110 to maximum Mana\n+32% to Fire Resistance\n+32% to Lightning Resistance\n+17% to Chaos Resistance")

-- SKILLS: Comet is self-cast while leveling, then triggered once 100 Spirit is free for Cast on Elemental Ailment.
if early then
	Skill{ "Comet", "Concentrated Area", "Considered Casting", "Efficiency II" }
	Skill{ "Spark" } Skill{ "Living Bomb" }
else
	Skill{ "Cast on Elemental Ailment", "Comet", "Spell Cascade", "Elemental Focus", "Boundless Energy II" }
	Skill{ "Spark", "Rapid Casting II" } Skill{ "Orb of Storms" } Skill{ "Firestorm" }
	Skill{ "Convalescence" } if not mid then Skill{ "Siphon Elements" } end
end
Skill{ "Frost Bomb" }
Skill{ "Elemental Weakness" }
Skill{ "Mana Remnants" }

-- SCENARIO: PoB cannot estimate the trigger rate, so 65 and 90 are judged on the size of one Comet hit
if not early then METRIC = "AverageDamage" end
if early then Main("Comet") else Main("Cast on Elemental Ailment", 2) end
CONFIG = { resistancePenalty = early and -30 or -60, enemyIsBoss = early and "None" or mid and "Boss" or "Pinnacle", conditionEnemyColdExposure = true, conditionEnemyFireExposure = true, conditionEnemyLightningExposure = true }
SetConfig(CONFIG)
-- TREE
if early then Ascend{ "Refracted Infusion" } elseif mid then Ascend{ "Refracted Infusion", "Storm's Recollection", "Shaper of Storms" }
else Ascend{ "Refracted Infusion", "Storm's Recollection", "Shaper of Storms", "Strike Twice" } end
local AVOID = { "as life costs", "cost life", "costs converted to life", "life cost" }   -- with Chaos Inoculation a life cost makes skills uncastable
Grow(12, 0.8, { avoid = AVOID })
if not early then Path{ "Elemental Equilibrium" } end   -- Frost Bomb's cold remnant becomes the fire one Comet eats
if L >= 80 then Path{ "Chaos Inoculation" } end
Grow(Budget() - Used(), 0.55, { avoid = AVOID })
FitAttributes()
