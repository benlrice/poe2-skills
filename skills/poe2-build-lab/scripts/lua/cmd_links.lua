-- What each piece is worth: damage of every skill, then the loss when one item, passive or gem is removed.
local HIT = ARGS[3] == "hit"   -- judge one hit, for skills whose rate PoB cannot know
local function dmg(o) return Damage(o, HIT and "AverageDamage" or nil) end
local keep = B.mainSocketGroup
-- a bare skill from an item is usually the weapon's default attack: listed, but never chosen as the main skill
local function real(i) local g = B.skillsTab.socketGroupList[i] return not g.source or #g.gemList > 1 end
if not MAIN then
	P("== SKILLS by PoB damage (combined, includes damage over time)") local r = {}
	for i, g in ipairs(B.skillsTab.socketGroupList) do if g.enabled then for k = 1, math.max(1, #(g.displaySkillList or {})) do
		B.mainSocketGroup = i g.mainActiveSkill = k Refresh() local e = B.calcsTab.mainEnv.player.mainSkill e = e and e.activeEffect.grantedEffect
		-- a skill with several parts is listed once per part: the largest may not be the one PoB has chosen
		local gem = g.gemList[1] local own = e and gem and gem.gemData and gem.gemData.grantedEffect and gem.gemData.grantedEffect.id == e.id and #(e.statSets or {}) > 1
		local old = own and gem.statSet and copyTable(gem.statSet)
		for part = 1, own and #e.statSets or 1 do MAIN = own and { group = i, skill = e.id, statSet = part } or nil Settle() local ms = not own and MinionSkills() or {} local was = gem and gem.skillMinionSkill
			for m = 1, math.max(1, #ms) do if #ms > 1 then MAIN = { group = i, minionSkill = m } Settle() end
				if e and dmg(Out()) > 0 then r[#r + 1] = { dmg(Out()), i, k, MainName() .. (own and ", part " .. part .. " " .. (e.statSets[part].label or "") or "") .. (Minions() and (ms[m] and ": " .. ms[m] or "") .. " (one of " .. Minions() .. ")" or ""), MAIN } end end
			if #ms > 1 then gem.skillMinionSkill = was end end
		MAIN = nil if own then gem.statSet = old end end g.mainActiveSkill = 1 end end
	table.sort(r, function(a, b) return a[1] > b[1] end) for i = 1, math.min(12, #r) do P(string.format("%.0f", r[i][1]), "group " .. r[i][2], "skill " .. r[i][3], r[i][4]) end
	local want, skill = tonumber(ARGS[1]), tonumber(ARGS[2]) local best for _, x in ipairs(r) do if want and x[2] == want and x[3] == (skill or 1) or not want and real(x[2]) then best = x break end end best = best or not want and r[1] or nil
	B.mainSocketGroup = want or (best and best[2]) or keep if best then B.skillsTab.socketGroupList[best[2]].mainActiveSkill = best[3] MAIN = best[5] end
end
if tonumber(ARGS[2]) then B.skillsTab.socketGroupList[B.mainSocketGroup].mainActiveSkill = tonumber(ARGS[2]) end
Settle() local calc, base = Calc() local e = B.calcsTab.mainEnv.player.mainSkill
P("\n== LINKS for " .. MainName() .. (MAIN and MAIN.statSet and ", part " .. MAIN.statSet or MAIN and MAIN.minionSkill and ", its " .. tostring(MinionSkills()[MAIN.minionSkill]) or "") .. ", group " .. B.mainSocketGroup .. string.format(": damage %.0f, effective health %.0f", dmg(base), base.TotalEHP or 0)) P("change when removed: damage, effective health")
local rows = {}
local function add(kind, name, o, bad) if o then rows[#rows + 1] = { (dmg(o) / math.max(1, dmg(base)) - 1) * 100, ((o.TotalEHP or 0) / math.max(1, base.TotalEHP or 1) - 1) * 100, kind, name, bad } end end
for name, s in pairs(B.itemsTab.slots) do local it = Worn(name) local j = name:match("^Jewel (%d+)$")
	if it and not (j and not B.spec.allocNodes[tonumber(j)]) then local ok, o = pcall(calc, { repSlotName = name }) add("item", name .. ": " .. it.name .. (Grants(it) ~= "" and " (its granted skill is a separate row)" or ""), ok and o) end end
for _, n in pairs(B.spec.allocNodes) do if n.type == "Notable" or n.type == "Keystone" then local ok, o = pcall(calc, { removeNodes = { [n] = true } }) add(n.ascendancyName and "ascendancy" or n.type:lower(), n.dn, ok and o, Unread(n)) end end
for i, g in ipairs(B.skillsTab.socketGroupList) do if g.enabled then for _, x in ipairs(g.gemList) do local support = x.gemData and x.gemData.grantedEffect and x.gemData.grantedEffect.support
	if x.enabled and (i ~= B.mainSocketGroup or support) and (not support or i == B.mainSocketGroup) then x.enabled = false if g.source and not support then g.enabled = false end Settle() local o -- PoB switches a granted gem back on, but not its group
		o = B.calcsTab.mainOutput local now = B.calcsTab.mainEnv.player.mainSkill add(support and "support" or "skill", x.nameSpec, now and now.activeEffect.grantedEffect.name == e.activeEffect.grantedEffect.name and o) x.enabled, g.enabled = true, true end end end end
Settle()
table.sort(rows, function(a, b) return a[1] < b[1] end)
local small = {} for _, r in ipairs(rows) do if math.abs(r[1]) >= 0.5 or math.abs(r[2]) >= 1 then P(string.format("%+.1f%%\t%+.1f%%", r[1], r[2]), r[3], r[4], r[5] and "partly UNREAD" or "") else small[#small + 1] = r[4] .. (r[5] and "*" or "") end end
P("\nno measurable effect in this scenario (* = PoB cannot read it): " .. table.concat(small, ", "))
