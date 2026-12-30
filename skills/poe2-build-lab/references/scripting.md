# Scripting the lab

State files and `pob.py run` scripts are Lua 5.1 with PoB loaded. `scripts/lua/lab.lua` defines the helpers; read it, it is short. `B` is the open build, `P(...)` prints, `ARGS` holds extra arguments.

## A run script

```lua
local calc, base = Calc()                       -- after this, calc(change) returns an output table
P("base", Line(base))

-- item and passives together, nothing committed
local q = calc({ repSlotName = "Amulet", repItem = Item(TEXT), addNodes = { [Node("Honed Blade")] = true } })
P("both", string.format("dps %+.1f%%  ehp %+.1f%%", Delta(q, base)))

-- or commit changes and read the result
Take("Honed Blade")  Refund(12345)  Put("Gloves", TEXT)  Settle()
P("committed", Line(Out()))
```

- `Settle()` before every `Out()`. PoB silently resets the chosen skill part on some edits.
- `calc` with `addNodes` needs every node on the path, not just the last one: `Node(x).path`.
- `Node("name")` picks the allocated or nearest match. Small passives share names, so use ids from `pob.py find`.
- Compare within one run. After a committed change, call `Calc()` again for a new baseline.

## Gems

```lua
local g = B.skillsTab.socketGroupList[1].gemList[3]      -- group numbers: pob.py summary
local new = nil
for id, d in pairs(B.data.gems) do if d.name == "Concentrated Area" then new = d end end
g.gemId, g.nameSpec, g.gemData = new.id, new.name, new
B.skillsTab:ProcessSocketGroup(B.skillsTab.socketGroupList[1]) Settle()
```

Group numbers shift when an item that grants a skill changes. After swapping a sceptre or a unique, find the group again by its gem name.

## CONFIG names

They are PoB's own option ids. Find them in `Modules/ConfigOptions.lua` inside the engine folder that `setup` prints, searching for the label shown in PoB. Ones used so far:

`enemyIsBoss = "Pinnacle"`, `enemyDistance`, `bannerPlanted`, `useFrenzyCharges`, `conditionConsumedFrenzyChargeRecently`, `conditionHitMeleeRecently`, `parryActive`, `configResonanceCount` (Trinity affinity, 0 to 300), `multiplierRage`, `conditionEnemyShocked` / `Chilled` / `Ignited` / `Pinned`, `conditionEnemyFireExposure` (and Cold, Lightning), `conditionMoving`, `conditionCritRecently`.

To price one piece of a rotation, turn its option off and rerun.
