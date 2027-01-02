-- pob.py toggle: every piece of a build, and every piece it could have, as a switch. Each is flipped alone and measured the same way.
-- ARGS: mode (measure, pairs, explain), side (off, on), kinds, share "2/4", file of pairs or a name
local MODE, SIDE, KINDS, SHARE, WHAT = ARGS[1], ARGS[2], {}, ARGS[4], ARGS[5]
for k in ARGS[3]:gmatch("[^,]+") do KINDS[k] = true end
dofile(ARGS[6])
Settle()
local calcs, L = B.calcsTab.calcs, B.skillsTab.socketGroupList
local function run(over) local env = calcs.initEnv(B, "CALCULATOR", over) env.triggerSourceCache = {} calcs.perform(env) return env end
local BASE = run({})
local function mainSkill(env) return env.player.mainSkill and env.player.mainSkill.activeEffect.grantedEffect.name end
local MAINNAME = mainSkill(BASE)

---------------------------------------------------------------- what moved
-- { output, label, "%" = compare as a ratio, "+" = as a difference }
local STATS = { { "Life", "life", "%" }, { "EnergyShield", "energy shield", "%" }, { "Mana", "mana", "%" }, { "Armour", "armour", "%" }, { "Evasion", "evasion", "%" }, { "DeflectionRating", "deflection", "%" }, { "Ward", "runic ward", "%" },
	{ "FireResist", "fire res", "+" }, { "ColdResist", "cold res", "+" }, { "LightningResist", "lightning res", "+" }, { "ChaosResist", "chaos res", "+" }, { "EffectiveBlockChance", "block", "+" },
	{ "ManaRegenRecovery", "mana regen", "%" }, { "ManaPerSecondCost", "mana cost a second", "%" }, { "LifeRegenRecovery", "life regen", "%" }, { "EnergyShieldRecharge", "shield recharge", "%" }, { "LifeLeechGainRate", "life leech", "%" }, { "ManaLeechGainRate", "mana leech", "%" },
	{ "Spirit", "Spirit", "+" }, { "SpiritUnreserved", "free Spirit", "+" }, { "EffectiveMovementSpeedMod", "movement", "%" }, { "AreaOfEffectRadiusMetres", "radius", "%" }, { "ProjectileCount", "projectiles", "+" }, { "ChainMax", "chains", "+" }, { "PierceCount", "pierce", "+" }, { "ForkCountMax", "fork", "+" },
	{ "Duration", "duration", "%" }, { "Cooldown", "cooldown", "%" }, { "Str", "strength", "+" }, { "Dex", "dexterity", "+" }, { "Int", "intelligence", "+" }, { "EffectiveLootRarityMod", "rarity", "%" }, { "StunThreshold", "stun threshold", "%" }, { "AilmentThreshold", "ailment threshold", "%" },
	{ "FreezeBuildupAvg", "freeze buildup", "%" }, { "HeavyStunBuildupAvg", "stun buildup", "%" }, { "IgniteDPS", "ignite", "%" }, { "BleedDPS", "bleed", "%" }, { "PoisonDPS", "poison", "%" }, { "CurrentShock", "shock", "+" }, { "CurrentChill", "chill", "+" } }
-- Damage as a product, so each share can be named: hit before the enemy, what the enemy lets through, criticals, chance to hit, rate, casts mana can pay for.
local function factors(o) local h = o.MainHand and (o.MainHand.AverageHit or 0) > 0 and o.MainHand or o.OffHand and (o.OffHand.AverageHit or 0) > 0 and o.OffHand or o local pre = 0
	for _, e in ipairs{ "Physical", "Fire", "Cold", "Lightning", "Chaos" } do pre = pre + (h[e .. "StoredHitAvg"] or o[e .. "StoredHitAvg"] or 0) end
	local crit = h.CritEffect or 1 local hit = (h.AverageHit or 0) / crit
	return { { "hit", pre > 0 and pre or hit }, { "enemy takes", pre > 0 and hit / pre or 1 }, { "crit", crit }, { "accuracy", h.HitChance or 100 }, { "speed", h.Speed or o.Speed or 1 }, { "mana to cast", Fuel(o) } } end
local function pct(a, b) return b ~= 0 and (a / b - 1) * 100 or a ~= 0 and math.huge or 0 end
local baseF = factors(BASE.player.output)
local function how(env) local o, b, t = env.player.output, BASE.player.output, {} local f = factors(o)
	for i, x in ipairs(f) do local d = pct(x[2], baseF[i][2]) if math.abs(d) >= 0.3 and math.abs(d) < 1e6 then t[#t + 1] = string.format("%s %+.1f%%", x[1], d) end end
	for _, s in ipairs(STATS) do local x, y = o[s[1]] or 0, b[s[1]] or 0 if type(x) == "number" and type(y) == "number" and x ~= y and math.abs(x) < 1e12 and math.abs(y) < 1e12 then
		if s[3] == "%" and y ~= 0 then local d = pct(x, y) if math.abs(d) >= 0.3 then t[#t + 1] = string.format("%s %+.1f%%", s[2], d) end else if math.abs(x - y) >= 0.5 then t[#t + 1] = string.format("%s %+.0f", s[2], x - y) end end end end
	if #t == 0 then local r = {} for k, v in pairs(o) do if type(v) == "number" and type(b[k]) == "number" and math.abs(v - b[k]) > math.abs(b[k]) * 0.003 + 1e-6 then r[#r + 1] = k end end table.sort(r) for i = 1, math.min(3, #r) do t[i] = "only " .. r[i] end end
	return t end

---------------------------------------------------------------- which modifiers arrived, and what they wait on
local function valueOf(v) if type(v) ~= "table" then return tostring(v) end if v.mod then return "{" .. tostring(v.mod.name) .. " " .. valueOf(v.mod.value) .. "}" end return "{" .. tostring(v.key or v.name or "") .. tostring(v.value or "") .. "}" end
local function each(env, f) for _, db in ipairs{ { "you", env.player.modDB }, { "enemy", env.enemyDB } } do for name, list in pairs(db[2].mods) do for _, m in ipairs(list) do f(db[1], m, db[2]) end end end
	local s = env.player.mainSkill if s and s.skillModList then for _, m in ipairs(s.skillModList) do f("skill", m, s.skillModList) end end end
local function key(who, m) return who .. "|" .. tostring(m.name) .. "|" .. tostring(m.type) .. "|" .. valueOf(m.value) .. "|" .. tostring(m.source) .. "|" .. (m.flags or 0) .. "|" .. #m end
local baseMods = {} each(BASE, function(w, m) local k = key(w, m) baseMods[k] = (baseMods[k] or 0) + 1 end)
local function met(env, db, tag, cfg) local who = tag.type == "ActorCondition" and tag.actor == "enemy" and env.enemyDB or tag.type == "Condition" and db or nil if not who then return true end
	local ok = false for _, v in ipairs(tag.varList or { tag.var }) do ok = ok or who:GetCondition(v, cfg) or cfg and cfg.skillCond and cfg.skillCond[v] end if tag.neg then ok = not ok end return ok and true or false end
-- the modifiers that are in one run and not in the other, with what each needs and gives
local function diff(env) local left, out = {}, {} for k, n in pairs(baseMods) do left[k] = n end
	local cfg = env.player.mainSkill and env.player.mainSkill.skillCfg
	each(env, function(w, m, db) local k = key(w, m) if (left[k] or 0) > 0 then left[k] = left[k] - 1 else local waits = {}
		for _, tag in ipairs(m) do if not met(env, db, tag, cfg) and tag.var ~= "MainHandAttack" and tag.var ~= "OffHandAttack" then waits[#waits + 1] = (tag.neg and "not " or "") .. (tag.type == "ActorCondition" and "Enemy:" or "") .. table.concat(tag.varList or { tag.var }, "/") end end
		out[#out + 1] = { who = w, m = m, waits = waits, misfit = cfg and bit.band(cfg.flags or 0, m.flags or 0) ~= (m.flags or 0) } end end)
	local gone = {} for k, n in pairs(left) do if n > 0 then gone[#gone + 1] = k end end return out, gone end
local function links(added, env) local needs, gives, waits = {}, {}, {}
	for _, a in ipairs(added) do local name = tostring(a.m.name) gives[name:gsub("^Condition:", "C:"):gsub("^Multiplier:", "M:")] = true
		if type(a.m.value) == "table" and a.m.value.mod then gives["E:" .. tostring(a.m.value.mod.name):gsub("^Condition:", "")] = true end if a.who == "enemy" then gives["E:" .. name:gsub("^Condition:", "")] = true end
		for _, t in ipairs(a.m) do if t.type == "Condition" then for _, v in ipairs(t.varList or { t.var }) do if not t.neg then needs["C:" .. tostring(v)] = true end end
			elseif t.type == "ActorCondition" and t.actor == "enemy" then for _, v in ipairs(t.varList or { t.var }) do if not t.neg then needs["E:" .. tostring(v)] = true end end
			elseif t.type == "Multiplier" or t.type == "MultiplierThreshold" then for _, v in ipairs(t.varList or { t.var }) do needs["M:" .. tostring(v)] = true end
			elseif t.type == "PerStat" or t.type == "PercentStat" or t.type == "StatThreshold" then for _, v in ipairs(t.statList or { t.stat }) do needs[tostring(v)] = true end end end
		for _, w in ipairs(a.waits) do waits[w] = true end end
	for k, v in pairs(env.player.output) do local b = BASE.player.output[k] if type(v) == "number" and type(b) == "number" and v > b * 1.02 + 0.5 then gives[k] = true end end
	local function flat(t) local r = {} for k in pairs(t) do r[#r + 1] = k end table.sort(r) return table.concat(r, ",") end return flat(needs), flat(gives), flat(waits) end

---------------------------------------------------------------- the switches
-- { kind, where, name, text, over = calculator override, on = function() (returns its undo), real = true when PoB must redraw, unread = true }
local T = {} local function add(x) x.id = x.kind .. "|" .. (x.where or "") .. "|" .. x.name T[#T + 1] = x end
local function want(k) return KINDS[k] end
local sorted = Sorted
local SLOTS = {} for _, n in ipairs(sorted(B.itemsTab.slots)) do local j = n:match("^Jewel (%d+)$") local it = Worn(n) if it and not n:find("Swap") and not (j and not B.spec.allocNodes[tonumber(j)]) then SLOTS[#SLOTS + 1] = n end end
local EMPTY = {} for _, n in ipairs{ "Weapon 1", "Weapon 2", "Helmet", "Body Armour", "Gloves", "Boots", "Belt", "Amulet", "Ring 1", "Ring 2" } do EMPTY[n] = not Worn(n) end
local NEXT = 900000
local function wear(slot, it) return function() local s, o = B.itemsTab.slots[slot], B.itemsTab.slots["Weapon 2"] local was, off = s.selItemId, o.selItemId if it then NEXT = NEXT + 1 it.id = NEXT B.itemsTab.items[NEXT] = it s.selItemId = NEXT else s.selItemId = 0 end
	-- a two-handed weapon takes the off hand away
	if it and slot == "Weapon 1" and off ~= 0 and not B.itemsTab:IsItemValidForSlot(B.itemsTab.items[off], "Weapon 2", setmetatable({ ["Weapon 1"] = { selItemId = NEXT } }, { __index = B.itemsTab.activeItemSet })) then o.selItemId = 0 end
	return function() s.selItemId, o.selItemId = was, off end end end
local function item(kind, slot, name, it, text) local bad = {} if it then for _, k in ipairs{ "implicitModLines", "explicitModLines" } do for _, l in ipairs(it[k] or {}) do if l.extra and l.extra:find("%S") then bad[#bad + 1] = l.line end end end end
	add{ kind = kind, where = slot, name = name, text = text, over = { repSlotName = slot, repItem = it }, on = wear(slot, it), real = Grants(it) ~= Grants(Worn(slot)), unread = #bad > 0 and table.concat(bad, " / ") or nil, slot = slot } end
-- a passive that grants a skill must really be taken: PoB's quick comparison leaves the skill out
local function passive(kind, name, nodes, adding, text, bad) local s = {} for _, n in ipairs(nodes) do s[n] = true end local function set(to) for _, n in ipairs(nodes) do n.alloc = to B.spec.allocNodes[n.id] = to and n or nil end end
	add{ kind = kind, where = #nodes > 1 and "x" .. #nodes or "", name = name, text = text, over = { [adding and "addNodes" or "removeNodes"] = s }, unread = bad and text or nil, real = text:find("Grants Skill") ~= nil, on = function() set(adding) return function() set(not adding) end end } end
local function gemSwitch(kind, where, g, i, x, make) add{ kind = kind, where = where, name = make and make.nameSpec or x.nameSpec, text = ((make or x).gemData and (make or x).gemData.grantedEffect.description or ""), group = g, on = function()
	if make then local i = i or #g.gemList + 1 local was = g.gemList[i] g.gemList[i] = make B.skillsTab:ProcessSocketGroup(g) return function() g.gemList[i] = was B.skillsTab:ProcessSocketGroup(g) end end
	x.enabled = false local off = g.source and i == 1 if off then g.enabled = false end B.skillsTab:ProcessSocketGroup(g) return function() x.enabled = true if off then g.enabled = true end B.skillsTab:ProcessSocketGroup(g) end end } end
local function config(name, value, label) add{ kind = "config", where = value == nil and "off" or tostring(value), name = name, text = label, on = function() local inp = B.configTab.input local was = inp[name] inp[name] = value B.configTab:BuildModList() return function() inp[name] = was B.configTab:BuildModList() end end } end
local function words(s) return (tostring(s):gsub("^condition", ""):gsub("(%l)(%u)", "%1 %2")) end
local function label(s, var) if type(s) == "function" then local ok, x = pcall(s, B) s = ok and type(x) == "string" and x or words(var) end return (tostring(s or ""):gsub("%^x%x%x%x%x%x%x", ""):gsub("%^%d", ""):gsub("%s+", " ")) end
local function shown(l) return l.range and itemLib.applyRange(l.line, l.range, l.valueScalar, l.corruptedRange) or l.line end
local MG = L[B.mainSocketGroup]

local function pieces()
	for _, slot in ipairs(SLOTS) do local it = Worn(slot)
		if want("item") then item("item", slot, it.name, nil, "") end
		if want("line") then for _, k in ipairs{ "enchantModLines", "runeModLines", "implicitModLines", "explicitModLines" } do for i, l in ipairs(it[k] or {}) do local copy = Item(it:BuildRaw()) if copy[k][i] then table.remove(copy[k], i) local ok = pcall(function() copy:BuildModList() end)
			if ok then add{ kind = "line", where = slot, name = shown(l), over = { repSlotName = slot, repItem = copy }, on = wear(slot, copy), unread = l.extra and l.extra:find("%S") and l.line or nil, slot = slot } end end end end end end
	local small = {} for _, id in ipairs(sorted(B.spec.allocNodes)) do local n = B.spec.allocNodes[id] local k = n.isQuestReward and "quest" or n.ascendancyName and "ascendancy" or n.type == "Keystone" and "keystone" or n.type == "Notable" and "notable" or n.type == "Normal" and "small"
		if k and n.sd and #n.sd > 0 and n.type ~= "ClassStart" and n.type ~= "AscendClassStart" and want(k) then local text = table.concat(n.sd, " ; ") if k == "small" then small[text] = small[text] or {} table.insert(small[text], n) else passive(k, n.dn, { n }, false, text, Unread(n)) end end end
	for _, text in ipairs(sorted(small)) do local s = small[text] passive("small", text, s, false, text, Unread(s[1])) end
	for i, g in ipairs(L) do if g.enabled then for j, x in ipairs(g.gemList) do local e = x.gemData and x.gemData.grantedEffect if e and x.enabled then
		if e.support and want("support") then gemSwitch("support", g.gemList[1].nameSpec .. (g == MG and " (main)" or ""), g, j, x) elseif not e.support and want("skill") and not (g == MG and j == 1) then gemSwitch("skill", "group " .. i, g, j, x) end end end end end
	if want("config") then for _, name in ipairs(sorted(B.configTab.input)) do local v = B.configTab.input[name] local d = B.configTab.defaultState[name] if v ~= d and v ~= false and v ~= "" and v ~= 0 and name ~= "customMods" then local o = B.configTab.varControls[name] config(name, d, label(o and o.label or "", name)) end end end
end

local function candidates()
	if want("unique") then local slots = {} for s in pairs(EMPTY) do slots[#slots + 1] = s end table.sort(slots) local seen = {}
		for _, kind in ipairs(sorted(B.data.uniques)) do local group = B.data.uniques[kind] if type(group) == "table" then for _, raw in ipairs(group) do if type(raw) == "string" then local ok, it = pcall(Item, "Rarity: UNIQUE\n" .. raw)
			if ok and it and it.base and not seen[it.title or it.name] and (it.requirements and it.requirements.level or 0) <= B.characterLevel then seen[it.title or it.name] = true local versions
				for _, slot in ipairs(slots) do if B.itemsTab:IsItemValidForSlot(it, slot) and not (Worn(slot) and (Worn(slot).title == it.title) and it.title) then item("unique", slot, it.title or it.name, FillSockets(Item("Rarity: UNIQUE\n" .. raw)), "")
					if not versions then versions = Versions("Rarity: UNIQUE\n" .. raw) end for _, v in ipairs(versions) do item("version", slot, (it.title or it.name) .. " (" .. v.name .. ")", v.item, "only this choice on it") end end end end end end end end end
	if want("support") then local have = {} for _, x in ipairs(MG.gemList) do have[x.nameSpec:gsub(" [IVX]+$", "")] = true end local seen = {}
		for _, id in ipairs(sorted(B.data.gems)) do local d = B.data.gems[id] local e = d.grantedEffect if e and e.support and not seen[d.name] and not have[d.name:gsub(" [IVX]+$", "")] then seen[d.name] = true
			local fits = false for _, a in ipairs(BASE.player.activeSkillList) do if a.socketGroup == MG and calcLib.canGrantedEffectSupportActiveSkill(e, a) then fits = true end end
			if fits then gemSwitch("support", "", MG, nil, nil, GEM(d.name)) end end end end
	if want("skill") or want("main") then local have, seen = {}, {} for _, g in ipairs(L) do if g.gemList[1] then have[g.gemList[1].nameSpec] = true end end
		for _, id in ipairs(sorted(B.data.gems)) do local d = B.data.gems[id] local e = d.grantedEffect if e and not e.support and not have[d.name] and not seen[d.name] then seen[d.name] = true local ok, x = pcall(GEM, d.name) if ok then x.quality = 20
			if want("skill") then add{ kind = "skill", where = "", name = d.name, text = e.description or "", on = function() local n = #L + 1 L[n] = { label = "", enabled = true, gemList = { x }, set1 = true, set2 = true, set3 = true, mainActiveSkill = 1, mainActiveSkillCalcs = 1 } B.skillsTab:ProcessSocketGroup(L[n]) return function() L[n] = nil end end } end
			if want("main") then gemSwitch("main", "", MG, 1, nil, x) end end end end end
	for _, id in ipairs(sorted(B.spec.nodes)) do local n = B.spec.nodes[id] if not n.alloc and n.sd and #n.sd > 0 and n.modList then local text = table.concat(n.sd, " ; ")
		if n.ascendancyName and n.type == "Notable" then local mine = n.ascendancyName == B.spec.curAscendClassName if want(mine and "ascendancy" or "otherclass") then passive(mine and "ascendancy" or "otherclass", n.dn .. (mine and "" or " (" .. n.ascendancyName .. ")"), { n }, true, text, Unread(n)) end
		elseif OnTree(n) and n.type == "Notable" and want("notable") then passive("notable", n.dn, { n }, true, text .. (n.recipe and "" or " (no anoint)"), Unread(n))
		elseif OnTree(n) and n.type == "Keystone" and want("keystone") then passive("keystone", n.dn, { n }, true, text, Unread(n)) end end end
	local function more(kind, slot, raw, name, lines) local ok, it = pcall(Item, raw .. "\n" .. table.concat(lines, "\n")) if ok and it and it.base then item(kind, slot, name, it, "") end end
	for _, slot in ipairs(SLOTS) do local it = Worn(slot) local raw = it:BuildRaw() if it.rarity == "RARE" or it.rarity == "MAGIC" then
		for _, x in ipairs{ { "mod", nil }, { "desecrated", B.data.itemMods.Desecrated }, { "corruption", B.data.itemMods.Corruption } } do if want(x[1]) and (x[1] == "mod" or not slot:find("Jewel")) then local best, taken = Affixes(it, 82, x[2]) for _, k in ipairs(sorted(best)) do local m, lines = best[k], {} for i = 1, 4 do if m[i] then lines[#lines + 1] = itemLib.applyRange(m[i], 0.5) end end
			more(x[1], slot, raw, table.concat(lines, " / ") .. (taken[m.group or ""] and " (has this kind)" or ""), lines) end end end
		if want("base") and it.base and not slot:find("Jewel") then for _, id in ipairs(sorted(B.data.itemBases)) do local b = B.data.itemBases[id] local name = b.name or id if b.type == it.base.type and b.subType == it.base.subType and name ~= it.baseName and (b.req and b.req.level or 0) <= B.characterLevel then local at = raw:find(it.baseName, 1, true) local ok, c = pcall(Item, at and raw:sub(1, at - 1) .. name .. raw:sub(at + #it.baseName) or raw) if ok then if c.base == b then item("base", slot, name, c, "") end end end end end end
		if want("rune") and it.base and (it.base.weapon or it.base.armour) then for _, name in ipairs(sorted(B.data.itemMods.Runes)) do for _, where in ipairs(sorted(B.data.itemMods.Runes[name])) do local r = B.data.itemMods.Runes[name][where] if type(r) == "table" and r[1] and (it.base.tags[where:gsub(" ", "_")] or where == it.type:lower() or where == "armour" and it.base.armour or where == "weapon" and it.base.weapon) then local lines = {} for i = 1, 4 do if r[i] then lines[#lines + 1] = "{enchant}{rune}" .. r[i] end end
			local ok, c = pcall(Item, (raw:gsub("Implicits: (%d+)", function(n) return "Implicits: " .. (n + #lines) .. "\n" .. table.concat(lines, "\n") end, 1))) if ok and c.base then item("rune", slot, name, c, where) end end end end end end
	if want("config") then for _, o in ipairs(LoadModule("Modules/ConfigOptions")) do if o.var and o.type == "check" and not B.configTab.input[o.var] then config(o.var, true, label(o.label, o.var)) end end end
end
if SIDE == "off" then pieces() else candidates() end
-- two pieces may share a name, such as the two notables called Devastation: keep them in the order they were found
for i, x in ipairs(T) do x.found = i end table.sort(T, function(a, b) if a.id == b.id then return a.found < b.found end return a.id < b.id end)
local BYID = {} for i, x in ipairs(T) do if BYID[x.id] then x.id = x.id .. "#" .. i end BYID[x.id] = x end

---------------------------------------------------------------- measuring
local function measure(x, inner) local undo = (x.real or not x.over) and x.on() or nil local env
	local ok, err = pcall(function() if x.real then Settle() for i, g in ipairs(L) do if g == MG then B.mainSocketGroup = i end end Settle() end env = inner and inner(x) or run(not x.real and x.over or {}) if env then env.count = Minions(env.player.output) end end)
	if undo then undo() if x.real then Settle() for i, g in ipairs(L) do if g == MG then B.mainSocketGroup = i end end Settle() end end
	return ok and env or nil, err end
local function score(env) local o = env.player.output return Damage(o) * (env.count or Minions(o) or 1), o.TotalEHP or 0 end
local d0, e0 = score(BASE)
local function gain(env) local d, e = score(env) return pct(math.max(d, 1e-9), math.max(d0, 1)), pct(e, math.max(e0, 1)) end
local function clean(s) return (tostring(s or ""):gsub("[\t\r\n]+", " ")) end
local share, of = (SHARE or "1/1"):match("(%d+)/(%d+)") share, of = tonumber(share), tonumber(of)

-- two switches at once
local function both(a, b) local env
			if a.real then a, b = b, a end
			if a.over and b.over and not a.real and not b.real and not (a.slot and b.slot) then local o = {} for _, x in ipairs{ a, b } do for k, v in pairs(x.over) do if type(v) == "table" and o[k] and k:find("Nodes") then local m = {} for q in pairs(o[k]) do m[q] = true end for q in pairs(v) do m[q] = true end o[k] = m else o[k] = v end end end env = run(o)
			elseif not (a.real and b.real) then if not a.on then a, b = b, a end env = measure(b.real and b or a, function(x) local y = x == a and b or a if y.on then local undo = y.on() local ok, r = pcall(run, x.over and not x.real and x.over or {}) undo() return ok and r or nil end
				local o = {} for k, v in pairs(y.over) do o[k] = v end if x.over and not x.real then for k, v in pairs(x.over) do o[k] = v end end return run(o) end) end
			return env, a, b end
if MODE == "measure" then
	P("BASE", string.format("%.1f", d0), string.format("%.1f", e0), MAINNAME)
	for i, x in ipairs(T) do if i % of == share % of then local env, err = measure(x)
		if not env or not env.player.output.TotalEHP then P("SKIP", clean(x.id), clean(err):sub(1, 160)) else local lost = x.kind ~= "main" and mainSkill(env) ~= MAINNAME local d, e = gain(env) local added = diff(env) local needs, gives, waits = links(added, env) local h = how(env)
			local fit = 0 for _, a in ipairs(added) do if not a.misfit then fit = fit + 1 end end
			P("ROW", clean(x.id), string.format("%.3f", d), string.format("%.3f", e), clean(table.concat(h, ", ")), waits, clean(x.unread), needs, gives, lost and "main skill lost" or #added > 0 and fit == 0 and "not for this skill" or "", clean(x.text)) end end end
elseif MODE == "check" then -- the quick measurement against a full recalculation of the changed character
	for i, x in ipairs(T) do if i % of == share % of and x.on and not x.real then local env = measure(x) if env then local d, e = gain(env) local undo = x.on() Settle() for j, g in ipairs(L) do if g == MG then B.mainSocketGroup = j end end Settle()
		local o = Out() local fd, fe = pct(math.max(Damage(o) * (Minions(o) or 1), 1e-9), math.max(d0, 1)), pct(o.TotalEHP or 0, math.max(e0, 1)) undo() Settle() for j, g in ipairs(L) do if g == MG then B.mainSocketGroup = j end end Settle()
		P("CHECK", math.abs(fd - d) < 0.1 and math.abs(fe - e) < 0.1 and "same" or "DIFFERENT", clean(x.id), string.format("%.2f", d), string.format("%.2f", fd), string.format("%.2f", e), string.format("%.2f", fe)) end end end
	local mine = {} for i, x in ipairs(T) do if x.on and not x.real and (x.kind == "support" or x.kind == "skill" or x.kind == "config") and i % of == share % of then mine[#mine + 1] = x end end
	for i = 1, #mine - 1, 2 do local a, b = mine[i], mine[i + 1] local env = both(a, b) if env then local d, e = gain(env) local u, v = a.on(), nil v = b.on() Settle() for j, g in ipairs(L) do if g == MG then B.mainSocketGroup = j end end Settle()
		local o = Out() local fd, fe = pct(math.max(Damage(o) * (Minions(o) or 1), 1e-9), math.max(d0, 1)), pct(o.TotalEHP or 0, math.max(e0, 1)) v() u() Settle() for j, g in ipairs(L) do if g == MG then B.mainSocketGroup = j end end Settle()
		P("CHECK", math.abs(fd - d) < 0.1 and math.abs(fe - e) < 0.1 and "same" or "DIFFERENT", "both: " .. clean(a.id) .. " + " .. clean(b.id), string.format("%.2f", d), string.format("%.2f", fd), string.format("%.2f", e), string.format("%.2f", fe)) end end
elseif MODE == "pairs" then local n = 0
	-- supports of one family cannot be linked together
	local function family(x) local t = {} if x.kind == "support" then for _, g in pairs(B.data.gems) do if g.name == x.name and g.gemFamily then for _, f in ipairs(type(g.gemFamily) == "table" and g.gemFamily or { g.gemFamily }) do t[f] = true end end end end return t end
	local function kin(a, b) local f = family(b) for k in pairs(family(a)) do if f[k] then return true end end return false end
	for line in io.lines(WHAT) do local a, b = line:match("^(.-)\t(.-)\r?$") a, b = BYID[a], BYID[b] n = n + 1
		if a and b and n % of == share % of and not (a.slot and a.slot == b.slot) and not kin(a, b) then local env, a, b = both(a, b)
			if env and env.player.output.TotalEHP then local d, e = gain(env) P("PAIR", a.id, b.id, string.format("%.3f", d), string.format("%.3f", e), clean(table.concat(how(env), ", "))) end end end
else local hit = {} for _, x in ipairs(T) do if x.name:lower() == WHAT:lower() then hit[#hit + 1] = x end end if #hit == 0 then for _, x in ipairs(T) do if x.name:lower():find(WHAT:lower(), 1, true) then hit[#hit + 1] = x end end end
	for i = 1, math.min(3, #hit) do local x = hit[i] local env, err = measure(x) P("== " .. (SIDE == "off" and "without " or "with ") .. x.name, x.kind, x.where or "") if x.text and x.text ~= "" then P(clean(x.text)) end if not env then P("could not be measured", clean(err)) else
		local d, e = gain(env) P(string.format("damage %+.1f%%  effective health %+.1f%%", d, e)) local a, g = diff(env)
		P("damage is the product of:") local f = factors(env.player.output) for k, v in ipairs(f) do P("  " .. v[1], string.format("%.4g -> %.4g", baseF[k][2], v[2]), string.format("%+.1f%%", pct(v[2], baseF[k][2]))) end
		P("moved:", table.concat(how(env), ", ")) if x.unread then P("PoB cannot read:", x.unread) end
		P("modifiers that arrive:") for j = 1, math.min(25, #a) do local m = a[j] P("  " .. m.who, tostring(m.m.name), tostring(m.m.type), valueOf(m.m.value), tostring(m.m.source or ""), #m.waits > 0 and "WAITS ON " .. table.concat(m.waits, ", ") or m.misfit and "not for this skill" or "") end
		P("modifiers that go:") table.sort(g) for j = 1, math.min(25, #g) do P("  " .. (g[j]:gsub("|", "\t"))) end end end
	if #hit == 0 then P("nothing here matches " .. WHAT) elseif #hit > 3 then P((#hit - 3) .. " more match; give more of the name") end end
