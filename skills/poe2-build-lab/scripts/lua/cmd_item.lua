local slot = ARGS[1] assert(B.itemsTab.slots[slot], "no slot named " .. slot .. "; see the ITEM lines of `pob.py summary`")
local calc, base = Calc() P("worn", Worn(slot) and Worn(slot).name or "nothing") P("  " .. Line(base))
for i = 2, #ARGS do local f = assert(io.open(ARGS[i], "rb")) local it = Item((f:read("*a"):gsub("\r", ""))) f:close()
	assert(it.base, "unknown base in " .. ARGS[i])
	local q = calc({ repSlotName = slot, repItem = it }) local d, e = Delta(q, base)
	P(ARGS[i]:match("[^/]+$"), string.format("dps %+.1f%%  ehp %+.1f%%", d, e)) P("  " .. Line(q))
	for _, l in ipairs(it.explicitModLines) do if l.extra and l.extra:find("%S") then P("  UNREAD", l.line) end end end