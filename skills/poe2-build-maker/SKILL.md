---
name: poe2-build-maker
description: Designs a new Path of Exile 2 build from scratch, or writes one up. Use when asked for a PoE2 build around a skill, class, unique or budget with no character yet, for what to use or aim at while leveling, in maps or at an endgame budget, or to turn a build into a guide.
license: MIT
compatibility: "Needs the poe2-build-lab skill, with Python 3.9+, to build and check a plan."
---

# Build maker

A build is an **engine** first: one thing that deals damage and the pieces that keep it running. It then has to be **legal** (every item, gem and point can exist together) and **finished** (every slot, socket and point works for the engine). An unfinished plan is the usual reason a sound engine looks weak: one engine went from 94,000 to over a million damage per second once its gear was crafted and every slot filled.

## 1. Fix the brief

You need the skill or idea, the ascendancy if they care, solo or trade, league start or finished, and what they want it to do: map fast, kill bosses, stay alive. Ask only for what would change the build; assume the rest and say so.

Done when the brief is one sentence.

## 2. See how it is really played

When the skill or ascendancy is yours to choose, start from who reaches the marks: filter the ladder by them, by solo self-found if that is the brief (`poe2-meta`), and read which ascendancies and skills are left. An engine almost nobody there uses needs a reason. A Monk ascendancy held by 0.2% of them took near-perfect gear to reach 1.2 million; the engine most of the solo self-found group uses passed that with swords of ordinary crafts.

Then read the ladder for that skill with each likely ascendancy, and note the share using each of these:

- **Delivery**: self-cast, triggered, totem, minion. Check this first. A legal, sensible self-cast Comet plan turned out to be a version almost nobody plays: nearly all its ladder peers trigger it.
- keystones and ascendancy nodes, weapon type, linked supports, Spirit skills, uniques

Take what the group does, never one player's character. Going against a pattern most of them share needs a reason you can state.

Done when every common choice is either adopted or refused with a reason, and you have said how many characters that is.

## 3. Write the engine

Choose the parts from `building-blocks.md` in `poe2-mechanics`: a maker, a spender and a multiplier, with every joint checked. Widen the search with `pob.py graph term` on the resource and `graph ask` on the main skill, whose closest partners are ideas to read (`knowledge-graph.md` in `poe2-build-lab`). Then write, in order: what builds each resource, what spends it, what must be up when the main hit lands, and what keeps the player alive and supplied with mana. Read the game text of every gem and node in it with `lookup` in `poe2-build-lab`; the four questions in `poe2-build-review` step 2 catch the usual mistakes.

Done when each piece has a job and each thing spent has a source.

## 4. Build it in the lab

Copy [plan-skeleton.lua](references/plan-skeleton.lua), fill in its `BUILD` table, and run it with `pob.py new`. It builds in the order that works: needs on the gear, weapon, half the tree, remaining gear, the rest of the tree, jewels, anoint, supports. Verbs for anything it lacks are in `scripting.md` of `poe2-build-lab`.

- **Needs first**: resistances, Spirit, attributes, movement speed and, for endgame gear, item rarity go on the gear by hand. `Fill` spends what is left on gains. Write resistances only up to the cap: when `new` prints them as `unfinished`, take that many lines off and fill again.
- **Scenario**: in `config`, turn on what the engine keeps up in a real fight, including conditions that *cost* it something, such as recent crits. Set `cycle` for anything that builds up, pauses or waits, and `mana` to what the engine really restores.
- **One setup for maps and bosses**: players keep one set of gems. Choose what clears by hand, put it in `supports.keep`, and let the lab fill the rest for bosses. A support that pays for boss damage with area goes in `supports.avoid`.
- **Uniques**: a finished build usually wears about two, each doing a job no rare can. See step 5.
- **Ascendancy**: if more than one fits, run the same plan with each and compare. Work out by hand what PoB reads as nothing.

- **Let a helper keep the conditions up**: a second skill that hits often can carry the Rage, Armour Break or exposure supports. One Sandblast disk did that for Eviscerate, and the 15 passive points it freed went into damage and defence.
- **Price the engine on ordinary gear first**: run with `itemLevel = 65, lines = 4` before polishing anything. At level 95, well under a million damage per second there means a weak engine: return to step 3. Filling all six lines from higher tiers added only about a third to a sound engine.
- **Joints**: run `pob.py graph check` on the saved file with that state. Give every "needed" line a source, and set each condition marked `SOURCE` that the engine really keeps up.

Done when the plan prints `LEGAL`, every joint has two sides, and `summary` on the saved file agrees, run with a state file holding the same `CYCLE` and `MANA`.

## 5. Drive it to finished

Work through the output until each of these lines is fixed or has a stated reason:

| Line | Ask |
|---|---|
| `unfinished` | what goes in this slot, socket or spare Spirit |
| `assumed` | does this build meet the condition during the fight? If not, put the passive's wording in `avoid` and rerun |
| `support` | does it break the engine, its ailments or its clear? If so, or if a `note` says it uses up something `config` counts as always there, add it to `supports.avoid`. The top pick is greedy, so read its text |
| `fill` | can a player get this? A tier's item level says when it *can* roll, never how often. Check the weight of each line that carries the damage (`craft-of-exile.md` in `poe2-crafting`) and write a common one by hand where the best tier is rare |
| `base` | is the best base for this engine worn? |
| `clear` | does one use kill an ordinary monster, and how many does it reach through radius, chains, forks or spread? How long is the wait before the first one dies? Once one use kills, more damage adds nothing to maps: trade it for reach or speed |
| `unique` | does its text feed this engine, and can its resistances be found elsewhere? Read the names under `text` too: PoB shows nothing for the effects that matter most there |
| `note` | where does the missing mana, attribute or condition come from |

Then run `floors`, with the state file that holds `CYCLE` and `MANA` (without it the damage row assumes nonstop use), and raise whatever defence is below its minimum before adding damage.

Next, drive every row to its **mark**, the level to recommend for a finished endgame build: about 3 million damage per second against a pinnacle boss in PoB, clear, every max hit, movement speed and item rarity, together and with one set of gems (`minimums.md` in `poe2-build-review`). Above the marks, more is still better. If damage is far short, `links` and `BestMods` show whether gear or the engine is the limit. If it is the engine, return to step 3.

Put the chosen uniques in `uniques` and rerun the whole plan, because they change what the tree and the other slots should hold.

Done when every line above is answered, one setup both clears and kills, each unique slot is filled or refused with a reason, `floors` shows every minimum met, and each mark is reached or its distance has a named cause.

## 6. Plan the road there

One plan per stage, each playable by itself, with a switch condition the player can check. [progression.md](references/progression.md) says what each act, maps and the endgame tiers make possible; for low-level uniques, read [early-pieces.md](references/early-pieces.md). [example-plan.lua](references/example-plan.lua) shows three levels from one file.

- Before the engine's latest part arrives, plan a simpler skill set that shares its weapon, damage type and tree region.
- Cap supports with `tier` at low levels.
- For the endgame, run decent, good and perfect gear by changing `itemLevel` and `roll`. Quote all three: one number hides what the gear is worth.

Done when every stage prints `LEGAL` and has its switch condition.

## 7. Check it against people

Compare energy shield or life, effective health and damage with ladder characters near the same level, through `poe2-meta`.

Done when each large gap is explained by gear, or fixed, or the ladder is stated as unchecked.

## 8. Hand it over

- **A build**: the engine in five lines, gem links, gear priorities, the order of the tree, every `floors` row and clear per gear level with its scenario, weaknesses, and an `export` code.
- **A guide**: follow [guide-template.md](references/guide-template.md).

Say it has not been played: PoB shows that it is legal and roughly how hard it hits, and the player finds out how it feels.

Done when a reader knows what to get first, what was assumed, and the one thing to test in game.
