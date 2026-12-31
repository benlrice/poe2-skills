# Defence

Patch 1.0. ✓ marks formulas recomputed by hand against Path of Building's output.

## Contents
Order of an incoming hit · Avoiding · Reducing · Pools · Biggest hit you survive · Stun and thresholds · Recovery · Judging a defence

## Order of an incoming hit

1. Evade, then block. Either stops the damage; a blocked hit can still stun.
2. Deflect: 40% of the damage is prevented.
3. "Taken as" shifts move damage to another type, which is then mitigated as that type.
4. Armour or resistance.
5. Increased and less damage taken.
6. Guard, then energy shield (or mana first with Mind Over Matter), then life. Runic Ward catches what would kill you.

The exact order of the layers in step 5 and 6 beyond this is Path of Building's model, not published rules.

## Avoiding

- ✓ **Evade**: `0.95 × evasion / (evasion + 4 × enemy accuracy)`, cap 95%. At level 82 (accuracy 2,114): 5,000 evasion is 35%, 10,000 is 51%, 20,000 is 67%.
- ✓ **Deflect**: `150% − 150% × accuracy / (accuracy + 0.12 × deflection)`, cap 95%. It does nothing at low rating and climbs quickly after.
- **Block**: `(shield's chance + flat) × (1 + increased)`, then the maximum (50% inherent; Path of Building's hard cap is 90%). Red-glow boss skills cannot be blocked. You cannot block while stunned or frozen.
- Evasion fails in bursts and does nothing against damage over time or ground effects. Pair it with something that softens the hits that land.
- **Blind** on enemies is 20% less accuracy for them.

## Reducing

- ✓ **Armour**: `armour / (armour + 10 × hit)`, cap 90%, physical only unless something says it also applies to other damage. With 10,000 armour: a 1,000 hit loses 50%, a 5,000 hit loses 17%.
- **Resistances**: 75% cap by default, 90% absolute. Endgame lowers elemental resistances by 60%.
- Each point of *maximum* resistance matters more than it looks: 75% to 80% is a fifth less damage taken.
- **"X% of armour also applies to elemental"** stacks with resistance: damage is multiplied by both.
- **Taken as**: moving 25% of physical into a capped element is strong, because armour is weak against exactly the big physical hits that kill.

## Pools

- **Life**: 12 per level plus items and tree. Giant's Blood halves the life Strength gives.
- **Energy shield**: recharges 12.5% of maximum per second ✓, 4 s after the last loss. Chaos damage removes twice as much. **Bleeding and poison go straight past it.**
- **Chaos Inoculation**: 1 life, immune to chaos damage and bleeding. Poison deals chaos damage, so it does nothing either.
- **Mind Over Matter**: *all* damage is taken from mana first, with 50% less mana recovery. Your mana for casting is now your health bar.
- **Eldritch Battery**: energy shield becomes mana, and costs double. Commonly paired with Mind Over Matter, turning three pools into one.
- **Guard**: a temporary buffer against hits, one at a time (the bigger is kept), up to 200% of maximum life.
- **Runic Ward**: used only when you would die. Regenerates 5% per second.
- **Phased or delayed damage** (Chronomancer's Phased Form, Blood Mage's Grasping Wounds): the hit is split over time, so recovery rate becomes mitigation.

## Biggest hit you survive

- Elemental or chaos: `pool ÷ ((1 − resistance + penetration) × (1 − armour share) × damage taken)`. For chaos, count energy shield at half ✓.
- **Penetration hurts more the better your resistance.** At 75%, 15% penetration is 60% more damage taken, and losing 7% to a curse is 28% more. Resistance above the cap absorbs the curse but does nothing against penetration.
- Physical, armour only ✓: `H = (P + √(P² + 0.4 × P × A)) ÷ 2`, P = pool and A = armour. 2,793 pool with 5,166 armour survives 3,238.
- "Effective health" averages this over damage types and adds avoidance. Two builds with the same figure can die to very different things, so report the lowest maximum hit next to it.

## Stun and thresholds

- Light Stun chance scales with hit ÷ stun threshold; below 15% counts as zero. Physical hits get 50% more.
- Stun threshold is based on life. Ailment threshold is **half your life** ✓. Low-life-pool builds (energy shield, Chaos Inoculation) need explicit threshold; Path of Building uses life *before* Chaos Inoculation for the stun part.
- Players take Heavy Stun buildup only while raising a shield, parrying, riding or sprinting. While Heavily Stunned you cannot block, deflect or evade.

## Recovery

- **Leech**: from hits, over 1 s, one instance per resource at a time. Damage above 40,000 in a hit counts as 40,000. Life leech is based on physical damage unless something widens it, and stops at full life.
- **Recoup**: a share of damage taken from hits, returned over 8 s.
- **Regeneration** works while you are being hit; recharge does not.

## Judging a defence

Name the killer first: a physical slam, an elemental spell, chaos, damage over time, stun-lock or freeze. Then find the layer that addresses it. Stacking a layer that is already strong reads well in "effective health" and changes nothing about the death.
