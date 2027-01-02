# Scripting the lab

State files and `pob.py run` scripts are Lua 5.1 with PoB loaded. `scripts/lua/lab.lua` defines the helpers; read it, it is short. `B` is the open build, `P(...)` prints, `ARGS` holds extra arguments.

**These files are code** and run with the player's full permissions. Write them yourself, or read one from anybody else in full before running it. Save item text in its own file and load it with `File("gloves.txt")`, which looks beside the script: text pasted into the Lua could end its quotes and run.

## A run script

```lua
local calc, base = Calc()                       -- after this, calc(change) returns an output table
P("base", Line(base))

-- item and passives together, nothing committed
local q = calc({ repSlotName = "Amulet", repItem = Item(File("amulet.txt")), addNodes = { [Node("Honed Blade")] = true } })
P("both", string.format("dps %+.1f%%  ehp %+.1f%%", Delta(q, base)))

-- or commit changes and read the result
Take("Honed Blade")  Refund(12345)  Put("Gloves", File("gloves.txt"))  Settle()
P("committed", Line(Out()))
```

- `Settle()` before every `Out()`. PoB silently resets the chosen skill part on some edits.
- `calc` with `addNodes` needs every node on the path, not just the last one: `Node(x).path`.
- `Node("name")` picks the allocated or nearest match. Small passives share names, so use ids from `pob.py find`.
- `Damage(o)` is the damage per second in an output table, with ailments and damage over time: yours, or **one** minion's when you only summon. `Damage(o, "AverageDamage")` is one use.
- Compare within one run. After a committed change, call `Calc()` again for a new baseline.

## Gems

```lua
local g = B.skillsTab.socketGroupList[1].gemList[3]      -- group numbers: pob.py summary
local new = Gem("Concentrated Area")                     -- the real gem, where an item grants a skill of the same name
g.gemId, g.nameSpec, g.gemData = new.id, new.name, new
B.skillsTab:ProcessSocketGroup(B.skillsTab.socketGroupList[1]) Settle()
```

Group numbers shift when an item that grants a skill changes. After swapping a sceptre or a unique, find the group again by its gem name.

## Plans

`pob.py new plan.lua -o build.xml --level 90` starts from an empty character, runs the plan, prints `LEGAL` or each problem, and saves. A plan uses the verbs in `scripts/lua/make.lua` on top of the helpers above:

| Verb | Does |
|---|---|
| `Start(class, ascendancy)` | sets the class and takes the permanent campaign rewards for that level |
| `Attribute("Int")` | what travel nodes become; `FitAttributes()` at the end turns some into whatever gear and gems lack |
| `Put(slot, item text)` | equips an item; `File(name)` reads the text |
| `Skill{ "Gem", "Support", ..., quality = 20, set = 1 }` | adds a group; levels default to the highest the character can use |
| `Put("Weapon 1 Swap", ...)`, `set = 2` | the second weapon set: its weapon (`Weapon 2 Swap` for the off hand, `Weapon 1 Set 3` for the third set) and the skills ticked for it. `Path({...}, 2)` and `Grow(n, w, { set = 2 })` spend weapon set points there |
| `Main("Gem", 2)` | the measured skill; the number picks one inside a meta gem. `Main("Gem", 1, 2)` picks part 2 of a skill with several, such as an explosion |
| `Skill{ "Summon Spectre", minion = "VaalGuardMortarLiving", count = 3 }` | a monster, by the id `lookup --kind spectre` shows, and how many are out. Tamed Companion works the same way. `Main("Spectre: Vaal Guard", 1, nil, 2)` measures its second skill |
| `Ascend{...}`, `Path{...}` | takes named nodes in order by the shortest route. `Ascend` also takes one option of a choice, such as Pit Fighter. `Ascend({ "Weapon Mastery: Ruin" }, 3)` takes the free mastery of weapon set 3 |
| `Grow(points, weight, { avoid = {"life cost"}, max = 4 })` | spends points on the best gain each; weight 1 is all damage, 0 all health |
| `BestSupports("Gem", 4, { avoid = {...} })` | tries every support that fits and prints the runners-up. A `note` marks one that needs a condition, such as moving 10 metres first |
| `BestSupports(..., { parts = {2, 3}, tier = 2 })` | adds up several parts of the skill, so a support that helps one and hurts another is judged fairly; leaves out supports the character is too low for |
| `BestBuffs(136)` | what each persistent buff of up to 136 Spirit would add, with its extra mana cost. Run it when Spirit is left over |
| `CYCLE = { uses = 10, ramp = 5, pause = 1.6 }` | for a skill that builds up and then waits: 10 uses, each 5% stronger, then 1.6 seconds of pause and helper casts. Every damage figure then uses the real rate. Works in a state file too. Add `casts = 1` when the uses are strikes of one paid use, such as Eviscerate: PoB charges the mana for every strike |
| `Sequence("Tempest Flurry", { {1, 2}, {2, 1, 3}, {3} })` | the true rate of a combo whose strikes differ: `{ part, uses, hits per use }` for each. PoB rates every part as if it were repeated alone |
| `BestMods("Ring 1", 80)` | every modifier that slot could roll up to item level 80, by what one more would add. `BestMods("Weapon 1", 82, 8, "Desecrated")` ranks what a bone can add, which `Fill` leaves out |
| `Fill("Ring 1", 80, { roll = 0.5, weight = 0.7 })` | fills the open prefixes and suffixes with the best of those. Write needs on the item first. `roll` is the position inside the tier. `lines = 4` stops at four modifiers in all, as on an ordinary rare |
| `BestBases("Weapon 1", 5)` | ranks every ordinary base of that kind the character can wear, with the same modifiers on each. `BestBases("Weapon 1", 5, "Weapon 2")` swaps a pair |
| `BestUniques({"Gloves"}, 5)` | tries every unique in those slots, or in all of them, and shows the resistance each swap leaves short. Names under `text` have effects PoB does not read |
| `Unique("Gloves", "Name")`, `Supports("Gem", {...})` | wears a unique at middle rolls; links more supports to a group that exists |
| `Jewels(18, "Sapphire")` | spends up to 18 points on the nearest sockets and fills them |
| `Anoint{ avoid = {...} }` | adds the best notable not yet taken to the amulet |
| `Assumed()` | the damage resting on passives with a condition in their text |
| `MANA = { seconds = 20, extra = 140 }` | counts only the casts mana can pay for over 20 seconds; `extra` is mana a second from remnants, flasks or leech. `Grow`, `Fill` and `BestSupports` then value sustain by themselves. Works in a state file too |
| `METRIC = "AverageDamage"` | makes `Grow` and `BestSupports` judge one hit instead of damage per second |

Weapon set points cannot pass through the other set's branch. If `Grow` says nothing within reach helps, give that set its own branch with `Path`, or raise `max`.

`Grow` only sees what PoB can calculate. Name the pieces that make the build work with `Path`, then let it fill the rest, and read each notable it bought: it will happily pay with a downside PoB ignores.

`ThisSetOnly()` turns off persistent buffs the main skill's weapon set does not have; PoB counts them otherwise.

From level 80, `new` also prints a `clear` line with the main part's radius, chains, how many ordinary monsters one use could kill and the length of a cycle, and an `unfinished` line for each open modifier, empty socket, missing rune, quality, anoint or support, and spare Spirit.

`CONFIG` in a state file, or `SetConfig{...}` in a plan, replaces the whole scenario; anything you leave out goes back to PoB's default.

## CONFIG names

They are PoB's own option ids. Find them in `Modules/ConfigOptions.lua` inside the engine folder that `setup` prints, searching for the label shown in PoB. Ones used so far:

`enemyIsBoss = "Pinnacle"`, `enemyDistance`, `bannerPlanted`, `useFrenzyCharges`, `conditionConsumedFrenzyChargeRecently`, `conditionHitMeleeRecently`, `parryActive`, `configResonanceCount` (Trinity affinity, 0 to 300), `multiplierRage`, `conditionEnemyShocked` / `Chilled` / `Ignited` / `Pinned`, `conditionEnemyFireExposure` (and Cold, Lightning), `conditionMoving`, `conditionCritRecently`.

To price one piece of a rotation, turn its option off and rerun.
