-- pob.py lookup: search the game data Path of Building ships with
local kind, text, full, limit = ARGS[1], ARGS[2]:lower(), ARGS[3] == "full", tonumber(ARGS[4])
local D, hits = B.data, {}
local function clean(s)
	s = tostring(s):gsub("%[([^%]|]+)|([^%]]+)%]", "%2"):gsub("%[([^%]]+)%]", "%1")
	return (s:gsub("%^x%x%x%x%x%x%x", ""):gsub("%^%d", ""):gsub("%s*\n%s*", " / "))
end
local function add(k, name, body, deep) hits[#hits + 1] = { k = k, name = clean(name), body = clean(body or ""), deep = deep } end
local function keys(t) local r = {} for k, v in pairs(t or {}) do if v then r[#r + 1] = tostring(k) end end table.sort(r) return table.concat(r, " ") end
local function lines(t) local r = {} for _, l in ipairs(t or {}) do r[#r + 1] = tostring(l) end return table.concat(r, " ; ") end
local function flat(t) local r = {} for k, v in pairs(t or {}) do if type(v) ~= "table" then r[#r + 1] = k .. " " .. tostring(v) end end table.sort(r) return table.concat(r, ", ") end
local function want(k) return kind == "any" or kind == k end
local function mod(id)
	for _, set in pairs(D.itemMods) do if set[id] then return lines(set[id]) .. " (" .. (set[id].type or "?") .. ", level " .. (set[id].level or "?") .. ")" end end
	return tostring(id)
end

if want("keyword") then
	for _, v in pairs(LoadModule("Data/KeywordPopups")) do if v.name then add("keyword", v.name, v.description) end end
end

if want("gem") or want("support") then
	for _, g in pairs(D.gems) do
		local ge = g.grantedEffect
		local k = ge and (ge.support and "support" or "gem")
		if ge and want(k) then
			add(k, g.name, (ge.description or "") .. " {" .. keys(g.tags) .. "}", function()
				local lv = ge.support and 1 or 20
				local r = { "tier " .. (g.Tier or "?") .. ", attribute weight str/dex/int " .. (g.reqStr or 0) .. "/" .. (g.reqDex or 0) .. "/" .. (g.reqInt or 0) .. ", shown at gem level " .. lv }
				local l = ge.levels and ge.levels[lv]
				if l then r[#r + 1] = flat(l) for c, v in pairs(l.cost or {}) do r[#r + 1] = "cost " .. c .. " " .. v end end
				for _, ss in ipairs(ge.statSets or {}) do
					local ok, ds = pcall(function() return D.describeStats(calcLib.buildSkillInstanceStats({ level = lv, quality = 0 }, ge, ss), ss.statDescriptionScope) end)
					if ss.label then r[#r + 1] = "-- " .. ss.label end
					for _, x in ipairs(ok and ds or {}) do r[#r + 1] = x end
				end
				return r
			end)
		end
	end
end

-- keep only the current version of a unique
local function unique(raw)
	local all, names = {}, {}
	for l in (raw .. "\n"):gmatch("(.-)\n") do
		if l:find("%S") then all[#all + 1] = l local v = l:match("^Variant: (.+)") or l:match("^Version: (.+)") if v then names[#names + 1] = v end end
	end
	local cur = #names
	for i, v in ipairs(names) do if v:find("Current") then cur = i end end
	local out = {}
	for i = 2, #all do
		local l = all[i]
		local vs = l:match("{version:([%d,]+)}") or l:match("{variant:([%d,]+)}")
		local keep = not vs
		for n in (vs or ""):gmatch("%d+") do if tonumber(n) == cur then keep = true end end
		if keep and not l:find("^Variant:") and not l:find("^Version:") and not l:find("^Implicits:") then
			l = l:gsub("unique{([^}]*)}", "%1"):gsub("normal{([^}]*)}", "(%1)"):gsub("{[%a_]+:[^}]*}", "")
			out[#out + 1] = l
		end
	end
	return all[1], table.concat(out, " | ")
end
if want("unique") then
	for slot, list in pairs(D.uniques) do for _, raw in ipairs(list) do if type(raw) == "string" then local n, b = unique(raw) add("unique", n, slot .. " | " .. b) end end end
end

if want("base") then
	for _, b in pairs(D.itemBases) do
		local st = {}
		for _, k in ipairs({ "weapon", "armour", "flask", "charm" }) do if b[k] then st[#st + 1] = flat(b[k]) end end
		add("base", b.name or "?", (b.type or "") .. " | requires " .. flat(b.req) .. " | " .. table.concat(st, ", ") .. " | " .. lines(b.implicitLines) .. " | tags " .. keys(b.tags))
	end
end

if want("rune") then
	for name, slots in pairs(LoadModule("Data/ModRunes")) do
		local r, lv = {}, 0
		for s, m in pairs(slots) do if type(m) == "table" then lv = m.levelReq or lv r[#r + 1] = s .. ": " .. lines(m) .. (m.limit and " (limit " .. m.limit .. ")" or "") end end
		table.sort(r) add("rune", name, "level " .. lv .. " | " .. table.concat(r, " | "))
	end
end

if want("essence") then
	for _, x in pairs(D.essences) do
		local by, r = {}, {}
		for c, id in pairs(x.mods) do by[id] = by[id] or {} table.insert(by[id], c) end
		for id, cs in pairs(by) do table.sort(cs) r[#r + 1] = mod(id) .. " on " .. table.concat(cs, ", ") end
		table.sort(r) add("essence", x.name, table.concat(r, " | "))
	end
end

if want("emotion") then
	for _, x in pairs(LoadModule("Data/LiquidEmotions")) do
		local r = {}
		for j, id in pairs(x.mods or {}) do for _, y in pairs(type(id) == "table" and id or { id }) do r[#r + 1] = j .. ": " .. mod(y) end end
		table.sort(r) add("emotion", x.name, table.concat(r, " | "))
	end
end

if want("affinity") then for n, x in pairs(D.affinities or {}) do add("affinity", n, lines(x)) end end
if want("charm") then for n, x in pairs(D.charmEmpowerments or {}) do add("charm", n, lines(x)) end end

if want("passive") then
	for _, n in pairs(B.spec.nodes) do
		if n.dn and n.type ~= "Normal" and n.sd and #n.sd > 0 then
			local need = {}
			for _, id in ipairs(n.unlockConstraint and n.unlockConstraint.nodes or {}) do need[#need + 1] = B.spec.nodes[id] and B.spec.nodes[id].dn or tostring(id) end
			add("passive", n.dn, (n.ascendancyName and n.ascendancyName .. " " or "") .. (n.type or "") .. " " .. n.id .. " | " .. lines(n.sd) .. (n.recipe and " | anoint: " .. table.concat(n.recipe, ", ") or "") .. (#need > 0 and " | opens after: " .. table.concat(need, " + ") or ""))
		end
	end
end

if want("area") then
	for _, a in pairs(D.worldAreas) do
		if a.name then add("area", a.name, "level " .. tostring(a.level) .. (a.bossVarieties and " | bosses: " .. table.concat(a.bossVarieties, ", ") or "") .. " | " .. (a.description or "")) end
	end
end

if want("quest") then
	for _, n in pairs(B.spec.nodes) do if n.isQuestReward then
		local r, lv = {}, QUESTS[n.dn]
		for _, o in ipairs(n.options or {}) do r[#r + 1] = o.dn .. ": " .. lines(o.sd) lv = lv or QUESTS[o.dn] end
		add("quest", n.dn, (#r > 0 and "choose one: " .. table.concat(r, " / ") or lines(n.sd)) .. (lv and " | " .. lv[2] .. ", area level " .. lv[1] or ""))
	end end
end

-- exact name, then name contains, then text contains
local found, seen = {}, {}
for _, h in ipairs(hits) do
	local n, id = h.name:lower(), h.k .. h.name .. h.body
	h.s = n == text and 0 or n:find(text, 1, true) and 1 or h.body:lower():find(text, 1, true) and 2 or nil
	if h.s and not seen[id] then seen[id] = true found[#found + 1] = h end
end
table.sort(found, function(a, b) if a.s ~= b.s then return a.s < b.s end if a.k ~= b.k then return a.k < b.k end if a.name ~= b.name then return a.name < b.name end return a.body < b.body end)
local cut = 0
for i = 1, math.min(#found, limit) do
	local h = found[i]
	local long, body = full or h.s == 0 or #found <= 5, h.body
	if not long and #body > 220 then body = body:sub(1, 220) .. " ..." cut = cut + 1 end
	P(h.k, h.name, body)
	if h.deep and long then for _, l in ipairs(h.deep()) do P("    " .. clean(l)) end end
end
if #found == 0 then P("nothing matches '" .. ARGS[2] .. "' in " .. kind) end
if #found > limit then P("... " .. (#found - limit) .. " more: narrow the text, or pass --kind / --limit") end
if cut > 0 then P("(" .. cut .. " shortened: pass --full)") end
