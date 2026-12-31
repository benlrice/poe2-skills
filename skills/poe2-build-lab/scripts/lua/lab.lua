-- Helpers over the PoB engine. State files and `pob.py run` scripts use these globals.
B = LoadXML(BUILD)
CONFIG, MAIN, APPLY = nil, nil, nil   -- a state file may set these
function Refresh() B.modFlag = true B.buildFlag = true RunCallback("OnFrame") if launch.promptMsg then P("PROMPT", launch.promptMsg) launch.promptMsg = nil end end
-- Replaces the scenario: PoB's own defaults (the ones it restores on load), then t on top.
function SetConfig(t) local inp = B.configTab.input for k in pairs(inp) do inp[k] = nil end for k, v in pairs(B.configTab.defaultState) do if v and v ~= 0 and v ~= "" then inp[k] = v end end for k, v in pairs(t) do inp[k] = v end B.configTab:BuildModList() Refresh() end
-- PoB resets the chosen skill part on some edits, so every reading goes through Settle().
function Settle() Refresh() if MAIN and MAIN.statSet then local g = B.skillsTab.socketGroupList[MAIN.group].gemList[1] g.statSet = g.statSet or {} g.statSet[MAIN.skill] = MAIN.statSet g.statSet.index = MAIN.statSet Refresh() end end
function Out() return B.calcsTab.mainOutput end
function Item(txt) local it = new("Item"):Item(txt) it:NormaliseQuality() return it end
function Put(slot, txt) local s = assert(B.itemsTab.slots[slot], "no slot " .. slot) local it = Item(txt) assert(it.base, "unknown base in item for " .. slot) B.itemsTab:AddItem(it, true) s:SetSelItemId(it.id) end
function Worn(slot) return B.itemsTab.items[B.itemsTab.slots[slot].selItemId] end
-- Some names belong to a gem and to skills that items grant (Spark, Unleash). The gem wins; ties go to the lowest id, so every run agrees.
function Gem(name) local best local function key(g) return (g.grantedEffect and g.grantedEffect.fromItem and "1" or "0") .. g.id end
	for _, g in pairs(B.data.gems) do if g.name == name and (not best or key(g) < key(best)) then best = g end end return assert(best, "no gem " .. name) end
function Desc(n) return (n.dn or n.name or "?") .. " [" .. table.concat(n.sd or {}, " ; ") .. "]" end
-- true when PoB shows a line but calculates nothing from it
function Unread(n) if n.unknown or n.extra then return true end for _, m in pairs(n.mods or {}) do if type(m) == "table" and m.extra and m.extra:find("%S") then return true end end return false end
function OnTree(n) return n.x and n.linked and #n.linked > 0 and not n.ascendancyName end
function Node(key) if type(key) == "number" then return assert(B.spec.nodes[key], "no node " .. key) end local best for _, n in pairs(B.spec.nodes) do if n.dn == key and OnTree(n) and (not best or n.alloc or (not best.alloc and (n.pathDist or 999) < (best.pathDist or 999))) then best = n end end return assert(best, "no node " .. key) end
function Take(key) local n = Node(key) if not n.alloc then B.spec:AllocNode(n) Refresh() end end
function Refund(key) local n = Node(key) if n.alloc then assert(#n.depends == 1, Desc(n) .. " has " .. (#n.depends - 1) .. " node(s) hanging off it") B.spec:DeallocNode(n) Refresh() end end
function Calc() Settle() local c = B.calcsTab:GetMiscCalculator() return c, c({}) end
function Delta(q, b) return (q.TotalDPS / b.TotalDPS - 1) * 100, (q.TotalEHP / b.TotalEHP - 1) * 100 end
function Line(o) return string.format("dps %.0f  ehp %.0f  life %d  mana %d  armour %d  res over cap %d/%d/%d  chaos %d  mana cost/s %.0f  regen/s %.0f  str/dex/int %d/%d/%d", o.TotalDPS or 0, o.TotalEHP or 0, o.Life or 0, o.Mana or 0, o.Armour or 0, o.FireResistOverCap or 0, o.ColdResistOverCap or 0, o.LightningResistOverCap or 0, o.ChaosResist or 0, o.ManaPerSecondCost or 0, o.ManaRegenRecovery or 0, o.Str or 0, o.Dex or 0, o.Int or 0) end
if STATE ~= "" then dofile(STATE) end
if CONFIG then SetConfig(CONFIG) end
if APPLY then APPLY() end
Settle()