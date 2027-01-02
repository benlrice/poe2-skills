# Minimums, and the marks a finished build should hit

Patch 1.0.1, for level 90+ characters in Tier 15 maps (area level 79) and first pinnacle attempts. `pob.py floors -b build.xml` checks a build against both columns; add `--hardcore` for those numbers.

- **Minimum**: where a build stops being the weak one. Fix what is below it before buying damage.
- **Mark**: what to recommend for a finished endgame build, all at once and with one set of gems. More is always better; past a mark, spend on whichever row is still furthest from its own.

| | Softcore minimum | Softcore mark | Hardcore minimum | Hardcore mark | Based on |
|---|---|---|---|---|---|
| Fire, cold, lightning resistance | 75% | 75% | 75% | 75%, plus spare for curses | rule: maps assume the cap |
| Physical max hit | 4,000 | 5,000 | 5,000 | 8,000 | boss hits, ladder |
| Fire, cold, lightning max hit, each | 10,000 | 15,000 | 15,000 | 22,000 | ladder |
| Chaos max hit (skip with Chaos Inoculation) | 5,000 | 8,000 | 8,000 | 12,000 | ladder; marks are judgement |
| Chaos resistance (skip with Chaos Inoculation) | 30% | 60% | 60% | 75% | ladder; marks are judgement |
| Movement speed, in total | 120% | 130% | 120% | 130% | ladder |
| Single-target damage per second | 50,000 | 3,000,000 | 50,000 | 3,000,000 | minimum: judgement; mark: player report |
| Clear | one use kills an ordinary monster, and reaches the pack | the same, with the gems that kill bosses | as softcore | as softcore | judgement |
| Item rarity | none | 30% | none | 30% | ladder, see below |

How many level 90+ softcore trade characters reach each mark (poe.ninja, 2 January 2027, 242,600 characters): physical max hit 49%, cold max hit 49%, movement speed 67%, item rarity 56%. All of those together with fire and lightning max hit: 18%. The damage mark is much harder:

| poe.ninja's damage figure | Trade, 90+ | Trade, 95+ | Solo self-found, 90+ |
|---|---|---|---|
| at least 50,000 | 69% | not read | not read |
| at least 1,000,000 | 26% | not read | 10% |
| at least 3,000,000 | 11% | 15% | 1.5% |
| at least 3,000,000 and the other marks above | 3% | not read | not read |

So 3 million is a finished build, not an ordinary one, and a solo self-found player gets there late if at all. Read these damage shares as rough: poe.ninja leaves many buffs and conditions at their defaults, and some figures count effects a fight would not keep up.

Max hit is the size of the hit **before** your mitigation, so it compares directly with what a boss deals.

## Contents
Where the numbers come from · Movement · Single target and clear · Item rarity · Charms · Flasks · Control as a defence

## Where the numbers come from

**Boss hits** (poe2db, before mitigation): Xesht at level 79 has physical hits of 2,540 to 3,810 and 1,588 to 2,382, and a fire hit of 2,540 to 3,810. 4,000 survives the largest; 5,000 survives it as a critical hit (+30%). The King in the Mists at level 80 reaches about 750. The Arbiter of Ash has fire attacks of 18,307 to 27,461, which are meant to be dodged. Map modifiers and other bosses add to these.

**Ladder** (poe.ninja, 31 December 2026, share of level 90+ characters at or above the minimum of their own league; chaos rows leave out Chaos Inoculation):

| | Softcore trade | Softcore SSF | Hardcore trade | Hardcore SSF |
|---|---|---|---|---|
| Characters | 238,935 | 4,845 | 3,560 | 1,311 |
| Physical max hit | 71% | 68% | 86% | 82% |
| Median physical max hit | 4,900 | 4,600 | 8,300 | 7,300 |
| Fire max hit | 82% | 86% | about 84% | about 81% |
| Median fire max hit | 14,900 | 14,200 | 26,100 | 21,400 |
| Chaos max hit | 75% | 76% | 87% | 84% |
| Chaos resistance | 77% | 82% | 79% | 73% |
| Movement speed | 91% | 83% | 82% | 76% |
| Median movement speed | 135% | 129% | 130% | 126% |
| Median item rarity | 37% | 27% | 23% | 21% |

Hardcore players carry over half again as much max hit, and the same movement speed. Cold and lightning were not counted separately; they share fire's minimum.

How far to trust it:

- **poe.ninja does not switch every buff on or off as the player would.** On one level 96 build, going from no settings to the player's own moved physical max hit 4%, fire 8%, effective health 31% and damage 370%. One element more than doubled, because an aura was what capped its resistance. So max hit is usable as a spread, effective health is rough, and damage from the ladder is no basis for a minimum.
- The ladder shows who reached level 90, not who died trying, and some characters are saved in town or farming gear.
- No guide found gives a sourced max-hit target. One-number life targets are poor advice: the same life survives very different hits.

Always read a build twice, with its buffs and without. A minimum met only with a buff needs that buff up *before* the hit.

## Movement

- **Total speed**: 30% boots (modifier level 65) carry most builds past the minimum. 35% needs level 82. Body armour and shields take a few percent off.
- **While using skills**: a skill usable while moving slows you, often to about half speed. `floors` prints the share you keep. No source gives a minimum, and it matters only to builds that fire on the move. The suffix (10 to 20% reduced penalty, level 55) rolls on bows, spears and crossbows; several notables give 3 to 6%. It is worth little if you stop, dodge or leap to attack.

## Single target and clear

- Judge damage by time. A boss that lives longer shows you more attacks, so low damage is also a defence problem. Listed life is 357,869 for Xesht at level 79; real fights add phases and multipliers, so treat it as the least you must deal.
- 50,000 is for starting Tier 15 and 3,000,000 is the mark for a finished build, both with honest settings: only buffs that are up in a real fight.
- **Clear** has two halves. Does one use kill an ordinary monster (about 31,000 life at level 80)? Does it reach the rest of the pack, through area, chaining, projectiles, or explosions on death? Radius alone misleads: explosions cover a screen with a small radius.

## Item rarity

No minimum, because it never keeps you alive. Add it once every minimum passes, and plan for it: 30% is the mark, and 30 to 50% is ordinary for a self-found or farming character. One item can hold it twice, up to 19% as a prefix (helmet, amulet, ring) and 18% as a suffix (also gloves and boots), so the mark costs two modifiers. Community testing puts the best value below 100 to 150% from gear with little gained above; nobody has published a formula, and rarity on the map is counted separately.

## Charms

A charm grants **full immunity while it lasts**, but fires only after the first freeze, stun or ailment lands. All base charms last 3 to 4 seconds, except Golden.

| Charm | While active | Charges per use |
|---|---|---|
| Thawing | immune to freeze | 40 of 40 |
| Stone | cannot be stunned | 20 of 40 |
| Silver | unaffected by slows | 20 of 40 |
| Staunching, Dousing, Grounding | immune to bleeding, ignite, shock | 30 of 40 |
| Antidote, Cleansing | immune to poison, curses | 20 of 40 |
| Ruby, Sapphire, Topaz | +25% to that resistance | 20 of 40 |
| Amethyst | +18% chaos resistance | 30 of 40 |
| Golden | 15% item rarity for 1 second | 80 of 80 |

- **Order**: freeze first unless you are immune, then whatever the death summary shows. Skip any charm your build is already immune to.
- Thawing empties itself in one use. "Reduced charges per use" does not buy a second, and the best "charges per second" suffix (0.25) takes over two minutes to refill it. Against a boss that freezes often, use a real [immunity](../../poe2-mechanics/references/immunities.md).
- Resistance charms do nothing for a resistance already at its maximum.
- **Worn by** 40 sampled level 92 characters in each: softcore Thawing 33, Dousing 19, Silver 13, Stone 11, Golden 8, Antidote 6, Staunching 5. Hardcore Thawing 21, Staunching 19, Dousing 18, Silver 12, Stone 9, Golden 9, Antidote 6. Two or three charms is normal. Small samples, so read the order and not the exact counts.
- Pragmatism disables charms and gives a different bonus for each instead; `lookup --kind charm` lists those bonuses.

## Flasks

- One life and one mana flask of the highest tier (Ultimate, level 60) is the norm: about three quarters of the sample had the Ultimate life flask.
- A flask heals over 3 seconds, so it does not answer a hit that nearly kills. For that take **instant recovery** (a prefix: all of it at half the amount, or 20 to 30% of it).
- Bosses give few kills. Take charges per second or reduced charges used for them.
- Energy shield is not healed by life flasks without something like Shavronne's Satchel. Chaos Inoculation gains nothing from a life flask.

## Control as a defence

An enemy that cannot act deals no damage. Count control as a layer, then ask what happens when it is not up.

| | Enemy can still act? | Lasts on monsters |
|---|---|---|
| **Freeze** | no | 4 s |
| **Electrocute** | no | 5 s |
| **Heavy Stun** | no | 3 s |
| **Pin** | **yes**: it cannot move or evade, and is lightly stunned once | 3 s |
| Chill, Maim, Hinder | yes, slower | |

- **Pin** protects from melee monsters you stay away from. It does not stop archers, casters or a boss standing next to you.
  A Tactician's Right Where We Want Them changes that: enemies they pin cannot act, so for them pin is as good as freeze.
- **Bosses**: the threshold is several times higher and climbs after each success, so control comes in windows. One guide puts the reset at 13 to 17 seconds; that is not confirmed in game data. Between windows your max hit is all you have.
- Damage already in flight, ground effects and explosions on death ignore control.
- So control never lowers a minimum above, least of all in hardcore. It does decide between two builds that both pass.
