-- Works the Squire's hits out by hand and compares them with the preview engine.
local group, gem = SquireGroup() B.mainSocketGroup = group
local function near(what, got, want) P(math.abs(got - want) <= math.max(1, want * 0.002) and "OK" or "WRONG", what, string.format("%.1f", got), string.format("by hand %.1f", want)) end
local function at(i) gem.skillMinionSkill = i Refresh() local s = B.calcsTab.mainEnv.minion return s, s.output, s.mainSkill end
local s, o = at(1)
near("Strength: 120, 50 for each of 4 Strength gems, 100 from Irongrasp", o.Str, 120 + 4 * 50 + 100) near("Dexterity", o.Dex, 120)
local function hit(skills) for i = 1, 2 do local s, o, k = at(i) local e, w = k.activeEffect, s.weaponData1
	local inc = k.skillModList:Sum("INC", k.skillCfg, "Damage", "PhysicalDamage") local base = inc - math.floor(o.Str / 2) near("1% increased damage per 2 Strength, on top of the tree", inc, base + 210)
	-- Heavy Swing is 35% more damage; each different skill is 20% more
	near(e.grantedEffect.name .. ", " .. skills .. " skills used", o.MainHand.PhysicalHitAverage, (w.PhysicalMin + w.PhysicalMax) / 2 * e.grantedEffect.levels[e.level].baseMultiplier * (1 + inc / 100) * 1.35 * (1 + 0.2 * skills)) end end
hit(3)
local function fire() local _, _, k = at(2) return k.skillModList:Sum("BASE", k.skillCfg, "FireMin") end
local function with(t) t.enemyIsBoss, t.enemyArmour, t.enemyFireResist = "None", 0, 0 SetConfig(t) end
with{ squireSkillsUsed = 1 } hit(1)
near("no Holyflame Link until it is switched on", fire(), 0)
with{ linkedToMinion = true } local a, life = fire(), Out().Life
with{ linkedToMinion = true, customMods = "+1000 to maximum Life" } near("Holyflame Link adds 2% of the Knight's life", fire() - a, (Out().Life - life) * 0.02)
with{ customMods = "Minions have 100% increased maximum Life" } local _, tough = at(2) near("increased life becomes Toughness", tough.Toughness, 100)
