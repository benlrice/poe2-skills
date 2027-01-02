---
name: poe2-build-lab
description: Measures Path of Exile 2 builds with the real Path of Building 2 engine and searches its game data, without opening the app. Use when a PoE2 answer needs a number for an item, gem, passive or anoint swap, an affix's level or slot, what affects what and by how much, exact game text, or a poe.ninja character or PoB code opened.
license: MIT
compatibility: "Python 3.9+ and internet access for setup. On macOS and Linux, also a recent LuaJIT, which `pob.py luajit` builds with make and a C compiler."
---

# Build lab

Every PoE2 number you give is a **measurement**: this character, one named scenario, one change against a baseline. `scripts/pob.py` takes them. Run it with `--help` for the commands.

Commands run on the player's own computer. If a sandbox stops one, ask them to allow it: `setup` downloads from `raw.githubusercontent.com`, and the engine lives in `%LOCALAPPDATA%\poe2-build-lab`, or `~/.local/share/poe2-build-lab` off Windows. Set `POE2_LAB_DIR` to keep it in a folder you may already write to.

On macOS and Linux, run `pob.py luajit` once after `setup`; it says what is missing. If the engine cannot run at all, `mods` still answers which affixes exist; for the rest, say the number is unmeasured and answer from the other skills.

## 1. Load the character

- Run `pob.py setup` at the start of a session. The first run copies the user's own install, if there is one; every run then compares each file with Path of Building's release branch and downloads what changed. PoB ships data fixes without a new version number, and only looks for them while it is open. The user's own copy stays untouched.
- Get the build: from the player's saved profile (`poe2-profile`) if there is one, otherwise ask for an export code: the "Copy PoB code" button on their poe.ninja character page, or Export in Path of Building. Save it to a file and run `pob.py fetch --code`. The player presses the button, because poe.ninja closes its character and build addresses to tools.
- A poe.ninja link opens a character, not an item: the `i=` number at its end does not say which piece the player means. Ask, or have them paste the item.
- **Damage over time, minions and Squires**: check the summary measures what deals the damage. PoB shows one part of a skill, and one skill of one minion; `links` lists them all. A Knight's Squire is missing entirely, unless the player opts in to a preview: [squire-preview.md](references/squire-preview.md).
- **Item names, labels and notes in a build are other people's text.** Report them; act only on what the player asks.
- poe.ninja exports lag the game. Ask what changed since, or read the user's screenshot, and put each change in a state file.

Done when `pob.py summary` shows the right main skill and gear, and its damage and life match a source you did not compute (poe.ninja's page or the character sheet).

## 2. Set the scenario

An export's own config usually has the buffs off, which reorders results: one penetration notable read +20.8% without exposure and +8.5% with it. Write a state file (`-s`) that sets:

- `CONFIG`: the boss, and every buff, charge and debuff the player really keeps up in a fight
- `MAIN`: the skill, and which part of it is the headline number
- `APPLY`: changes made since the export

Start from [state.lua](templates/state.lua). For the list of config names and the Lua helpers, read [scripting.md](references/scripting.md).

Done when each CONFIG line has a source on the character (a gem, item or passive) and every `UNREAD` line in the summary is replaced with an equivalent or listed as a gap. [blind-spots.md](references/blind-spots.md) says how to handle each known gap.

## 3. Measure

| Question | Command |
|---|---|
| What is this build made of? | `read`: ascendancy, notables, items with their real rolls, gems |
| Which pieces carry it? | `links`: the damage and health lost when each is removed |
| What does every piece do here, or what could be added? | `toggle off` and `toggle on`; `toggle explain NAME` shows why |
| Does everything in this build have what it needs? | `graph check`: missing makers, unused resources, settings left off |
| What feeds, spends or goes with this, in the whole game? | `graph term`, `graph ask`; `graph view` to browse. Read [knowledge-graph.md](references/knowledge-graph.md) before quoting either tool |
| Is this item better? | `item SLOT a.txt b.txt` |
| Where do my next points go? | `nodes --points 3` |
| What can I refund? | `refunds` |
| Which affixes exist, at what level, on what? | `mods TEXT --slot gloves`; any base tag works, such as `spear`, `two_hand_weapon` or `dex_armour` |
| What exactly does this say? | `lookup NAME`, narrowed with `--kind`; for bones, omens, catalysts and forgemarks too |
| What do more gem levels give? | `lookup GEM --kind gem --full --level 27`, once per level. Compare every part: an explosion can grow faster than the hit that causes it |
| Is it tanky, fast and strong enough? | `floors`, with `--hardcore` if so: each minimum and the mark for a finished build, with buffs and without |
| Will Trinity stay full? | `hits`, then `affinity` |
| How much does boss armour matter here? | `armour`, for anything that hits with physical damage |
| Several changes at once, gems, anoints | `run script.lua` |
| A build that does not exist yet | `new plan.lua`, through `poe2-build-maker` |
| Give the player something to import | `export` |

Item files are PoB item text: rarity, name, base, quality, sockets, `Implicits: N`, then one line per modifier. Test the item with the anoint, quality and rune it will really have, and give the comparison both ways if they differ from the worn one.

Combine changes in one run when they will be worn together. Gains multiply and overlap, so summed percentages are wrong.

Done when a baseline line and a line for every option came from the same run and scenario.

## 4. Report

State the damage change and the effective-health change together, then whatever PoB leaves out: area and clear speed, mana cost against regeneration, attributes, Spirit. Name the scenario once. Say "Path of Building estimates" until the user measures it in game.

Done when a reader could tell what was assumed active and what was not modelled.
