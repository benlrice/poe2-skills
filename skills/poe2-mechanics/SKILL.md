---
name: poe2-mechanics
description: Rules and maths of Path of Exile 2. Use for how damage, mitigation, ailments, immunities or stacking work, or what a gem, unique, passive or keyword does and what it interacts with, which pieces combine into an engine, or how weapon sets and swapping work.
license: MIT
---

# Mechanics

Answer from **game text**, then do the maths. Remembered PoE2 facts are usually a patch or a whole game out of date: patch 1.0 rewrote ailments, crit, shields and many keystones, and Path of Exile 1 rules look similar but differ.

## 1. Pull the text

```
pob.py lookup NAME [--kind gem|support|unique|passive|keyword|base|rune|essence|emotion|affinity|charm|area|quest] [--full]
```

`pob.py` lives in `poe2-build-lab/scripts`. `lookup` searches names and text, so it also answers reverse questions: `lookup "Grants Skill" --kind unique --limit 250`, `lookup "consumed a" --kind support`. Look up every keyword the text uses, too; most "does it work with" questions are settled by a keyword definition.

For what makes, spends or pairs with something across the whole game, ask `pob.py graph term NAME` or `graph ask NAME`, after reading `knowledge-graph.md` in `poe2-build-lab`.

Without Path of Building installed, use poe2db.tw or poe2wiki.net and check the page's patch.

Done when you hold the exact wording of every piece in the question.

## 2. Read the reference for the branch

| Question | Read |
|---|---|
| Damage, crit, conversion, penetration, armour break, DPS | [damage.md](references/damage.md) |
| Armour, evasion, deflection, block, resistances, energy shield, max hit | [defence.md](references/defence.md) |
| Ignite, shock, chill, freeze, bleed, poison, stun, slow: chance, magnitude, buildup | [ailments.md](references/ailments.md) |
| "How do I stop X happening to me" | [immunities.md](references/immunities.md) |
| Whether two things stack, override, trigger or enable each other, scaling exposure or Parried, banners | [interactions.md](references/interactions.md) |
| What could feed, multiply or convert what: parts for a new build or a weak spot in one, and what each ascendancy opens | [building-blocks.md](references/building-blocks.md) |
| Weapon sets: what swaps, what carries over, splitting passives, what to put in the second set | [weapon-sets.md](references/weapon-sets.md) |
| Whether advice or a guide predates 1.0 | [patch-1.0.md](references/patch-1.0.md) |

Done when every mechanic in the question has its reference open.

## 3. Reason in the game's order

For any interaction, answer these in turn. The first "no" is the answer.

1. **Tags**: does the modifier's wording cover this skill? Attack, spell, hit, area, projectile, melee and minion are separate gates. "Hits" excludes damage over time.
2. **Who**: you, your minions, or allies in your Presence? Your modifiers skip minions unless the text says minions or allies.
3. **When**: is the condition true at the moment of the hit, and how much of the time?
4. **Stacking**: same buff or debuff twice usually means the strongest only.
5. **Bucket**: increased adds up, more multiplies. The same line is worth less to a build already stacked in that bucket.

Done when each gate has an answer backed by quoted text.

## 4. Answer

Lead with yes, no or the number. Then the one line of game text that decides it, and the working. Mark the confidence:

- **Game text**: quoted from the data
- **Calculated**: from a formula in these references
- **Measured**: run in `poe2-build-lab`
- **Inferred**: the text is silent. Say so, and give a test the player can do in a minute

Done when a reader could tell which of the four each claim is. For "how much does it give *my* build", finish in `poe2-build-lab`.
