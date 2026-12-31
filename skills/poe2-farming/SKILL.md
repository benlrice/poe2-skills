---
name: poe2-farming
description: Decides what to farm in Path of Exile 2 and what the odds are. Use when asked where something drops, how rare it is, how to reach a boss, how maps or Atlas points work, how to run Expedition, or how castles, armies and Sevira work.
license: MIT
---

# Farming

Farm the **bottleneck**: the thing that blocks the next upgrade. In a trade league, compare against farming currency and buying it; in solo self-found, prices only hint at rarity.

## 1. Name the bottleneck

List what the current upgrade plan still needs and what the stash already covers.

Done when each target is tied to the upgrade it unlocks, and the first is the one that unblocks most.

## 2. Find the source and rate

Say which kind of number you have:

- **Official**: patch notes or game data
- **Sampled**: someone counted. Give the count, the patch and a range
- **None published**: say that

A page repeating another page's figure is the same source, so trace a rate back to its count. For a sample of *k* drops in *n* kills, give a 95% range as well as the rate; 8 in 100 means roughly 4% to 15%. Chance of at least one in *m* kills is 1 − (1 − p)^m.

Bosses, how to reach them and their uniques: [bosses.md](references/bosses.md). Sampled rates, high item levels and Spirit: [drops.md](references/drops.md).

Done when the player has a rate with its quality stated, and the kills for 50% and 90%.

## 3. Decide whether it is worth it

Test the drop in `poe2-build-lab` against what they wear today, at an average roll. Then weigh kills needed and access cost against the next target.

Done when the answer is farm it, take it as a bonus, or skip it.

## 4. Plan the session

Atlas points first if any tree is unfinished, since they raise everything after. Map tiers, tablets and what to run: [endgame.md](references/endgame.md). For Expedition points, the quest, logbooks or Boons, read [expedition.md](references/expedition.md). For the Conquerors league, castles, troops or Sevira, read [conquerors.md](references/conquerors.md); one unit's numbers, or what beats it, are in [troops.md](references/troops.md).

Read the player's Atlas from a screenshot and take node text from the game, because guides lag patches. Keep finished trees as they are unless asked.

Done when the plan has one current objective, what to pick up along the way, and the point at which to stop.
