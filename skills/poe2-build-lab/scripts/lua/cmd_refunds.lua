local calc, base = Calc() local rows = {}
for _, n in pairs(B.spec.allocNodes) do if OnTree(n) and n.type ~= "Socket" and n.type ~= "ClassStart" and n.depends and #n.depends == 1 then local ok, q = pcall(calc, { removeNodes = { [n] = true } }) if ok and q.TotalDPS then local d, e = Delta(q, base) rows[#rows + 1] = { n = n, d = d, e = e } end end end
table.sort(rows, function(a, b) return a.d + a.e > b.d + b.e end)
P("Dead-end nodes, cheapest to lose first. set 0 = both weapon sets.")
for _, x in ipairs(rows) do P(string.format("dps %+.2f%%  ehp %+.2f%%  set %s", x.d, x.e, tostring(x.n.allocMode or 0)), Unread(x.n) and "UNREAD" or "", x.n.id, Desc(x.n)) end