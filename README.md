# PoE2 skills

[![Path of Building check](https://github.com/benlrice/poe2-skills/actions/workflows/pob.yml/badge.svg)](https://github.com/benlrice/poe2-skills/actions/workflows/pob.yml)

Claude skills for Path of Exile 2, patch 1.0. Ask about rules, damage, builds, crafting or drops, and get answers from game text and real calculations instead of memory.

| Skill | Ask it |
|---|---|
| `poe2-mechanics` | "Does exposure stack?" "How big a hit can I take?" "How do I get freeze immunity?" |
| `poe2-meta` | "What makes this ascendancy work?" "What do people pair with this unique?" Knight and Squire builds |
| `poe2-build-lab` | "Is this amulet better?" Runs Path of Building's own engine and searches its data |
| `poe2-build-review` | "Look over my build and tell me what to improve", "how does this poe.ninja build work?" |
| `poe2-build-maker` | "Make me a Comet build from scratch", "write a guide for it" |
| `poe2-crafting` | "What do I do next with this item?" |
| `poe2-gear-fit` | "Can I wear this? I'm short on Spirit" |
| `poe2-passives` | "I have a point to spend", "where is that node?" |
| `poe2-farming` | "Where does this drop and how rare is it?" |
| `poe2-profile` | Remembers your character between sessions, on your computer only |

Claude picks the right one by itself. You can also call one by name.

## Install

In Claude Code:

```
/plugin marketplace add benlrice/poe2-skills
/plugin install poe2@poe2-skills
```

Or copy the folders inside `skills/` to `.claude/skills/` in your user folder.

`poe2-build-lab` needs Windows and Python 3.9 or newer. Nothing from [Path of Building for PoE2](https://github.com/PathOfBuildingCommunity/PathOfBuilding-PoE2) is included here. Setup makes a work copy: from your own install if you have one, otherwise about 80 MB from its GitHub. Your install is left alone.

```
python skills/poe2-build-lab/scripts/pob.py setup
```

Run it again any time. It checks every file against Path of Building's live version and downloads only what changed.

The other skills work without it, with less exact answers.

## How far to trust it

- **Formulas** come from Path of Building's code. The main ones were recomputed by hand and matched its results on three unlike characters.
- **Claims are labelled**: game text, guide, single source, sampled, or inferred.
- **Not modelled**: a Knight's Squire, some conditional effects, and real boss armour. `blind-spots.md` lists the known gaps.
- **New builds** are checked for legality: points, attributes, resistances, item levels and which modifiers can roll. Nobody has played them. [An example guide](skills/poe2-build-maker/examples/comet-stormweaver/guide.md) shows what to expect.
- **Drop rates**: none are published for bosses. The skills say so instead of guessing.
- **Ladder figures** are a poe.ninja snapshot from 30 December 2026.

A daily check runs the tools against the newest Path of Building and opens an issue when a number, a rule or a known gap changes.

Patches will date all of this. `patch-1.0.md` says what it was written against.

## Sources

Path of Building Community (PoE2), poe.ninja, the PoE2 Wiki, official patch notes through summaries, and several crafting and boss guides, in our own words. Crafting loops are credited to their video authors on the page that uses them.

Unofficial. Not affiliated with or endorsed by Grinding Gear Games, Path of Building or poe.ninja.

Licensed under [MIT](LICENSE). Path of Exile's own names and text belong to Grinding Gear Games.
