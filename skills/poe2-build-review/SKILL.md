---
name: poe2-build-review
description: Reviews a whole Path of Exile 2 build and produces a ranked upgrade plan. Use when asked to look over or improve a PoE2 character, or to judge whether one of its gems or uniques is pulling its weight.
---

# Build review

The job is the **engine**: which pieces switch which others on. Recommendations come after it, because a swap that looks good alone can stop the engine.

## 1. Read everything

Read the full text of every item, socketed gem, support, jewel, keystone, notable and ascendancy node, in both weapon sets. `pob.py summary` in `poe2-build-lab` lists them; get the wording with its `lookup`, and the rules behind it from `poe2-mechanics`.

Done when every unique, granted skill and support has a one-line role, with "unknown" allowed only if you then look it up.

## 2. Map the engine

Write the loop in order: what generates each charge or debuff, what spends it, what must be active when the main skill lands. Mark every dependency that crosses pieces, such as a jewel needing two other jewels, a buff counting gem colours, or a skill granted by body armour. If a minion or Squire deals the damage, map *its* engine too.

Then price each link: turn it off in the lab and record the damage lost.

Done when every unique and keystone sits in the map and every link has a price or a reason it cannot be measured.

## 3. Compare

- **Peers**: the ladder for the same skill, ascendancy and league type, through `poe2-meta`. Say how many there are.
- **A guide**, if the user follows one. Check its assumptions before its numbers; showcase builds often assume a Rage or modifier total ordinary play never reaches.
- **Sources**: PoB data, poe.ninja, poe2wiki.net, poe2db, Maxroll, the guide's author and official patch notes. Leave Fextralife out. Check that a page is about the current patch.

Done when each gap to the peers is either an upgrade candidate or explained.

## 4. Test the candidates

Run each through `poe2-build-lab`. Judge a piece on every job it does before calling it weak: clear as well as bosses, area as well as damage, gem colour, recovery, the ally or armour half of an aura.

Items to look at first because they are cheap: gem swaps, refunded dead nodes, anoints, resistances over cap, omens and currency already owned.

Done when each candidate has damage, effective health, cost and what it breaks.

## 5. Rank for this player

Order by what they can get. Solo self-found: owned now, craftable from what they own, farmable at a known place, then lucky drops. Trade: gain per cost, with prices from poe.ninja or the player. Hand crafting steps to `poe2-crafting`, drops to `poe2-farming`, and anything that moves Spirit or attributes to `poe2-gear-fit`.

Lead with the one next action. Follow with the ranked list, then the assumptions. Charts earn their place for the priced links and the cumulative upgrade path.

Done when the first line tells the player what to do today and every number carries its scenario.

## Reading the game client

Prefer a screenshot from the user. If they ask you to look yourself, it is view-only: open panels, hover, swap sets, restore the view. Left-click only where the click opens a panel; clicking an aura icon can switch it off. Let the player finish if they are using the mouse.
