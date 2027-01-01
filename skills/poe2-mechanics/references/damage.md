# Damage

Patch 1.0. Formulas are Path of Building's own (0.28.1), restated. Those marked ✓ were recomputed by hand and matched its output on three unlike builds.

## Contents
Order of a hit · Conversion · Increased and more · Crit · Accuracy · Enemy mitigation · Speed and DPS · Enemy numbers · Worked example

## Order of a hit

1. **Base**: weapon damage (attacks) or the gem's own (spells), times the skill's damage percentage.
2. **Added damage**, scaled by the skill's effectiveness. A slow skill with 300% gets three times the flat roll a 100% skill does.
3. **Conversion and "gained as extra"**, the skill's own first, then everything else.
4. **Increased**, then **more**, for the final type.
5. **Crit**.
6. **Enemy**: hit chance, resistance or armour, then damage taken.

## Conversion and gain

- Each of the two conversion steps caps at 100%; above that, every part is scaled down to fit.
- Converted damage uses modifiers of the **new type only**. This is unlike Path of Exile 1.
- "Gain X% as extra Y" adds Y without removing anything. Two gains do not feed each other ✓.
- **Read what the gain counts.** "Gain X% of **Damage**" reads the whole hit, so conversion never hurts it. "Gain X% of **Physical** Damage" reads only physical, and a skill's own conversion has already taken its share. On Glacial Lance (80% cold by itself), 12% of Damage as extra fire adds 12%, and 12% of Physical adds 2.4% ✓. Burning Strikes, Unquenchable Iron and Electrocuting Exposure are of the Physical kind.
- **Unsettled**: the same physical gain when *gear or supports* do the converting. Path of Building converts first, so at 100% converted the gain is worth 0. The game's text puts both in the same step without giving an order, and guides disagree. Test it: with everything converted, take the gain off and see whether its damage type leaves the skill's tooltip.
- Damage over time can be neither converted nor gained.
- **Consequence**: converting everything to one type makes one penetration, exposure and increased-damage line cover the whole hit. Splitting types feeds effects that count elements, and costs that focus.

## Increased and more

`damage = base × (1 + sum of increased − sum of reduced) × product of each (1 + more)`

- Value of a new increased line = `added / (100 + current increased)`. With 300% already, 40% increased is worth 10%.
- "More" keeps its full value whatever you have.
- Effects that depend on state ("against Rare and Unique", "while Surrounded") sit in the same buckets, only gated.

## Crit

- `chance = (base + flat) × (1 + increased) × more`. Base is the weapon's for attacks, the gem's for spells.
- Base Critical Damage Bonus is +100%, so a crit deals 2×. Average gain ✓ `1 + chance × bonus`.
- An attack crit makes a second accuracy check. If it fails the hit still lands, without the crit.
- **Lucky** chance: `1 − (1 − c)²`. **Inevitable** crits: reroll until a crit lands, each reroll costing 50% of the bonus (additive), so high base chance still matters.
- **Critical Weakness**: +1% *total* chance per stack, up to 10. **Resolute Technique**: accuracy doubled, no crits.
- In 1.0 most crit chance left the tree.

## Accuracy

- ✓ Your chance to hit: `1.25 × accuracy / (accuracy + 0.3 × enemy evasion)`, from 5% to 100%.
- Attacks lose accuracy with distance: none within 2 m, up to 90% less past 9 m.
- Spells do not check accuracy.

## Enemy mitigation

- **Resistance**: `× (1 − resistance)`. Curses and exposure can take it below 0. **Penetration stops at 0** ✓: against an enemy already at 0 or lower it does nothing. Leopold's Applause (gloves) moves that stop to −50%, so with them penetration keeps its value under curses and exposure ✓.
- So lower resistance first, then count penetration only on what is left. Quote penetration with your exposure and curses on; without them it looks two or three times better than it is.
- **Armour** (physical hits): `reduction = armour / (armour + 10 × hit)` ✓, enemies capped at 75%. Big hits ignore most of it.
- **Armour Break** at 0 removes it and adds 25% increased physical damage taken from hits, for 15 s. You break 3× against normal and 2× against magic monsters.
- **Damage taken** multiplies the result, in two buckets. Every *increased* source adds up first ✓: shock 20%, Intimidate 10% and fully broken armour 25% (physical hits) make +55%, not 1.2 × 1.1 × 1.25 = +65%. *More*, such as Parried, multiplies separately. A second increased source is worth less than it says: Intimidate adds 8.3% to a shocked enemy.
- Debuffs weaken on tougher monsters. Curses, exposure and slows: 15% less on magic, 30% less on rare, **50% less on unique**.

## Speed and DPS

- ✓ `DPS = average hit × hit chance × uses per second`. Skill speed adds to attack or cast speed in one bucket.
- **Double damage** chance D and triple T: `× (1 + D + 2T)`. **Lucky damage** averages `min/3 + 2·max/3`.
- Cooldown skills gain nothing from speed past their cooldown.
- Rage is 1% more *attack* damage each, 30 by default.

## Enemy numbers

Path of Building's tables for an ordinary monster:

| Level | Life | Armour | Evasion | Accuracy | Ailment threshold | Stun and freeze threshold |
|---|---|---|---|---|---|---|
| 65 | 6,555 | 2,023 | 663 | 1,114 | 9,649 | 26,703 |
| 75 | 18,609 | 3,617 | 819 | 1,632 | 34,602 | 106,973 |
| 80 | 31,065 | 4,803 | 905 | 1,964 | 65,527 | 213,635 |
| 82 | 32,956 | 5,375 | 941 | 2,114 | 71,303 | 236,905 |
| 84 | 34,963 | 6,011 | 977 | 2,273 | 77,079 | 260,175 |

Its boss presets: *Boss* has 30% elemental resistance. *Pinnacle* has 50%, 1.5× armour, and hits with 3% penetration. *Uber* also takes 70% less damage. The armour and evasion multipliers are averages over **Path of Exile 1** bosses, so treat boss armour as a rough guess.

## Worked example

A hit of 1,000 physical, 60% converted to cold, 20% of damage gained as extra lightning. 150% increased cold, 80% increased lightning, 100% increased physical, one 30% more.

- Physical left 400, cold 600, lightning 20% of 1,000 = 200
- Physical 400 × 2.0 × 1.3 = 1,040; cold 600 × 2.5 × 1.3 = 1,950; lightning 200 × 1.8 × 1.3 = 468
- Boss at 50% resistance, exposure −30% halved to −15%, 10% cold penetration: cold takes 0.75, lightning 0.65
- Physical against 5,375 armour: 5,375 ÷ (5,375 + 10,400) = 34% reduction, so 686
- Total: 686 + 1,462 + 304 = **2,452**
