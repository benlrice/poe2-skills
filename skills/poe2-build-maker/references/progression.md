# Progression by stage

Patch 1.0.1. What becomes possible when, and what makes the next step worth it. Levels, rewards and modifiers are game data. Lines marked *(guides)* are habits shared by several of 57 Maxroll guides; *(inferred)* is reasoning from the rules. **Plan a build as a chain of states, each playable by itself, with a condition the player can check for moving on.**

## Contents
The clock · Acts 1 to 3 · Acts 4 to 6 · Entering maps · Red maps · Endgame tiers · Solo self-found · When to switch

## The clock

| Act | Area levels | Elemental resistance penalty | Weapon set points so far, at the end |
|---|---|---|---|
| 1 | 1–15 | 0 | 4 |
| 2 | 16–32 | -10% | 8 |
| 3 | 33–45 | -20% | 12 |
| 4 | 46–53 | -30% | 16 |
| 5 | 54–60 | -40% | 20 |
| 6 | 61–64 | -50% | 24 |
| Maps | 65 and up | -60% | 24 |

**A gem's level is a character level**, so a skill's first level dates the whole engine:

| Gem level | 3 | 5 | 7 | 9 | 11 | 13 | 14 | 16 | 18 | 20 |
|---|---|---|---|---|---|---|---|---|---|---|
| Character level | 6 | 14 | 22 | 31 | 41 | 52 | 58 | 66 | 78 | 90 |

`lookup NAME --kind gem` prints the tier a skill starts at. An engine's start date is its **latest** part: gem, Spirit, notable, attribute or item.

| Spirit from the campaign | Total |
|---|---|
| Act 1, area level 11 | 30 |
| Act 3, area level 36 | 60 |
| End of the campaign, area level 61 | 100 |
| Body armour or amulet, from item level 16 | +30 or more each |

Ascendancy trials open in Act 2 (area level 22) and Act 3 (38). The third and fourth usually follow after the campaign *(guides)*.

## Acts 1 to 3: one skill, one good weapon

- **The weapon is the build.** Physical damage modifiers step up at item level 8, 16 and 33; "+2 levels" for spell wands at 24, for bows at 36. Check vendors when a new base level arrives *(guides)*.
- Supports are few and low, so prefer a skill that works unsupported. A builder and spender pair covers single target.
- **The first Spirit buff comes at 30.** Take clear speed or flat damage. Two cheap buffs can share 30 Spirit across weapon sets (`weapon-sets.md` in `poe2-mechanics`).
- First ascendancy: take what helps the leveling skill. Refunding costs gold, which grows with level, so early mistakes are cheap.
- Movement speed boots: 10%, then 15% at item level 16 and 20% at 33.
- Defence is life, flasks and killing first. Energy shield needs bases and modifiers that have not arrived.

## Acts 4 to 6: the engine arrives

- **Levels 41 to 58 unlock the last skills**, gem levels 11 to 14. This is the usual point for the real engine.
- Meta gems that take 100 Spirit fit only after the last campaign reward, or earlier with a Spirit amulet.
- "+2 levels" on amulets, and on helmets for minions or gloves for melee, starts at item level 41; "+3" for bows at 55.
- The penalty rises 10% an act, so gear that was capped is not. Carry resistances on rings and boots, which cost no damage.
- **Support tiers arrive late**: tier 2 in Act 2, tier 5 around the start of Act 5 *(guides)*. Judge a low-level plan with the supports it can have.
- Stronger spectres: bind from the zone where the monster lives, even if that means going back.
- Armour types are chosen here: start collecting bases for the endgame defence while keeping life.

## Entering maps: stop dying

In order: **75% elemental resistances, the Spirit for the main buffs, life or shield, then damage.**

- The last -10% lands with the first map. Resistance steps at item level 60 (31–35%) and 71 (36–40%) fix it with fewer slots.
- Movement speed 30% starts at item level 65, flat Spirit 54 on body armour at 65.
- **Move resistances instead of adding them.** One element 20% over and another short is the usual state after a few upgrades; swapping one ring line fixes it for free.
- Spend spare Spirit: the big damage buffs start at gem level 14, character level 58.
- Finish the tree's engine before its luxuries, and split the weapon set points now that there are 24.
- Chaos resistance is the one most often left behind. Plan either to raise it or to take a rule that removes it.

## Red maps: one defence, done properly

- **Commit to a layer that has a rule behind it**: a keystone or ascendancy notable that turns one stat into another (`building-blocks.md` in `poe2-mechanics`). Half of two layers is worse than one.
- **Chaos Inoculation** at about 5,000 to 6,000 energy shield *(guides)*. It makes life and chaos resistance modifiers worthless, which frees those slots. Before switching, remove anything that costs life or lets damage bypass energy shield. Convalescence (30 Spirit, both weapon sets) restarts the recharge on demand.
- **Critical strikes** pay once the weapon's base chance and accuracy carry them, or at once if an item makes them inevitable. Until then, those points do more elsewhere.
- Third and fourth ascendancies often **replace** an earlier choice instead of adding to it. Plan the refund.

## Endgame tiers

Tiers by **how hard a piece is to get**, which outlasts any price. A tier is done when its column is true, whatever the level.

| Tier | You have | It opens | Move on when |
|---|---|---|---|
| **1. Common** | Rares with four useful modifiers, common uniques, 20% quality, sockets filled, lesser runes | The engine at all: every slot pays a requirement | Resistances capped, all key buffs on, T10 or so without dying |
| **2. Targeted** | Modifiers picked for the build: + levels on weapon and amulet, attributes solved, a chosen anoint | The second multiplier, and dropping "fixer" nodes and rings | The weakest slot costs more than a modifier's worth of damage or health |
| **3. Crafted** | Five or six good modifiers on weapon and body; essences, desecration and omens; jewels with two or three matching modifiers; a boss unique that an engine is built on | Conversions and keystones with a high entry price: Chaos Inoculation, crit, aura stacking | The next upgrade is a top tier of a modifier already there |
| **4. Scarce** | Lineage supports, rare boss uniques, item level 75+ rolls: +3 amulet, +4 wand | New rules: extra fissures, walls into fissures, minions that fight on after death | The tree and gems no longer change |
| **5. Perfect** | Item level 82 rolls, fractures, good corruptions, both halves of a rare pair | Percentages, and slots freed for speed or rarity | Never required |

- **The marks are for tiers 3 to 5**, and every minimum for the start of tier 2 (`minimums.md` in `poe2-build-review`).
- **Price each tier by what it unlocks, not by its damage line.** A Spirit roll that fits one more aura, or an attribute roll that removes two travel nodes, often beats a damage tier.
- **Cheap before dear**: gem levels and quality, sockets and runes, anoint, refunds, jewels. Many players jump past these.
- **An enabler cannot be half owned.** If the engine needs a tier 4 piece, give the plan a tier 2 engine that shares the same tree and gear.
- Corruption comes last: afterwards almost nothing else can change.
- Level matters more than it looks: gem levels at 66, 72, 78, 84 and 90, and one more support socket on some granted companions at 65 and 90.

## Solo self-found

Rank pieces by **who decides whether you get them**:

1. **Certain**: campaign rewards, gems, tree, vendors, bench recipes.
2. **Repeatable**: a craft with a guaranteed modifier, rare bases, common uniques.
3. **Targetable**: a drop tied to one boss (`poe2-farming`). Count the keys and the kills.
4. **Chance**: everything that drops anywhere, and most lineage supports.

Build the engine from the first two, upgrade with the third, and treat the fourth as a reason to re-plan when it drops. Copying a trade plan often fails at a single category 4 item *(inferred)*.

## When to switch

Switch when **every** line is true, in town, with the refund gold in hand:

- The latest part of the new engine is owned and wearable: level, attributes, Spirit.
- Resistances stay capped with the new gear on.
- The lab says it is better *at this level, with this gear*, not with the finished set (`poe2-build-lab`).
- The old setup could be restored: keep its weapon and gems until the new one has cleared a few maps.

Shared parts make a switch cheap. Before leveling, list what the early and final setups have in common (weapon type, damage type, defence, tree region) and choose the early one for that overlap.
