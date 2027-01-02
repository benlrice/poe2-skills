# Path of Building blind spots

Observed on PoB2 0.28.1, patch 1.0. `UNREAD` in the tool's output marks a line PoB shows but does not calculate. The rest below give no warning.

| PoB does this | So |
|---|---|
| Ignores "Inflict Elemental Exposure on Hit while you have X socketed" | Replace the line with `Inflict Elemental Exposure on Hit, lowering total Elemental Resistances by N%` |
| Ignores "Skills that have consumed a Frenzy Charge Gain 15% of Damage as Extra ..." | The notable reads 0% and is real damage. Keep it; estimate separately |
| Applies all conversion, then every "gain as extra" | "Gain X% of Physical" reads 0 once gear or supports convert all physical. The game's text leaves that order open, so call the figure unconfirmed. "Gain X% of Damage" is not affected |
| Counts a persistent buff ticked only for the other weapon set, and reserves no Spirit for it | Trinity in set II read +60% on a set I attack. `summary` prints `OTHER SET` for these; `ThisSetOnly()` in the state file removes them |
| Trusts the Trinity affinity you type in | Changing weapon or gloves can starve an element. Check with `hits` and `affinity` |
| Treats charms and "when Stunned" effects as always on | Quote effective health with and without. A single stone charm can move it by a quarter |
| Uses the Rage number you type in | A maximum Rage change shows nothing until you change `multiplierRage` too |
| Has no Squire: no gear, skills or damage | A support Knight's number is only the Knight. The opt-in [preview](squire-preview.md) calculates him; otherwise judge by hand with `squire.md` in `poe2-meta` |
| Has Iron Will and Iron Grip swapped: Will boosts projectile attacks, Grip boosts spells | A piece with both, like Irongrasp, comes out right. With only one, test it with the other's name |
| Ignores the exposure and Withered settings when nothing in the build applies them, without a warning | Name the source first: a skill such as Frost Bomb, or a line such as `Inflict Lightning Exposure on Hit`. The Withered line needs its duration: `100% chance to inflict Withered for 8 seconds on Hit` |
| Caps Subjugation's exposure at 80%, the limit before 1.0 | The game stops at 50%. Above 25,000 armour the number is too high: use `CONFIG` or a test item to bring armour to 25,000 for the damage figure |
| Turns banner effects off unless `bannerPlanted` is set, including for The Fallen Formation, which never plants them | Set it for that armour too. Inspiring Leader reads 0 without it |
| Removes Aspect of the Sisters when one of its three notables is refunded | A guide says the game keeps it. Check in game |
| Lets cold damage build Heavy Stun | The game's text says it cannot. Ignore that part |
| Uses Path of Exile 1 bosses for boss armour and its named boss skills | Nobody publishes the real values. Run `armour` and quote the range for physical hits; elemental and chaos hits ignore armour. Resistance, penetration and level are the useful parts of the preset |
| Fixes Impale chance at 0 | Any Impale build reads far too low. Compare one hit of the extracting skill instead, and say the total is unknown |
| Guesses how often energy triggers fire (Cast on Elemental Ailment and its family) | Judge one hit: `links --hit`, or `METRIC` in a plan. Chasing the damage-per-second number buys ailment passives for a rate PoB made up |
| Ignores stacks a unique builds during the fight, such as the Dark Whispers of Veilpiercer (4% curse magnitude each, up to 10) | Add the stacks the fight really reaches with `customMods`, and say so |
| Assumes you can always pay the mana | Added gem levels raise the cost as well as the damage. One finished plan emptied its pool in 1.7 s, and nothing in the damage figure showed it. Set `MANA` |
| Charges a skill that strikes many times for every strike | Eviscerate's mana reads 9 to 12 times too high. `casts = 1` in `CYCLE` |
| Keeps a resource full while a support uses it up | Rageforged spends 10 Rage a use; Exploit Weakness consumes broken Armour on the first hit and cannot break it again, yet read as 40% more on all 12. `BestSupports` prints a `note` for these: avoid them, or count the hits that really get the bonus |
| Assumes no recent crit until told otherwise | A build that crits often gets paid for "if you haven't dealt a Critical Hit Recently" and nothing for the opposite, and `Grow` buys the wrong passives. Set `conditionCritRecently` |
| Assumes a full ten flames for Into the Breach | Added 85% damage to a bare character by itself. Set `purpleFlameStacks` to what is really picked up in a fight |
| Gives every attack the repeats of **Barrage** | The game adds 410% of the attack's time to Barrage's cooldown, so about one attack in five at best has them. A spear skill read +110%; count the share of attacks that really get it |
| Counts every minion you could have as standing by the enemy for **Predator's Mark** | Set "# of Minions in your Presence" to the number that really stays close. 15 fill it at gem level 20 |
| Keeps **Mana Tempest** up all the time | It drains mana faster the more you spend and ends when you leave it. Work out how long the mana lasts |
| Keeps **Mana Battery** up all the time | The storm starts when you use a Mana Flask and lasts 8 seconds. Count the share of the fight it covers |
| Gives every use the 50% more damage of **Zerphi's Infamy** | Each use needs 50 Glory, which is 1,000 Life spent on other skills. Work out how often that is |
| Assumes nonstop use | Skills that build up and release (Ember Fusillade, channels with a wait, anything placed and then set off) read too high, and cast speed looks better than it is. An Ember volley really did about two thirds of the figure. Set `CYCLE` |
| Ignores "more damage for each previous Ember" and similar ramps | `ramp` in `CYCLE` |
| Rates a support that costs something you lack, such as Runic Ward for Scouring Flame | `new` reports it as a problem; `BestSupports` skips it |
| Assumes 10 seconds since the last crit for Inexorable Critical, which is its full bonus all the time | Set `SecondsSinceInevitableCrit` to the real gap between crits. A support that read +25% was worth +6%. `BestSupports` does this by itself |
| Miscounts Spirit reserved | Total Spirit is right. Read reservations in game (`poe2-gear-fit`) |
| Reports single-target damage | A radius support reads 0%. Report the radius in metres next to it |
| Reports a hit and its debuff as separate parts | Essence Drain's own damage over time is part 2 and its projectile part 1. `links` lists every part; pick the one that matters and add the other by hand |
| Assumes a debuff is always up | With Hourglass, Essence Drain lasted 8.8 s on a 10 s cooldown, so its 30% more was really 14%. `summary` prints `UPTIME` when that happens, and `BestSupports` and `Grow` allow for it. Longer cooldowns also ruin clear, which no figure shows |
| Reports **one** minion, and the first of its skills, usually a plain attack | `links` and `summary` list each skill. One spectre's grenade was 318 a second against 47 for its attack. Pick it with `minionSkill`, and multiply by how many are out: `floors` uses the gem's count, which is 1 until someone sets it |
| Reads Eldritch Empowerment as nothing | Add `customMods = "30% more Spell Damage"` while energy shield covers the cost |
| Reports one part of a multi-part skill (`MAIN.statSet`) | Measure every part that hits the target and add them when a change affects parts differently. An area support read +30.5% on a spear skill's explosion but +21% overall, because the thrown spear's own hit is not area damage |
| Ignores what a sceptre's aura magnitude does for some auras | A sceptre reading 0% damage may still matter |
| Averages effective health over damage types | Keystones that trade evasion for armour can read a few percent wrong for a given threat. Look at armour and resistances before advising a keystone change |

## Mechanics worth checking by hand

- **Exposure** does not stack: only the strongest applies. A second source is worth 0%.
- **Support gem colour counts** can be a defence (Crystallised Immunities) or a threshold (Gem Enthusiast needs 10 of a colour). Recount after every gem swap.
- **Trinity**: 6% more elemental damage per 30 affinity. A hit gives its highest element 13 at gem level 20 (14 at higher levels) and takes 3 from the others, so each element must lead about one hit in five to climb. Pass your gem's number as `affinity --gain`.
- **Added damage to attacks** on gloves and rings is scaled by the skill's own effectiveness and by the weapon it is used with. Run it.
