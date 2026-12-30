local t = ARGS[1]:lower()
for _, n in pairs(B.spec.nodes) do if OnTree(n) and Desc(n):lower():find(t, 1, true) then
	local l = {} for _, k in ipairs(n.linked) do l[#l + 1] = (k.alloc and "*" or "") .. (k.dn or "?") .. "(" .. k.id .. ")" end
	P(n.id, n.alloc and "ALLOCATED" or ("path " .. tostring(n.path and #n.path or "-")), string.format("x %d y %d", n.x, n.y), Desc(n), "links: " .. table.concat(l, ", ")) end end