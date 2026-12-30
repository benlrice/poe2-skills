local max, top = tonumber(ARGS[1]), tonumber(ARGS[2])
local calc, base = Calc() local rows, unread = {}, {}
for _, n in pairs(B.spec.nodes) do if OnTree(n) and not n.alloc and n.type ~= "Socket" and n.path and #n.path <= max then
	local s, bad = {}, false for _, p in ipairs(n.path) do s[p] = true bad = bad or Unread(p) end
	local ok, q = pcall(calc, { addNodes = s }) if ok and q.TotalDPS then local d, e = Delta(q, base) rows[#rows + 1] = { n = n, c = #n.path, d = d, e = e, bad = bad } if bad then unread[#unread + 1] = rows[#rows] end end end end
local function show(x) P(string.format("%d pt  dps %+.2f%%  ehp %+.2f%%", x.c, x.d, x.e), x.bad and "UNREAD" or "", x.n.id, Desc(x.n)) end
for _, k in ipairs({ "d", "e" }) do P(k == "d" and "== damage per point" or "== effective health per point") table.sort(rows, function(a, b) return a[k] / a.c > b[k] / b.c end) for i = 1, math.min(top, #rows) do if rows[i][k] > 0.05 then show(rows[i]) end end end
P("== notables PoB cannot fully value: judge these by hand") for _, x in ipairs(unread) do if x.n.type ~= "Normal" then show(x) end end