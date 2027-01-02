-- A whole build from a short list of choices. Copy it, fill in BUILD, and run it at each stage:
--   pob.py new plan.lua -o 95.xml --level 95
-- The values here only show the shape. They are not a recommended build. Runs take two to three minutes at level 95.
local BUILD = {
	class = "Sorceress", ascendancy = "Stormweaver", attribute = "Int",
	ascend = { "Strike Twice", "Shaper of Storms", "Refracted Infusion", "Constant Gale" },
	main = "Arc", part = 1, parts = nil,                 -- parts = { 2, 3 } when the skill does damage in several
	cycle = { uses = 10, pause = 0 },                    -- build-up skills: uses per volley, ramp, pause plus helper casts. casts = 1 when the uses are strikes of one paid use
	mana = { seconds = 20, extra = 180 },                -- mana a second beyond regeneration: a level 20 Mana Remnant is 281 every 2 s at most, a flask about 100
	helpers = { "Orb of Storms", "Frost Bomb" },         -- each must have a job in the engine
	buffs = { "Mana Remnants" },                         -- total Spirit must fit
	config = { resistancePenalty = -60, enemyIsBoss = "Pinnacle", -- then only what the engine really keeps up
		conditionCritRecently = true },
	avoid = { "life cost", "cost life", "bypasses energy shield" }, -- passive text that breaks the build
	supports = { keep = {}, avoid = { "Elemental Focus", "Concentrated Area" } }, -- keep: chosen by hand, such as what clears. avoid: breaks the engine or the clear
	uniques = {},                                        -- { Gloves = "Name" }: pieces that do a job no rare can. BestUniques finds candidates
	jewel = "Sapphire", jewelPoints = 18,
	weapon = { "Chiming Staff", "{enchant}{rune}+1 to Level of all Spell Skills\n{enchant}{rune}60% increased Spell Damage" },
	armourRune = "{enchant}{rune}20% increased Armour, Evasion and Energy Shield",
	-- base, then only what the character NEEDS there. Fill chooses the rest.
	gear = {
		Helmet = { "Kamasan Tiara", "+40% to Fire Resistance\n+40% to Cold Resistance" },
		["Body Armour"] = { "Enlightened Robe", "+56 to Spirit\n+40% to Lightning Resistance\n+40% to Cold Resistance" },
		Gloves = { "Opulent Gloves", "+40% to Fire Resistance\n+40% to Lightning Resistance" },
		Boots = { "Luxurious Slippers", "30% increased Movement Speed\n+40% to Fire Resistance\n+40% to Cold Resistance" },
		Belt = { "Utility Belt", "+40% to Fire Resistance\n+40% to Lightning Resistance\n+17% to Chaos Resistance" },
		Amulet = { "Stellar Amulet", "+110 to maximum Mana" },
		["Ring 1"] = { "Sapphire Ring", "+110 to maximum Mana\n+27% to Cold Resistance\n+27% to Lightning Resistance" },
		["Ring 2"] = { "Sapphire Ring", "+110 to maximum Mana\n+33 to Intelligence" },
	},
	itemLevel = 75, roll = 0.3, lines = nil,             -- six useful lines from high tiers: very good crafts. 65, 0.4 and lines = 4 for ordinary ones, 82 and 1 for perfect ones
}

Start(BUILD.class, BUILD.ascendancy) Attribute(BUILD.attribute)
local function rare(slot, base, needs, runes) Put(slot, "Rarity: RARE\nPlan " .. slot .. "\n" .. base .. "\nQuality: 20\nImplicits: " .. (runes and select(2, runes:gsub("{enchant}", "")) or 0) .. (runes and "\n" .. runes or "") .. (needs and "\n" .. needs or "")) end
rare("Weapon 1", BUILD.weapon[1], nil, BUILD.weapon[2])
local order = { "Helmet", "Body Armour", "Gloves", "Boots", "Belt", "Amulet", "Ring 1", "Ring 2" }
for _, s in ipairs(order) do if BUILD.uniques[s] then Unique(s, BUILD.uniques[s]) else rare(s, BUILD.gear[s][1], BUILD.gear[s][2], (s == "Helmet" or s == "Body Armour" or s == "Gloves" or s == "Boots") and (BUILD.gear[s][3] or BUILD.armourRune) or nil) end end
Skill{ BUILD.main, quality = 20 } Supports(BUILD.main, BUILD.supports.keep) for _, k in ipairs(BUILD.helpers) do Skill{ k } end for _, k in ipairs(BUILD.buffs) do Skill{ k } end
Main(BUILD.main, 1, BUILD.part) CYCLE, MANA = BUILD.cycle, BUILD.mana
SetConfig(BUILD.config)
Ascend(BUILD.ascend)

local function step(name) Settle() P("step", name, math.floor(Damage(Out()))) end
local how = { roll = BUILD.roll, lines = BUILD.lines } step("bare")
-- Weapon first: every later choice is judged against its modifiers.
Fill("Weapon 1", BUILD.itemLevel, how) step("weapon")
Grow(math.floor((Budget() - Used() - BUILD.jewelPoints) * 0.5), 0.7, { avoid = BUILD.avoid }) step("half the tree")
for _, s in ipairs(order) do if not BUILD.uniques[s] then Fill(s, BUILD.itemLevel, how) end end step("gear")
Grow(Budget() - Used() - BUILD.jewelPoints, 0.6, { avoid = BUILD.avoid }) step("tree")
Jewels(BUILD.jewelPoints, BUILD.jewel, how) step("jewels")
Anoint{ avoid = BUILD.avoid } step("anoint")
if Budget() > Used() then Grow(Budget() - Used(), 0.6, { avoid = BUILD.avoid }) end
BUILD.supports.parts = BUILD.parts BestSupports(BUILD.main, 5, BUILD.supports) step("supports")
FitAttributes() Settle() Assumed() BestBases("Weapon 1", 4) BestUniques(nil, 3)
if (Out().SpiritUnreserved or 0) >= 30 then BestBuffs(Out().SpiritUnreserved) end
for _, p in ipairs(BUILD.parts or {}) do Main(BUILD.main, 1, p) step("part " .. p) end Main(BUILD.main, 1, BUILD.part)
