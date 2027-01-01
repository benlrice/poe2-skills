---
name: poe2-gear-fit
description: Checks whether a Path of Exile 2 character can actually wear a new item, and finds the cheapest way to make it fit. Use when a swap costs Spirit, attributes or resistances, or an aura or gem has switched off.
license: MIT
---

# Gear fit

Weapon sets are two separate characters sharing one body. Keep a **ledger per weapon set**, because a fix in one set often does nothing in the other. What belongs to a set is listed in `weapon-sets.md` in `poe2-mechanics`.

## 1. Fill both ledgers

For each set, from the game:

| Line | Where it comes from |
|---|---|
| Spirit total and reserved | skills panel, once per set |
| Each aura's reservation, and which sets it is ticked for | the skill's details pane |
| Strength, Dexterity, Intelligence | character panel, once per set |
| Highest requirement per attribute among gems and gear active in that set | gem and item tooltips |
| Resistances and how far over cap | character panel |

PoB gives a usable Spirit total and attributes, but read reservations in game.

Done when the reservations you listed add up to the reserved number shown in each set.

## 2. Apply the swap

Subtract the old item, add the new one. Scale Spirit by any "increased Spirit" on the tree: with 8% increased, 49 on an item is really 53. Count what leaves with the old item as well: its anoint, its attributes, its resistances.

Done when both ledgers show a shortfall or a spare for Spirit, all three attributes and all four resistances.

## 3. Close the shortfalls

Work down the list and stop when both ledgers are clear:

1. Supports on auras that cost Spirit and give only recovery or convenience
2. Unticking an aura in the set where it does nothing
3. Swapping small +5 attribute passives; use nodes shared by both sets
4. Lowering a gem level to drop its requirement
5. Spirit from sockets, boots or permanent bonuses
6. Dropping an aura, cheapest damage per Spirit first

Check each cut for its second job: a support's colour, a banner that keeps another buff active. Ask which auras the player refuses to lose before proposing any.

Two limits seen in game: an aura granted by body armour (Enduring Legacy) could not be split by set, and supports on a sceptre-granted aura free Spirit only in the sceptre's set.

Permanent Spirit is easy to miss: `pob.py lookup Spirit --kind quest` lists the campaign rewards, and `poe2-farming` the endgame ones.

Done when both ledgers are at zero or better using only cuts the player accepts. If one set cannot be closed, say so with the exact number missing and keep the old item on.

## 4. Give the order

Attributes, then supports and auras, then equip, then swap sets and look for anything switched off, then anoint. Anoint last because it is spent on the item.

Done when the player confirms nothing is greyed out in either set.
