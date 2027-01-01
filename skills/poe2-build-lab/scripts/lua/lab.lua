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
-- Permanent campaign rewards, with the area level and place that give them.
QUESTS = {
	["Head of the Winter Wolf"] = { 2, "Act 1, Clearfell" }, ["Gembloom Skull"] = { 11, "Act 1, Freythorn" }, ["Candlemass' Essence"] = { 15, "Act 1, Ogham Manor" },
	["Kabala Clan Relic"] = { 26, "Act 2, Valley of the Titans" }, ["Sisters of Garukhan"] = { 30, "Act 2, Spires of Deshar" }, ["Venom Draught of Stone"] = { 35, "Act 3, Venom Crypts" },
	["Gemrot Skull"] = { 36, "Act 3, Azak Bog" }, ["The Flame Core"] = { 37, "Act 3, Jiquani's Machinarium" }, ["Goddess of Justice"] = { 51, "Act 4, Abandoned Prison" },
	["Eye of Hinekora"] = { 51, "Act 4, Eye of Hinekora" }, ["Kaom's Lesson"] = { 51, "Act 4, Eye of Hinekora" }, ["Strength Tattoo of Ngamahu"] = { 52, "Act 4, Halls of the Dead" },
	["Dexterity Tattoo of Tawhoa"] = { 52, "Act 4, Halls of the Dead" }, ["Intelligence Tattoo of Tasalio"] = { 52, "Act 4, Halls of the Dead" }, ["Gemcrust Skull"] = { 61, "Interlude 3, Kriar Village" },
	["Mysterious Vial"] = { 61, "Interlude 2, Khari Crossing" },
}
-- An item saved as text. The name is relative to the file that calls this. Keeps other people's item text out of Lua code.
function File(name) if not name:match("^[/\\]") and not name:match("^%a:") then name = (debug.getinfo(2, "S").source:match("^@(.*[/\\])") or "") .. name end
	local f = assert(io.open(name, "rb")) local txt = f:read("*a"):gsub("^\239\187\191", ""):gsub("\r", "") f:close() return txt end
function Put(slot, txt) local s = assert(B.itemsTab.slots[slot], "no slot " .. slot) local it = Item(txt) assert(it.base, "unknown base in item for " .. slot) B.itemsTab:AddItem(it, true) s:SetSelItemId(it.id) end
function Worn(slot) return B.itemsTab.items[B.itemsTab.slots[slot].selItemId] end
-- Some names belong to a gem and to skills that items grant (Spark, Unleash). The gem wins; ties go to the lowest id, so every run agrees.
function Gem(name) local best local function key(g) return (g.grantedEffect and g.grantedEffect.fromItem and "1" or "0") .. g.id end
	for _, g in pairs(B.data.gems) do if g.name == name and (not best or key(g) < key(best)) then best = g end end return assert(best, "no gem " .. name) end
-- The skills an item grants, as one string.
function Grants(it) local t = {} for _, s in ipairs(it and it.grantedSkills or {}) do t[#t + 1] = s.skillId .. " " .. (s.level or "") end table.sort(t) return table.concat(t, ",") end
function Desc(n) return (n.dn or n.name or "?") .. " [" .. table.concat(n.sd or {}, " ; ") .. "]" end
-- true when PoB shows a line but calculates nothing from it
function Unread(n) if n.unknown or n.extra then return true end for _, m in pairs(n.mods or {}) do if type(m) == "table" and m.extra and m.extra:find("%S") then return true end end return false end
function OnTree(n) return n.x and n.linked and #n.linked > 0 and not n.ascendancyName end
function Node(key) if type(key) == "number" then return assert(B.spec.nodes[key], "no node " .. key) end local best for _, n in pairs(B.spec.nodes) do if n.dn == key and OnTree(n) and (not best or n.alloc or (not best.alloc and (n.pathDist or 999) < (best.pathDist or 999))) then best = n end end return assert(best, "no node " .. key) end
function Take(key) local n = Node(key) if not n.alloc then B.spec:AllocNode(n) Refresh() end end
function Refund(key) local n = Node(key) if n.alloc then assert(#n.depends == 1, Desc(n) .. " has " .. (#n.depends - 1) .. " node(s) hanging off it") B.spec:DeallocNode(n) Refresh() end end
-- The weapon sets a skill group is ticked for, such as "I+II".
function SetsOf(g) local t, all = {}, B.itemsTab:GetWeaponSetCount() for i = 1, all do if g["set" .. i] ~= false then t[#t + 1] = ("I"):rep(i) end end return table.concat(t, "+") end
-- Persistent buffs ticked only for a set the main skill does not use. PoB adds their bonus anyway; the game does not.
function OtherSetBuffs() local now, t = B.calcsTab.mainEnv.weaponSet, {} for i, g in ipairs(B.skillsTab.socketGroupList) do local e = g.gemList[1] and g.gemList[1].gemData and g.gemList[1].gemData.grantedEffect
	if g.enabled and g["set" .. now] == false and e and e.skillTypes and e.skillTypes[SkillType.HasReservation] then t[#t + 1] = { i, e.name, g } end end return t end
-- Turns those off, for a true figure. Put it in a state file's APPLY.
function ThisSetOnly() for _, x in ipairs(OtherSetBuffs()) do x[3].enabled = false end Settle() end
function Calc() Settle() local c = B.calcsTab:GetMiscCalculator() return c, c({}) end
-- Damage of the chosen skill. When you only summon, it is the minion's: PoB reports yours as 0. key picks another figure, such as AverageDamage.
function Damage(o, key) key = key or "TotalDPS" local v = o[key] or 0 return v > 0 and v or o.Minion and o.Minion[key] or 0 end
function Delta(q, b) return (Damage(q) / math.max(1, Damage(b)) - 1) * 100, (q.TotalEHP / b.TotalEHP - 1) * 100 end
function Line(o) return string.format("dps %.0f  ehp %.0f  life %d  mana %d  armour %d  res over cap %d/%d/%d  chaos %d  mana cost/s %.0f  regen/s %.0f  str/dex/int %d/%d/%d", Damage(o), o.TotalEHP or 0, o.Life or 0, o.Mana or 0, o.Armour or 0, o.FireResistOverCap or 0, o.ColdResistOverCap or 0, o.LightningResistOverCap or 0, o.ChaosResist or 0, o.ManaPerSecondCost or 0, o.ManaRegenRecovery or 0, o.Str or 0, o.Dex or 0, o.Int or 0) end
-- The Squire (only with --preview squire). His gear lives in its own item set, which a PoB export leaves out.
-- The ascendancy also adds an empty Summon Squire group, so take the one with the most gems.
function SquireGroup() local at, gem for i, g in ipairs(B.skillsTab.socketGroupList) do local x = g.gemList[1] if x and x.gemData and x.gemData.grantedEffectId == "SquireCompanionPlayer" and (not at or #g.gemList > #B.skillsTab.socketGroupList[at].gemList) then at, gem = i, x end end return at, gem end
-- SquireGear{ ["Weapon 1"] = "item text", Helmet = "", ... }: text puts an item on him, "" empties the slot, slots left out stay
function SquireGear(t) local _, gem = SquireGroup() assert(gem, "no Summon Squire gem in this build") local tab, set = B.itemsTab, nil
	for _, id in ipairs(tab.itemSetOrderList) do if tab.itemSets[id].title == "Squire" then set = tab.itemSets[id] end end
	if not set then set = tab:NewItemSet(nil, "Squire") set.weaponSet = 1 for i, id in ipairs(tab.itemSetOrderList) do if id == set.id then goto listed end end table.insert(tab.itemSetOrderList, set.id) ::listed:: end
	for slot, txt in pairs(t) do assert(set[slot], "no slot " .. slot) if txt == "" then set[slot].selItemId = 0 else local it = Item(txt) assert(it.base, "unknown base for the Squire's " .. slot) tab:AddItem(it, true) set[slot].selItemId = it.id end end
	gem.skillMinionItemSet, gem.skillMinionItemSetCalcs = set.id, set.id Refresh() end
if STATE ~= "" then dofile(STATE) end
if CONFIG then SetConfig(CONFIG) end
if APPLY then APPLY() end
Settle()