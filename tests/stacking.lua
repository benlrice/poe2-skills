-- What adds and what multiplies (tests/check_engine.py runs this). Each line: name, factor by hand, modifiers, scenario.
local function read(mods, cfg)
	local c = { enemyIsBoss = "None", enemyArmour = 0, enemyFireResist = 0, enemyColdResist = 0, enemyLightningResist = 0, enemyChaosResist = 0, customMods = "Your hits can't be Evaded\nNever deal Critical Hits\n" .. mods }
	for k, v in pairs(cfg or {}) do c[k] = v end
	SetConfig(c) Settle() return Out().MainHand
end
local function bench(key, start, rows)
	local base = read(start)[key]
	for _, r in ipairs(rows) do local got = read(start .. r[3], r[4])[key] / base P(math.abs(got - r[2]) < 0.005 and "OK" or "WRONG", r[1], string.format("%.3f by hand %.3f", got, r[2])) end
end
local toFire, toLightning = "100% of Physical Damage Converted to Fire Damage\n", "100% of Physical Damage Converted to Lightning Damage\n"
function Club()
	bench("AverageHit", "", {
		{ "shock", 1.2, "", { conditionEnemyShocked = true } },
		{ "shock and Intimidate add", 1.3, "", { conditionEnemyShocked = true, conditionEnemyIntimidated = true } },
		{ "shock and broken armour add", 1.45, "", { conditionEnemyShocked = true, conditionEnemyArmourBroken = true } },
		{ "all three add", 1.55, "", { conditionEnemyShocked = true, conditionEnemyIntimidated = true, conditionEnemyArmourBroken = true } },
		{ "more multiplies", 1.56, "20% more Damage\n30% more Damage" },
		{ "Rage is its own more", 1.69, "Gain 5 Rage on Melee Hit\n30% more Damage", { multiplierRage = 30 } },
		{ "converted damage drops the old type", 1, toLightning .. "100% increased Physical Damage" },
		{ "gain of Damage ignores conversion", 1.2, "60% of Physical Damage Converted to Cold Damage\nGain 20% of Damage as Extra Lightning Damage" },
		{ "gains do not feed each other", 1.5, "Gain 50% of Physical Damage as Extra Cold Damage\nGain 50% of Cold Damage as Extra Fire Damage" },
		{ "PoB converts before it gains (blind-spots.md)", 1, toLightning .. "Gain 50% of Physical Damage as Extra Cold Damage" },
		{ "Avatar of Fire", 0.75, "Avatar of Fire" },
		{ "Avatar of Fire loses gained cold", 0.75, "Avatar of Fire\nGain 20% of Damage as Extra Cold Damage" },
		{ "Avatar of Fire keeps gained fire", 0.95, "Avatar of Fire\nGain 20% of Damage as Extra Fire Damage" },
	})
	local pen = toLightning .. "Damage Penetrates 30% Lightning Resistance\n"
	local deep = pen .. "Your Hits can Penetrate Elemental Resistances down to a minimum of -50%"
	bench("AverageHit", "", {
		{ "penetration from 50", 0.8, pen, { enemyLightningResist = 50 } },
		{ "penetration stops at 0", 1, pen, { enemyLightningResist = 20 } },
		{ "nothing to penetrate below 0", 1.2, pen, { enemyLightningResist = -20 } },
		{ "Leopold's Applause passes 0", 1.5, deep, { enemyLightningResist = -20 } },
	})
	bench("IgniteDPS", toFire, {
		{ "fire damage counts twice for ignite", 2.25, "50% increased Fire Damage" },
		{ "ignite magnitude counts once", 1.5, "50% increased Ignite Magnitude" },
		{ "penetration does nothing for ignite", 0.5, "Damage Penetrates 30% Fire Resistance", { enemyFireResist = 50 } },
	})
end
function Lance()
	bench("AverageHit", "", {
		{ "gain of Physical sees what the skill left", 1.024, "Gain 12% of Physical Damage as Extra Fire Damage" },
		{ "gain of Damage sees it all", 1.12, "Gain 12% of Damage as Extra Fire Damage" },
	})
end
