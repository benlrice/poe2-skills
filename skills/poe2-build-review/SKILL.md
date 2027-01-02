---
name: poe2-build-review
description: Reviews a whole Path of Exile 2 build and produces a ranked upgrade plan. Use when asked to look over or improve a PoE2 character, to explain how someone's build works from a poe.ninja link, to judge whether one of its gems or uniques is pulling its weight, or to say how much max hit, speed, rarity or damage is enough and which charms and flasks to take.
license: MIT
---

# Build review

The job is the **engine**: which pieces switch which others on. Recommendations come after it, because a swap that looks good alone can stop the engine.

## 1. Read everything

Read the full text of every item, socketed gem, support, jewel, keystone, notable and ascendancy node, in both weapon sets. `pob.py read` in `poe2-build-lab` prints them with their real rolls; get gem wording with its `lookup`, and the rules behind it from `poe2-mechanics`.

Done when every unique, granted skill and support has a one-line role, with "unknown" allowed only if you then look it up.

## 2. Map the engine

Write the loop in order: what generates each charge or debuff, what spends it, what must be active when the main skill lands. Mark every dependency that crosses pieces, such as a jewel needing two other jewels, a buff counting gem colours, or a skill granted by body armour. If a minion or Squire deals the damage, map *its* engine too.

For every debuff, charge or infusion in the loop, answer four questions. They are where a plausible reading goes wrong:

- **Who applies it, who spends it, and which skills can never do both?** A hit that inflicts Impale cannot extract one.
- **Does a tag trigger it without the damage?** A skill tagged chaos can set off "on Hit with Chaos Skills" while dealing none.
- **Whose hit is it?** Your global stats reach your own skills, and usually miss minions.
- **What is each weapon set for?** A second set often exists to cast one long buff, or to keep a harmful modifier away from a skill. Check each skill's set, the split passives and auras against `weapon-sets.md` in `poe2-mechanics`; an empty second set is usually the cheapest upgrade.

`pob.py graph check -b build.xml -s state.lua` drafts this map: what is needed with no maker, what is made with no user, and each setting that is off while the build has a source for it. Read the text behind a line before reporting it (`knowledge-graph.md` in `poe2-build-lab`).

Then price each link with `pob.py links`. If it calls the main skill's damage tiny, check `blind-spots.md` before believing it.

When you were only asked how the build works, stop here: explain the loop, and say which parts are read from text and which are your inference.

Done when every unique and keystone sits in the map and every link has a price or a reason it cannot be measured.

## 3. Compare

- **Minimums and marks**: run `pob.py floors` (`--hardcore` if so). It checks resistances, every max hit, movement speed, damage and item rarity against what a build needs and what a finished one should reach, with the build's buffs and without. Report every row with clear beside it, so a gap shows even when damage is high. [minimums.md](references/minimums.md) has the sources, and what to take for charms, flasks, item rarity and control such as freeze and pin; read it when a line is below the minimum, when judging clear, or when the player asks how much of a stat is enough.
- **Peers**: the ladder for the same skill, ascendancy and league type, through `poe2-meta`. Say how many there are.
- **A guide**, if the user follows one. Check its assumptions before its numbers; showcase builds often assume a Rage or modifier total ordinary play never reaches.
- **Sources**: PoB data, poe.ninja, poe2wiki.net, poe2db, Maxroll, the guide's author and official patch notes. Leave Fextralife out. Check that a page is about the current patch.

Done when each gap to the peers is either an upgrade candidate or explained.

## 4. Test the candidates

Run each through `poe2-build-lab`. Judge a piece on every job it does before calling it weak: clear as well as bosses, area as well as damage, gem colour, recovery, the ally or armour half of an aura.

`pob.py toggle on --kind unique,support,notable` finds candidates you would not have thought of; each is measured free of its cost, so build the good ones properly.

Items to look at first because they are cheap: gem swaps, refunded dead nodes, anoints, resistances over cap, omens and currency already owned.

Done when each candidate has damage, effective health, cost and what it breaks.

## 5. Rank for this player

A defence below its minimum goes ahead of any damage. Then order by what they can get. Solo self-found: owned now, craftable from what they own, farmable at a known place, then lucky drops. Trade: gain per cost, with prices from poe.ninja or the player. Hand crafting steps to `poe2-crafting`, drops to `poe2-farming`, and anything that moves Spirit or attributes to `poe2-gear-fit`.

Lead with the one next action. Follow with the ranked list, then the assumptions. Charts earn their place for the priced links and the cumulative upgrade path.

Done when the first line tells the player what to do today and every number carries its scenario.

## Reading the game client

Prefer a screenshot from the user. If they ask you to look yourself, it is view-only: open panels, hover, swap sets, restore the view. Left-click only where the click opens a panel; clicking an aura icon can switch it off. Let the player finish if they are using the mouse.
