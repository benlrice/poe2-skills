-- Per-element hit range of the main skill, for `pob.py affinity`
Settle() local o = Out() local m = o.MainHand or {} local t = {}
for _, e in ipairs({ "Fire", "Cold", "Lightning" }) do t[#t + 1] = string.format("%s=%.0f-%.0f", e, m[e .. "Min"] or o[e .. "Min"] or 0, m[e .. "Max"] or o[e .. "Max"] or 0) end
P(table.concat(t, " "))