# PoE2 skills

[![Path of Building check](https://github.com/benlrice/poe2-skills/actions/workflows/pob.yml/badge.svg)](https://github.com/benlrice/poe2-skills/actions/workflows/pob.yml)

Skills for Path of Exile 2, patch 1.0, for Claude Code, Codex, Cursor, Copilot, Gemini CLI, OpenCode and other coding agents. Ask about rules, damage, builds, crafting or drops, and get answers from game text and real calculations instead of memory.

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

Your agent picks the right one by itself. You can also call one by name.

## Install

**Claude Code**

```
/plugin marketplace add benlrice/poe2-skills
/plugin install poe2@poe2-skills
```

**Any other agent**, with [GitHub CLI](https://cli.github.com) 2.90 or newer, signed in:

```
gh skill install benlrice/poe2-skills --all --scope user --agent codex
```

Swap `codex` for `cursor`, `github-copilot`, `gemini-cli`, `antigravity-cli`, `opencode` or another name from `gh skill install --help`. Leave out `--scope user` to install into the current project only. `gh skill update --all` updates every skill you installed this way, not just these.

**By hand**: copy the folders inside `skills/` to `.agents/skills/` in your project. Codex, Cursor, Copilot, Gemini CLI and OpenCode all read it. Claude Code reads `.claude/skills/`.

Install all ten together, because they call on each other. Pick one method per agent, or it will see everything twice.

## What it needs

| To do this | You need |
|---|---|
| Ask about rules, meta, crafting, drops, bosses, or keep a character profile | Nothing extra |
| Look up which affixes exist (`mods`), open or export a build code | Python 3.9+ on any system, and internet for the first setup |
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

**Agents that sandbox commands** may ask you to allow downloads from `raw.githubusercontent.com` (and `codeload.github.com` to build LuaJIT) and writing to `%LOCALAPPDATA%\poe2-build-lab` (`~/.local/share/poe2-build-lab` elsewhere). Set `POE2_LAB_DIR` to use another folder.

**Tested so far**: triggering and full answers in Claude Code. The calculations give the same results on Windows, Linux and macOS. For the other agents, the install and file format are tested, but not a conversation. Reports are welcome in [issues](https://github.com/benlrice/poe2-skills/issues).

## How far to trust it

- **Formulas** come from Path of Building's code. The main ones were recomputed by hand and matched its results on three unlike characters.
- **Claims are labelled**: game text, guide, single source, sampled, or inferred.
- **Not modelled**: a Knight's Squire, some conditional effects, and real boss armour. `blind-spots.md` lists the known gaps.
- **New builds** are checked for legality: points, attributes, resistances, item levels and which modifiers can roll. Nobody has played them. [An example guide](skills/poe2-build-maker/examples/comet-stormweaver/guide.md) shows what to expect.
- **Drop rates**: none are published for bosses. The skills say so instead of guessing.
- **Ladder figures** are read live from the poe.ninja page you open. None are stored, and nothing here calls poe.ninja: its [rules](https://poe.ninja/docs/api) close build and character data to other tools.

A daily check runs the tools against the newest Path of Building and opens an issue when a number, a rule or a known gap changes.

Patches will date all of this. `patch-1.0.md` says what it was written against.

## Sources

Path of Building Community (PoE2), poe.ninja, the PoE2 Wiki, official patch notes through summaries, and several crafting and boss guides, in our own words. Crafting loops are credited to their video authors on the page that uses them.

Unofficial. Not affiliated with or endorsed by Grinding Gear Games, Path of Building or poe.ninja.

Licensed under [MIT](LICENSE). Path of Exile's own names and text belong to Grinding Gear Games.
