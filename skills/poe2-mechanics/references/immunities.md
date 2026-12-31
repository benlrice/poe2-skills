# Immunities

Patch 1.0, from Path of Building's item, passive and modifier data. Confirm the wording with `pob.py lookup` before recommending one.

**Immune / cannot be**: it never lands. **Unaffected**: it lands but does nothing to you, so effects that check for it still see it. **Threshold** and **reduced duration** only soften.

| Against | Passives | Uniques | Crafted, corrupted, other |
|---|---|---|---|
| **Freeze** | Embodiment of Frost (with an Archon buff) | Dream Fragments, Loreweave, Shiversting | Bloodmark |
| **Chill** | Embodiment of Frost; Slippery Ice (while rolling) | Dream Fragments, Loreweave, Byrnabas | Bloodmark; flask suffix |
| **Shock** | Embodiment of Lightning (with an Archon buff) | Byrnabas | Flask suffix |
| **Ignite** | Heatproofing (Smith of Kitava) | Ashrend, Birth of Fury | Flask suffix |
| **One elemental ailment** | Crystallised Immunities: the element follows your most numerous support gem colour | | |
| **Electrocute** | Morgana, the Storm Seer | | |
| **Bleeding** | Unfettered; Chaos Inoculation; Tolerant Equipment (helmet armour above evasion); Conall the Hunted (shapeshifted); Embodiment of Death (Archon buff); Heatproofing | Hyrri's Ire | Flask suffix |
| **Poison** | Toxic Tolerance; Tolerant Equipment (helmet evasion above armour); Heatproofing | Quatl's Molt | Item suffix, modifier level 63; flask suffix |
| **Chaos damage** | Chaos Inoculation | | |
| **Corrupted Blood** | Wildwood Persistence (Ritualist) | Zerphi's Genesis | Corruption; desecrated; Bloodmark; a Prospero's Coin |
| **Curses** | The Hollowkeeper (50% reduced effect) **plus** Craiceann's Rune of Warding on the body (50%) add up to none | Geofri's Sanctuary, The Unleashed | |
| **Exposure** | Dominus' Providence | | |
| **Light Stun** | Unwavering Stance; Steadfast Resolve (if stunned Recently); Wary Dodging (if not hit Recently) | Kaom's Roots, Titanrot Cataphract, Eye of Chayula; Atziri's Step (deflected hits); Ervig's Cane (channelling) | |
| **Heavy Stun while sprinting** | Running Assault (Pathfinder) | Edyrn's Tusks | |
| **Slows** | Relentless Pursuit (Pathfinder) | Wanderlust, Kaom's Roots; Ab Aeterno (sprinting) | |
| **Hinder, Maim** | Light on your Feet (both) | | Corruption |
| **Blind** | Chakra of Sight; First Approach (full life) | Hinekora's Sight | Corruption |
| **Knockback** | | Kaom's Roots | |
| **Armour Break** | | The Celestial Brace | Bloodmark (body with armour) |
| **Crits** | Consistent Intake (while parrying); Internal Layer (Smith: no crit bonus); Gem Studded (Gemling, most supports red: no crit bonus) | | Bloodmark (shield, focus): 75 to 100% less crit bonus |

**Shackles of the Wretched** covers chill, freeze, ignite and shock for 6 s after each first lands.

## Choosing one

1. Ask what actually kills or stops the character. Freeze and stun-lock kill in maps; bleeding, poison and Corrupted Blood kill energy shield builds, because they skip it.
2. Prefer a source already on the path: a colour of supports, an Archon buff, a corruption outcome.
3. **A charm is a short immunity that comes late.** Thawing gives full immunity to freeze and Stone stops all stuns, for 3 seconds, but only after the first one lands, and only while it has charges. `lookup "charm" --kind base` shows each effect; [minimums.md](../../poe2-build-review/references/minimums.md) says which to take first.
4. Avoid paying twice. Chaos Inoculation already covers bleeding, chaos and poison damage.

## A trap in the data

`ModItemExclusive.lua` still lists old immunity lines that no obtainable item carries, many from Path of Exile 1. An immunity counts only when a named item, passive or rollable modifier has it.
