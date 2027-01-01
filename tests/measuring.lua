-- Two places where PoB's comparison once disagreed with really wearing the item. Run by test_switchboard.py.
local raw for _, r in ipairs(data.uniques.body) do if r:match("^%s*Soul Mantle") then raw = "Rarity: UNIQUE\n" .. r:gsub("^%s+", "") end end
local it = Item(raw) local made = it.armourData.EnergyShield it:BuildModList()
P("QUALITY", made == it.armourData.EnergyShield and it.quality == 20 and "same" or "DIFFERENT", made, it.armourData.EnergyShield)
Put("Weapon 1", "Rarity: RARE\nTest Sceptre\nRattling Sceptre") Put("Weapon 2", "Rarity: RARE\nTest Focus\nTasalian Focus\n+100 to maximum Energy Shield") Settle()
local calc, base = Calc() local again = calc({ repSlotName = "Weapon 1", repItem = Worn("Weapon 1") })
P("SCEPTRE", Worn("Weapon 2") and math.abs(again.EnergyShield - base.EnergyShield) < 0.5 and "same" or "DIFFERENT", base.EnergyShield, again.EnergyShield)
