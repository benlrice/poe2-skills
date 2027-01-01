---
name: poe2-passives
description: Plans Path of Exile 2 passive tree changes and shows where they are. Use when the player has a point to spend or refund, or asks where a passive is.
license: MIT
compatibility: "Node values come from the poe2-build-lab skill (Python 3.9+). Marking a screenshot needs Windows PowerShell."
---

# Passives

Commands are in `poe2-build-lab`; take measurements there, in the player's real scenario.

## 1. Match the tree

Exports lag. Compare the allocated notables with a screenshot of the tree or the player's own words, and put the differences in the state file. Ask about any notable you see lit that the export lacks.

Done when the point count agrees with the game.

## 2. Price both sides

- **Spend**: `pob.py nodes --points N`, with N one more than the points available, so a bigger cluster one level away shows up.
- **Refund**: `pob.py refunds`. A node reading 0% may be doing a job PoB cannot see, so read its text before offering it. Around a hidden notable such as Aspect of the Sisters, small passives can often go for free: "Refund the way in" in `interactions.md` of `poe2-mechanics`.
- Hand-judge the notables it lists as UNREAD.

Weapon set points buy one passive in each set. If the build uses both sets and some are unsplit, splitting them is free power: price each set with that set's own skill as the main one, and see `weapon-sets.md` in `poe2-mechanics` for what to split.

A single point rarely beats the first step of a strong cluster. Compare plans at equal total points, including the plan that keeps everything.

Done when the best spend, the best refund-and-spend, and "do nothing" have been run together.

## 3. Recommend

Give one plan, its damage and effective-health change, and the next cluster after it. Prefer bonuses that are always on; name the condition on any that are not, and drop conditional ones for good if the player says so. Refund only nodes with nothing hanging off them.

Say "the passive X": names like Leather Bound Gauntlets sound like items.

Done when the player has node names, count and order.

## 4. Show, on their own screenshot

Directions in words tend to fail; a marked screenshot works first time. Give the in-game search text for small passives, and mark the image:

1. Get coordinates and neighbours with `pob.py find`; without a character, leave out `-b` and it searches an empty tree, where `path` is not counted from their class. State the start node from its `links`, where `*` means allocated, rather than from what looks adjacent.
2. Pick two notables you can recognise in the screenshot, far apart, and note their pixel centres.
3. Run `scripts/mark.ps1` (Windows; elsewhere, draw the same rings with whatever image tool you have). Its header explains the marks file. Red for refund, lime for take, numbered in order, one mark for the start node and one for any neighbour that must be kept.
4. Open the result and check that each ring sits on a node.

If the script reports a mark off screen, ask for a screenshot of that area. If two spots are far apart, add an enlarged crop of each.

Done when every node in the plan is ringed on an image, or named as off screen.
