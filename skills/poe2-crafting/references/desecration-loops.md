# Retrying a desecration without Omen of Light

Patch 1.0. An item with a desecrated modifier cannot be desecrated again, so a miss must be cleared first. Omen of Light with an Annulment does it directly. These loops do it with cheaper currency by **turning the miss into something the next bone can remove**.

**[game]** is in the game's own text. **[shown]** was done on video; see Sources. Prices move daily, so compare one lap against one Omen of Light before starting.

## Which loop

Call the side you are fishing on the *open side*, and the finished side the *safe side*.

| | Forgemark loop | Two-craft loop | Fractured-side loop |
|---|---|---|---|
| Item has a fracture | **not allowed** | allowed | **required**: two on the open side |
| Crafted modifiers allowed | one free | needs Astrid's Creativity socketed and no craft yet | one free |
| Works on | anything forgemarks fit | weapons and armour (a rune socket is needed) | mainly amulets |
| Cleared by | a forgemark | an essence of the open side | an essence or alloy that adds to the open side |
| Lap cost, when filmed | about 1 divine | about ½ to ⅔ divine | about 12 chaos |

Omen of Light was 14 to 17 divines at the time.

Pieces they rely on:

- **Essence of the Abyss** adds the *Mark of the Abyssal Lord*. The next desecration **always removes that mark** and gives a higher-tier modifier in its place [game]. It is a crafted modifier, and cannot be used on an item that is already desecrated [shown].
- **Astrid's Creativity**, a rune, allows one extra crafted modifier [game].
- **Forgemarks** replace a modifier you choose, desecrated ones included [shown]. Never on an item with a fracture; several marks can sit on one item [game].

## Forgemark loop

Start: safe side finished, at least one junk or missing modifier on the open side, no fracture.

1. Crystallisation omen for the open side + Essence of the Abyss: junk becomes the mark.
2. Bone: eats the mark. Reveal.
3. Missed: the slot's forgemark on the desecrated modifier (weapon: Sanguine Iron; the rest are in [currency.md](currency.md)).
4. Crystallisation omen + Essence of the Abyss again: the forgemark becomes the mark. Back to 2.

When it hits, forgemark the leftover junk and reforge. The marks become random *fractured* modifiers, so this is the last thing you do on the item.

**Short version** [shown]: skip the essence and use the bone straight on the forgemarked item, with the Necromancy omen for that side. Cheaper, but the bone then removes a *random* modifier of that side. Only when every other modifier there is junk.

## Two-craft loop

Start: Astrid's Creativity socketed, nothing crafted yet, **open side completely full**, safe side finished. A fracture is fine.

1. Bone with the Necromancy omen for the open side. Reveal.
2. Missed: Crystallisation omen + any Perfect Essence of the open side. It must turn the desecrated modifier into a crafted one, so the *other* modifiers of that side need to be fractured or expendable.
3. Crystallisation omen + Essence of the Abyss: allowed because a second craft fits.
4. Bone: eats the mark. Reveal. Back to 2.

## Fractured-side loop

Start: two of the open side's three modifiers are fractured, the third slot is the one to fish in. To get there, forgemark two unwanted modifiers and reforge once: both come back fractured. Accept whatever they are.

1. Bone with the Necromancy omen for the open side. Reveal.
2. Missed: any Perfect Essence or Runic Alloy that **adds to the open side**. The two fractured ones cannot move, so it can only replace the desecrated one. No Crystallisation omen needed.
3. Bone with the Necromancy omen: only the crafted modifier can go. Back to 2.

- A modifier already on the item cannot roll again, so leave a **useless one in place while reforging** to block it (mana, for a build that ignores mana).
- Check the essence's modifier is not the same type as a fractured one, or it is refused.
- The essence uses the item's crafted modifier, so this cannot make an item whose key line is itself crafted.

## Before each bone

- **Is the mark or crafted modifier showing on the item?** This is the one step that can ruin it: a bone on a full item without one removes something at random. The other steps are refused by the game when wrong.
- Omens on, right side. Essences sometimes need a second click.
- Safe side untouched since the last lap.

## Expected laps

One reveal shows three choices, but by Craft of Exile's estimate usually only one of them is a desecrated modifier. Read its **Reveal %** for the one you want ([craft-of-exile.md](craft-of-exile.md)); the average number of laps is 1 ÷ that chance, and `craft.py odds` gives the rest. The amulet example, 45+ Spirit, was put at 1 in 20 to 25.

Budget for twice the average: about one try in seven takes longer than that. If the budget is above the price of the finished item, or of the Omens of Light, stop here.

## Sources

Own-words summaries of [Dsfarblarwaggle on bypassing Omen of Light](https://www.youtube.com/watch?v=GeF6kCwnFfw) (20 December 2026) and [his impale dagger craft](https://www.youtube.com/watch?v=IGjf_yYsvBI) (15 December), and [XTheFarmerX on the double fracture cycle](https://www.youtube.com/watch?v=laE4-h21Fg4) (21 December).
