-- Verbs for writing a build from nothing. `pob.py new plan.lua` loads this, runs the plan, checks it and saves it.
LEVEL = tonumber(ARGS[4] ~= "" and ARGS[4]) TAKEN = {}   -- LEVEL comes from --level; TAKEN records the order points were spent
-- The scenario a plan sets is also the one it is checked and saved with.
local setConfig = SetConfig function SetConfig(t) CONFIG = t setConfig(t) end
local function took(n) if n.type ~= "Normal" then TAKEN[#TAKEN + 1] = n.dn .. " (" .. Used() .. ")" end end
function Budget() local quest = 0 for _, a in ipairs(B.acts) do if B.characterLevel >= a.level then quest = a.questPoints end end return B.characterLevel - 1 + quest + (Out().ExtraPoints or 0) end
function Used() local n, asc, _, _, a, b, c = B.spec:CountAllocNodes() return n - (a + b + c - math.max(a, b, c)), asc end
function Start(class, ascendancy, level)
	level = level or LEVEL or 90 B.characterLevelAutoMode = false B.characterLevel = level
	local id for i, c in pairs(B.spec.tree.classes) do if c.name == class then id = i end end assert(id, "no class " .. class)
	B.spec:SelectClass(id)
	if ascendancy then local a for i, c in pairs(B.spec.curClass.classes) do if c.name == ascendancy then a = i end end assert(a, class .. " has no ascendancy " .. ascendancy) B.spec:SelectAscendClass(a) end
	Refresh() Quests()
end
-- Takes the campaign rewards for this level. Pass choices for the ones that offer some: Quests{ ["Kaom's Lesson"] = 2 }
function Quests(choice) for id, n in pairs(B.spec.nodes) do if n.isQuestReward and QUESTS[n.dn] and QUESTS[n.dn][1] <= B.characterLevel then if not n.alloc then B.spec:AllocNode(n) end if choice and choice[n.dn] then B.spec:SwitchVariantNode(id, n.options[choice[n.dn]].effectId) end end end B.spec:BuildAllDependsAndPaths() Refresh() end
local ATTR = { Str = 1, Dex = 2, Int = 3 }
function Attribute(name) B.spec.attributeIndex = assert(ATTR[name], "Str, Dex or Int") end
-- shortest path to each notable, keystone, or node id, in order; set = 1, 2 or 3 spends weapon set points
function Path(list, set) for _, k in ipairs(type(list) == "table" and list or { list }) do
	local n = Node(k) B.spec.allocMode = set or 0 local before = Used() if not n.alloc then assert(n.path, "no path to " .. tostring(k)) B.spec:AllocNode(n) end B.spec.allocMode = 0 Refresh() assert(n.alloc, "no route to " .. tostring(k) .. (set and " for weapon set " .. set .. ": it cannot pass the other set's nodes, keystones or sockets" or "")) P("path", k, (Used() - before) .. " points") took(n) end end
-- Link these supports to a skill group that exists.
function Supports(name, list) local g = B.skillsTab.socketGroupList[Group(name)] for _, n in ipairs(list or {}) do g.gemList[#g.gemList + 1] = GEM(n) end B.skillsTab:ProcessSocketGroup(g) Refresh() end
-- A name may also be one option of a node that offers a choice, such as Pit Fighter in Formative Years. set = 1, 2 or 3 is for the free Weapon Masteries of Manifold Master.
function Ascend(list, set) for _, k in ipairs(list) do local n, pick for _, x in pairs(B.spec.nodes) do if x.ascendancyName == B.spec.curAscendClassName then
		if x.dn == k then n = x pick = nil elseif not n then for _, o in pairs(x.options or {}) do if (o.name or o.dn) == k then n, pick = x, o.effectId or o.id end end end end end
	assert(n, "no ascendancy node " .. k) if not n.alloc then B.spec.allocMode = set or 0 B.spec:AllocNode(n) B.spec.allocMode = 0 Refresh() end if pick then B.spec:SwitchVariantNode(n.id, pick) B.spec:BuildAllDependsAndPaths() Refresh() end assert(n.alloc or B.spec.allocNodes[n.id], "could not reach " .. k) end end
local function gem(name, level, quality)
	local d = Gem(name)
	local support = d.grantedEffect and d.grantedEffect.support
	if not level then level = 1 if not support then for l = 1, 20 do local x = d.grantedEffect.levels[l] if x and (x.levelRequirement or 0) <= B.characterLevel then level = l end end end end
	return { nameSpec = d.name, gemId = d.id, gemData = d, level = level, quality = quality or 0, enabled = true, enableGlobal1 = true, enableGlobal2 = true, count = 1, corruptLevel = 0, corrupted = false }
end
GEM = gem
-- Skill{ "Comet", "Support", ..., level = 19, quality = 20, set = 1 }: returns the group number
-- minion = a monster name or id for Summon Spectre and Tamed Companion; count = how many of the minion are out
function Skill(t) local g = { label = t.label or "", enabled = true, gemList = {}, set1 = (t.set or 1) == 1, set2 = (t.set or 2) == 2, set3 = (t.set or 3) == 3, mainActiveSkill = 1, mainActiveSkillCalcs = 1 }
	for i, name in ipairs(t) do g.gemList[i] = gem(name, i == 1 and t.level or nil, i == 1 and t.quality or 0) end
	g.gemList[1].count = t.count or 1
	if t.minion then local id = Monster(t.minion) local list = t[1] == "Summon Spectre" and B.spectreList or B.beastList if not isValueInArray(list, id) then table.insert(list, id) end g.gemList[1].skillMinion = id end
	table.insert(B.skillsTab.socketGroupList, g) B.skillsTab:ProcessSocketGroup(g) Refresh() return #B.skillsTab.socketGroupList end
-- by gem name, or by the number Skill returned. A spectre's group is renamed after its monster: "Spectre: Vaal Guard"
function Group(name) if type(name) == "number" then return name end if name == "Summon Squire" and SquireGroup() then return (SquireGroup()) end for i, g in ipairs(B.skillsTab.socketGroupList) do if g.gemList[1] and (g.gemList[1].nameSpec == name or g.gemList[1].gemData and g.gemList[1].gemData.name == name) then return i end end error("no group " .. name) end
-- part picks one part of a skill that has several, such as an explosion; minionSkill picks which of a minion's skills. `pob.py summary` lists both
function Main(name, skill, part, minionSkill) local i = Group(name) B.mainSocketGroup = i B.skillsTab.socketGroupList[i].mainActiveSkill = skill or 1
	MAIN = nil if part then local e = B.skillsTab.socketGroupList[i].gemList[1].gemData.grantedEffect assert(e.statSets and e.statSets[part], name .. " has no part " .. part) MAIN = { group = i, skill = e.id, statSet = part } end
	if minionSkill then MAIN = MAIN or { group = i } MAIN.minionSkill = minionSkill end Settle() end
-- Sequence("Tempest Flurry", { {1, 2}, {2, 1, 3}, {3} }): the true rate of an attack whose uses differ, such as a combo. Each entry is { part, uses, hits per use }.
-- PoB rates every part as if it were repeated alone. Read the gem's text for how often each comes and how many times it strikes.
function Sequence(name, steps) local was, group, time, sum = MAIN, B.mainSocketGroup, 0, 0
	for _, s in ipairs(steps) do Main(name, 1, s[1]) local o = Out() assert((o.Speed or 0) > 0, name .. " part " .. s[1] .. " has no speed") local t = (s[2] or 1) / o.Speed time = time + t sum = sum + Damage(o) * t * (s[3] or 1) end
	MAIN, B.mainSocketGroup = was, group Settle() P("sequence", name, math.floor(sum / time), string.format("a round takes %.2f s", time)) return sum / time end
-- METRIC = "AverageDamage" makes Grow and BestSupports judge one hit: use it when PoB cannot know the rate (triggered skills, long cooldowns)
local function dmg(o) return Damage(o, METRIC) * (METRIC and 1 or Uptime(o)) end
local function worth(o, b, w) return w * math.log(math.max(1, dmg(o)) / math.max(1, dmg(b))) + (1 - w) * math.log(math.max(1, o.TotalEHP or 1) / math.max(1, b.TotalEHP or 1)) end
-- The line of a support's text that says it spends or consumes something, or nil.
function Spends(name) local e = Gem(name).grantedEffect for _, ss in ipairs(e.statSets or {}) do local ok, text = pcall(function() return B.data.describeStats(calcLib.buildSkillInstanceStats({ level = 1, quality = 0 }, e, ss), ss.statDescriptionScope) end)
	for _, l in ipairs(ok and text or {}) do if l:find("Supported Skills? spend") or l:find("Supported Skills? Consume") then return (l:gsub("%s*\n%s*", " ")) end end end end
-- Try every support in one group and keep the best until it holds `total` supports. Judges PoB damage only.
-- opt.tier = 2 leaves out supports of a higher tier, which a low character cannot have yet.
-- opt.parts = { 2, 3 } adds up those parts of the skill, so a support that helps one and hurts another is judged fairly.
function BestSupports(name, total, opt) opt = opt or {} local part = MAIN and MAIN.statSet
	local function dmg(o) if not opt.parts then return Damage(o, METRIC) * (METRIC and 1 or Uptime(o)) end local s = 0 for _, p in ipairs(opt.parts) do MAIN.statSet = p Settle() s = s + Damage(Out(), METRIC) end MAIN.statSet = part Settle() return s end
	local g, avoid, old = B.skillsTab.socketGroupList[Group(name)], {}, B.mainSocketGroup for _, k in ipairs(opt.avoid or {}) do avoid[k] = true end
	local fam = function(n) return (n:gsub(" [IVX]+$", "")) end local pool = {} for _, d in pairs(B.data.gems) do local e = d.grantedEffect if e and e.support and not avoid[d.name] and not avoid[fam(d.name)] and (opt.lineage or not e.isLineage and not (d.tags and d.tags.lineage)) then local alone = (e.description or ""):find("no other Support") if (not opt.tier or (d.Tier or 0) <= opt.tier) and not (alone and total > 1) then pool[#pool + 1] = d.name end end end
	-- PoB pretends the last critical hit was 10 s ago, which maxes Inexorable Critical. Use this skill's own gap between them.
	Settle() local o, input = Out(), B.configTab.input if (input.SecondsSinceInevitableCrit or 10) == 10 and (o.CritChance or 0) > 0 and (o.Speed or 0) > 0 then input.SecondsSinceInevitableCrit = math.min(10, math.floor(100 / o.CritChance / o.Speed + 0.5)) B.configTab:BuildModList() end
	-- measure only supports that can attach to one of the group's skills
	local fits = {} for _, n in ipairs(pool) do local e = Gem(n).grantedEffect for _, a in ipairs(B.calcsTab.mainEnv.player.activeSkillList) do if a.socketGroup == g and calcLib.canGrantedEffectSupportActiveSkill(e, a) then fits[#fits + 1] = n break end end end if #fits > 0 then pool = fits end
	Settle() while #g.gemList - 1 < total do local base = dmg(Out()) local have, rank = {}, {} for _, x in ipairs(g.gemList) do have[fam(x.nameSpec)] = true end
		for _, n in ipairs(pool) do if not have[fam(n)] then local slot = #g.gemList + 1 g.gemList[slot] = gem(n) B.skillsTab:ProcessSocketGroup(g) Refresh() local v = dmg(Out()) g.gemList[slot] = nil if v > base * 1.002 then rank[#rank + 1] = { v / base * 100 - 100, n } end end end
		B.skillsTab:ProcessSocketGroup(g) Refresh() table.sort(rank, function(a, b) return a[1] > b[1] end) if not rank[1] then P("supports", name, "nothing else raises damage") break end
		-- PoB rates a support that costs Runic Ward or life you do not have as if it worked; take the next one
		local lacks = function() local n = 0 for _, l in ipairs(B.controls.warnings and B.controls.warnings.lines or {}) do if tostring(l):find("do not have enough") then n = n + 1 end end return n end local was = lacks()
		g.gemList[#g.gemList + 1] = gem(rank[1][2]) B.skillsTab:ProcessSocketGroup(g) Refresh()
		while lacks() > was and rank[2] do P("skipped", rank[1][2], "cannot pay its cost") avoid[rank[1][2]] = true table.remove(rank, 1) g.gemList[#g.gemList] = gem(rank[1][2]) B.skillsTab:ProcessSocketGroup(g) Refresh() end
		for i = #pool, 1, -1 do if avoid[pool[i]] then table.remove(pool, i) end end local alt = {} for i = 2, math.min(6, #rank) do alt[#alt + 1] = string.format("%s %+.0f%%", rank[i][2], rank[i][1]) end
		if opt.parts then pool = {} for i = 2, math.min(25, #rank) do pool[#pool + 1] = rank[i][2] end end   -- measuring several parts is slow, and the front runners barely change
		if Gem(rank[1][2]).tags.conditional then P("note", rank[1][2] .. " only works under a condition PoB assumes is met: " .. (Gem(rank[1][2]).grantedEffect.description or "read its text")) end
		local uses = Spends(rank[1][2]) if uses then P("note", rank[1][2] .. " uses something up, and PoB goes on counting it as there: " .. uses) end
		P("support", rank[1][2], string.format("%+.0f%%", rank[1][1]), "next: " .. table.concat(alt, ", ")) end end
-- What each persistent buff would add to the main skill, for spare Spirit. Lists those of at most `spirit` Spirit; adds none.
-- Attribute needs are not checked, and a buff PoB cannot price (remnants, triggers, minions) does not show.
function BestBuffs(spirit) Settle() local o = Out() local d0, e0, m0, list, have, L = Damage(o), o.TotalEHP or 0, o.ManaPerSecondCost or 0, {}, {}, B.skillsTab.socketGroupList
	for _, g in ipairs(L) do if g.gemList[1] then have[g.gemList[1].nameSpec] = true end end
	for _, d in pairs(B.data.gems) do local e = d.grantedEffect if e and not e.support and e.levels and e.skillTypes and e.skillTypes[SkillType.Persistent] and e.skillTypes[SkillType.HasReservation] and not have[d.name] then have[d.name] = true
		local x = gem(d.name) local lv = e.levels[x.level] or {} local cost = lv.spiritReservationFlat or 0 if cost > 0 and cost <= spirit and (lv.levelRequirement or 0) <= B.characterLevel then
			local n = #L + 1 L[n] = { label = "", enabled = true, gemList = { x }, set1 = true, set2 = true, set3 = true, mainActiveSkill = 1, mainActiveSkillCalcs = 1 }
			local ok = pcall(function() B.skillsTab:ProcessSocketGroup(L[n]) Settle() end) local q = Out()
			if ok then local a, b = (Damage(q) / math.max(1, d0) - 1) * 100, ((q.TotalEHP or 0) / math.max(1, e0) - 1) * 100 if a > 0.5 or b > 0.5 then list[#list + 1] = { math.max(a, b), d.name, cost, a, b, (q.ManaPerSecondCost or 0) - m0 } end end
			L[n] = nil Refresh() end end end
	Settle() table.sort(list, function(a, b) return a[1] > b[1] end) for i = 1, math.min(10, #list) do local r = list[i] P("buff", r[2], r[3] .. " Spirit", string.format("dps %+.0f%%  ehp %+.0f%%", r[4], r[5]), r[6] > 1 and string.format("costs %.0f more mana a second", r[6]) or "") end end
-- Damage that rests on a condition in a passive's text, biggest first. PoB may assume it is met: read each, and refuse those the build breaks.
function Assumed() Settle() local calc, base = Calc() local r = {}
	for _, n in pairs(B.spec.allocNodes) do local txt = table.concat(n.sd or {}, " ; ") local low = txt:lower() if low:find(" if ") or low:find(" while ") or low:find("recently") or low:find(" within ") or low:find(" against ") or low:find(" per ") or low:find("for each") or low:find(" when ") then
		local ok, q = pcall(calc, { removeNodes = { [n] = true } }) if ok and q.TotalEHP then local d = (Damage(base) / math.max(1, Damage(q)) - 1) * 100 if d > 0.3 then r[#r + 1] = { d, n.dn, txt } end end end end
	table.sort(r, function(a, b) return a[1] > b[1] end) for _, x in ipairs(r) do P("assumed", x[2], string.format("%+.0f%%", x[1]), x[3]) end end
-- Spend points greedily on the best gain per point. weight 1 = damage only, 0 = effective health only.
-- Returns the points it spent. opt: max = longest step (4, widened to 8 when nothing nearer helps), set = weapon set, keystones = true, avoid = { words in a node's name or text }
function Grow(points, weight, opt) opt = opt or {} local max, left = opt.max or 4, points
	local function banned(n) local d = Desc(n):lower() for _, k in ipairs(opt.avoid or {}) do if d:find(k:lower(), 1, true) then return true end end end
	local guess, turn = {}, 0 B.spec.allocMode = opt.set or 0
	-- a set's points may not pass the other set's nodes, so its route can be longer than n.path, or missing
	local route = function(n) return n.path and (opt.set and B.spec:GetEffectiveAllocationPath(n) or not opt.set and n.path) or nil end local way = {}
	while left > 0 do way = {} Settle() local calc, base = Calc() local list, best, score = {}, nil, 1e-6 turn = turn + 1
		for _, n in pairs(B.spec.nodes) do if OnTree(n) and not n.alloc and n.type ~= "Socket" and (n.type ~= "Keystone" or opt.keystones) and n.path and #n.path <= math.min(max, left) then way[n] = route(n) end if way[n] and #way[n] <= math.min(max, left) then
			local through = false for _, q in ipairs(way[n]) do through = through or q.type == "Keystone" and q ~= n or banned(q) end if not through then list[#list + 1] = n end end end
		-- gains change slowly, so most turns only re-measure the front runners and anything new
		if turn % 5 ~= 1 then local old, new = {}, {} for _, n in ipairs(list) do if guess[n.id] then old[#old + 1] = n else new[#new + 1] = n end end table.sort(old, function(x, y) return guess[x.id] / #way[x] > guess[y.id] / #way[y] end) for i = 1, math.min(25, #old) do new[#new + 1] = old[i] end list = new end
		for _, n in ipairs(list) do local s = {} for _, q in ipairs(way[n]) do s[q] = true end local ok, o = pcall(calc, { addNodes = s })
			if ok and o.TotalEHP then local v = worth(o, base, weight) guess[n.id] = v if v / #way[n] > score then best, score = n, v / #way[n] end end end
		if not best and turn % 5 ~= 1 then turn = 0 elseif not best and not opt.max and max < math.min(8, left) then max, turn = max + 2, 0 P("grow", "looking up to " .. max .. " points away")
		elseif not best then P("grow", "nothing within " .. max .. " points helps; " .. left .. " left") break
		else local c = #way[best] B.spec:AllocNode(best) assert(best.alloc, "could not take " .. best.dn) Refresh() left = left - c took(best) if best.type ~= "Normal" or opt.verbose then P("grow", c .. " pt", string.format("%.2f%% per point", score * 100), Desc(best)) end end
	end B.spec.allocMode = 0 return points - left end
-- Turn travel attribute nodes to whatever gems and gear still lack.
function FitAttributes() local names = { "Str", "Dex", "Int" }
	for _ = 1, 60 do Refresh() local o, need, spare = Out(), nil, nil
		for _, a in ipairs(names) do local gap = (o["Req" .. a] or 0) - (o[a] or 0) if gap > 0 and (not need or gap > need[2]) then need = { a, gap } end end
		if not need then return true end
		local done for _, n in pairs(B.spec.allocNodes) do if n.isAttribute then for _, a in ipairs(names) do if n.dn ~= need[1] and a ~= need[1] and (o[a] or 0) - (o["Req" .. a] or 0) >= 5 and B.spec:GetAttributeIndexForNodeId(n.id, n.dn) == ATTR[a] then B.spec:SwitchAttributeNode(n.id, ATTR[need[1]]) B.spec:BuildAllDependsAndPaths() done = true break end end end if done then break end end
		if not done then return false end
	end end
-- Can this rare exist? Every modifier must roll on the base, within a real tier, three per side.
local function shape(l) return (l:gsub("%(%-?[%d%.]+%-%-?[%d%.]+%)", "#"):gsub("%d+%.?%d*", "#"):lower()) end
local function nums(l) local t = {} for n in l:gmatch("%d+%.?%d*") do t[#t + 1] = tonumber(n) end return t end
local function tier(line, m) -- numbers of `line` against one tier's line
	if shape(line) ~= shape(m) then return false end local v, k = nums(line), 0
	local s2 = m:gsub("%((%-?[%d%.]+)%-(%-?[%d%.]+)%)", "<%1|%2>") local pos = 1
	while true do local a, b, lo, hi = s2:find("<(%-?[%d%.]+)|(%-?[%d%.]+)>", pos) local c, d, one = s2:find("(%d+%.?%d*)", pos) if not a and not c then return true end k = k + 1
		if a and a < c then if not v[k] or v[k] < tonumber(lo) or v[k] > tonumber(hi) then return false end pos = b + 1 else if v[k] ~= tonumber(one) then return false end pos = d + 1 end end end
function Rollable(it) local lines, side, need, bad, pool = {}, { Prefix = 0, Suffix = 0 }, 0, {}, {}
	for _, l in ipairs(it.explicitModLines) do lines[#lines + 1] = l.range and itemLib.applyRange(l.line, l.range, l.valueScalar) or l.line end
	for _, m in pairs(it.affixes or {}) do if side[m.type] then local w = 0 for i, k in ipairs(m.weightKey or {}) do if it.base.tags[k] or k == "default" then w = m.weightVal[i] break end end
		if w > 0 or (m.affix and m.affix:find("Essence")) then pool[#pool + 1] = m end end end
	table.sort(pool, function(a, b) return #a == #b and a.level < b.level or #a > #b end)
	local used, groups = {}, {}
	for _, m in ipairs(pool) do if #m > 0 and not groups[m.group] then local at = {} for i = 1, #m do for j, l in ipairs(lines) do if not used[j] and tier(l, m[i]) then at[i] = j break end end end
		if #at == #m then for _, j in ipairs(at) do used[j] = true end groups[m.group] = true side[m.type] = side[m.type] + 1 need = math.max(need, m.level) end end end
	for j, l in ipairs(lines) do if not used[j] then bad[#bad + 1] = l end end return side, need, bad end
-- What one more modifier would add to the item in `slot`, best first: every kind it can roll up to item level `level`, at the middle of its best tier.
-- "have" marks a kind already on it. Works on jewels too. Look here before deciding what a slot is for.
local function plain(l) return (l:gsub("[%d%.%(%)%-]+", "#")) end
-- Every kind of modifier the item can roll, at the best tier `level` allows, and the kinds already on it. pool is another of PoB's modifier lists, such as B.data.itemMods.Desecrated.
function Affixes(it, level, pool) local best, taken = {}, {}
	pool = pool or it.affixes or {} for _, id in ipairs(Sorted(pool)) do local m = pool[id] if (m.type == "Prefix" or m.type == "Suffix") and m[1] then for _, l in ipairs(it.explicitModLines) do if plain(l.line) == plain(m[1]) and not (m[2] and #it.explicitModLines == 1) then taken[m.group or ""] = true end end
		if (m.level or 0) <= level then local w = 0 for i, k in ipairs(m.weightKey or {}) do if it.base.tags[k] or k == "default" then w = m.weightVal[i] break end end
			local key = (m.group or "") .. plain(m[1]) if w > 0 and (not best[key] or m.level > best[key].level) then best[key] = m end end end end return best, taken end
local function ranked(slot, level, roll, pool) local it = assert(Worn(slot), "nothing in " .. slot) local raw, calc, base = it:BuildRaw(), Calc() local list = {} local best, taken = Affixes(it, level, pool)
	for _, k in ipairs(Sorted(best)) do local m, lines = best[k], {} for i = 1, 4 do if m[i] then lines[#lines + 1] = itemLib.applyRange(m[i], roll) end end
		local ok, q = pcall(function() return calc({ repSlotName = slot, repItem = Item(raw .. "\n" .. table.concat(lines, "\n")) }) end)
		if ok and q and q.TotalEHP then local d, e = Delta(q, base) if d > 0.3 or e > 0.3 then list[#list + 1] = { math.max(d, e), m, lines, d, e, taken[m.group or ""] } end end end
	table.sort(list, function(a, b) if a[1] == b[1] then return a[2][1] < b[2][1] end return a[1] > b[1] end) return list, raw end
-- BestMods("Weapon 1", 82, 8, "Desecrated") ranks a special pool instead: what a bone can add. Names: the keys of B.data.itemMods.
function BestMods(slot, level, n, pool) local list = ranked(slot, level, 0.5, pool and assert(B.data.itemMods[pool], "no modifier pool " .. pool))
	for i = 1, math.min(n or 12, #list) do local r = list[i] P("mod", slot, r[2].type, "level " .. r[2].level, string.format("dps %+.0f%%  ehp %+.0f%%", r[4], r[5]), table.concat(r[3], " / "), r[6] and "have" or "") end end
-- Fill an item's open prefixes and suffixes with what helps most. Write resistances, Spirit and attributes on it first; they are needs, not gains.
-- weight is how much damage counts against effective health, 0 to 1. roll is where in the tier it lands, 0.5 by default.
-- lines = 4 stops at four modifiers in all, which is what a good found or lightly crafted rare has: the rest count as dead.
function Fill(slot, level, opt) opt = opt or {} local w, most = opt.weight or 0.7, Worn(slot).type == "Jewel" and 2 or 3
	for _ = 1, 6 do local side = Rollable(Worn(slot)) if opt.lines and side.Prefix + side.Suffix >= opt.lines then break end local list, raw = ranked(slot, level, opt.roll or 0.5) local best, score = nil, 0.2
		for _, r in ipairs(list) do local v = r[4] * w + r[5] * (1 - w) if not r[6] and side[r[2].type] < most and v > score then best, score = r, v end end
		if not best then break end Put(slot, raw .. "\n" .. table.concat(best[3], "\n")) Settle() P("fill", slot, string.format("dps %+.0f%%  ehp %+.0f%%", best[4], best[5]), table.concat(best[3], " / ")) end end
-- Rank the ordinary bases of the worn item's kind that this level can wear, with the same modifiers on each. both = the other hand's slot, to swap the pair.
function BestBases(slot, n, both) Settle() local old, was = Worn(slot), { Worn(slot):BuildRaw(), both and Worn(both):BuildRaw() } local now, list, seen = Out(), {}, {} local d0, e0 = Damage(now), now.TotalEHP or 0
	local function wear(name) for i, s in ipairs{ slot, both } do Put(s, (was[i]:gsub("\n" .. old.baseName:gsub("%p", "%%%0") .. "\n", "\n" .. name .. "\n", 1):gsub("\nLevelReq: %d+", "", 1))) end Settle() end
	for id, b in pairs(B.data.itemBases) do local name = b.name or id if b.type == old.type and b.subType == old.base.subType and not b.hidden and not seen[name] and not name:find("^Runeforged") and (b.req and b.req.level or 0) <= B.characterLevel and pcall(wear, name) then seen[name] = true local o = Out()
		list[#list + 1] = { name, (Damage(o) / math.max(1, d0) - 1) * 100, ((o.TotalEHP or 0) / math.max(1, e0) - 1) * 100, b.req and b.req.level or 0 } end end
	wear(old.baseName) table.sort(list, function(a, b) if a[2] == b[2] then if a[3] == b[3] then return a[1] < b[1] end return a[3] > b[3] end return a[2] > b[2] end)
	for i = 1, math.min(n or 5, #list) do local r = list[i] P("base", slot, r[1], string.format("dps %+.0f%%  ehp %+.0f%%", r[2], r[3]), "level " .. r[4], r[1] == old.baseName and "worn" or "") end return list end
-- Spend up to `points` on the nearest jewel sockets and fill each with a rare jewel made by Fill. base is Ruby, Emerald or Sapphire.
function Jewels(points, base, opt) local stop, text = Used() + points, nil
	while true do local best for _, n in pairs(B.spec.nodes) do if n.type == "Socket" and OnTree(n) and not n.alloc and n.path and B.itemsTab.slots["Jewel " .. n.id] and #n.path <= math.min(stop, Budget()) - Used() and (not best or #n.path < #best.path or #n.path == #best.path and n.id < best.id) then best = n end end
		if not best then return end Path{ best.id } local slot = "Jewel " .. best.id
		if text then Put(slot, text) else Put(slot, "Rarity: RARE\nPlan Jewel\n" .. base .. "\nImplicits: 0") Settle() Fill(slot, 82, opt) text = Worn(slot):BuildRaw() end end end
-- Equip a unique by name, at the middle of its rolls.
function Unique(slot, name) for _, group in pairs(B.data.uniques) do if type(group) == "table" then for _, raw in ipairs(group) do if type(raw) == "string" and raw:match("^%s*([^\n]+)") == name then Put(slot, "Rarity: UNIQUE\n" .. raw) return end end end end error("no unique " .. name) end
-- Try every unique in each slot against what is worn there, best first. `short` is the resistance the swap leaves to find elsewhere.
-- PoB cannot price an effect it does not read, so those are listed by name under `text`: read them.
function BestUniques(slots, n) Settle() local calc, base = Calc() local els = { "Fire", "Cold", "Lightning" } local function gap(o) local s = {} for _, e in ipairs(els) do local v = 75 - (o[e .. "Resist"] or 0) if v > 0 then s[#s + 1] = v .. " " .. e:lower() end end return table.concat(s, ", ") end
	for _, slot in ipairs(slots or { "Weapon 1", "Helmet", "Body Armour", "Gloves", "Boots", "Belt", "Amulet", "Ring 1", "Ring 2" }) do local list, text, seen = {}, {}, {}
		for _, group in pairs(B.data.uniques) do if type(group) == "table" then for _, raw in ipairs(group) do if type(raw) == "string" then local ok, it = pcall(Item, "Rarity: UNIQUE\n" .. raw)
			if ok and it and it.base and not seen[it.title or it.name] and (it.requirements and it.requirements.level or 0) <= B.characterLevel and B.itemsTab:IsItemValidForSlot(it, slot) then local name = it.title or it.name seen[name] = true
				local good, q = pcall(calc, { repSlotName = slot, repItem = it }) if good and q and q.TotalEHP then local d, e = Delta(q, base) list[#list + 1] = { d, name, e, gap(q) } end
				for _, l in ipairs(it.explicitModLines) do if l.extra and #l.extra > 0 then text[#text + 1] = name break end end end end end end end
		table.sort(list, function(a, b) if a[1] == b[1] then return a[2] < b[2] end return a[1] > b[1] end) table.sort(text)
		for i = 1, math.min(n or 5, #list) do local r = list[i] P("unique", slot, r[2], string.format("dps %+.0f%%  ehp %+.0f%%", r[1], r[3]), r[4] ~= "" and "short " .. r[4] or "") end P("text", slot, table.concat(text, ", ")) end end
-- Anoint the amulet with the notable that helps most, of those not taken. Pass avoid as for Grow.
function Anoint(opt) opt = opt or {} local w, calc, base, r = opt.weight or 0.7, nil, nil, {} Settle() calc, base = Calc()
	for _, n in pairs(B.spec.nodes) do if n.type == "Notable" and OnTree(n) and not n.alloc and n.recipe then local no, txt = false, (n.dn .. " " .. table.concat(n.sd or {}, " ")):lower() for _, a in ipairs(opt.avoid or {}) do no = no or txt:find(a:lower(), 1, true) end
		if not no then local ok, q = pcall(calc, { addNodes = { [n] = true } }) if ok and q.TotalEHP then local d, e = Delta(q, base) r[#r + 1] = { d * w + e * (1 - w), n.dn, d, e } end end end end
	table.sort(r, function(a, b) if a[1] == b[1] then return a[2] < b[2] end return a[1] > b[1] end) for i = 1, math.min(5, #r) do P("anoint", r[i][2], string.format("dps %+.0f%%  ehp %+.0f%%", r[i][3], r[i][4])) end
	if r[1] then Put("Amulet", (Worn("Amulet"):BuildRaw():gsub("Implicits: (%d+)", function(n) return "Implicits: " .. (n + 1) .. "\n{enchant}Allocates " .. r[1][2] end, 1))) Settle() end end
-- Endgame pieces a plan tends to forget. Called by Check from level 80.
local function unfinished(o) local function todo(...) P("unfinished", ...) end
	for _, k in ipairs{ "Weapon 1", "Weapon 2", "Helmet", "Body Armour", "Gloves", "Boots", "Amulet", "Ring 1", "Ring 2", "Belt" } do local it = Worn(k) if not it then if k ~= "Weapon 2" then todo(k, "empty") end
		elseif it.rarity == "RARE" and it.affixes and it.base then local side = Rollable(it) local p, x = 3 - side.Prefix, 3 - side.Suffix if p > 0 or x > 0 then todo(k, "open prefixes " .. math.max(p, 0) .. ", open suffixes " .. math.max(x, 0)) end
			if (it.base.weapon or it.base.armour) and #(it.runeModLines or {}) == 0 then todo(k, "no runes") end end end
	local am = Worn("Amulet") if am and not am:BuildRaw():find("Allocates") then todo("Amulet", "no anoint") end
	local jewels = 0 for id in pairs(B.spec.allocNodes) do if B.spec.nodes[id] and B.spec.nodes[id].type == "Socket" then jewels = jewels + 1 if not Worn("Jewel " .. id) then todo("Jewel " .. id, "empty socket") end end end if jewels == 0 then todo("jewels", "no sockets taken") end
	local m = B.skillsTab.socketGroupList[B.mainSocketGroup] if m then if (m.gemList[1].quality or 0) < 20 then todo(m.gemList[1].nameSpec, "no gem quality") end if #m.gemList < 6 then todo(m.gemList[1].nameSpec, 6 - #m.gemList .. " support slots free") end end
	local life, hit = B.data.monsterLifeTable[82] or 0, (o.AverageDamage or 0) P("clear", "radius " .. (o.AreaOfEffectRadiusMetres and o.AreaOfEffectRadiusMetres .. " m" or "none"), "chains " .. (o.ChainMax or 0), string.format("one use is %.1f ordinary monsters of level 82", hit / math.max(1, life)), CYCLE and (CYCLE.pause or 0) > 0 and string.format("a full cycle takes %.1f s", CYCLE.uses / math.max(0.01, o.Speed or 0) + CYCLE.pause) or "")
	if (o.SpiritUnreserved or 0) >= 30 then todo("Spirit", o.SpiritUnreserved .. " spare: try BestBuffs") end
	local over = {} for _, e in ipairs{ "Fire", "Cold", "Lightning" } do local x = o[e .. "ResistOverCap"] or 0 if x >= 25 then over[#over + 1] = e:lower() .. " " .. math.floor(x) end end
	if #over > 0 then todo("resistances", "past the cap by " .. table.concat(over, ", ") .. ": each 25 or more is a modifier that could do something else") end
	if (o.CritChance or 0) >= 15 and not B.configTab.input.conditionCritRecently then todo("config", "crits often, but conditionCritRecently is off, so PoB pays for bonuses that need no recent crit") end
	if not MANA and (o.ManaPerSecondCost or 0) > 2 * (o.ManaRegenRecovery or 0) then todo("mana", "no MANA set, so damage assumes casts nobody can pay for") elseif MANA and Fuel(o) < 0.99 then P("note", string.format("mana pays for %.0f%% of the casts, and the damage is cut to match", Fuel(o) * 100)) end
	if not CYCLE then P("note", "no CYCLE set: right only if the main skill is used nonstop, and every use is the same (see Sequence)") end end
function Check() Settle() local o, bad = Out(), 0 local function no(...) bad = bad + 1 P("PROBLEM", ...) end
	local used, asc = Used() P("points", used .. " of " .. Budget(), "ascendancy " .. asc .. " of 8")
	if used > Budget() then no("too many passive points", used - Budget()) elseif used < Budget() then P("note", Budget() - used .. " passive points unspent") end
	if asc > 8 then no("too many ascendancy points", asc) elseif asc < 8 then P("note", 8 - asc .. " ascendancy points unspent") end
	for _, a in ipairs({ "Str", "Dex", "Int" }) do if (o["Req" .. a] or 0) > (o[a] or 0) then no(a .. " " .. (o[a] or 0) .. ", needs " .. o["Req" .. a]) end end
	P("spirit", "total " .. (o.Spirit or 0), "unreserved " .. (o.SpiritUnreserved or 0), "PoB's reservation count is approximate") if (o.SpiritUnreserved or 0) < 0 then P("note", "Spirit looks short by " .. -o.SpiritUnreserved .. ": add the reservations by hand") end
	for _, e in ipairs({ "Fire", "Cold", "Lightning" }) do local v = o[e .. "Resist"] or 0 if v < 75 then if B.characterLevel >= 65 then no(e .. " resistance " .. v .. "%") else P("note", e .. " resistance " .. v .. "%") end end end
	for name in pairs(B.itemsTab.slots) do local it = Worn(name) if it and it.requirements and (it.requirements.level or 0) > B.characterLevel then no(name .. " needs level " .. it.requirements.level) end
		if it and it.rarity == "RARE" and it.affixes and it.base and it.type ~= "Jewel" then local side, need, odd = Rollable(it) P("item", name, it.name, side.Prefix .. " prefixes " .. side.Suffix .. " suffixes", "needs item level " .. need)
			if side.Prefix > 3 or side.Suffix > 3 then no(name .. " has too many modifiers on one side") end for _, l in ipairs(odd) do no(name .. " cannot roll normally (desecrated, corrupted, boosted by catalysts, or invented): " .. l) end end end
	for i, g in ipairs(B.skillsTab.socketGroupList) do local s = {} for _, x in ipairs(g.gemList) do if s[x.nameSpec] then no("group " .. i .. " has " .. x.nameSpec .. " twice") end s[x.nameSpec] = true
		local d = x.gemData if d and not d.grantedEffect.support and not g.source and (d.Tier or 0) > (x.level or 0) then no(x.nameSpec .. " is a tier " .. d.Tier .. " gem, so level " .. x.level .. " of it does not exist") end
		if x.gemData and x.gemData.grantedEffect.support and x.displayEffect == nil and x.supportEffect and x.supportEffect.isSupporting and next(x.supportEffect.isSupporting) == nil then no("group " .. i .. ": " .. x.nameSpec .. " supports nothing here") end end end
	local w = B.controls.warnings and B.controls.warnings.lines or {} for _, l in ipairs(w) do no("PoB: " .. StripEscapes(tostring(l))) end
	if B.characterLevel >= 80 then unfinished(o) end
	local cost, back = ManaSpent(o), o.ManaRegenRecovery or 0 if cost > back then P("note", string.format("mana: costs %.0f a second, regenerates %.0f, so a full pool lasts %.1f s. Remnants, leech, flasks and pauses must cover the rest", cost, back, (o.Mana or 0) / (cost - back))) end
	if #TAKEN > 0 then P("order (points spent)", table.concat(TAKEN, " > ")) end
	local e = B.calcsTab.mainEnv.player.mainSkill if not e or dmg(o) == 0 then no("the main skill does no damage: wrong weapon, or PoB cannot model it") else for _, k in ipairs({ "disableReason" }) do if e[k] then no(e[k]) end end end
	P(bad == 0 and "LEGAL" or "NOT LEGAL: " .. bad .. " problem(s)", Line(o)) return bad == 0 end
