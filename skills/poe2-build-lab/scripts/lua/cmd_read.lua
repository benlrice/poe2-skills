-- Everything a build is made of, with its text, on one page.
local function lines(t) local o = {} for _, l in ipairs(t or {}) do local bad = l.extra and l.extra:find("%S") o[#o + 1] = (bad and "[UNREAD] " or "") .. (l.range and itemLib.applyRange(l.line, l.range, l.valueScalar, l.corruptedRange) or l.line) end return o end
P("CHARACTER", B.spec.curClassName, B.spec.curAscendClassName, "level " .. B.characterLevel) P(Line(Out()))
local kinds = { Keystone = {}, Notable = {}, asc = {}, small = {} }
for _, n in pairs(B.spec.allocNodes) do
	local k = n.ascendancyName and n.type ~= "AscendClassStart" and "asc" or kinds[n.type] and n.type
	if k then table.insert(kinds[k], n) elseif n.type == "Normal" then for _, s in ipairs(n.sd or {}) do kinds.small[s] = (kinds.small[s] or 0) + 1 end end
end
for _, k in ipairs({ "asc", "Keystone", "Notable" }) do P("\n== " .. (k == "asc" and "ASCENDANCY" or k:upper())) table.sort(kinds[k], function(a, b) return a.dn < b.dn end)
	for _, n in ipairs(kinds[k]) do P((n.allocMode and n.allocMode > 0) and "set " .. n.allocMode or "both", (Unread(n) and "[UNREAD] " or "") .. Desc(n)) end end
P("\n== SMALL PASSIVES (count, line)") local s = {} for l, c in pairs(kinds.small) do s[#s + 1] = { l, c } end table.sort(s, function(a, b) return a[2] == b[2] and a[1] < b[1] or a[2] > b[2] end) for i = 1, math.min(25, #s) do P(s[i][2], s[i][1]) end
P("\n== ITEMS") local names = {} for name in pairs(B.itemsTab.slots) do names[#names + 1] = name end table.sort(names)
for _, name in ipairs(names) do local it = Worn(name) local node = name:match("^Jewel (%d+)$")
	if it and not (node and not B.spec.allocNodes[tonumber(node)]) then
		P(name, it.rarity, it.name, it.quality and it.quality > 0 and "quality " .. it.quality or "")
		for _, k in ipairs({ "enchantModLines", "runeModLines", "implicitModLines", "explicitModLines" }) do for _, l in ipairs(lines(it[k])) do P("", k == "explicitModLines" and "" or k:sub(1, -9) .. ":", l) end end end end
P("\n== SKILLS (group, where, on/off, weapon sets, gems with level)")
for i, g in ipairs(B.skillsTab.socketGroupList) do local t = {} for _, x in ipairs(g.gemList) do t[#t + 1] = (x.enabled and "" or "(off) ") .. x.nameSpec .. " " .. (x.level or "?") end P(i, g.source and "from item or passive" or g.slot or "-", g.enabled and "on" or "OFF", "set " .. SetsOf(g), table.concat(t, " + ")) end
P("\nGem text: pob.py lookup NAME. A Squire's or tamed beast's gear is never in an export.")
