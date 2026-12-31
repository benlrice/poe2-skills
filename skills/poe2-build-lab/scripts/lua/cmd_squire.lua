-- The Squire's own numbers. Needs the preview engine: PoB itself has no Squire.
local group, gem = SquireGroup()
if not gem then P("No Summon Squire gem in this build.") return end
B.mainSocketGroup = group B.skillsTab.socketGroupList[group].mainActiveSkill = 1 Settle()
local SLOTS = { "Weapon 1", "Weapon 2", "Helmet", "Body Armour", "Gloves", "Boots" }
local function squire() return B.calcsTab.mainEnv.minion end
local function read(i) gem.skillMinionSkill = i Refresh() local s = squire() return s.output, s.mainSkill end
local function dps(o) return math.max(Damage(o, "CombinedDPS"), Damage(o)) end
local s = squire() assert(s, "PoB did not build the Squire")
local skills = {} for i, k in ipairs(s.activeSkillList) do skills[i] = k.activeEffect.grantedEffect.name end
local o = read(1)
P("SQUIRE", string.format("level %d  str/dex/int %d/%d/%d  life %d  toughness %d%%  armour %d  evasion %d  block %d%%  res %d/%d/%d/%d", s.level, o.Str or 0, o.Dex or 0, o.Int or 0, o.Life or 0, o.Toughness or 0, o.Armour or 0, o.Evasion or 0, o.BlockChance or 0, o.FireResist or 0, o.ColdResist or 0, o.LightningResist or 0, o.ChaosResist or 0))
local set, any = s.itemSet, false
for _, slot in ipairs(SLOTS) do local it = s.itemList[slot] if it then any = true P("GEAR", slot, it.name) local q = it.requirements or {}
	for _, a in ipairs({ "str", "dex", "int" }) do local need, have = q[a .. "Mod"] or q[a] or 0, o[a:sub(1, 1):upper() .. a:sub(2)] or 0 if need > have then P("  CANNOT WEAR", slot, "needs " .. need .. " " .. a .. ", has " .. have) end end
	if q.level and q.level > s.level then P("  CANNOT WEAR", slot, "needs level " .. q.level .. ", he is " .. s.level) end end end
if set.title ~= "Squire" then P("NOTE", "He has no item set of his own, so these are the Knight's items. Give him his with SquireGear{} in a state file.") elseif not any then P("NOTE", "He is wearing nothing.") end
local input, used = B.configTab.input, B.calcsTab.mainEnv.player.modDB:GetMultiplier("SquireSkillsUsed")
P("DIFFERENT SKILLS", used, string.format("%d%% more damage", used * 20), input.squireSkillsUsed and "set in CONFIG" or "assumes he used every one inside 8 s; set squireSkillsUsed if he does not")
local link for _, k in ipairs(B.calcsTab.mainEnv.player.activeSkillList) do if k.activeEffect.grantedEffect.name == "Holyflame Link" then link = true end end
if link then P("HOLYFLAME LINK", input.linkedToMinion and "on" or "off: set linkedToMinion = true in CONFIG to link him") end
local base, best = {}, 0
for i, name in ipairs(skills) do local q, k = read(i) base[i] = dps(q) best = base[i] > (base[best] or 0) and i or best
	P("SKILL", name, "level " .. k.activeEffect.level, k.disableReason or (k.skillFlags and k.skillFlags.disable and "not usable") or string.format("dps %.0f  hit %.0f  rate %.2f  crit %.0f%%", dps(q), q.AverageDamage or 0, q.Speed or 0, q.CritChance or 0)) end
if best == 0 then P("NOTE", "None of his skills deal damage here. Check his weapon.") return end
P("", "What each piece adds to " .. skills[best] .. ", found by removing it. Damage per second is for that skill repeated, not for his real rotation.")
local function again() Refresh() for i, k in ipairs(squire().activeSkillList) do if k.activeEffect.grantedEffect.name == skills[best] then return dps((read(i))) end end return 0 end -- taking a gem out renumbers his skills
local rows = {} local function row(name) rows[#rows + 1] = { (base[best] / math.max(1, again()) - 1) * 100, name } end
for _, slot in ipairs(SLOTS) do if slot ~= "Weapon 1" and s.itemList[slot] and set.title == "Squire" then local was = set[slot].selItemId set[slot].selItemId = 0 row(slot .. ": " .. s.itemList[slot].name) set[slot].selItemId = was end end
for i, g in ipairs(B.skillsTab.socketGroupList) do for j, x in ipairs(g.gemList) do if (i ~= group or j > 1) and x.enabled and x.gemData and x.nameSpec ~= gem.nameSpec and not (i == group and x.nameSpec == skills[best]) then x.enabled = false row((i == group and "his " or "your ") .. x.nameSpec) x.enabled = true end end end
if link and input.linkedToMinion then input.linkedToMinion = nil B.configTab:BuildModList() row("your Holyflame Link") input.linkedToMinion = true B.configTab:BuildModList() end
Refresh() table.sort(rows, function(a, b) return a[1] > b[1] end) for _, w in ipairs(rows) do if math.abs(w[1]) > 0.05 then P("WORTH", string.format("%+.1f%%", w[1]), w[2]) end end
