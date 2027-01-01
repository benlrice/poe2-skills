# PoE2 skills

[![Path of Building check](https://github.com/benlrice/poe2-skills/actions/workflows/pob.yml/badge.svg)](https://github.com/benlrice/poe2-skills/actions/workflows/pob.yml)
[![Latest release](https://img.shields.io/github/v/release/benlrice/poe2-skills)](https://github.com/benlrice/poe2-skills/releases/latest)

Skills for Path of Exile 2, patch 1.0, for Claude Code, Codex, Cursor, Copilot, Gemini CLI, OpenCode and other coding agents. Ask about rules, damage, builds, crafting or drops, and get answers from game text and real calculations instead of memory.

| Skill | Ask it |
|---|---|
| `poe2-mechanics` | "Does exposure stack?" "How big a hit can I take?" "How do I get freeze immunity?" |
| `poe2-meta` | "What makes this ascendancy work?" "What do people pair with this unique?" Knight and Squire builds |
| `poe2-build-lab` | "Is this amulet better?" "What feeds Rage?" Runs Path of Building's own engine, searches its data, and maps what affects what |
| `poe2-build-review` | "Look over my build and tell me what to improve", "how does this poe.ninja build work?" |
| `poe2-build-maker` | "Make me a Comet build from scratch", "what could feed this skill?" |
| `poe2-crafting` | "What do I do next with this item?" |
| `poe2-gear-fit` | "Can I wear this? I'm short on Spirit" |
| `poe2-passives` | "I have a point to spend", "where is that node?" |
| `poe2-farming` | "Where does this drop and how rare is it?" |
| `poe2-profile` | Remembers your character between sessions, on your computer only |

Your agent picks the right one by itself. You can also call one by name.

## Install

Pick **one** way per agent, or it will see everything twice. Install all ten skills together, because they call on each other.

### Claude Code

```
/plugin marketplace add benlrice/poe2-skills
/plugin install poe2@poe2-skills
```

### Any other agent

With [GitHub CLI](https://cli.github.com) 2.90 or newer, signed in:

```
gh skill install benlrice/poe2-skills --all --scope user --agent codex
```

- **Other agents**: swap `codex` for `cursor`, `github-copilot`, `gemini-cli`, `antigravity-cli`, `opencode` or another name from `gh skill install --help`.
- **One project only**: leave out `--scope user`.
- **Update**: `gh skill update --all`. It updates every skill you installed this way, not just these.

### By hand

1. Download the [latest release](https://github.com/benlrice/poe2-skills/releases/latest) (Source code, zip) and unpack it.
2. Copy the ten folders **inside** `skills/` into your project:

| Your agent | Copy them to |
|---|---|
| Codex, Cursor, Copilot, Gemini CLI, OpenCode | `.agents/skills/` |
| Claude Code | `.claude/skills/` |

## What it needs

| To do this | You need |
|---|---|
| Ask about rules, meta, crafting, drops, bosses, or keep a character profile | Nothing extra |
| Look up which affixes exist (`mods`), open or export a build code | Python 3.9+ on any system, and internet for the first setup |
| Get the odds of a craft | Python 3.9+, and the Craft of Exile page open in a browser your agent can read |
| Measure items, gems and passives, search game text (`lookup`), create or check builds | The same, 64-bit. On macOS and Linux also [LuaJIT](https://luajit.org), see below |
| Draw rings on a passive tree screenshot | Windows PowerShell (part of Windows) |
| Open a character from poe.ninja | Its "Copy PoB code" button, pasted to your agent |
| See what the ladder plays now | The poe.ninja page open in a browser your agent can read, or a screenshot |
| Read your screenshots | An agent that accepts images |

There are no Python packages to install, and Path of Building does not have to be installed.

**Path of Building.** Nothing from [Path of Building for PoE2](https://github.com/PathOfBuildingCommunity/PathOfBuilding-PoE2) is included here. Setup makes a work copy: from your own install if you have one, otherwise about 80 MB from its GitHub. Your install is left alone. Your agent runs setup for you, or run it yourself from a clone:

```
python skills/poe2-build-lab/scripts/pob.py setup
```

Run it again any time. It checks every file against Path of Building's live version and downloads only what changed.

**macOS and Linux.** Path of Building uses syntax LuaJIT gained in mid-2026, and most Linux packages are older. On a Mac, `brew install luajit` is enough. Otherwise this builds a private copy in seconds, given `make` and a C compiler, and installs nothing system-wide:

```
python3 skills/poe2-build-lab/scripts/pob.py luajit
```

**Knights: an optional preview.** Path of Building does not calculate the Squire yet. A contributor's [pull request](https://github.com/PathOfBuildingCommunity/PathOfBuilding-PoE2/pull/3009) does, and you can switch it on:

```
python skills/poe2-build-lab/scripts/pob.py setup --preview squire
```

Path of Building **has not reviewed or merged that code**. We read its changes in full and pinned that exact version. It lives in its own folder, runs only when asked for, and labels every result. Leave it off and nothing changes.

**The knowledge graph** behind questions like "what feeds Rage?" is a project of its own, [poe2-knowledge-graph](https://github.com/benlrice/poe2-knowledge-graph). The lab downloads one fixed version the first time it is needed and builds the graph on your computer in about three minutes. It can also draw it as a page with a 3D map: ask your agent for the knowledge graph view.

**Agents that sandbox commands** may ask you to allow downloads from `raw.githubusercontent.com` (also `codeload.github.com` to build LuaJIT, and `api.github.com` for the Squire preview) and writing to `%LOCALAPPDATA%\poe2-build-lab` (`~/.local/share/poe2-build-lab` elsewhere). Set `POE2_LAB_DIR` to use another folder.

**Tested so far**: triggering and full answers in Claude Code. The calculations give the same results on Windows, Linux and macOS. For the other agents, the install and file format are tested, but not a conversation. Reports are welcome in [issues](https://github.com/benlrice/poe2-skills/issues).

## How far to trust it

- **Parts, not builds.** The skills hold rules, interactions and what feeds what, so your agent can design or refine a build. They hold no builds to copy.

- **Formulas** come from Path of Building's code. The main ones were recomputed by hand and matched its results on three unlike characters.
- **Claims are labelled**: game text, guide, single source, sampled, or inferred.
- **Not modelled**: a Knight's Squire (unless you turn on the preview), some conditional effects, and real boss armour. `blind-spots.md` lists the known gaps.
- **New builds** are checked for legality: points, attributes, resistances, item levels and which modifiers can roll. Nobody has played them.
- **What runs on your computer.** Setup downloads Path of Building's current files from its GitHub, and the calculations run them with your own permissions, as the app would. The hash check catches a broken download, not a compromised Path of Building.
- **Files from strangers.** A build code is only data. State files, plans and `run` scripts are code: read one before you run it.
- **Crafting odds** use [Craft of Exile](https://beta.craftofexile.com/?game=poe2)'s weights, which are community estimates. They are read from the page you open; none are stored here. The link holds the item's text, without a rare's name or price note.
- **Drop rates**: none are published for bosses. The skills say so instead of guessing.
- **Ladder figures** are read live from the poe.ninja page you open. None are stored, and nothing here calls poe.ninja: its [rules](https://poe.ninja/docs/api) close build and character data to other tools.

A daily check runs the tools against the newest Path of Building and opens an issue when a number, a rule or a known gap changes.

Each [release](https://github.com/benlrice/poe2-skills/releases) is named for the Path of Exile 2 patch it was written for, plus a number that goes up by one: `1.0.1-2` is the second release for patch 1.0.1 and its hotfixes. It is published only after the checks pass on Windows, Linux and macOS. [CHANGELOG.md](CHANGELOG.md) lists what changed.

Patches will date all of this. `patch-1.0.md` says what it was written against.

## Sources

Path of Building Community (PoE2), poe.ninja, Craft of Exile (with weights by Krakenbul and the Prohibited Library), the PoE2 Wiki, official patch notes through summaries, and several crafting and boss guides, in our own words. Crafting loops are credited to their video authors on the page that uses them.

Unofficial. Not affiliated with or endorsed by Grinding Gear Games, Path of Building, poe.ninja or Craft of Exile.

Licensed under [MIT](LICENSE). Path of Exile's own names and text belong to Grinding Gear Games.
