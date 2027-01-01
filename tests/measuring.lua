-- Two places where PoB's comparison once disagreed with really wearing the item. Run by test_switchboard.py.
local raw for _, r in ipairs(data.uniques.body) do if r:match("^%s*Soul Mantle") then raw = "Rarity: UNIQUE\n" .. r:gsub("^%s+", "") end end
local it = Item(raw) local made = it.armourData.EnergyShield it:BuildModList()
P("QUALITY", made == it.armourData.EnergyShield and it.quality == 20 and "same" or "DIFFERENT", made, it.armourData.EnergyShield)
Put("Weapon 1", "Rarity: RARE\nTest Sceptre\nRattling Sceptre") Put("Weapon 2", "Rarity: RARE\nTest Focus\nTasalian Focus\n+100 to maximum Energy Shield") Settle()
local calc, base = Calc() local again = calc({ repSlotName = "Weapon 1", repItem = Worn("Weapon 1") })
P("SCEPTRE", Worn("Weapon 2") and math.abs(again.EnergyShield - base.EnergyShield) < 0.5 and "same" or "DIFFERENT", base.EnergyShield, again.EnergyShield)
-- each version of a unique holds its own line and no other version's
local function find(kind, name) for _, r in ipairs(data.uniques[kind]) do if r:match("^%s*" .. name) then return "Rarity: UNIQUE\n" .. r:gsub("^%s+", "") end end end
local vs, good = Versions(find("body", "Morior Invictus")), true
for _, v in ipairs(vs) do local own = 0 for _, l in ipairs(v.item.explicitModLines) do if l.variantList and v.item:CheckModLineVariant(l) then own = own + 1 end end good = good and own == 1 end
local belt = Versions(find("belt", "Byrnabas")) local old = Versions(find("gloves", "Northpaw"))
P("VERSIONS", good and #vs > 5 and #belt == 2 and #old == 0 and "same" or "DIFFERENT", tostring(good), #vs, #belt, #old)
-- "per Socket filled" counts, and the blank runes bring nothing else
local mana for _, v in ipairs(vs) do if v.name == "Mana" then mana = v.item end end -- mana, since life stays at 1 under Chaos Inoculation
local calc2, base2 = Calc() local bare = Item(mana:BuildRaw():gsub("\nRune: Blank", "\nRune: None")) bare.runes = {}
local a, b = calc2({ repSlotName = "Body Armour", repItem = mana }), calc2({ repSlotName = "Body Armour", repItem = bare })
P("SOCKETS", a.Mana > b.Mana + 50 and a.Life == b.Life and a.EnergyShield == b.EnergyShield and "same" or "DIFFERENT", a.Life, b.Life, a.Mana, b.Mana, a.EnergyShield, b.EnergyShield)
