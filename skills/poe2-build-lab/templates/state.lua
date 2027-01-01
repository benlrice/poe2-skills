-- The fight to measure in, plus changes made since build.xml was exported.
-- Copy this next to the player's build.xml and pass it with -s. Delete lines that do not apply.

-- Only what the character really keeps up. Give each line its source.
CONFIG = {
	enemyIsBoss = "Pinnacle",            -- "None", "Boss", "Pinnacle" or "Uber"
	enemyDistance = 15,
	-- conditionEnemyShocked = true,     -- source:
	-- conditionEnemyFireExposure = true, conditionEnemyColdExposure = true, conditionEnemyLightningExposure = true,
	-- useFrenzyCharges = true, usePowerCharges = true, useEnduranceCharges = true,
	-- multiplierRage = 30,
	-- bannerPlanted = true,
}

-- The headline skill. Group numbers come from `pob.py summary`.
-- statSet picks a part of a multi-part skill; leave MAIN out to use the export's choice.
-- MAIN = { group = 1, skill = "SkillIdPlayer", statSet = 1 }
-- For a minion, minionSkill picks which of its skills: MAIN = { group = 1, minionSkill = 2 }

-- Changes made in game since the export. Remove them after a fresh export.
function APPLY()
	-- Take("Notable Name")  Refund(12345)
	-- Put("Gloves", File("gloves.txt"))   -- item text saved beside this file: rarity, name, base, quality, Implicits: N, modifiers
end
