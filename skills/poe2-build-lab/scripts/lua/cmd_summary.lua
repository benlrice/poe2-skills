P(Line(Out()))
local m = B.calcsTab.mainEnv.player.mainSkill P("MAIN SKILL", MainName())
if Uptime(Out()) < 1 then P("UPTIME", string.format("the debuff lasts %.1f s but can only be reapplied every %.1f s, so the real damage is %.0f%% of the figure above", Out().Duration, 1 / Out().Speed, Uptime(Out()) * 100)) end
if Minions() then P("MINIONS", "the damage above is one minion's. The gem's count is " .. Minions() .. ": multiply by how many are really out") end
if #MinionSkills() > 1 then local g = B.skillsTab.socketGroupList[B.mainSocketGroup].gemList[1] local was, keep = g.skillMinionSkill, MAIN
	for i, name in ipairs(MinionSkills()) do MAIN = { group = B.mainSocketGroup, minionSkill = i } Settle() P("MINION SKILL", i, name, string.format("%.0f a second", Damage(Out())), i == (was or 1) and "measured" or "") end
	g.skillMinionSkill, MAIN = was, keep Settle() P("  choose with MAIN.minionSkill in a state file, or Main(name, 1, nil, number) in a plan") end
-- a skill with several parts reports only one of them, so show the others
local g = B.skillsTab.socketGroupList[B.mainSocketGroup] local gem = g and g.gemList[1] local e = gem and gem.gemData and gem.gemData.grantedEffect
if e and m and m.activeEffect.grantedEffect.id == e.id and #(e.statSets or {}) > 1 then
	local keep = MAIN local old = gem.statSet and copyTable(gem.statSet)
	for i, part in ipairs(e.statSets) do MAIN = { group = B.mainSocketGroup, skill = e.id, statSet = i } Settle() P("PART", i, part.label or "?", (Out().TotalDot or 0) > 0 and (Out().AverageDamage or 0) == 0 and string.format("damage over time %.0f a second", Out().TotalDot) or string.format("average hit %.0f", Damage(Out(), "AverageDamage"))) end
	MAIN = keep gem.statSet = old Settle()
	P("  the damage above is one part; choose with MAIN.statSet in a state file, or Main(name, 1, part) in a plan")
end
for i, g in ipairs(B.skillsTab.socketGroupList) do local t = {} for _, x in ipairs(g.gemList) do t[#t + 1] = x.nameSpec end P("GROUP", i, g.slot or "-", "set " .. SetsOf(g), table.concat(t, ", ")) end
for _, x in ipairs(OtherSetBuffs()) do P("OTHER SET", "group " .. x[1], x[2] .. " is off in the main skill's weapon set, yet PoB counts it. ThisSetOnly() in a state file removes it") end
for name, s in pairs(B.itemsTab.slots) do local it = B.itemsTab.items[s.selItemId] if it then P("ITEM", name, it.name) for _, k in ipairs({ "implicitModLines", "explicitModLines" }) do for _, l in ipairs(it[k] or {}) do if l.extra and l.extra:find("%S") then P("  UNREAD", l.line) end end end end end
for _, n in pairs(B.spec.allocNodes) do if Unread(n) then P("UNREAD PASSIVE", n.id, Desc(n)) end end