P(Line(Out()))
local m = B.calcsTab.mainEnv.player.mainSkill P("MAIN SKILL", m and m.activeEffect.grantedEffect.name)
for i, g in ipairs(B.skillsTab.socketGroupList) do local t = {} for _, x in ipairs(g.gemList) do t[#t + 1] = x.nameSpec end P("GROUP", i, g.slot or "-", table.concat(t, ", ")) end
for name, s in pairs(B.itemsTab.slots) do local it = B.itemsTab.items[s.selItemId] if it then P("ITEM", name, it.name) for _, k in ipairs({ "implicitModLines", "explicitModLines" }) do for _, l in ipairs(it[k] or {}) do if l.extra and l.extra:find("%S") then P("  UNREAD", l.line) end end end end end
for _, n in pairs(B.spec.allocNodes) do if Unread(n) then P("UNREAD PASSIVE", n.id, Desc(n)) end end