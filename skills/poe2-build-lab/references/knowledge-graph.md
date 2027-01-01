# Switchboard and knowledge graph

Two tools for "what affects what, by how much, and how". Both change one thing at a time and recalculate the character.

- **Switchboard** (`toggle`): one build, every piece in it or every piece it could have.
- **Knowledge graph** (`graph`): everything Path of Building knows, linked by what it makes, spends and needs, with measured impact on a set of test characters.

## Switchboard

| Question | Command |
|---|---|
| What is each piece of this build worth? | `toggle off -b build.xml -s state.lua` |
| What would help it most? | `toggle on -b build.xml -s state.lua`, narrowed with `--kind unique,support` |
| What moves one stat? | `toggle on ... --by "mana regen"` |
| Why does this piece do that? | `toggle explain NAME ...`: damage as a product of factors, each modifier that arrives, what it waits on. Add `--side off` for a piece already worn |

Kinds when removing: item, line, ascendancy, keystone, notable, small, quest, support, skill, config. When adding: unique, support, skill (a helper beside the main skill), main (a replacement for it), ascendancy, otherclass, notable, keystone, config, mod, desecrated, corruption, base, rune.

Each switch is flipped **alone, for free**: no path to the passive, no lost resistance repaired, no extra Spirit or attributes. Use it to find candidates, then build the change with `run` or a plan. A `config` row is a setting turned on, which is worth its number only if the character can cause that state.

## Graph

The graph is a separate project, [poe2-knowledge-graph](https://github.com/benlrice/poe2-knowledge-graph). The first `graph` command downloads one fixed version of it from GitHub; tell the player before that happens.

Run `graph guide` before quoting an answer: it says what each word and number means and where they are weak. [blind-spots.md](blind-spots.md) says how to handle what it marks as a known gap.

`graph build` takes about three minutes and keeps its file beside the engine. Rebuild it after `setup` downloads new game data. `-b build.xml -s state.lua` measures the player's own character too, as `mine`.

| Question | Command |
|---|---|
| What feeds Rage, and what spends it? | `graph term Rage` |
| What does this piece do, and what goes with it? | `graph ask "Name"` |
| Which two pieces beat the sum of their parts? | `graph pairs --bench spell` |
| How does one piece lead to another? | `graph path "Name" --to "Name"` |
| Does a whole build join up, and are its settings right? | `graph check -b build.xml -s state.lua` |
| Look around by eye | `graph view -o poe2-graph.html` writes one page that opens in any browser. Its 3D map fetches one open source library; the flat view works offline |
| See the whole graph in Gephi or a similar program | `graph export -o poe2-graph.gexf` |

Done when `graph guide` has been read, each number you quote names the character it was measured on, and each link you rely on has been read in the piece's own text.
