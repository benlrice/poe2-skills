# Crafting patterns

Orders that work, and why. Fit them to the item in hand; each step still goes through the three questions in SKILL.md.

## Contents
Which pattern · From a white base · Around one great modifier · Polishing · Second chances with bones · Everything in one reforge · Levelling weapon · Fixing resistances · By slot · Stopping · Mistakes

## Which pattern

| You have | Use |
|---|---|
| A good base, no modifiers | From a white base |
| A found rare with one or two top rolls | Around one great modifier |
| Four or five good modifiers and some junk | Polishing |
| One open slot and nothing desecrated | Second chances with bones |
| A good base with junk on it, item level 65+ | Everything in one reforge |
| A weapon of item level 35 or less | Levelling weapon |
| Good item, wrong resistances | Fixing resistances |

## From a white base

1. Transmute, then augment, until one modifier is worth keeping. Greater or Perfect versions when the wanted tier is high. This is the cheapest place to be picky.
2. Greater Essence for the wanted modifier that is hardest to roll, or a Regal if none fits.
3. Exalt with a side omen. Fill the side whose *misses hurt least* first.
4. Leave one slot open for a bone near the end.

## Around one great modifier

1. Decide what would be impossible to buy or roll again. That modifier is the item.
2. If at least four modifiers are eligible and you own a Fracturing Orb, weigh the 1 in 4 now, before spending anything else. Each extra modifier makes it worse: 1 in 6 on a full item.
3. Work on the **other side** first: side omens cannot touch it.
4. Perfect Essence while that side is still junk.
5. Polish.

## Polishing: Whittling

1. List every modifier's level. Whittling + Chaos takes the lowest.
2. If the lowest is junk, go. If it is a keeper, check whether an Erasure omen moves the target to the other side.
3. Re-read the list after every orb; a new roll can become the next lowest.
4. Stop when the lowest is worth keeping. That is the natural end of the craft, even with one weak line left.

A Greater Chaos raises the floor of the replacement, which also makes the *new* line less likely to be the next one removed.

## Second chances with bones

The desecrated slot is the only one you can retry without risking the rest:

1. Bone with a side omen, and a lord's omen if its pool has what you want.
2. Abyssal Echoes on, then reveal.
3. Missed? Clear it and go again. Light + Annulment is the plain way; [desecration-loops.md](desecration-loops.md) has three that usually cost far less. Pick the loop *before* fracturing or crafting anything, since each needs a different item.

Do it last, with one slot open, or the bone removes something.

## Everything in one reforge

Marks wait on an item, and one reforge reveals them all. After it the item has a fracture and takes no more marks, so put every mark on first.

1. Forgemark what you would replace anyway. A mark becomes a random modifier **of its side**, so mark the side with the better pool.
2. **Keep the common unwanted modifiers on the item while reforging.** An item cannot hold two of a kind, so each one kept cannot come back as your fracture. `pob.py mods` shows which share a group.
3. Add a Bloodvial if one of its outcomes helps the build; the pools are small ([currency.md](currency.md)).
4. Reforge, then clear the junk with Annulment. It cannot take the fractures.
5. Fill up as in "Around one great modifier". On boots an Essence of Hysteria gives 30% movement speed as a prefix, so leave that side open.

CaptainLance9 makes [two-fracture boots](https://www.youtube.com/watch?v=r27vfGGkn-U) this way: item level 82, one prefix and one suffix marked, life and mana kept as blockers. jungroan marks and Bloodmarks [in the same reforge](https://www.youtube.com/watch?v=x8jOL70A0T8).

## Levelling weapon

For item level 35 or less, from [CaptainLance9's dagger video](https://www.youtube.com/watch?v=DI97aD13I-U). *(guide; the marks are game text)*

1. Greater Essence of Abrasion for flat physical damage, then fill the item with exalts and a bone.
2. Sanguar Resin on every good modifier (one tier up each), Crimson Iron on the bad ones.
3. Leave one prefix open and reforge once.
4. He found a second bone usable afterwards, because the reforge clears the desecrated tag. Read the item before spending one. *(one source)*

## Fixing resistances

- One resistance, wrong type: a Flux.
- Several, one wrong: a Flux picks at random, so count the odds first.
- Over cap elsewhere: change the *over-capped* item, not the good one.

## By slot

- **Weapon**: base type and damage prefixes decide everything; crit, speed and levels are suffixes. Compare finished weapons in the lab, not by damage per second alone, since added damage and speed scale skills differently.
  - Top % physical is the rare line. On a two-handed sword at item level 75, 135% or more is about 1.5% of prefixes on a Perfect Exalted Orb; flat physical (17 to 27 or better) is 13% and the hybrid with accuracy 12% *(Craft of Exile weights)*. So look for a found sword with the % line, or settle for flat plus hybrid.
  - Perfect Essence of Battle guarantees + levels of attack skills: 3 on a two-hander, 2 on a one-hander. Exalts hit + melee levels about 2% of the time.
- **Caster weapon**: + levels are now prefixes and compete with spell damage.
- **Body, helmet, gloves, boots**: life or energy shield, one defence line, resistances. Movement speed on boots is not optional. Gloves roll crit chance; crit damage reaches them only through an Essence of Hysteria (item level 45, a suffix).
- **Amulet**: + levels, Spirit and attributes. List what the old one supplies before replacing it.
- **Rings**: resistances and flat damage; with a third ring slot or stronger rings, worth much more.
- **Belt**: life, resistances, charm slots.
- **Jewels**: two prefixes and two suffixes; check with the lab, since small percentages vary a lot by build.

`pob.py mods " " --slot gloves --limit 300` lists everything a slot can roll from ordinary orbs. For weapons and armour, use the kind of base (`spear`, `dex_armour`) in place of `gloves`.

## Stopping

Stop when the next step's worst outcome costs more than its best adds. A mixed result may still beat what is worn: test before calling it a failure.

## Mistakes

| Mistake | What catches it |
|---|---|
| A second bone on a desecrated item | Flags in step 1 |
| Whittling before knowing the levels | The level column |
| Essence of the Breach before forgemarks or a Fracturing Orb | It fractures the item: [currency.md](currency.md) |
| Calling a modifier safe because it is valuable | "What can it remove?" |
| Exalting before choosing a side | Omens listed before the orb |
| Crafting on a base whose item level cannot roll the goal | `pob.py mods` first |
| Finishing an item that cannot be worn | `poe2-gear-fit` while planning |
