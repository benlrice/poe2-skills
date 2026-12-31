---
name: poe2-profile
description: Remembers a player's own Path of Exile 2 character between sessions. Use at the start of any request about "my build", "my character" or "my gear", and when the player equips, crafts, allocates or decides something worth keeping.
license: MIT
---

# Character profile

A profile is one private folder per character, outside this repository: `~/.poe2/<character>/`. Every coding agent on the computer shares it.

| File | Holds |
|---|---|
| `profile.md` | who the character is, what they want, what is settled. Start from [profile.md](templates/profile.md) |
| `build.xml` | last Path of Building export |
| `state.lua` | the fight to measure in, and changes since the export. Start from the template in `poe2-build-lab` |

## Start of a request

Read the folder if it exists. Check the export date against what the player says or shows; the game wins over the file.

If none exists, answer the question first with what they gave you. Then offer to save a profile, in one line. Create it only on a yes.

Done when every fact you are about to rely on is either dated or freshly confirmed.

## Keeping it true

Update after each confirmed change: the item now worn, points moved, the next step, a preference they stated. Record **decisions with the reason** ("keeps Dread Banner: wants the stun"), so they are not argued again. Replace outdated lines instead of adding below them.

When a new export arrives, delete from `state.lua` whatever it already contains.

Done when someone reading only the folder could give the right next step.

## Private

Profiles hold account names, gear and plans. Keep them out of this repository, shared files and web requests; the one exception is a poe.ninja fetch the player asked for.
