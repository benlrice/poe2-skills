-- What adds and what multiplies (tests/check_engine.py runs this). Each line: name, factor by hand, modifiers, scenario.
local function read(mods, cfg)
	local c = { enemyIsBoss = "None", enemyArmour = 0, enemyFireResist = 0, enemyColdResist = 0, enemyLightningResist = 0, enemyChaosResist = 0, customMods = "Your hits can't be Evaded\nNever deal Critical Hits\n" .. mods }
	for k, v in pairs(cfg or {}) do c[k] = v end
	SetConfig(c) Settle() return Out().MainHand
end
local function bench(key, start, rows)
	local base = read(start)[key]
	for _, r in ipairs(rows) do local got = read(start .. r[3], r[4])[key] / base P(math.abs(got - r[2]) < 0.005 and "OK" or "WRONG", r[1], string.format("%.3f by hand %.3f", got, r[2])) end
end
local toFire, toLightning = "100% of Physical Damage Converted to Fire Damage\n", "100% of Physical Damage Converted to Lightning Damage\n"
function Club()
	bench("AverageHit", "", {
		{ "shock", 1.2, "", { conditionEnemyShocked = true } },
		{ "shock and Intimidate add", 1.3, "", { conditionEnemyShocked = true, conditionEnemyIntimidated = true } },
		{ "shock and broken armour add", 1.45, "", { conditionEnemyShocked = true, conditionEnemyArmourBroken = true } },
		{ "all three add", 1.55, "", { conditionEnemyShocked = true, conditionEnemyIntimidated = true, conditionEnemyArmourBroken = true } },
		{ "more multiplies", 1.56, "20% more Damage\n30% more Damage" },
		{ "Rage is its own more", 1.69, "Gain 5 Rage on Melee Hit\n30% more Damage", { multiplierRage = 30 } },
		{ "converted damage drops the old type", 1, toLightning .. "100% increased Physical Damage" },
		{ "gain of Damage ignores conversion", 1.2, "60% of Physical Damage Converted to Cold Damage\nGain 20% of Damage as Extra Lightning Damage" },
		{ "gains do not feed each other", 1.5, "Gain 50% of Physical Damage as Extra Cold Damage\nGain 50% of Cold Damage as Extra Fire Damage" },
		{ "PoB converts before it gains (blind-spots.md)", 1, toLightning .. "Gain 50% of Physical Damage as Extra Cold Damage" },
		{ "Avatar of Fire", 0.75, "Avatar of Fire" },
		{ "Avatar of Fire loses gained cold", 0.75, "Avatar of Fire\nGain 20% of Damage as Extra Cold Damage" },
		{ "Avatar of Fire keeps gained fire", 0.95, "Avatar of Fire\nGain 20% of Damage as Extra Fire Damage" },
	})
	local pen = toLightning .. "Damage Penetrates 30% Lightning Resistance\n"
	local deep = pen .. "Your Hits can Penetrate Elemental Resistances down to a minimum of -50%"
	bench("AverageHit", "", {
		{ "penetration from 50", 0.8, pen, { enemyLightningResist = 50 } },
		{ "penetration stops at 0", 1, pen, { enemyLightningResist = 20 } },
		{ "nothing to penetrate below 0", 1.2, pen, { enemyLightningResist = -20 } },
		{ "Leopold's Applause passes 0", 1.5, deep, { enemyLightningResist = -20 } },
	})
	bench("IgniteDPS", toFire, {
		{ "fire damage counts twice for ignite", 2.25, "50% increased Fire Damage" },
		{ "ignite magnitude counts once", 1.5, "50% increased Ignite Magnitude" },
		{ "penetration does nothing for ignite", 0.5, "Damage Penetrates 30% Fire Resistance", { enemyFireResist = 50 } },
	})
end
-- Claims in interactions.md and building-blocks.md that change a hit.
function Rules()
	local toChaos, exposed = "100% of Physical Damage Converted to Chaos Damage\n", "Inflict Lightning Exposure on Hit\n"
	local function from50(more) local c = { enemyLightningResist = 50 } for k, v in pairs(more or {}) do c[k] = v end return c end
	local on = from50{ conditionEnemyLightningExposure = true }
	bench("AverageHit", "", {
		{ "exposure from 50", 0.8, toLightning .. exposed, on },
		{ "Exposure Effect scales it", 0.95, toLightning .. exposed .. "50% increased Exposure Effect", on },
		{ "exposure passes 0", 1.3, toLightning .. exposed, { conditionEnemyLightningExposure = true } },
		{ "penetration takes what exposure leaves", 1, toLightning .. exposed .. "Damage Penetrates 30% Lightning Resistance", on },
		{ "half exposure on a pinnacle boss", 0.65, toLightning .. exposed, from50{ conditionEnemyLightningExposure = true, enemyIsBoss = "Pinnacle" } },
		{ "PoB ignores exposure nobody applies (blind-spots.md)", 0.5, toLightning, on },
		{ "Unholy Might", 1.3, "You have Unholy Might" },
		{ "broken armour helps physical only", 1, toLightning, { conditionEnemyArmourBroken = true } },
		{ "Imploding Impacts helps every type", 1.25, toLightning .. "Fully Broken Armour you inflict increases all Damage Taken from Hits instead", { conditionEnemyArmourBroken = true } },
		{ "Withering Disintegration", 1.5, toChaos .. "Withering Disintegration\n100% chance to inflict Withered for 8 seconds on Hit", { multiplierWitheredStackCount = 10 } },
		{ "Withered leaves chaos hits alone without it", 1, toChaos .. "100% chance to inflict Withered for 8 seconds on Hit", { multiplierWitheredStackCount = 10 } },
		{ "Pain Attunement", 1.2, "Pain Attunement", { conditionLowLife = true, conditionBeenHitRecently = true } },
		{ "Doryani's Prototype copies your resistance", 2.1, toLightning .. "Enemies in your Presence have Lightning Resistance equal to yours\n-60% to Lightning Resistance" },
	})
	local function stat(name, key, want, before, after) read(before) local x = Out()[key] read(before .. after) local y = Out()[key] P(math.abs(y - want(x)) < 1 and "OK" or "WRONG", name, x, y, want(x)) end
	local coal = "Modifiers to Fire Resistance also grant Cold and Lightning Resistance at 50% of their value\n"
	stat("Coal Stoker", "ColdResistTotal", function(x) return x + 20 end, coal, "+40% to Fire Resistance")
	stat("Coal Stoker counts Fire and Cold lines", "ColdResistTotal", function(x) return x + 60 end, coal, "+40% to Fire and Cold Resistances")
	stat("PoB leaves all Elemental lines out of Coal Stoker", "ColdResistTotal", function(x) return x + 40 end, coal, "+40% to all Elemental Resistances")
	stat("Mind Over Matter halves mana recovery", "ManaRegenRecovery", function(x) return x / 2 end, "", "Mind Over Matter")
	stat("Eldritch Battery doubles mana costs", "ManaCost", function(x) return x * 2 end, "", "Eldritch Battery")
	stat("Phased Form", "TotalEHP", function(x) return x / 0.7 end, "", "Take 30% less Damage")
end
function Fuse()
	local function row(name, want, mods) read(mods) P(math.abs(Out().DetonationTime - want) < 0.005 and "OK" or "WRONG", name, Out().DetonationTime, want) end
	row("less and reduced detonation time multiply", 0.6, "40% less Detonation Time\n75% reduced Detonation Time")
	row("skill duration leaves detonation alone", 4, "50% increased Skill Effect Duration")
end
function Lance()
	bench("AverageHit", "", {
		{ "gain of Physical sees what the skill left", 1.024, "Gain 12% of Physical Damage as Extra Fire Damage" },
		{ "gain of Damage sees it all", 1.12, "Gain 12% of Damage as Extra Fire Damage" },
	})
end
-- Weapon sets (weapon-sets.md, blind-spots.md). g: 1 is the set I attack, 2 the curse, 3 the aura.
function Sets()
	local base, g, names = nil, {}, { Boneshatter = 1, ["Elemental Weakness"] = 2, Trinity = 3 }
	for _, x in ipairs(B.skillsTab.socketGroupList) do local i = x.gemList[1] and names[x.gemList[1].nameSpec] if i then g[i] = x end end
	local function hit(curse, aura) g[2].enabled, g[3].enabled = curse ~= nil, aura ~= nil g[2].set1 = curse ~= 2 g[3].set1 = aura ~= 2 return read("100% of Physical Damage Converted to Fire Damage", { configResonanceCount = 300 }).AverageHit end
	local function row(name, ok) P(ok and "OK" or "WRONG", name) end
	base = hit() row("swap weapon's damage stays in its set", math.abs(Out().MainHand.AverageHit - base) < 1 and Out().WeaponSwapSpeed == 0)
	local both, own = hit(1), hit(2) row("curse from set II uses set II's magnitude", both > base * 1.1 and (own / base - 1) / (both / base - 1) > 1.4)
	local aura = hit(nil, 2) row("PoB counts the other set's aura", aura > base * 1.3 and #OtherSetBuffs() == 1)
	ThisSetOnly() row("ThisSetOnly removes it", math.abs(Out().MainHand.AverageHit - base) < 1)
	row("SetsOf", SetsOf(g[1]) == "I" and SetsOf(g[2]) == "I+II")
	local near = {} for _, n in pairs(B.spec.nodes) do if n.type == "Notable" and OnTree(n) and n.path then near[#near + 1] = n end end
	table.sort(near, function(a, b) return #a.path < #b.path or #a.path == #b.path and a.id < b.id end)
	for set = 1, 2 do B.spec.allocMode = set B.spec:AllocNode(near[set]) end
	local _, _, _, _, a, b = B.spec:CountAllocNodes() row("each set spends the same points", a > 0 and b > 0)
	local keys = 0 for _, n in pairs(B.spec.nodes) do if n.type == "Keystone" and OnTree(n) and n.path and #n.path < 12 then B.spec:AllocNode(n) if n.allocMode ~= 0 then keys = keys + 1 end end end
	row("no keystone in a set", keys == 0)
end
-- Who deals the damage, and how it is counted (blind-spots.md). Essence Drain is one hit plus a debuff; a spectre has several skills.
function Counts()
	local function row(name, ok) P(ok and "OK" or "WRONG", name) end
	local ed, sp, drain = Group("Essence Drain"), Group("Spectre: Vaal Guard")
	drain = B.skillsTab.socketGroupList[ed].gemList[1].gemData.grantedEffect.id
	local function part(n) B.mainSocketGroup = ed MAIN = { group = ed, skill = drain, statSet = n } Settle() return Out() end
	row("the projectile is counted by its hit", part(1).AverageDamage > 0 and Damage(Out(), "AverageDamage") == Out().AverageDamage)
	local o = part(2) row("the debuff has no hit, and still counts", o.TotalDPS == 0 and o.TotalDot > 0 and math.abs(Damage(o) - o.TotalDot) < 1)
	row("one use is the whole debuff", math.abs(Damage(o, "AverageDamage") - o.TotalDotInstance * o.Duration) < 1)
	row("your own damage is not a minion's", Minions(o) == nil)
	local calc, base = Calc() local wand = Item("Rarity: RARE\nTest\nWithered Wand\nImplicits: 0\n100% increased Spell Damage")
	row("a swap is judged by the debuff", (Delta(calc({ repSlotName = "Weapon 1", repItem = wand }), base)) > 50)
	local cd = { TotalDPS = 0, TotalDot = 10, TotalDotInstance = 10, Duration = 5, Speed = 0.1 } row("a cooldown longer than the debuff halves it", Uptime(cd) == 0.5 and Uptime(part(2)) == 1 and Uptime(part(1)) == 1)
	local hits = { TotalDPS = 100, CombinedDPS = 100, AverageDamage = 50, Speed = 2 } CYCLE = { uses = 10, pause = 5 } local slow = Damage(hits) CYCLE.ramp = 5 local ramped = Damage(hits) local one = Damage(hits, "AverageDamage") CYCLE = nil
	row("a cycle counts the pause and the ramp", math.abs(slow - 50) < 0.01 and math.abs(ramped - 61.25) < 0.01 and one == 50 and Damage(hits) == 100)
	local dry = { TotalDPS = 100, CombinedDPS = 100, AverageDamage = 50, Speed = 2, ManaPerSecondCost = 100, ManaRegenRecovery = 20, Mana = 200 } MANA = { seconds = 10, extra = 10 } local paid = Damage(dry) local use = Damage(dry, "AverageDamage") MANA = nil
	CYCLE = { uses = 10, pause = 5 } local each = ManaSpent(dry) CYCLE.casts = 1 local once = ManaSpent(dry) CYCLE = nil row("strikes of one paid use cost once", math.abs(each - 50) < 0.01 and math.abs(once - 5) < 0.01 and ManaSpent(dry) == 100)
	local all, a, b = Sequence("Essence Drain", { { 1, 2 } }), nil, nil part(1) a = Damage(Out()) row("a sequence of one kind is its plain rate", a > 0 and math.abs(all / a - 1) < 0.001 and math.abs(Sequence("Essence Drain", { { 1, 1, 3 } }) / a - 3) < 0.001)
	row("damage counts only the casts mana pays for", math.abs(paid - 50) < 0.01 and use == 50 and Damage(dry) == 100)
	part(2) Put("Ring 1", "Rarity: RARE\nTest\nSapphire Ring\nImplicits: 0\n+30 to Intelligence") Settle() local before = Damage(Out()) Fill("Ring 1", 75) local side, need, odd = Rollable(Worn("Ring 1"))
	row("Fill makes a ring that can exist, and it helps", side.Prefix <= 3 and side.Suffix <= 3 and side.Prefix + side.Suffix >= 4 and need <= 75 and #odd == 0 and Damage(Out()) > before)
	Put("Ring 2", "Rarity: RARE\nTest\nSapphire Ring\nImplicits: 0\n+30 to Intelligence") Settle() Fill("Ring 2", 75, { lines = 3 }) local few = Rollable(Worn("Ring 2")) row("lines stops Fill early", few.Prefix + few.Suffix == 3)
	row("supports that use something up are known", Spends("Exploit Weakness") ~= nil and Spends("Rageforged I") ~= nil and Spends("Heft") == nil and Spends("Bleed III") == nil)
	Put("Weapon 1", "Rarity: RARE\nTest\nWithered Wand\nImplicits: 0\n100% increased Spell Damage") Settle() local was = Worn("Weapon 1"):BuildRaw() local ranked = BestBases("Weapon 1", 3) local top = true for i = 2, #ranked do top = top and ranked[i - 1][2] >= ranked[i][2] end
	row("bases are ranked and the worn one comes back", #ranked > 3 and top and Worn("Weapon 1"):BuildRaw() == was)
	Unique("Gloves", "Leopold's Applause") Settle() row("a unique is worn by name", Worn("Gloves").rarity == "UNIQUE" and Worn("Gloves"):BuildRaw():find("minimum of %-50%%") ~= nil and not pcall(Unique, "Gloves", "No Such Item"))
	local function guard(n) MAIN = { group = sp, minionSkill = n } B.mainSocketGroup = sp Settle() return Damage(Out()) end
	local plain = guard(1) row("a spectre's grenade is not its plain attack", MinionSkills()[2] == "Explosive Grenade" and guard(2) > plain * 2)
	row("the gem's count is the number of minions", Minions() == 3 and MainName() == "Spectre: Vaal Guard")
	row("a shared monster name is refused", not pcall(Monster, "Vaal Guard") and pcall(Monster, "VaalGuardMortarLiving"))
end

-- One option of an ascendancy choice, and a weapon mastery of the third set, both read back from the saved file.
function Choice()
	local function row(name, ok) P(ok and "OK" or "WRONG", name) end
	local function node(name) for _, n in pairs(B.spec.allocNodes) do if n.ascendancyName == "Master at Arms" and (n.dn == name or n.name == name) then return n end end end
	local pit, ruin = node("Pit Fighter") or node("Formative Years"), node("Weapon Mastery: Ruin") local text = pit and table.concat(pit.sd, " ") or ""
	row("the chosen option is taken, and only that one", text:find("Blood of the Arena") ~= nil and text:find("Sand of the Dunes") == nil)
	row("the mastery belongs to set 3", ruin ~= nil and ruin.allocMode == 3)
end
