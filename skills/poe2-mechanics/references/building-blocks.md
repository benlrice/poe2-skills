# Building blocks

Patch 1.0.1. Parts to design or refine a build with, sorted by the job they do. Everything is game text except lines marked *(inferred)* or *(player)*; ✓ was also measured in Path of Building. Numbers are at gem level 20. **Pick a job the build is missing, then `lookup` the piece for its current text.** What people play now is a separate question: `poe2-meta`.

## Contents
Joining parts · One action, many hits · Setup and payoff · Making and spending resources · One stat becomes another · Changing the enemy · Passing things to allies · Defence that rewrites a rule · What each ascendancy changes

## Joining parts

An engine is a chain: **something makes a state, something spends it, something multiplies the spender.** A part joins two others when its output is the other's input. Check each joint for:

- **Supply**: does the maker work on a lone boss, or only on kills?
- **Theft**: does another skill spend the same thing first? Charge Inhibitor stops a skill consuming charges, and gives it 15% more damage while you hold one.
- **Wording**: "use" is not "trigger", "hit" is not damage over time, "you place" is not "you have".
- **Side effects**: a support that lifts one half can starve the other. Elemental Focus stops ailments, and with them Mana Remnants and every trigger on ailments; Fire Attunement halves the lightning half of a fire and lightning skill; less area shrinks clear.
- **Pace**: the slowest maker sets the rate. More damage on the spender does not fix a starved engine.
- **Rivals**: Rage, Darkness and Valour push each other out (`interactions.md`).

## One action, many hits

| Part | Multiplies |
|---|---|
| **Blazing Vortex** | Any arrow, spear or bolt fired into it: 7 copies at 13% less damage, 6 m range, gone after 3 hits. Copies can be copied by the next Vortex. Returning projectiles cannot |
| **Aftershocks** | Slams you use yourself. Hrimnor's Hymn adds one; Earthbreaker 35%, Clawed Hammer 10%, Caged Mammoth 10% surpassing chance. Above 100%, surpassing chance keeps counting |
| **Fissures** | Kaom's Madness adds 3 (20% less damage and speed, 30% less area); Devastation 30%, Splitting Ground 20%, Clawed Hammer 15% surpassing chance |
| **Ahn's Citadel** | Turns a wall skill into a fissure, so a wall can use the row above *(inferred; check both supports light up)* |
| **Volcanic Fissure, Volcano** | Stay on the ground and answer *other* slams: an aftershock, or another spray |
| **Ancestrally Boosted** | A strike repeats through two spirits |
| **Ember Fusillade** | Every Ember adds 5% to those after it. Up to 10, and extra projectiles raise that limit. Recasting resets the hover timer, so they fire only when casting stops. At 0.4 s a cast it loads quickly, and extra projectiles do nothing for a volley you release early |
| **Mirage Deadeye** | Firing a projectile attack makes a mirage that uses other socketed ones |
| **Lundara's Gale** | A storm skill fires twisters every 2.5 s for its whole duration. Cooldown recovery on the storm speeds it up |
| **Kalguuran and Karui Standard** | Placed banners keep making runes, or protrusions that a warcry shatters. Both speed up with cooldown recovery |
| **Hollow Focus** | Bells every 2 s that burst on your hits, and every hit on a bell is a critical hit |

**Spend overkill on reach.** When one hit kills ordinary monsters several times over, a support that chains for "less Hit damage after Chaining" costs clear nothing, and costs bosses only its slot, because the first hit is whole. Read where a penalty applies: "after Chaining" and "after Forking" spare the first target, a plain "less Damage" does not.

**Shorter waits help both jobs.** Less skill effect duration shortens a hover or fuse, so maps die sooner and the boss cycle repeats faster. It also shortens anything the same skill leaves behind.

## Setup and payoff

| Setup | Payoff |
|---|---|
| **Frozen** | Concussive Trap, Shred and Fragmentation Rounds each get an extra explosion or fragments. Only Fragmentation Rounds say they consume the freeze |
| **Parried** | Engage consumes it for 3 Frenzy Charges; Bloodied Blade for a bleeding explosion. **Greentusk** in the off hand makes Engage apply Parried itself. In the main hand, every hit counts as consuming it without removing it |
| **Ready Stance** (hold certain sword skills) | Charged Slash becomes a spin with chaining projectiles; Earthrend leaves a row of Buried Blades, which lightning beams then charge |
| **Oil** | 30% exposure and 40% slow by itself; a detonator or Ignited Ground lights it |
| **Stormblast Bolts, grenades, gas** | Go off when hit by a **Detonator** skill, such as Explosive Shot. Lightning beams that chain to them also set off Stormblast Bolts |
| **Shield Wall** | Your slam, warcry or Shield Charge shatters it for 100% more damage. Its damage grows with *armour on the shield* |
| **Impale** | A later *attack* hit extracts it. A hit that can inflict Impale cannot extract one, so plan two skills, or a combo where only some strikes impale |
| **Contagion** | On death it spreads itself, curses and other chaos debuffs, and deals 100% more per spread, up to 300% |
| **Corpse or dying minion** | Detonating or reanimating a Contagion corpse carries Contagion along |
| **Elemental Infusion** | Comet spends fire, Spark cold, Ember Fusillade lightning, **Firestorm all three**, so Firestorm can eat what another spell needs |

**Delayed detonations.** Time left = base × (1 − less) × (1 − reduced). An aftershock with a 4 s base, Short Fuse I (40% less) and a 75% Caged Mammoth lands in 0.6 s; with a 25% one, 1.8 s ✓. Short Fuse II is 80% less time for 30% less damage. Skill duration changes none of this.

## Making and spending resources

| Resource | Makers | Spenders |
|---|---|---|
| **Frenzy Charge** | Engage on Parried; Resonance swaps another charge for it | Eviscerate: 3 strikes each, 4 at 20% quality, and none can be gained while it runs; Bloodied Blade |
| **Rage** | Ferocious Roar: 2 per enemy Power. On melee hit: Rage I to III, Bestial Rage, or Short Temper (5 a hit after spending a Frenzy Charge, so Eviscerate fills it by itself) | Rageforged; Bhatair's Vengeance reads it without spending |
| **Glory**, separate for each skill | Depends on the skill: hitting (Sandblast), igniting (Ancestral Cry), **gaining Rage while already full** (Walking Calamity). Some bases add a little on warcry, kill or being hit | That one skill. Everlasting Glory keeps it 15% of the time |
| **Broken Armour** | 25% increased physical damage taken, 15 s. Eroding Sands on Sandblast: up to 820 a hit, every 0.15 s, so a level 82 pinnacle boss (about 8,000) is broken in under 2 s. Armour Break II and III: a share of physical damage dealt | Exploit Weakness; Runeforged Blades; Battershout. Scavenged Plating gains from each full break without spending it |
| **Infusion** | Frost Bomb leaves cold, Orb of Storms lightning, Living Bomb fire. Refracted Infusion adds a second, different one; Elemental Equilibrium shifts its element | See above |
| **Flames of Chayula** | Into the Breach: one every 1.2 s, with no action needed. Remnant effect scales them, and Lucid Dreaming adds 50% | Collecting them |
| **Energy** | Your own events, never triggered skills | The meta gem's socketed skill |
| **Energy shield** | Recharge, leech | Eldritch Empowerment: 5% per spell cast for 30% more damage, without interrupting recharge |

Walking Calamity only runs in Bear form, but its timer keeps going while you are out of it.

**Makers that the spender feeds.** Orb of Storms fires when you cast a spell near it and expires after 6 bolts, leaving a lightning infusion you can collect from any distance. So six quick casts of a lightning infusion spender, such as Ember Fusillade or Arc, pay for the next infusion, at one Orb cast per cycle. Look for makers that count *casts*, *hits* or *time*, and match them to the spender's pace.

**Build up and release.** Average rate = uses ÷ (uses ÷ speed + pause). Fill the whole volley, since the pause costs the same either way. The pause also makes cast speed worth less than it reads, "more damage, less cast speed" worth more, and mana easier to sustain.

**Changed elements chain.** Frost Bomb leaves a cold infusion; Elemental Equilibrium makes it fire; Comet consumes fire for about 84% more damage *(measured)*. Look for the same shape elsewhere: a converter between a maker you have and a spender you want.

## One stat becomes another

| From | To | Through |
|---|---|---|
| Armour | exposure | Subjugation on a placed banner |
| Armour | deflection | Polish That Gear, 20% |
| Armour and evasion | a barrier that refills | Sorcery Ward, 30% up to 5,000. Ceremonial Ablution lets it take physical and chaos hits too |
| Armour on the shield | damage | Shield Wall: 5 to 7 per 15 |
| Armour on the body | Thorns | Revenge, 10% |
| Armour | less lightning damage | Doryani's Prototype; your lightning resistance then stops mattering, and **enemies near you copy it**, so make it very low. The campaign's penalty counts: at -110% they take 2.1 times lightning damage ✓ |
| Energy shield on the body | life | Crimson Power, 100% |
| Life | Spirit | Beidat's Will: 1 per 25, with 33% of life reserved |
| Fire resistance | cold and lightning resistance | Coal Stoker, 50%. Path of Building counts "Fire and Cold" lines ✓ but not "all Elemental" ones; check the character sheet |
| Strength | spell, then attack damage | Iron Will with Crown of Eyes |
| Strength, Dexterity, Intelligence | chance of each Elemental Expression type | the gem itself |
| Maximum mana | Unholy Might magnitude | Blackened Heart, 4% per 100 |
| Accuracy above the cap | critical chance, physical damage | Amazon notables |
| Main hand weapon | companions' attack damage | The Mórrigan's Balance, 60% |
| Thorns | melee hit damage | **Prized Pain**: 15 to 25% chance per ring to deal your Thorns on a melee hit. Three rings (Unfurled Finger) with Mystic Attunement's 25% reach 94%. Favours many small hits |

Thorns are neither attack nor spell damage, so only general, hit, type and Thorns modifiers touch them. "Retaliate" means only the answer to being hit; Prized Pain is not retaliation.

**A drawback can be the point.** Doryani's Prototype wants the worst lightning resistance you can find; Treefingers' Giant's Blood triples requirements it then lets the main hand ignore (Strength only).

## Changing the enemy

- **Inevitable critical hits** (Hinekora's Sight for attacks, Forced Outcome for all) make every "on critical hit" line a per-hit line: Cast on Critical, Elemental Expression, The Honoured Dead.
- **Base critical chance** for spells set to 15% by Sunder the Flesh: worth most on spells with a low base.
- **Resistance pushed below zero**: exposure and curses can do it, penetration cannot, unless **Leopold's Applause** moves its stop to -50%. Exposure, curse magnitude and penetration then all keep paying on the same hit.
- **Curses that travel**: with **Veilpiercer**, a dying cursed enemy passes your curses on within 3 m, so one cast covers a pack. Each second near a cursed enemy adds 4% curse magnitude, up to 40%, which mostly pays on bosses. When the stacks run out you lose up to 30% of life, mana and energy shield over 4 s.
- **Imploding Impacts** does two things. *Fully broken* armour gives 25% increased damage taken from hits of every type ✓, where it normally helps physical only. Armour *below zero* adds more on physical hits alone, down to minus the enemy's base armour.
- **Predator's Mark**, triggered by Pounce: the target takes 4% increased damage for each of its enemies near it, up to 60% at gem level 20 ✓. You count, and so does every minion, so 15 cheap bodies fill it for any main skill. It shares its bucket with shock and the other increased damage taken. Path of Building counts your minions and leaves you out *(game text and engine; the fight itself is not tested)*.
- **Pin** stops moving and evading, not acting. With Right Where We Want Them, projectile damage builds it and **pinned enemies cannot act at all**.
- **Freeze** scales with cold damage and buildup. Permafrost Bolts and Lunar Assault (506% more) carry their own.
- **More poisons**: Overwhelming Toxicity doubles the limit at 50% less duration, so it needs a hit rate that can fill it.

## Passing things to allies

- **Lochtonial Caress** shares the wearer's charges with allies in Presence. Worn by a companion that builds charges, such as a Squire, it hands them to you *(player)*.
- **Unholy Might** (30% of damage gained as chaos): Necromantic Conduit gives it to you and nearby allies while you are not on low mana, at 5% of maximum mana a second. Other sources: Vis Mortis, Death's Hand, Kurgal's Leash.
- **Pain Offering**: nearby minions get 29% attack and cast speed and 58% increased damage for 6 s.
- **"+ levels to minion skills"**, offerings, curses and Presence auras reach every minion; your own damage lines reach none.
- **More bodies**: reservation efficiency, Spirit, and Sylvan's Effigy for any number of companion types. Compare types with `lookup --kind spectre`, and read **each of a minion's skills** in `links`: the first is often its weakest.
- **Remnants** you create can also feed allies through The Hollow Mask.

## Defence that rewrites a rule

- **Eternal Life**: life cannot change while energy shield is up. So "damage bypasses energy shield" drawbacks (Soulless Form, Heavy Buffer) cost nothing until it is gone *(inferred)*.
- **Chayula's Gift**: chaos resistance doubled, 20% of physical taken as chaos.
- **Avatar of Evolution with Reactive Growth**: physical hits are partly turned elemental, which then adapts to them.
- **Phased Form**: 30% less now, the same amount 4 s later. It needs recovery inside those 4 s.
- **Converting evasion** (Iron Reflexes) or **energy shield** (Crimson Power) makes the "wrong" body armour the right one.
- **Control counts as defence**: pin, freeze, stun and slow. Bosses resist more each time (`minimums.md` in `poe2-build-review`).

## What each ascendancy changes

The rule it bends, and so what to look for. Read the notables with `lookup`.

| Ascendancy | Changes | Opens |
|---|---|---|
| Master at Arms | leech from Blood Loss | fast multi-hit melee, dual two-handers |
| Knight | a Squire with his own gear; banners that attack | anything the Squire can apply for you, see `squire.md` in `poe2-meta` |
| Infiltrator | an extra use on cooldown skills; armour to Runic Ward | traps, Vortex, cooldown stacking |
| Assassin | Darkness, resettable Shroud, **Prospero's Coins copy lines of other ascendancies** (`mods TEXT --file ModAssassinCoin.lua`) | ambush hits, impale chains |
| Acolyte of Chayula | Flames that appear by themselves; doubled chaos resistance | remnant scaling, any weapon |
| Martial Artist | bells, glove modifiers, rune sockets | fast hits, critical triggers |
| Invoker | triggers on critical hits; body armour to Spirit | inevitable criticals, several Heralds |
| Deadeye | one more projectile, mirages | anything that copies projectiles |
| Pathfinder | double poison limit; slows ignored | high hit rate poison |
| Ritualist | third ring, 25% stronger jewellery | any effect that sits on a ring |
| Spirit Walker | your weapon feeds companions | the hardest-hitting weapon you can hold, used by others |
| Amazon | accuracy becomes damage | accuracy as a main stat |
| Gemling Legionnaire | gem levels by attribute | many skills, mixed attributes |
| Tactician | half reservation on persistent buffs; pin stops actions | three or more auras, control by projectiles |
| Witchhunter | a barrier against every hit type | armour and evasion together |
| Titan | small passives 50% stronger; aftershocks | trees of small nodes, slams |
| Smith of Kitava | defences granted through a normal body armour | fire resistance stacking |
| Warbringer | broken armour that raises every type of hit; warcries without cooldown cost | warcry-driven payoffs |
| Infernalist | life reserved for Spirit, mana or shield | minions, mana stacking |
| Blood Mage | 15% base spell critical chance; leech from spells | spells with a low base |
| Lich | life frozen behind energy shield; shield as fuel | drawbacks that touch life; curses, chaos |
| Stormweaver | doubled infusions; all damage can shock | infusion spenders, ailment triggers |
| Chronomancer | delayed damage, slows | recovery bursts |
| Disciple of Varashta | earlier recharge; staff with focus | two sets of caster lines |
| Shaman | adaptation; runes and idols; Spirit from empty charm slots | Rage-fed skills, socket scaling |
| Oracle | inevitable criticals; passives without a path; unlucky enemy damage | critical triggers, far clusters |
