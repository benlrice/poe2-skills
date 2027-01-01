-- Checks a build against the minimums in poe2-build-review/references/minimums.md, with its own settings and with every setting off.
local hard = ARGS[1] == "hardcore"
local ROWS = { -- name, output, softcore, hardcore, skipped by Chaos Inoculation
	{ "fire resistance", "FireResist", 75, 75 }, { "cold resistance", "ColdResist", 75, 75 }, { "lightning resistance", "LightningResist", 75, 75 }, { "chaos resistance", "ChaosResist", 30, 60, true },
	{ "physical max hit", "PhysicalMaximumHitTaken", 4000, 5000 }, { "fire max hit", "FireMaximumHitTaken", 10000, 15000 }, { "cold max hit", "ColdMaximumHitTaken", 10000, 15000 },
	{ "lightning max hit", "LightningMaximumHitTaken", 10000, 15000 }, { "chaos max hit", "ChaosMaximumHitTaken", 5000, 8000, true }, { "movement speed %", "EffectiveMovementSpeedMod", 120, 120 },
}
local function read() Settle() local o, t = Out(), {} for i, r in ipairs(ROWS) do t[i] = (o[r[2]] or 0) * (r[2]:find("Mod$") and 100 or 1) end
	return { t = t, n = Minions(o), dps = Damage(o) * (Minions(o) or 1), hit = Damage(o, "AverageDamage"), ehp = o.TotalEHP or 0, rarity = ((o.EffectiveLootRarityMod or 1) - 1) * 100, keep = o.MovementSpeedWhileUsingSkillPercent, ci = o.ChaosInoculation } end
local function n(v) return v > 1e7 and "immune" or string.format("%.0f", v) end
local with = read()
local level = B.configTab.enemyLevel or math.min(B.characterLevel, 84)
SetConfig({})
local bare, low = read(), 0
P("FLOORS", hard and "hardcore" or "softcore", "level " .. B.characterLevel, "made for level 90+ in Tier 15 maps")
P("", "stat", "minimum", "with its settings", "all settings off")
for i, r in ipairs(ROWS) do
	local floor, a, b = r[hard and 4 or 3], with.t[i], bare.t[i]
	local s = r[5] and with.ci and "SKIP" or a + 0.5 < floor and "LOW" or b + 0.5 < floor and "BUFFED" or "OK"
	if s == "LOW" or s == "BUFFED" then low = low + 1 end
	P(s, r[1], floor, n(a), n(b))
end
local life = B.data.monsterLifeTable[level] or 0
P(with.dps < 50000 and "LOW" or bare.dps < 50000 and "BUFFED" or "OK", "damage per second", 50000, n(with.dps), n(bare.dps))
P(with.hit < life and "LOW" or bare.hit < life and "BUFFED" or "OK", "one use kills an ordinary monster of level " .. level, n(life), n(with.hit), n(bare.hit))
if with.n then P("INFO", "damage is " .. with.n .. " minion(s), the gem's count in Path of Building", "-", "set it to how many are really out") end
P("INFO", "effective health", "-", n(with.ehp), n(bare.ehp))
P("INFO", "item rarity %", "-", n(with.rarity), n(bare.rarity))
if with.keep then P("INFO", "speed kept while using the main skill %", "-", n(with.keep), n(bare.keep or 0)) end
for i = 1, 6 do local s = B.itemsTab.slots["Charm " .. i] local it = s and B.itemsTab.items[s.selItemId] if it then P("CHARM", it.name, it.base and it.base.charm and table.concat(it.base.charm.buff or {}, ", ") or "") end end
P("  LOW: below the minimum. BUFFED: passes only with its settings on, so check that buff is up before the hit.")
P("  Not checked: how much of a pack one use reaches, recovery, and control such as freeze. " .. low .. " defence or movement line(s) need a look.")
