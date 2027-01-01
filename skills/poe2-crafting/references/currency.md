# Crafting currency

Patch 1.0.1. **[game]**: read in item text (tooltips as shown on [poe2db](https://poe2db.tw/us/Stackable_Currency)) or seen working. **[guide]**: from crafting guides that agree. **[one source]**: a single guide, so have the player read the tooltip before spending something they cannot replace.

## Contents
Basic orbs · Greater and Perfect · Omens · Essences · Desecration · Changing one modifier · Locking · Sockets, runes and quality · Jewels and anoints · Corruption · Item level

## Basic orbs [game]

| Orb | Does |
|---|---|
| Transmutation, Augmentation | normal to magic with one modifier; adds the second |
| Regal | magic to rare, adds one |
| Alchemy | normal **or magic** to rare with four random modifiers; a magic item's own are not kept *(inferred: the text promises none)* |
| Exalted | adds one to a rare |
| Chaos | removes one at random, adds one |
| Annulment | removes one; never a fractured one |
| Divine | rerolls the numbers, not fractured ones |
| Chance | a normal item to a unique, or destroys it |
| Hinekora's Lock | shows the result of the next currency before you use it. Any change to the item ends the preview. Have your omens on before you look *(inferred)*. For the one click you cannot afford to miss |

## Greater and Perfect [game]

They only add modifiers at or above a **minimum modifier level**, so weak tiers cannot appear:

| Minimum modifier level | Greater | Perfect |
|---|---|---|
| Transmutation, Augmentation | 44 | 70 |
| Regal, Exalted, Chaos | 35 | 50 |

A line whose best tier is below the floor can still roll its best tier. The floor filters *tiers*, not lines you dislike.

## Omens

**Sinistral = prefix, Dextral = suffix** [game]. An omen is spent by the next matching orb, and different omens for the same orb combine.

| Orb | Omens |
|---|---|
| Exalted | Sinistral/Dextral Exaltation; Greater Exaltation (adds two); Catalysing Exaltation (uses up catalyst quality to favour that type); Homogenising Exaltation (adds a modifier of the same type as one already there) |
| Regal | Sinistral/Dextral Coronation; Homogenising Coronation (same type as the one there) |
| Alchemy | Sinistral/Dextral Alchemy (as many of that side as possible) |
| Annulment | Sinistral/Dextral; Greater (removes two); **Light** (only the desecrated modifier) |
| Chaos | **Whittling** (removes the lowest modifier level; the game marks it first [game]); Sinistral/Dextral Erasure. Together: lowest on that side |
| Perfect or Corrupted Essence, **Alloy** | Sinistral/Dextral Crystallisation (which side it replaces) |
| Bones | Sinistral/Dextral Necromancy; Liege (Amanamu), Sovereign (Ulaman), Blackblooded (Kurgal) limit the pool on weapons and jewellery; Putrefaction (all modifiers become up to six unrevealed ones, and it corrupts) |
| Reveal | Abyssal Echoes: one reroll of the three choices; on *before* you start [game] |
| Divine | Blessed: implicits only; **Sanctification**: each modifier of a rare is multiplied by 78% to 122%, and most crafting stops working on it, so it is a last step |
| Vaal | Omen of Corruption: never "no change" |
| Chance | Omen of Chance: a miss does not destroy the item; Omen of the Ancients: a random unique of that item class |

Cannot combine: both sides at once, Light with Greater Annulment, Putrefaction with Necromancy, two lords.

**Modifier level is not value.** A build-defining line can be the lowest on the item. Read levels with `pob.py mods` before Whittling.

## Essences

- **Lesser, normal, Greater**: magic to rare with one guaranteed modifier. [guide]
- **Perfect**: replaces a random modifier on a rare. Use it while there is junk to lose, with the Crystallisation omen for that side. [game]
- Corrupted essences (Hysteria and the like) come from corrupting a trapped essence monster. [guide]
- An item holds **one crafted modifier** [game], shared by essences, Runic Alloys and liquid emotions on jewels. The rune Astrid's Creativity allows one more [game]. Do not spend a normal essence before a planned Perfect one.
- **Essence of the Breach** gives a ring or amulet +20% maximum quality as a modifier that is crafted **and fractured** [game]. It can never be removed, uses the crafted slot for good, and its fracture shuts out forgemarks, Bloodvials and the Fracturing Orb. Do all of those first.
- **Bloodbound Essence** replaces a random modifier on a martial weapon: its crits inflict Corrupted Blood for 21 to 27% of the damage [game].
- **Essence of the Abyss** adds a mark that the next bone always eats, for a higher-tier result [game]. Refused on an item already desecrated.
- `pob.py lookup NAME --kind essence` gives the modifier per slot.

## Desecration

- **One desecrated modifier per item**; an item that has one cannot take another bone [game]. Clear it with Light + Annulment, or more cheaply with a loop from [desecration-loops.md](desecration-loops.md).
- Rare items only. On a full item the bone removes a random modifier. [game]
- Bones: Jawbone for weapons and quivers, Rib for armour, Collarbone for amulets, rings and belts, Cranium for jewels, Vertebrae for waystones. An Altered Collarbone can also give otherworldly (Breach) modifiers. [game]
- Gnawed works up to item level 64, Preserved has no limit, Ancient gives modifier level 40 or more. Craniums and Vertebrae come only as Preserved. [game]
- Reveal at the Well of Souls, choosing one of three. The pools: `pob.py mods TEXT --file ModVeiled.lua`. The chance to see one: [craft-of-exile.md](craft-of-exile.md).

## Changing one modifier [guide]

- **Fluxes** turn one random resistance into another type at the same tier: Void to chaos; Blazing, Chilling, Crackling to fire, cold, lightning. Safest on an item with exactly one. They cannot create two of the same type. No flux takes *chaos* resistance, so Void cannot be undone. [game]
- **Runic Alloys** replace a random modifier with a set one, on the side the new one belongs to when that side is full.
- **Bloodvials** put a Bloodmark in place of a suffix *you choose*: see Locking.

## Locking

- **Fracturing Orb**: locks one random modifier on a rare with at least four eligible. Desecrated ones do not count and cannot be fractured, and an item that already has a fracture is refused. [game] One wanted modifier is 1 in 4 with four eligible, 1 in 6 with six, so use it *before* filling the item.
- **Forgemarks**: replace a modifier *you choose*, then reforging turns every mark into a random fractured modifier of its side. Several marks can wait on one item, but none can be added once it has a fracture, so reforge once, last. [game]
  - Weapon and quiver: Crimson, Sanguine, Sovereign Iron. Armour and belt: Scarlet, Incurable, Undying Hide. Amulet and ring: Vermilion, Auric, Eternal Gold. Jewel: Raw Bloodstone. [game]
  - Minimum modifier level: none, 35 (Greater), 50 (Perfect). The plain ones (Crimson Iron, Scarlet Hide, Vermilion Gold) stop at item level 64. [game]
- **Upgrading Forgemarks**: Sanguar Resin (weapon, quiver), Thread (armour, belt), Oil (amulet, ring). They keep the modifier and raise it **one tier** at the bench. Item level 35 or less. Guides from before 1.0.0c call them Crimson Copper, Leather and Silver. [game]
- **Bloodmarks**: a forgemark for a suffix from a separate pool, item level 65+, one per item. They follow the forgemark rules, so mark first and reforge once; an item with a fracture takes neither. [game]

  | Bloodvial of | Goes on | Outcomes |
  |---|---|---|
  | Komaki | weapons | talisman 7, quarterstaff 6, bow, dagger, sword, mace, spear 4, crossbow, wand, staff 3, sceptre, trap 2 |
  | Eldra | armour | body 5 or 6, gloves, shield 4, helmet, boots, focus 3 |
  | Rithva | amulet, ring | amulet 6, ring 5 |
  | Sevira | amulet, belt | belt 8, amulet 5 |

  The odds are unknown: the game files hold no weights. *If* all outcomes are equally likely, one wanted out of four is 1 in 4; say it is an assumption. List them: `pob.py mods " " --file ModBloodmarked.lua --limit 200`.

## Sockets, runes and quality

- Artificer's Orb: up to two sockets on body armour and two-handers, one on helmets, gloves, boots and one-handers. Corruption can add one more. [guide]
- Three matching runes make the next tier. Runes can be overwritten, not taken out. [guide]
- Quality currency stops at 20%; the cap from everything is 50%. Vaal Infusers (Armourer's, Blacksmith's, Arcanist's, Catalysing) go up to 10% past the maximum and may corrupt the item, so use them last. [game] Quality on armour and weapons is multiplicative with the base.

## Jewels and anoints

- **Catalysts** add quality to one kind of modifier on rings and amulets (life, defences, attack, caster, each element and so on). The **Refined** ones do the same for jewels. A new kind replaces the old quality. [game]
- **Liquid emotions** on a jewel replace a random modifier with a set, crafted one; three on an amulet anoint a notable. Recipe: `pob.py lookup NOTABLE --kind passive`. A new anoint overwrites the old. [guide]

## Corruption

Vaal Orb: nothing, an enchantment, one to three modifiers changed, or an extra socket. [guide] Ordinary crafting no longer works after that. Only for spares, or when every outcome is acceptable.

What still works on a corrupted item [game]: an **Architect's Orb** changes it again or destroys it. An **Orb of Sacrifice** upgrades its corruption enchantment and removes a random modifier: Yaomac's for weapons and quivers, Kopec's armour, Kamasa's amulets, rings and belts, Yugul's jewels.

## Item level

A modifier needs item level at or above its own level. Look it up *before* choosing a base; `poe2-farming` says where high ones drop.
