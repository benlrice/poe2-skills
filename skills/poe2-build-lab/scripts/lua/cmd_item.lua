local slot = ARGS[1] assert(B.itemsTab.slots[slot], "no slot named " .. slot .. "; see the ITEM lines of `pob.py summary`")
local calc, base = Calc() P("worn", Worn(slot) and Worn(slot).name or "nothing") P("  " .. Line(base))
local later, had = {}, Grants(Worn(slot))
local function show(i, it, q) local d, e = Delta(q, base)
	P(ARGS[i]:match("[^/]+$"), string.format("dps %+.1f%%  ehp %+.1f%%", d, e)) P("  " .. Line(q))
	for _, l in ipairs(it.explicitModLines) do if l.extra and l.extra:find("%S") then P("  UNREAD", l.line) end end end
for i = 2, #ARGS do local f = assert(io.open(ARGS[i], "rb")) local txt = f:read("*a"):gsub("\r", "") f:close() local it = Item(txt)
	assert(it.base, "unknown base in " .. ARGS[i])
	if Grants(it) == had then show(i, it, calc({ repSlotName = slot, repItem = it })) else later[#later + 1] = { i, it, txt } end end
-- PoB's quick comparison keeps the buffs of a skill the old item granted, so these are really put on. Losing the skill renumbers the groups.
local main = B.skillsTab.socketGroupList[B.mainSocketGroup]
for _, x in ipairs(later) do Put(slot, x[3]) Refresh() local at for i, g in ipairs(B.skillsTab.socketGroupList) do if g == main then at = i end end
	if at then B.mainSocketGroup = at Settle() show(x[1], x[2], Out()) P("  changes a granted skill", "was " .. (had ~= "" and had or "none") .. ", now " .. (Grants(x[2]) ~= "" and Grants(x[2]) or "none"))
	else P(ARGS[x[1]]:match("[^/]+$"), "the main skill comes from the worn item, so this swap removes it") end end