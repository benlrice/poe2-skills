-- No source publishes PoE2 boss armour, so show how much the answer depends on it.
Settle() local t = B.configTab local level = t.enemyLevel or B.characterLevel local base = B.data.monsterArmourTable[level] local rows = {}
for _, m in ipairs{ 0, 0.5, 1, 2, 3 } do t.input.enemyArmour = math.floor(base * m + 0.5) t:BuildModList() Settle() local o = Out() rows[#rows + 1] = { m, t.input.enemyArmour, o.TotalDPS or 0 } end
local ref = rows[3][3] P("enemy level " .. level .. ", ordinary monster armour " .. base)
for _, r in ipairs(rows) do P(string.format("x%-4g armour %-6d dps %.0f  %+.1f%%", r[1], r[2], r[3], ref > 0 and (r[3] / ref - 1) * 100 or 0)) end
