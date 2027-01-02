-- Checks a build against the minimums and marks in poe2-build-review/references/minimums.md, with its own settings and with every setting off.
local hard = ARGS[1] == "hardcore"
local ROWS = { -- name, output, { minimum, mark } softcore, the same for hardcore, skipped by Chaos Inoculation
	{ "fire resistance", "FireResist", { 75, 75 }, { 75, 75 } }, { "cold resistance", "ColdResist", { 75, 75 }, { 75, 75 } }, { "lightning resistance", "LightningResist", { 75, 75 }, { 75, 75 } }, { "chaos resistance", "ChaosResist", { 30, 60 }, { 60, 75 }, true },
	{ "physical max hit", "PhysicalMaximumHitTaken", { 4000, 5000 }, { 5000, 8000 } }, { "fire max hit", "FireMaximumHitTaken", { 10000, 15000 }, { 15000, 22000 } }, { "cold max hit", "ColdMaximumHitTaken", { 10000, 15000 }, { 15000, 22000 } },
	{ "lightning max hit", "LightningMaximumHitTaken", { 10000, 15000 }, { 15000, 22000 } }, { "chaos max hit", "ChaosMaximumHitTaken", { 5000, 8000 }, { 8000, 12000 }, true }, { "movement speed %", "EffectiveMovementSpeedMod", { 120, 130 }, { 120, 130 } },
}
local function read() Settle() local o, t = Out(), {} for i, r in ipairs(ROWS) do t[i] = (o[r[2]] or 0) * (r[2]:find("Mod$") and 100 or 1) end
	return { t = t, n = Minions(o), dps = Damage(o) * (Minions(o) or 1), hit = Damage(o, "AverageDamage"), ehp = o.TotalEHP or 0, rarity = ((o.EffectiveLootRarityMod or 1) - 1) * 100, keep = o.MovementSpeedWhileUsingSkillPercent, ci = o.ChaosInoculation } end
local function n(v) return v > 1e7 and "immune" or string.format("%.0f", v) end
local with = read()
local level = B.configTab.enemyLevel or math.min(B.characterLevel, 84)
SetConfig({})
local bare, low = read(), 0
P("FLOORS", hard and "hardcore" or "softcore", "level " .. B.characterLevel, "made for level 90+ in Tier 15 maps")
P("", "stat", "minimum", "mark", "with its settings", "all settings off")
local short = {}
local function line(name, floor, mark, a, b, skip)
	local s = skip and "SKIP" or a + 0.5 < floor and "LOW" or b + 0.5 < floor and "BUFFED" or a + 0.5 < mark and "OK" or "MARK"
	if not skip and a + 0.5 < mark then short[#short + 1] = name end
	P(s, name, n(floor), n(mark), n(a), n(b)) return s end
for i, r in ipairs(ROWS) do
	local goal = r[hard and 4 or 3]
	local s = line(r[1], goal[1], goal[2], with.t[i], bare.t[i], r[5] and with.ci)
	if s == "LOW" or s == "BUFFED" then low = low + 1 end
end
local life = B.data.monsterLifeTable[level] or 0
line("damage per second", 50000, 3000000, with.dps, bare.dps)
line("item rarity %", 0, 30, with.rarity, bare.rarity)
P(with.hit < life and "LOW" or bare.hit < life and "BUFFED" or "OK", "one use kills an ordinary monster of level " .. level, n(life), "-", n(with.hit), n(bare.hit))
if with.n then P("INFO", "damage is " .. with.n .. " minion(s), the gem's count in Path of Building", "-", "-", "set it to how many are really out") end
P("INFO", "effective health", "-", "-", n(with.ehp), n(bare.ehp))
if with.keep then P("INFO", "speed kept while using the main skill %", "-", "-", n(with.keep), n(bare.keep or 0)) end
for i = 1, 6 do local s = B.itemsTab.slots["Charm " .. i] local it = s and B.itemsTab.items[s.selItemId] if it then P("CHARM", it.name, it.base and it.base.charm and table.concat(it.base.charm.buff or {}, ", ") or "") end end
P("  LOW: below the minimum. BUFFED: passes only with its settings on, so check that buff is up before the hit. OK: past the minimum. MARK: where a finished build should be.")
P("  Short of the mark: " .. (#short > 0 and table.concat(short, ", ") or "nothing"))
P("  Not checked: how much of a pack one use reaches, recovery, and control such as freeze. " .. low .. " defence or movement line(s) need a look.")
