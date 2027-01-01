# Weapon sets

Patch 1.0.1. Plain lines are game text, [GGG's patch notes](https://poe2db.tw/us/Version_0.3.0) or measured in Path of Building. *(guide)* is a build author's word, *(inferred)* is reasoning to test in game.

On this page: How a swap works · What belongs to a set · What carries over · Weapon set points · What builds use the second set for · Setting it up · Playing it · When something is wrong

## How a swap works

- Two sets, I and II. Master at Arms can have a third. Armour, rings, amulet, belt and jewels are shared.
- Each skill has a tick per set in its details. **One tick**: using it swaps to that set first. **Both ticks**: it uses whatever is in hand, and swaps only if that weapon cannot perform it.
- Swapping is instant, and has been since 0.3.0. "Increased Weapon Swap Speed" on old jewels does nothing useful and no longer rolls.
- **Nothing swaps you back.** You stay in the new set until a skill ticked only for the other one, or the swap key.
- One weapon can serve both sets: right-click the set icon above it (controller: hold Y or Triangle on the weapon). Main hand and off hand lock separately. The other set's slot must be empty *(guide)*.

## What belongs to a set

Only while that set is in hand:

- The weapon's and off hand's stats, including Spirit, resistances, life and attributes
- Passives bought with weapon set points
- Persistent buffs ticked for that set only, and the Spirit they reserve
- Combo (Martial Master lifts this), Elemental Surges, Wind Dancer stages
- The talisman's shape. A talisman in hand blocks skills that cannot be used shapeshifted
- A Weapon Mastery: Master at Arms picks one per set

Blink, Convalescence, Sacrifice and Eternal Rage must be active in **every** set, so each set needs the Spirit.

## What carries over

- **Lingering effects belong to the set that made them.** The game says so while naming Shades as the exception: Shades follow the set you hold now. So curses, marks, ground effects and totems should keep the bonuses they were made with *(inferred beyond the wording)*.
- This is why curse, duration and area passives go in the set that casts, and damage passives in the set that hits. The lab agrees for curses: 50% curse magnitude on the swap weapon raised a set I attack only when the curse was ticked for set II alone.
- **Timed buffs vary, so test each one.** Savage Fury and Rend's buff keep the longer duration of the set that cast them *(guide)*. Shard Scavenger's buff [survives a swap](https://maxroll.gg/poe2/build-guides/permafrost-bolt-witchhunter-build-guide); Charged Staff's [is lost](https://maxroll.gg/poe2/build-guides/hollow-focus-storm-wave-martial-artist-build-guide), which its guide calls a bug.
- **Minions** need their Spirit in both sets. Swap away from the sceptre and some are removed, newest first. Lock the sceptre to both sets.
- **Ailments on you**: since 1.0, gaining immunity by swapping also removes the ailment you already have.
- Align Fate and Idle Hands cast from your *first* valid set, so the better caster weapon goes in set I.

## Weapon set points

- The campaign gives 24, two at a time, mostly from optional bosses and quests. Some come as a book to right-click, so a missing pair may be in the inventory. Expedition has one more (`expedition.md` in `poe2-farming`).
- They are not extra points. Each is a normal point you may spend **twice**, once per set: in the lab, 5 points bought 10 passives, 5 active at a time. So a point not split is a passive given away.
- Keystones, jewel sockets and ascendancy notables cannot be split.
- A set's passives must connect through shared ones or their own, never through the other set's.
- Attributes on a set's travel passives count for skills used from that set.
- Weapon Master (Witchhunter) turns 100 more points into weapon set points, enough for two different trees. Manifold Master adds 6.
- **Cheap reach**: From Nothing frees the passives around one keystone from connecting, so set II can take a far curse cluster without travel *(guide)*.

What is worth splitting: single-target against area; attack speed for a builder against damage for the spender; and for a utility set, curse magnitude, warcry speed, skill duration, Glory or movement. Keep life, resistances and Spirit shared.

## What builds use the second set for

Of 57 [Maxroll](https://maxroll.gg/poe2/category/build-guides) build guides read on 1 January 2027, 46 mention weapon sets. The jobs:

| Job | Second set | Example |
|---|---|---|
| Movement | Talisman for Pounce; dagger for Shroud, whose cooldown resets on a kill. Attack speed is the stat | [Knight](https://maxroll.gg/poe2/build-guides/charged-slash-eviscerate-knight-build-guide), casters, archers |
| Curse or mark | Any weapon, plus curse passives | [Essence Drain Lich](https://maxroll.gg/poe2/build-guides/essence-drain-lich-build-guide) |
| Warcries | Warcry passives; Redblade Banner doubles enemy Power | [Earthshatter Titan](https://maxroll.gg/poe2/build-guides/earthshatter-titan-build-guide) |
| Buff before a fight | Chiming Staff for Sigil of Power | Minion Lich, Shaman, Infernalist |
| Builder and spender | Fast spear for Whirling Slash, strong one for Twister | [Storm Wave Martial Artist](https://maxroll.gg/poe2/build-guides/hollow-focus-storm-wave-martial-artist-build-guide) |
| A second damage skill | Different weapon, element or passives | Entangle with one staff, Thunderstorm with another |
| No reloading | Same crossbow in both, a different ammunition ticked in each: both stay loaded | [Permafrost Witchhunter](https://maxroll.gg/poe2/build-guides/permafrost-bolt-witchhunter-build-guide) |
| Two auras for one price | Each ticked only where its skill is used: 30 Spirit runs two 30-Spirit buffs | [Galvanic Rounds Deadeye](https://maxroll.gg/poe2/build-guides/galvanic-rounds-deadeye) |
| Same weapon, two trees | Locked weapon, passives split | Clear and boss versions of one skill |
| Keeping a rule away | A unique with a drawback sits in the set that does not mind it | Avatar of Fire from The Flame of Hope |

- **Rigwald's Ferocity** rewards the split by itself: 30% attack speed for 15% less damage in set I, 30% more damage for 10% less attack speed in set II. Fast skills go in I, slow hits in II.
- Concoctions need an **unarmed** set, so leave one empty.
- **Snapshots**: one guide enters each area in a set full of Remnant passives, then swaps, and [keeps their benefit](https://maxroll.gg/poe2/build-guides/lightning-minion-acolyte-of-chayula-build-guide) until the next area or level *(guide, one source)*. Forgetting costs it half its damage, and GGG may remove it, so never build a plan on it alone.

## Setting it up

1. Put the main damage skill and its weapon in one set. Tick it for **that set only**.
2. Name the one job of the other set, and tick those skills for it only.
3. Give every skill used from both the same answer: both ticks only if it does not care about weapon, passives or auras.
4. Tick each persistent buff where it does work. Check Spirit and attributes in both sets (`poe2-gear-fit`).
5. Split the points, damage first.
6. Swap by hand in town and look for anything greyed out in either set.

Done when each skill has a set on purpose, and a skill that returns you to the main set is on the bar.

## Playing it

- Set up from II, then attack: the attack itself brings you back. Curse, warcry or dash, then hit.
- After a dash you are still holding the dagger, with its passives and without the main set's shield, Spirit and auras. Attack or press swap before standing in danger.
- If the main skill should not be used yet, a quick one ticked for the main set works as a return key.
- A banner can only be placed from the set its buff is ticked for *(guide)*.
- A regeneration aura paid for by a sceptre stops when you swap away, while Berserk goes on draining you *(guide)*.
- Keep Combo builders and spenders together.
- Put block, life and resistances on both sides where possible: the worse set decides whether you survive the swap.
- Every swap skill costs its own use time even though the swap is free. Count that before calling a second set free damage.

## When something is wrong

| Symptom | Look at |
|---|---|
| Damage is sometimes far too low | The main skill is ticked for both, and is being used with the utility set |
| A skill does nothing, or swaps when you do not want it | Its ticks, then whether the weapon and attributes in that set allow it |
| An aura or minion vanishes | Spirit in the other set, or the buff is ticked for one set |
| A new weapon changed nothing | It is in the other set |
| Path of Building looks too good | It counts persistent buffs from the other set. `pob.py summary` names them |
