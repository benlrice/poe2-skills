---
name: poe2-build-maker
description: Designs a new Path of Exile 2 build from scratch, or writes one up. Use when asked for a PoE2 build around a skill, class, unique or budget with no character yet, for a league starter, for leveling gear and skills, for what to aim at in each act, in maps or at an endgame budget, or to turn a build into a guide others can follow.
license: MIT
compatibility: "Needs the poe2-build-lab skill, with Python 3.9+, to build and check a plan."
---

# Build maker

A build is an **engine** first: one thing that deals damage and the pieces that keep it running. Design the engine, prove it is **legal** in the lab, then fill in the numbers.

## 1. Fix the brief

You need the skill or idea, the ascendancy if they care, solo or trade, league start or finished, and what they want it to do: map fast, kill bosses, stay alive. Ask only for what would change the build; assume the rest and say so.

Done when the brief is one sentence.

## 2. See how it is really played

Read the live ladder for that skill with each likely ascendancy (`poe2-meta`), and note the share using each of these:

- **Delivery**: self-cast, triggered, totem, minion. Check this first. A legal, sensible self-cast Comet plan turned out to be a version almost nobody plays: nearly all its ladder peers trigger it.
- keystones and ascendancy nodes, weapon type, linked supports, Spirit skills, uniques

Take what the group does, never one player's character. Going against a pattern most of them share needs a reason you can state.

Done when every common choice is either adopted or refused with a reason, and you have said how many characters that is.

## 3. Write the engine

Choose the parts from `building-blocks.md` in `poe2-mechanics`: a maker, a spender and a multiplier, with every joint checked. Then write, in order: what builds each resource, what spends it, what must be up when the main hit lands, and what keeps the player alive and supplied with mana. Read the game text of every gem and node in it with `lookup` in `poe2-build-lab`; the four questions in `poe2-build-review` step 2 catch the usual mistakes.

Done when each piece has a job and each thing spent has a source.

## 4. Build it in the lab

Write a plan file with the verbs in `poe2-build-lab`'s `scripting.md`, and run `pob.py new`. [example-plan.lua](references/example-plan.lua) shows the verbs, with three levels from one file.

- **Gear**: rares with rolls from the middle tiers, looked up with `mods`. The check refuses anything that cannot roll. Uniques only if the brief allows them.
- **Tree**: `Path` to what the engine needs, then `Grow` for the rest. Read every notable it buys and block the harmful ones with `avoid`.
- **Pace**: if the skill is built up and released, set `CYCLE` first. PoB assumes nonstop use, and that changes which supports and passives win.
- **Ascendancy**: if more than one fits, run the same plan with each, on the same gear, and compare. Count what PoB reads as nothing by hand.
- **Supports**: run `BestSupports` on the finished character, since results change with gear, then remove any that break the engine or the mana. Cap the `tier` at low levels.
- **Spare Spirit**: run `BestBuffs` with what is left. Refuse a buff whose mana cost empties the pool within one cycle.
- **Stages**: read [progression.md](references/progression.md) for what each act, maps and the endgame tiers make possible, and plan one state per stage with its switch condition. Where the engine needs a gem or Spirit the character does not have yet, plan a simpler skill set for that stage. For low-level uniques, read [early-pieces.md](references/early-pieces.md).

Done when every stage prints `LEGAL`, each `note` line has an answer, and `summary` on the saved file matches.

## 5. Check it against people

Compare energy shield or life, effective health and damage with ladder characters near the same level. Expect a plan with middling rares to sit below them. Use `links` to see what carries it.

Done when each large gap is explained by gear, or fixed.

## 6. Hand it over

- **A build**: the engine in five lines, the gem links, gear priorities, the order of the tree, weaknesses, and an `export` code.
- **A guide**: follow [guide-template.md](references/guide-template.md).

Say it has not been played. PoB proves it is legal and roughly how hard it hits, never how it feels.
