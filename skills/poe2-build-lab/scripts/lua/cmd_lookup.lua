-- pob.py lookup: search the game data Path of Building ships with
local kind, text, full, limit = ARGS[1], ARGS[2]:lower(), ARGS[3] == "full", tonumber(ARGS[4])
local gemLevel, D, hits = tonumber(ARGS[5]), B.data, {}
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
				local lv = ge.support and 1 or gemLevel
				if not (ge.levels and ge.levels[lv]) then return { "no data for gem level " .. lv .. "; levels go up to " .. #(ge.levels or {}) } end
				local r = { "tier " .. (g.Tier or "?") .. ", attribute weight str/dex/int " .. (g.reqStr or 0) .. "/" .. (g.reqDex or 0) .. "/" .. (g.reqInt or 0) .. ", shown at gem level " .. lv }
				local l = ge.levels and ge.levels[lv]
				if l then r[#r + 1] = flat(l) for c, v in pairs(l.cost or {}) do r[#r + 1] = "cost " .. c .. " " .. v end end
				for _, ss in ipairs(ge.statSets or {}) do
					local ok, ds = pcall(function() return D.describeStats(calcLib.buildSkillInstanceStats({ level = lv, quality = 0 }, ge, ss), ss.statDescriptionScope) end)
					-- a part can have its own damage multiplier, which may grow faster than the gem's
					local own = flat((function() local t = {} for k, v in pairs(ss.levels and ss.levels[lv] or {}) do if type(k) == "string" and k ~= "actorLevel" then t[k] = v end end return t end)())
					if ss.label then r[#r + 1] = "-- " .. ss.label .. (own ~= "" and " | " .. own or "") end
					for _, x in ipairs(ok and ds or {}) do r[#r + 1] = x end
				end
				return r
			end)
		end
	end
end

if want("spectre") then
	for id, m in pairs(D.spectres) do local s = {} for _, k in ipairs(m.skillList or {}) do local g = D.skills[k] s[#s + 1] = g and g.name or k end
		add("spectre", m.name, string.format("id %s | %s Spirit as a spectre, %s%% as a companion | life x%s, damage x%s, attack time %s | skills: %s", id:match("[^/]+$"), m.spectreReservation or "?", m.companionReservation or "?", m.life or "?", m.damage or "?", m.attackTime or "?", table.concat(s, ", "))) end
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
		for _, k in ipairs({ "weapon", "armour", "flask", "charm" }) do if b[k] then st[#st + 1] = flat(b[k]) if b[k].buff then st[#st + 1] = "while active: " .. table.concat(b[k].buff, "; ") end end end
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
		table.sort(r) add("essence", x.name, #r > 0 and table.concat(r, " | ") or "gives no modifier of its own here; read its tooltip")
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
if want("charm") then for n, x in pairs(D.charmEmpowerments or {}) do add("charm", n, "worn with Pragmatism, which disables the charm itself: " .. lines(x)) end end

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

-- crafting currency: the game data has the names, our crafting page has what they do
local function words(s, skip) local r = {} for w in s:gsub("'s?%f[%W]", ""):gmatch("%a+") do w = w:lower():gsub("s$", "") if not (skip or {})[w] then r[#r + 1] = w end end return r end
if want("currency") then
	local rows, section, open, head = {}, "", false, nil
	for l in ((ARGS[6] or "") .. "\n"):gmatch("(.-)\r?\n") do
		if l:find("^## ") then section = l:sub(4):gsub("%s*%[.*", "") open = section ~= "Contents"
		elseif not l:find("^%s*|") then head = nil
		elseif not head then
			head = {} for c in l:gmatch("|([^|]*)") do head[#head + 1] = c:match("^%s*(.-)%s*$") end
			l = ""
		elseif #head > 3 then   -- the last cell is empty: three columns or more need their headings
			local i = 0 l = l:gsub("|([^|]*)", function(c) i = i + 1 return "| " .. (head[i] or "") .. c end)
		end
		if open and l:find("%a") and not l:find("^## ") then
			local has = {} for _, w in ipairs(words(l)) do has[w] = true end
			rows[#rows + 1] = { text = l:gsub("^[%s|%-]+", ""):gsub("[%s|]+$", ""):gsub("%*%*", ""):gsub("%s+|%s+", ": "):gsub("%[([^%]]+)%]%([^)]+%)", "%1"):gsub("%[([%a ]+)%]", "(%1)"), section = section, has = has }
		end
	end
	local skip = { omen = true, of = true, the = true, orb = true, bloodvial = true }
	local function about(name)
		local ws, all, any = words(name, skip), {}, {}
		for _, r in ipairs(rows) do
			local n = 0 for _, w in ipairs(ws) do if r.has[w] then n = n + 1 end end
			if #ws > 0 and n == #ws then all[#all + 1] = r elseif n > 0 then any[#any + 1] = r end
		end
		return all, any
	end
	local quality = { Defences = "defence" }
	for id, name in pairs(LoadModule("Data/CurrencyNames")) do
		id = id:match("([^/]+)$")
		local on, of = id:match("^Currency(Jewel%a-)Quality(%a+)$")
		if on then add("currency", name, "adds quality to " .. (quality[of] or of:lower()) .. " modifiers on " .. (on == "Jewel" and "jewels" or "rings and amulets"))
		elseif id:find("^AbyssalBenchTicket") or id:find("^ConquerorsReforge") or id:find("^CurrencyArcaneFlux") or id:find("^CurrencyVerisiumAlloy") then
			local all, any = about(name)
			local r = {} for _, x in ipairs(#all > 0 and all or any) do r[#r + 1] = x.text end
			if id:find("Alloy") then r = { "replaces a random modifier with a set one; read its tooltip for which" } end
			if #r > 0 then add("currency", name, table.concat(r, " / ")) hits[#hits].named = true end
		end
	end
	-- omens and orbs have no entry of their own, so show the lines that hold every word
	local known for _, h in ipairs(hits) do known = known or h.named and h.name:lower() == text end
	for _, r in ipairs(known and {} or (about(text))) do add("currency", r.section, r.text) hits[#hits].s = 3 end
end

-- exact name, then name contains, then text contains
local found, seen = {}, {}
for _, h in ipairs(hits) do
	local n, id = h.name:lower(), h.k .. h.name .. h.body
	h.s = h.s or n == text and 0 or n:find(text, 1, true) and 1 or not h.named and h.body:lower():find(text, 1, true) and 2 or nil
	if h.s and not seen[id] then seen[id] = true found[#found + 1] = h end
end
-- nothing: accept the words in any order, then names spelled almost the same
if #found == 0 then
	local need = {} for w in text:gmatch("%w+") do if #w > 1 then need[#need + 1] = w end end
	for _, h in ipairs(#need > 1 and hits or {}) do
		local all, id = (h.name .. " " .. h.body):lower(), h.k .. h.name .. h.body
		local ok = true for _, w in ipairs(need) do ok = ok and all:find(w, 1, true) end
		if ok and not seen[id] then seen[id] = true h.s = 4 found[#found + 1] = h end
	end
	if #found > 0 then P("no exact match for '" .. ARGS[2] .. "'; these hold every word:") end
end
if #found == 0 and #text > 4 and #text < 40 then
	local function pairsOf(s) local r, n = {}, 0 for i = 1, #s - 1 do local x = s:sub(i, i + 1) r[x] = (r[x] or 0) + 1 n = n + 1 end return r, n end
	local mine, n = pairsOf(text) local best = {}
	for _, h in ipairs(hits) do
		local theirs, m, same = pairsOf(h.name:lower()) same = 0
		for x, c in pairs(mine) do same = same + math.min(c, theirs[x] or 0) end
		local score = 2 * same / math.max(1, n + m)
		if score >= 0.7 and not best[h.name] then best[h.name] = score best[#best + 1] = h.name end
	end
	table.sort(best, function(a, b) if best[a] ~= best[b] then return best[a] > best[b] end return a < b end)
	if #best > 0 then P("did you mean: " .. table.concat(best, ", ", 1, math.min(5, #best)) .. "?") end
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
