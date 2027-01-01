# Interactions

Patch 1.0. From game text unless marked *inferred*.

## Contents
Stacks or not · Timing words · Triggers and energy · Charges, Rage and rivals · Keystones that rewrite rules · Uniques that grant skills · Exposure, Parried and banners · Pieces that need each other · Minions, companions, allies · Weapon sets · Supports · Passives · Finding combinations

## Stacks or not

| Same thing twice | Result |
|---|---|
| Exposure | strongest only; a second source is worth 0. Scale the one you have (below) |
| Shock, chill | strongest only, unless text says two of yours can apply (Strike Twice, Heavy Snows) |
| Ignite, bleeding | strongest deals damage |
| Poison | one, plus each "+1 of your Poisons"; Necrotic Poison is unlimited |
| Curses | one per target; Whispers of Doom and Incessant Cacophony add one each |
| Marks | one per enemy |
| Guard | bigger one kept, duration partly refreshed |
| Archon buffs | one at a time, then a 20 s recovery that starts when it ends. Dominion removes the recovery for 66% less effect |
| Banners | one per type; different types together |
| Slows | multiply, floor at 25% speed |
| Withered 10, Critical Weakness 10, Impale 20, Volatility 200 | up to the number |
| Leech | one instance per resource at a time, so bigger hits beat more hits |
| Two triggers on one skill | the skill is **disabled** |

## Timing words

- **Recently**: the last 4 seconds.
- **Consumed**: used up by the skill that names it. "Skills that have consumed a Frenzy Charge" gates on *that use*, not on having charges.
- **On use** is not "on trigger": triggering a skill does not count as using it.
- **On hit** needs a hit. Damage over time, and hits that were evaded, do not qualify.
- **While / against** is checked at the moment of the hit.
- **Opening Blow**: a hit on an enemy still above 65% life if normal, 80% magic, 90% rare, 95% unique.
- **Empowered** has no bonus of its own; other lines look for it. **Every Boosted skill counts as Empowered** (Ancestrally, Holyflame, Lunaris, Vampirically, Runically). An Ancestrally Boosted strike repeats through two spirits; other skills get 30% more damage and 25% area.
- **Detonation time** ignores duration modifiers. Only lines that name it work: Short Fuse, Caged Mammoth.
- **Surrounded**: 5 enemies within 3 m. **Presence**: 4 m around you, grown by Presence area, not skill area.
- **Low life** 35%.

## Triggers and energy

- Meta gems ("Cast on ...") build energy from the event and trigger when full. Skills they trigger cannot generate energy themselves, so loops do not feed themselves.
- Energy cost follows the triggered spell's cast time, and changes to *total* use time count double.
- Channelled skills cannot be triggered.
- Cast on Elemental Ailment gets 10 energy per enemy power for a freeze, 1 for an ignite or shock. Freezes are the engine; bosses freeze rarely.

## Charges, Rage and rivals

- Charges do nothing by themselves. A generator needs a spender, and a spender needs a generator that works on a lone boss, not only on kills.
- Resonance swaps which charge you gain: Power for Frenzy, Frenzy for Endurance, Endurance for Power.
- **Rage and Darkness push each other out**, and Valour blocks both. Do not plan a build on two of them, with one exception: **Inner Rage** turns Darkness an attack consumes into the same amount of Rage, and **Rageforged** on that attack spends 10 Rage for 35% more damage. The Rage arrives as the Darkness leaves ([Zizaran](https://www.youtube.com/watch?v=jv05etNesQM)).
- Berserk raises Rage's effect and drains life whenever Rage is not decaying. Its cost shows up in recovery, not in the damage figure.

## Keystones that rewrite rules

| Keystone | What it breaks or enables |
|---|---|
| Giant's Blood | Two-handers in one hand, so two of them or one with a shield. Triples martial weapon attribute requirements, halves Strength's life. Treefingers grants it and waives the main hand's Strength requirement |
| Iron Reflexes | All evasion becomes armour. Evasion gear and evasion auras now feed armour; evade chance is gone |
| Avatar of Fire | 75% of damage becomes fire and the rest is *lost* unless already fire. Convert the remaining 25% first, or start from fire. Damage gained as extra fire is kept; gained as any other type is lost ✓ |
| Blood Magic | No mana. Anything reading maximum mana reads 0; reserving life lowers your pool |
| Mind Over Matter + Eldritch Battery | Energy shield and mana become one pool in front of life. Pays twice the mana cost |
| Chaos Inoculation | 1 life. Life-based effects (Holyflame Link, stun threshold in game) collapse; energy shield is everything |
| Withering Disintegration | Withered boosts chaos *hits*; all damage over time is off |
| Resolute Technique | No crits, so crit supports, crit-triggered metas and "on crit" uniques are dead |
| Elemental Equilibrium | Infusion remnants you create change element: fire to lightning, lightning to cold, cold to fire |
| Whispers of Doom | Second curse, doubled activation delay. Aura curses (Blasphemy) hide the delay |
| Lord of the Wilds | A non-unique sceptre with a talisman. Half Spirit, and non-minion skills also lose half their reservation efficiency |
| Arcane Archery | Wand with a bow at half its bonuses |
| Embrace the Night | No Spirit at all, so no persistent buffs |
| Zealot's Oath | Excess regeneration fills energy shield; no recharge |
| Pain Attunement | 20% more damage for 8 s, but only after an enemy *hits* you while on low life. Crits against you always hurt more |

## Uniques that grant skills

Around 200 lines on uniques do. List them with `lookup "Grants Skill" --kind unique --limit 250`. Rules that decide whether one fits:

- The skill's level follows the item's own range and *not* your gems, unless a "+ levels" line covers its tag.
- It can take supports in its own panel group, and many cost Spirit.
- Take the item off, or swap to a set without it, and the skill is gone.
- Two copies of the same aura do not add up.
- Look for the pair, not the item: The Fallen Formation (Enduring Legacy) carries banners without planting them; The Flame of Hope supplies Blazing Vortex, which copies projectiles from *any* bow or crossbow skill shot into it; Svalinn supplies Cast on Block; Chernobog's Pillar turns block chance into fire damage.

## Exposure, Parried and banners

Each has a small base and a multiplier that is easy to miss.

**Exposure** ✓ = base × (1 + increased Exposure Effect), then 30% less on rares and 50% less on uniques.
- The base is 30%. **Subjugation**, on a banner, replaces it with 2% per 1,000 armour up to 50%, so 25,000 armour is enough. Defiance Banner's armour counts.
- Exposure Effect on the tree totals 220%, led by Overexposure and Alchemical Oil (40% each), Harmony of Elements (25%) and Aspect of the Sisters (20%). Also up to 55% on staves and wands, and Potent Exposure for spells.
- Curses are separate, so Elemental Weakness adds to it.

**Parried** ✓ = 50% more attack damage taken × (1 + increased Parried Debuff Magnitude).
- The tree holds 122%, which makes it 111% more: Reprisal 25%; Consistent Intake, Knight of Chitus and Reverberating Parry 15% each; the rest on small passives.
- Ancient Rune of Dueling adds 30% on a buckler or targe, Dunkelhalt 50%, a desecrated shield suffix 20 to 30%.
- Ways to inflict it: Parry, Engage with Greentusk in the off-hand, or Raise Shield with the notable Bastion of Light.

**Placed or worn banners.** Read whether a line says "Banners" or "Banners **you place**".
- The Fallen Formation's Enduring Legacy applies banners without placing them, at 50% less aura magnitude and 41% less area at level 20 (69% and 60% at level 1). Aura magnitude wins some back.
- **Subjugation and Refraction do nothing inside it**, because they need a placed banner. Patch 1.0.1 reworded all three to say so, without changing how they work. A second War Banner outside the armour, planted by hand, carries them and is not weakened.
- **Inspiring Leader** gives +25% to all elemental resistances **per banner** ✓: three banners are worth 75%, or about 37% inside Enduring Legacy before aura magnitude. That can free several suffixes, but the resistance goes when the banners do.

**Hidden notables** open once you hold others, and cannot be anointed. `pob.py lookup NAME --kind passive` prints "opens after". Three worth knowing:
- **The Hollowkeeper**, after First Teachings of the Keeper and First Principle of the Hollow: 50% reduced effect of curses on you, 35% of non-damaging ailments.
- **Commandments of Silence** and more Darkness, through Oath and then Teachings of the Brotherhood.
- **The Cup Runneth Over**, after the three Chalice notables: mana flasks recharge by themselves.

**Refund the way in.** Aspect of the Sisters opens after Solaris' Wrath, Lunaris' Despair and Viridi's Will, and is linked directly to all three. So once it is taken, it holds them, and the small passives around them can be refunded:
- Take everything needed to open the middle, then refund the smalls. **Only the one small you enter through has to stay**: five points for three notables and the middle *(seen in game, patch 1.0.1)*.
- Vial of Tainted Blood and Viridi's Boon are also linked to every notable they need, so the same should work there *(inferred from the tree)*. The Hollowkeeper, The Cup Runneth Over and Path of the Renegade are linked to only one of theirs, so the others keep their own path.
- Path of Building drops the middle when you refund a small. Measure with the smalls in place, then subtract what they give.
- Ruetoo's guide also refunds one of the three *notables* and keeps the middle *(guide, one source)*. Check that the game offers it before planning on that point.

Sources: game text, [poe2db on Subjugation](https://poe2db.tw/us/Subjugation) and [Enduring Legacy](https://poe2db.tw/us/Enduring_Legacy), and [Ruetoo's banner Tactician guide](https://www.youtube.com/watch?v=1AR4DbG89w0), whose ideas are checked above where marked ✓.

## Pieces that need each other

- **The Honoured Dead**: enemies you fully armour break count as on full life, and your crits break 500 to 750 armour. So "against full life" bonuses last the whole fight. Hinekora's Sight supplies the crits. [Palsteron](https://www.youtube.com/watch?v=JGaysvDCncw) levels warriors on the pair.
- **Herald of Chayula**: every *non-herald attack hit* adds the same flat Decay (108 at gem level 20), whatever its damage. Fast, many-hit attacks feed it best. With Threads of Chaos (Weaving Fire), its chaos explosions also ignite.
- **Impale on Herald of Chayula**: the explosions impale, but they ignore your weapon, so the impales need flat physical damage from elsewhere, such as gloves and rings *([CaptainLance9](https://www.youtube.com/watch?v=JxOu0RJJbfM), one source)*.
- **Shadow Assault with Ancestral Crescendo**: the final strike is Boosted, so also Empowered. With "Hits with Empowered Attacks Impale" (an Assassin coin, or Weapon Mastery: Malice) each one leaves an impale for the next to extract, which feeds Jagged Edge.
- **Winter's Bite**: its Opening Blow freezes, once per enemy and at 40 to 50% less duration. The text makes no exception for bosses, and [Zizaran's editor](https://www.youtube.com/watch?v=jv05etNesQM) freezes pinnacle bosses with it from the second weapon set, expecting a fix.
- **Uruk's Smelting**: 70% more armour break, and each full break adds a permanent 5% physical damage taken, up to 20%. A Mail Breaker breaks 400 to 500 armour on every ambushing hit.
- **Lundara's Gale**: cooldown recovery on the storm it supports also speeds up the Gale.
- **Pyromantic Pact** (Infernalist): 4% extra fire per 100 *current* mana, doubled on high mana, for a cost based on maximum mana. It wants a large pool that stays full.
- **Bat Idol** on boots drops blood ground as you move and costs 25% of your life per second. Sanguine Rite turns blood ground into Satiated, and Vampiric Embrace turns full Satiated into Onslaught.
- **Bloodmark triggers** such as "Trigger Ice Fragments when you Hit a Frozen enemy" are on the weapon; jungroan reports his still working from the [other weapon set](https://www.youtube.com/watch?v=x8jOL70A0T8) *(guide, one source)*.

## Minions, companions, allies

- Your damage modifiers do not reach minions. Reaching them takes "Minions", "Companions" or "Allies in your Presence" (Warlord Leader).
- Some effects copy *your weapon* to allies: The Mórrigan's Balance (60% to companions), Watch How I Do It (25%), The Fallen Formation (10–15%). For those, your weapon's base damage is the minions' upgrade.
- One companion by default. Trusted Kinship allows two different types; Sylvan's Effigy any number of different types. A pack counts as one.
- The Knight's Squire has its own gear and gems: see `squire.md` in `poe2-meta`.

## Weapon sets

- Each set has its own Spirit, attributes from weapons, and set-specific passives. An aura can be on in one and off in the other.
- Combo is lost on a swap, and Elemental Surges stay with their weapon. Ground effects and debuffs you already placed appear to stay *(inferred; test it)*.
- Buffs saying "Must be active in both Weapon Sets" (Eternal Rage, Convalescence) must be paid for twice.
- A sceptre's Spirit and resistances leave with it on a swap. A life regeneration aura paid for that way can drop while Berserk is still draining you *(guide)*.
- Common split: one set applies exposure, marks and charges; the other lands the hit.

## Supports

- The same support can sit in several skills at once; ladder characters run one support in three or four groups. Lineage supports are the limited ones.
- "More damage" supports often charge it back in speed, area or cost. Compare them as a whole in the lab.
- A support must match the skill's tags; a mismatch shows greyed out.
- Supports count by *colour* for some passives and keystones, so a swap can silently switch off a defence.
- Lineage supports are unique drops and often change the rule, not the number.

## Passives

- Small passives cost the same as notables. Titan's Hulking Form raises small ones by 50%.
- Radius jewels read the notables in range, allocated ones only when the text says so.
- An anoint gives any notable with a recipe, so use it for the one that is far away, not one you pass.
- Zarokh's Gift is an anoint for a jewel socket: compare it with your best spare jewel.
- Weapon-set passive points only work in their set.

## Finding combinations

1. Write what the skill *needs* (a charge, Parried, freeze, Glory, a corpse, a remnant).
2. `lookup` that word across `support`, `passive` and `unique`: every generator and every spender.
3. Check each pair with the five gates in SKILL.md.
4. See whether anyone plays it: `poe2-meta`.
5. Price it with each piece switched off: `poe2-build-lab`.
