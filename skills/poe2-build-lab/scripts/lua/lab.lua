-- Helpers over the PoB engine. State files and `pob.py run` scripts use these globals.
B = LoadXML(BUILD)
CONFIG, MAIN, APPLY = nil, nil, nil   -- a state file may set these
function Refresh() B.modFlag = true B.buildFlag = true RunCallback("OnFrame") if launch.promptMsg then P("PROMPT", launch.promptMsg) launch.promptMsg = nil end end
-- Replaces the scenario: PoB's own defaults (the ones it restores on load), then t on top.
function SetConfig(t) local inp = B.configTab.input for k in pairs(inp) do inp[k] = nil end for k, v in pairs(B.configTab.defaultState) do if v and v ~= 0 and v ~= "" then inp[k] = v end end for k, v in pairs(t) do inp[k] = v end B.configTab:BuildModList() Refresh() end
-- PoB resets the chosen skill part on some edits, so every reading goes through Settle().
-- keys in one fixed order: Lua's own differs from run to run, and several processes share one list
function Sorted(t) local r = {} for k in pairs(t) do r[#r + 1] = k end table.sort(r, function(a, b) return tostring(a) < tostring(b) end) return r end
function Settle() if MAIN and MAIN.minionSkill then B.skillsTab.socketGroupList[MAIN.group].gemList[1].skillMinionSkill = MAIN.minionSkill end Refresh() if MAIN and MAIN.statSet then local g = B.skillsTab.socketGroupList[MAIN.group].gemList[1] g.statSet = g.statSet or {} g.statSet[MAIN.skill] = MAIN.statSet g.statSet.index = MAIN.statSet Refresh() end end
function Out() return B.calcsTab.mainOutput end
-- PoB raises a unique to 20% quality without working out its armour or damage again, so that is done here.
function Item(txt) local it = new("Item"):Item(txt) it:NormaliseQuality() if it.base then it:BuildModList() end return it end
-- Lines that count filled sockets would read as nothing on an item without runes. A blank rune is counted and adds no stats.
function FillSockets(it) for _, l in ipairs(it.explicitModLines or {}) do if l.line:find("per Socket filled") then for i = 1, it.itemSocketCount or 0 do if (it.runes[i] or "None") == "None" then it.runes[i] = "Blank" end end break end end return it end
-- The versions a unique can really drop in, each with only that choice on it: Morior Invictus with Spirit, with Life, ... Old patches are left out,
-- and so is a unique with more than 100 choices, for which the second result is how many there are.
function Versions(raw) local it = Item(raw) local names, groups, picks = it.variantList, it:HasVariantGroups(), {} if not names then return {}, 0 end
	local first = {} for g in pairsSortByKey(it.variantGroups or {}) do for v in pairs(it.variantGroups[g]) do if not first[v] and it:IsVariantGroupOptionEligible(g, v) then first[v] = g end end end
	for v, n in ipairs(names) do if not n:find("Pre %d") and not n:find("^%d+%.%d") and n ~= "Current" and n ~= "Unrevealed" and n ~= "Incubating" and (not groups or first[v]) then picks[#picks + 1] = v end end
	if #picks < 2 or #picks > 100 then return {}, #picks end
	local out = {} for _, v in ipairs(picks) do local x if groups then x = Item(raw) x.variantGroupSelections = { [first[v]] = v } else
			x = Item((raw:gsub("\nSelected Variant: [^\n]*", ""):gsub("\nVariant: ", "\nSelected Variant: " .. v .. "\nVariant: ", 1))) x.variant = v for _, k in ipairs{ "", "2", "3", "4", "5" } do if x["variantAlt" .. k] then x["variantAlt" .. k] = v end end end
		if x.base then x:BuildModList() out[#out + 1] = { name = names[v], item = FillSockets(x) } end end
	return out, #picks end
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
-- A monster for Spectre or Tamed Companion, by name or by the last part of its id. Many share a name, so a clash lists the ids.
function Monster(text) local hit, near = {}, {} for id, m in pairs(B.data.spectres) do local short = id:match("[^/]+$") if short == text then return id, m end if m.name == text then hit[#hit + 1] = id near[#near + 1] = short end end
	table.sort(near) assert(#hit > 0, "no monster " .. text .. ": try `pob.py lookup --kind spectre`") assert(#hit == 1, text .. " is the name of several monsters, so use an id: " .. table.concat(near, ", ")) return hit[1], B.data.spectres[hit[1]] end
-- The main skill's name. PoB keeps one shared name for all spectres, so those take theirs from the gem.
function MainName() local m, g = B.calcsTab.mainEnv.player.mainSkill, B.skillsTab.socketGroupList[B.mainSocketGroup] local e, x = m and m.activeEffect.grantedEffect, g and g.gemList[1]
	return e and e.name:find("^Spectre") and x and x.nameSpec or e and e.name end
-- The skills of the minion the main skill summons: { number, name } each. PoB measures one, at first usually its plain attack.
function MinionSkills() local m, t = B.calcsTab.mainEnv.minion, {} for i, k in ipairs(m and m.activeSkillList or {}) do t[i] = k.activeEffect.grantedEffect.name end return t end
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
-- Damage of the chosen skill per second, with its ailments and damage over time: TotalDPS alone is hits, and 0 for Essence Drain's debuff.
-- key = "AverageDamage" is one use: the hit, or for a part that only deals damage over time, one full debuff.
-- When you only summon, both are ONE minion's: PoB reports yours as 0.
-- CYCLE = { uses = 10, ramp = 5, pause = 1.3 }, in a plan or state file: the skill is used 10 times, each 5% stronger than the last, then you wait 1.3 s.
-- casts = 1: those uses are the strikes of ONE paid use, as with Eviscerate. PoB charges the mana for every strike.
-- PoB assumes nonstop use and ignores all of it. ramp is per use already made; add the cast time of helper skills to pause.
local function cycled(o) local hit, c = o.TotalDPS or 0, CYCLE if not c or hit == 0 or (o.Speed or 0) == 0 then return 0 end
	return hit * ((1 + (c.ramp or 0) / 100 * (c.uses - 1) / 2) * c.uses / (c.uses / o.Speed + (c.pause or 0)) / o.Speed - 1) end
-- MANA = { seconds = 20, extra = 140 }: count only the casts that regeneration, `extra` mana a second (remnants, flasks, leech) and one full pool can pay for over that many seconds.
function ManaSpent(o) local c, y = o.ManaPerSecondCost or 0, CYCLE if y and (o.Speed or 0) > 0 then c = c * (y.casts or y.uses) / (y.uses + (y.pause or 0) * o.Speed) end return c end
function Fuel(o) local c = ManaSpent(o) if not MANA or c <= 0 then return 1 end
	return math.min(1, ((o.ManaRegenRecovery or 0) + (MANA.extra or 0) + (o.Mana or 0) / (MANA.seconds or 20)) / c) end
local function amount(o, key) if key ~= "AverageDamage" then return key and (o[key] or 0) or (math.max(o.CombinedDPS or 0, o.TotalDPS or 0) + cycled(o)) * Fuel(o) end
	local hit, dot = o.AverageDamage or 0, o.TotalDotInstance or 0 return hit > 0 and hit or dot * (o.Duration or 1) end
function Damage(o, key) local v = amount(o, key) return v > 0 and v or o.Minion and amount(o.Minion, key) or 0 end
-- The share of the time a debuff can be up when you reuse the skill as fast as it allows. PoB assumes always. 1 for hits and for debuffs that stack.
function Uptime(o) if (o.TotalDPS or 0) > 0 or (o.TotalDot or 0) == 0 or o.TotalDot ~= o.TotalDotInstance or (o.Speed or 0) == 0 or not o.Duration then return 1 end return math.min(1, o.Duration * o.Speed) end
-- How many minions deal it: the gem's count in PoB, which the player has to set. nil when the damage is your own.
function Minions(o) o = o or Out() if not o.Minion or amount(o) > 0 or amount(o.Minion) == 0 then return nil end local g = B.skillsTab.socketGroupList[B.mainSocketGroup] return g and g.gemList[1] and g.gemList[1].count or 1 end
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