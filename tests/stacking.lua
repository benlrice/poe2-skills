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
-- Weapon sets (weapon-sets.md, blind-spots.md). g: 1 is the set I attack, 2 the curse, 3 the aura.
function Sets()
	local base, g, names = nil, {}, { Boneshatter = 1, ["Elemental Weakness"] = 2, Trinity = 3 }
	for _, x in ipairs(B.skillsTab.socketGroupList) do local i = x.gemList[1] and names[x.gemList[1].nameSpec] if i then g[i] = x end end
	local function hit(curse, aura) g[2].enabled, g[3].enabled = curse ~= nil, aura ~= nil g[2].set1 = curse ~= 2 g[3].set1 = aura ~= 2 return read("100% of Physical Damage Converted to Fire Damage", { configResonanceCount = 300 }).AverageHit end
	local function row(name, ok) P(ok and "OK" or "WRONG", name) end
	base = hit() row("swap weapon's damage stays in its set", math.abs(Out().MainHand.AverageHit - base) < 1 and Out().WeaponSwapSpeed == 0)
	local both, own = hit(1), hit(2) row("curse from set II uses set II's magnitude", both > base * 1.1 and (own / base - 1) / (both / base - 1) > 1.4)
	local aura = hit(nil, 2) row("PoB counts the other set's aura", aura > base * 1.3 and #OtherSetBuffs() == 1)
	ThisSetOnly() row("ThisSetOnly removes it", math.abs(Out().MainHand.AverageHit - base) < 1)
	row("SetsOf", SetsOf(g[1]) == "I" and SetsOf(g[2]) == "I+II")
	local near = {} for _, n in pairs(B.spec.nodes) do if n.type == "Notable" and OnTree(n) and n.path then near[#near + 1] = n end end
	table.sort(near, function(a, b) return #a.path < #b.path or #a.path == #b.path and a.id < b.id end)
	for set = 1, 2 do B.spec.allocMode = set B.spec:AllocNode(near[set]) end
	local _, _, _, _, a, b = B.spec:CountAllocNodes() row("each set spends the same points", a > 0 and b > 0)
	local keys = 0 for _, n in pairs(B.spec.nodes) do if n.type == "Keystone" and OnTree(n) and n.path and #n.path < 12 then B.spec:AllocNode(n) if n.allocMode ~= 0 then keys = keys + 1 end end end
	row("no keystone in a set", keys == 0)
end
