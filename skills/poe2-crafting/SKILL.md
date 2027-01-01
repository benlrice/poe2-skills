---
name: poe2-crafting
description: Walks a Path of Exile 2 craft one orb at a time. Use when the player shows an item and asks what to do next with it, wants to plan a craft or choose a base, or asks what an orb, omen, essence or bone does.
license: MIT
---

# Crafting

Every craft is the same move: **lock** what you cannot roll again, then gamble only on the open side. Each orb is a separate decision, made from the item as it is now.

## 1. Read the item

If it is not clear which item they mean, ask before planning: a poe.ninja link names only the character.

Rebuild this table each time the item changes, from the item with advanced modifier descriptions shown:

| | |
|---|---|
| Base, item level, rarity, quality, sockets | |
| Each prefix and suffix: text, tier, **modifier level** | `pob.py mods` in `poe2-build-lab` gives levels |
| Open prefixes and suffixes (three of each on a rare) | |
| Flags: desecrated, fractured, corrupted | |
| Omens that are active right now | highlighted in the inventory |

Done when every modifier has a side and a level and the flags are filled in.

## 2. Set the goal

Name the modifiers wanted, from what the build gains in the lab, and confirm the base can roll them at its item level. Mark each modifier on the item keep, tolerate or replace.

Done when you can say which single modifier the next orb is for.

## 3. Choose the orb

[currency.md](references/currency.md) lists what each orb, omen, essence and bone does and the rules that block it; read it before naming one. [patterns.md](references/patterns.md) has the orders that work, by starting point and by slot; read it when planning a craft. [desecration-loops.md](references/desecration-loops.md) replaces Omen of Light; read it when a reveal missed or an item needs repeated desecration.

For the chosen orb, answer three questions in the reply:

- **What can it remove?** Name the modifier. With Whittling that is the lowest modifier level, on the side the erasure omen allows.
- **What can it add?** The side, and the odds. For a number, open the item on Craft of Exile: [craft-of-exile.md](references/craft-of-exile.md) has the link command, the odds command and what the site cannot do. Without one, give the odds in words.
- **What does the worst outcome leave?** If that is worse than stopping, recommend stopping.

Done when the worst case is one the player accepts.

## 4. Give one step

Say which omens to have on and off, the orb, and what the game's own highlight should show before they click. End by asking for the result.

Leave Omen of Amelioration on: it protects experience on death and no craft consumes it.

When the item comes back, return to step 1. A bad roll changes the plan, not the item's worth: test it in the lab before calling it a failure, since a consolation roll often still beats the worn item.

Done when the item is finished, or every remaining step risks more than it gains.

## 5. Finish

Quality, sockets, rune, then anoint. Check wearability with `poe2-gear-fit` before the anoint. Corruption ends crafting, so keep it for spares.

Done when every socket, the quality and the anoint are filled, and the item is worn with nothing switched off.
