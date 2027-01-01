# Ailments, buildup and debuffs

Patch 1.0, from the game's keyword text and constants. "Threshold" is the target's ailment threshold; the table in [damage.md](damage.md) has it by level.

## Damaging ailments

| | Base damage per second | Counts | Chance | Duration | Limit |
|---|---|---|---|---|---|
| **Ignite** | 20% of the hit's fire damage | fire | from Flammability | 5 s | strongest deals damage |
| **Bleeding** | 30% of pre-mitigation physical | physical | needs a source | 8 s (5 s on players) | strongest |
| **Poison** | 20% of pre-mitigation physical + chaos | physical, chaos | needs a source | 4 s | one, plus "+1 of your Poisons" |

- Totals over the full duration, per 100 damage counted: ignite 100, bleeding 240 (480 if moving or Aggravated), poison 80.
- The magnitude is fixed by the hit. Modifiers to your damage have already counted through the hit; scale further with **ailment magnitude**, "faster" and duration.
- Anything that changes damage *taken* in general (shock) raises ailment damage. Anything about *hits* (penetration, Armour Break) does not.
- Bleeding and poison bypass energy shield; ignite does not.
- **Aggravated** bleeding always counts the target as moving. An Aggravated ignite deals 100% extra.
- **Flammability**: 1% ignite chance per 5% of threshold dealt as fire. Instances stack to 100% and last 8 s each, so fast small hits reach full chance too. Non-hit sources such as Ignited Ground ignite at 50%. Oil gives 200% more, Covered in Ash 100% increased.
- **Below 100% ignite chance, fire damage counts twice**: a bigger hit ignites harder and more often. 50% more of it gave 2.25 times the ignite damage ✓ *(Path of Building's average)*, while 50% ignite magnitude gave 1.5. At full chance both give 1.5.
- One big hit suits ignite and bleeding; many hits suit poison with extra stacks. **Necrotic Poison** ignores the stack limit.

## Shock, chill

- **Shock**: 20% increased damage taken, 8 s (4 s on players). Chance is 1% per 4% of threshold dealt as lightning. The size is flat unless you have shock magnitude, so a bigger hit shocks more *often*, not harder.
- **Chill**: slows 30% to 50%, by cold damage against threshold, 8 s (2 s on players). Below 30% it is ignored, so **a cold hit under 30% of threshold does not chill at all**. At level 82 that is about 21,400 cold damage.

## Buildup: freeze, electrocute, heavy stun, pin

`buildup % = damage × scale ÷ threshold × 100 × (1 + increased) × more`

| | Scale | Counts | Duration | |
|---|---|---|---|---|
| **Freeze** | 2.1 | cold | 4 s (2 s) | |
| **Electrocute** | 1.7 | lightning, only from skills that say so | 5 s (2 s) | |
| **Heavy Stun** | 0.58 | all except cold | 3 s | physical 50% more, player melee 50% more, multiplied together |
| **Pin** | 4.2 | skills that say so | 3 s (2 s) | |

- Bosses multiply the threshold several times over, and it rises for a while after each success.
- **Consuming**: one freeze, electrocute or pin can be consumed once on normal and magic monsters, **twice on rares, three times on uniques** before it ends.
- **Primed for Stun** at 40% buildup on normal, 50% magic, 60% rare, 70% unique. Crushing Blows finish a Primed enemy.
- "Damage contributes to X" adds that type to the formula. For bleeding and poison you still need a chance to inflict.

## Other debuffs

| Debuff | Effect | Lasts |
|---|---|---|
| Exposure | −30% elemental resistances, strongest only | 4 s |
| Withered | 5% increased damage over time taken, 10 stacks | |
| Parried | 50% more attack damage taken, scaled by Parried Debuff Magnitude ([sources](interactions.md)); cannot evade attacks | 2 s |
| Intimidate | 10% increased damage taken, 10% reduced dealt | 4 s |
| Maim | 30% slower movement, 15% reduced evasion | 4 s |
| Hinder | 30% slower movement | 4 s |
| Blind | 20% less accuracy and evasion | 4 s |
| Critical Weakness | +1% total crit chance against it, 10 stacks | 8 s |
| Impale | stores 30% of physical; the next attack that cannot itself impale adds it, unscaled. Each such hit takes one, more with extra-extraction chance. Extracting from a *poisoned* target also erupts for 20% of the stored damage within 1.5 m | 20 stacks |
| Paralysis | 20% increased chaos damage taken. In the game's constants only: no gem, passive or unique names it | 5 s |

One curse per target by default, one mark per enemy. Rares take 30% less effect from curses, exposure and slows, uniques 50% less. Slows multiply with each other and stop at 25% of base speed.

## Magnitude, effect, chance

Three different words that are often mixed up:

- **Magnitude** comes from whoever applies it and sets its size.
- **Effect on you/on the target** belongs to the receiver and multiplies the magnitude.
- **Application** (chance, buildup, Flammability) only decides whether it lands.

## Where Path of Building differs

- It lets **cold** damage build Heavy Stun. The game's text says cold cannot. Ignore its stun number for cold hits.
- It weights ailments by your crit rate and average roll. Real play shows the best roll in the window, a little higher.
