# Comet Stormweaver

Patch 1.0, written 31 December 2026. Made with `poe2-build-maker` as a worked example. **Nobody has played this exact version**: Path of Building says it is legal, and its main choices match the ladder.

## In short

You throw quick lightning, fire and cold spells to shock, ignite and freeze. Those ailments fill Cast on Elemental Ailment, which drops Comets on whatever you are hitting. You never wait for Comet's 2.4 second cast.

- **Play it if** you want big area hits while staying mobile, on ordinary rare gear and no required unique.
- **Skip it if** you dislike picking up remnants, or want few buttons on bosses.

## How it works

1. Spark, Orb of Storms and Firestorm hit often and inflict ailments. Each shock, ignite or freeze from your own hits gives energy. Shaper of Storms lets all your damage count toward shock chance, and Strike Twice lets a target hold two shocks. [game]
2. At full energy, Cast on Elemental Ailment triggers Comet with no cast time. Triggered skills give no energy, so Comet never feeds itself. [game]
3. Frost Bomb applies exposure, then leaves an infusion. Elemental Equilibrium turns that cold infusion into a **fire** one, which Comet consumes for about 84% more damage. It also turns Orb of Storms' infusion into a cold one, which Spark consumes for a full circle of sparks. [game, lab]
4. Refracted Infusion adds a second, different infusion to each one you collect. Storm's Recollection makes your remnants appear a second time. [game]
5. Mana Remnants pays for your spells. Chaos Inoculation removes chaos damage as a threat, so energy shield is the only health that matters.

Firestorm can consume every infusion type, including the fire one Comet wants. Cast it before you collect, or accept the trade while clearing. [inferred]

## Rotation

**Maps**: Orb of Storms into the pack, Spark until it dies, walk through the remnants.

**Bosses**: Elemental Weakness (it lands after 1.5 seconds), Frost Bomb, Orb of Storms, Firestorm. Collect the infusions, then Spark and move. Renew Frost Bomb when it is ready and the curse every 9 seconds.

## Leveling

| Until | Do |
|---|---|
| your first level 11 skill gem | Spark as the main skill, Frost Bomb, then Living Bomb (level 3 gem) and Orb of Storms (level 5) |
| the trigger is ready | **Self-cast Comet.** Living Bomb leaves the fire infusion it wants. Take spell, elemental and cold damage |
| **100 Spirit and a level 14 skill gem** | Swap to Cast on Elemental Ailment with Comet inside, and take Elemental Equilibrium |
| 160 Spirit | Add Mana Remnants and Convalescence. The campaign gives 100 in total; the other 60 comes from a body armour and an amulet |
| energy shield near 4,000 (rule of thumb) | Take Chaos Inoculation |

A Chiming Staff works from level 25 to the end of the game.

## Gems

| Group | Level 45 | Level 65 and up |
|---|---|---|
| Comet | Concentrated Area, Considered Casting, Efficiency II | inside **Cast on Elemental Ailment**, with Spell Cascade, Elemental Focus, Boundless Energy II |
| Spark | alone | Rapid Casting II |
| Others | Living Bomb, Frost Bomb, Elemental Weakness, Mana Remnants | Orb of Storms, Firestorm, Frost Bomb, Elemental Weakness, Mana Remnants, Convalescence; Siphon Elements at 190 Spirit |

- **Spell Cascade** makes each Comet 30% weaker and adds one on either side. For a single small target, swap it for Concentrated Area: that raises one Comet by 86%.
- **Elemental Focus** adds 25% and stops Comet causing ailments, which costs nothing because triggered hits give no energy.
- **Boundless Energy II** gives 45% increased energy. The lab cannot price it; keep it.
- Give Spark, Orb of Storms and Firestorm supports that add hits or ailment chance as sockets open. Keep Elemental Focus off them: it would stop the engine.

## Tree

Order at level 90, with total points spent:

Raw Power (5), Elemental Force (8), **Elemental Equilibrium (24)**, **Chaos Inoculation (35)**, Patient Barrier (38), Invocated Efficiency (42), Enhanced Barrier (45), Endless Blizzard (49), Glaciation (50), All Natural (56), Pure Energy (60), Direct Approach (63), Flurry (68), Dampening Shield (70), Brain Freeze (74), Harmony of Elements (77), Turn the Clock Forward (85), Turn the Clock Back (87), Critical Overload (94), Potent Incantation (98), Melding (107), Insightfulness (110), Stripped Defences (113).

- **Invocated Efficiency** (triggered spells deal 40% increased spell damage) and **Endless Blizzard** (+1 to all cold skills) are the standouts.
- Skipped on purpose: anything that adds a life cost. With Chaos Inoculation you have 1 life, and your skills would become uncastable.
- Ascendancy: Refracted Infusion, then Storm's Recollection, Shaper of Storms, Strike Twice.

## Gear

Damage lost when the piece is removed, for one Comet at level 90:

| Slot | Must have | Then | Item level | Worth |
|---|---|---|---|---|
| **Staff** | + levels to cold spells, damage gained as extra cold | cast speed, spell crit chance, crit damage | 60 | -70% |
| **Amulet** | +2 spell levels, Spirit | mana, elemental resistance, cast speed | 60 | -25% |
| **Body** | energy shield (flat and %), Spirit | resistances | 70 | -43% health |
| **Helmet, gloves, boots** | energy shield, 30% movement speed on boots | mana, resistances | 60 to 65 | -22 to -35% health each |
| **Rings, belt** | mana, resistances | cast speed on rings | 60 to 65 | small |

Cast speed makes your own spells quicker, so it raises how often Comet drops. PoB does not show that.

Fix them in that order: staff levels, 160 Spirit, 75% resistances, then energy shield. The plan uses rares only; a Nascent Hope charm, which starts energy shield recharge, is on more than half of the ladder's versions.

## Crafting

The staff and body armour are the two worth making. Ask `poe2-crafting` with the base and item level: the staff wants its level modifier secured first and the rest filled around it, and the body wants flat plus percentage energy shield with Spirit.

## Numbers

Pinnacle boss for level 90, ordinary boss for 65, normal enemy for 45. Cursed and exposed, fire infusion in the second Comet column. Path of Building estimates.

| Level | One Comet | Fire-infused | Energy shield | Effective health | Biggest physical / fire hit |
|---|---|---|---|---|---|
| 45, self-cast | 12,400 | 24,000 | 1,390 | 4,300 | 2,500 / 10,100 |
| 65, triggered | 14,800 | 27,800 | 5,250 | 12,900 | 6,400 / 26,800 |
| 90, triggered | 46,300 | 85,000 | 7,000 | 16,800 | 7,000 / 25,900 |

There is no damage per second here on purpose. It depends on how often you trigger, and Path of Building cannot calculate that. Time it in game: count Comets over ten seconds on a rare monster and multiply.

## Weak points

- **Physical hits**: the lowest of its limits, with no armour or evasion behind the shield.
- **Bosses give less energy than packs.** The lab puts a single Spark hit at about 1% to shock a pinnacle boss, so many small hits matter more than one big one. This is the first thing to test in game.
- **Curse and freeze immunity**: an uncursed target takes about 14% less.
- **Mana**: spells cost far more than you regenerate, so fighting without collecting remnants will empty you.

## Compared with the ladder

100 highest-listed Comet Stormweavers on poe.ninja, trade league, 31 December 2026:

| Choice | Ladder | Here |
|---|---|---|
| Comet triggered, through Cast on Elemental Ailment | 98% | yes, after leveling |
| Mana Remnants | 97% | yes |
| Frost Bomb | 96% | yes |
| Each of the four ascendancy notables | 82 to 92% | all four |
| Rare staff | 88% | yes |
| Spell Cascade on Comet | 87% | yes |
| Elemental Weakness | 80% | yes |
| Chaos Inoculation | 59% | yes |
| Elemental Focus on Comet | 57% | yes |
| Elemental Equilibrium | 54% | yes |

Those characters are level 98 to 100. The ones with Chaos Inoculation mostly show 8,000 to 11,000 energy shield, against 7,000 here on middling rares.

## Import

Codes for Path of Building: [level 45](code-45.txt), [65](code-65.txt), [90](code-90.txt). In the app: Import/Export, paste, Import. The [plan](plan.lua) rebuilds all three.

## Sources

Game text and calculations: Path of Building Community (PoE2) 0.28.1. Popularity: [poe.ninja](https://poe.ninja/poe2/builds/conquerorsofwraeclast?class=Stormweaver&skills=Comet).
