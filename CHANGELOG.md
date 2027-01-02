# Changelog

Releases are named for the Path of Exile 2 patch they were written for, plus a number that goes up by one: `1.0.1-1`, `1.0.1-2`. A new patch starts again at 1, and hotfixes do not count as one. Sections up to 1.6.0 used the skills' own numbers.

## 1.0.1-24

- **New warning**: `BestSupports` prints a `note` when a support spends or consumes something that Path of Building goes on counting as there. One plan counted the one-hit bonus of Exploit Weakness on all 12 strikes.
- **Build maker**: give Rage, Armour Break and similar jobs to a helper skill that hits often, which frees the main skill's supports and passive points.
- **Mechanics**: what breaks Armour and what uses it up, and Eviscerate's fourth strike per charge at 20% quality.

## 1.0.1-23

- **Build maker, choose the engine before the gear**: when the choice is open, it starts from the ladder filtered by the marks, then prices the engine on ordinary gear. A weak engine shows there, before hours of polishing. In a test, one engine needed near-perfect rolls for 1.2 million damage per second, and another passed that with easy crafts.
- **New, `lines` for `Fill` and the plan skeleton**: stops at that many modifiers an item, so a plan can wear ordinary rares instead of six useful lines everywhere.
- **New, `BestBases`** ranks every base of a kind for your build. It found a sword 28% better than one picked by hand.
- **`Ascend`** takes the options of a choice, such as Pit Fighter, and the free weapon masteries of the third weapon set.
- **Fixed, mana for skills that strike many times a use**, such as Eviscerate: `casts = 1` in `CYCLE` pays once.
- **Crafting**: how rare top physical damage is on a two-handed sword, and what to roll instead.

## 1.0.1-22

- **New, `Sequence`** for plans: the true rate of an attack whose strikes differ, such as Tempest Flurry. PoB rates each strike as if it were repeated alone, so the best one can read almost twice the real figure.
- **New**: `new` lists resistance past the cap as unfinished, since each spare line could be damage or defence, and `BestMods` can rank what a bone can add.
- **Knowledge graph 0.5.1**: "does not contribute to" and "calculated from" are read the right way round, and `graph ask` finds the options of a choice, such as Far Shot. See [its notes](https://github.com/benlrice/poe2-knowledge-graph/blob/main/CHANGELOG.md).

## 1.0.1-21

- **New, marks for a finished build**: beside each minimum there is now a mark to recommend for the endgame, for boss damage (3 million), clear, every max hit, chaos resistance, movement speed and item rarity. `floors` checks both and lists what is short of its mark. The build maker drives every row to its mark, not only damage.
- **How common the marks are** on the ladder is on the same page, with why its damage figures are rough.
- **Knowledge graph 0.5.0**: it says what a piece affects and how, without percentages from test characters. `graph pairs` is gone, `graph ask` lists closest partners, and building takes seconds. See [its notes](https://github.com/benlrice/poe2-knowledge-graph/blob/main/CHANGELOG.md).

## 1.0.1-20

- **Fixed**: `toggle` and the knowledge graph could measure one of two passives with the same name twice and skip the other, as with the two notables called Devastation. Tied affixes could also swap between runs. Two runs now give the same table.
- **Knowledge graph 0.4.0**: conversions, "set to zero" and effects on yourself are read the right way round, and best pairs separate two pieces from a piece and a state to cause. See [its notes](https://github.com/benlrice/poe2-knowledge-graph/blob/main/CHANGELOG.md).

## 1.0.1-19

- **New**: `toggle` and the knowledge graph measure every version of a unique that drops in several, such as Morior Invictus with Spirit or with Life.
- **Knowledge graph 0.3.0**: more links, and best pairs no longer filled by skills Path of Building rates too high. See [its notes](https://github.com/benlrice/poe2-knowledge-graph/blob/main/CHANGELOG.md).
- **Blind spots**: Mana Battery and Zerphi's Infamy read too high. For Predator's Mark, the setting to change is named.

## 1.0.1-18

An independent check of the knowledge graph found mistakes in it and in the lab. This fixes them.

- **Fixed, item comparisons**: a unique pasted without a quality line was measured without its full armour, evasion, energy shield or weapon damage. Soul Mantle counted 320 armour where it has 384.
- **Fixed, sceptres**: comparing a new sceptre dropped the focus or shield, which cost one character 25% of its effective health on paper. The mistake is in Path of Building's comparison, and the lab now corrects it.
- **Fixed, `toggle`**: ascendancy nodes that grant a skill are measured with that skill, and a minion skill tried as the main one uses its own count.
- **Fixed, the knowledge graph**: see [its notes](https://github.com/benlrice/poe2-knowledge-graph). Broken armour is no longer listed backwards, and a gem Path of Building has no rule for says so and quotes the line.
- **Blind spots**: Barrage, Predator's Mark and Mana Tempest read too high.
- **Tests**: passives, item quality and sceptres are now compared with a full recalculation too.

## 1.0.1-17

Which pieces affect what, by how much, and how: now measured for the whole game instead of looked up one at a time.

- **New, `pob.py toggle`**: switches off every piece of a build, or tries every unique, support, skill, passive, ascendancy node, rune, modifier and base it could have, one at a time. Each row gives the damage, the effective health and what moved. `--by "mana regen"` ranks by one stat; `explain NAME` shows the factors and the modifiers behind a number.
- **New, `pob.py graph`**: a knowledge graph built on your computer from Path of Building's data. It is a project of its own, [poe2-knowledge-graph](https://github.com/benlrice/poe2-knowledge-graph); the lab downloads one fixed version of it, checked file by file, the first time you use the command. Every piece is linked to what it makes, spends and needs, with its impact measured on eleven test characters, one per way of dealing damage. Pairs are measured together, so it shows which do more than their parts.
- **New, `graph check`**: reads a whole build and lists what it needs with no source, what it makes with no use, and each setting that is off although the build can cause it. The review and build workflows now run it.
- **Ask it**: `graph term Rage`, `graph ask NAME`, `graph pairs`, `graph path A --to B`. `graph view` writes a page to search and click through, with a 3D map: fly around one piece, or see the strongest pieces placed by damage, health and how many characters they help. `graph export` writes a file for Gephi.
- **Honest gaps**: text Path of Building cannot read is marked unknown, never zero. Known mistakes and settings it assumes are shown beside the number.
- **Found with it**: Predator's Mark grows with every minion near the target, for any main skill.
- **Tests**: the quick measurement is compared with a full recalculation on every run.

## 1.0.1-16

The interaction notes were checked against game text, and their maths against Path of Building.

- **Fixed**: a hit that can inflict Impale cannot extract one, so a boosted final strike does not extract the impale the last one left. The combo's ordinary strikes do.
- **Fixed**: Imploding Impacts is two effects. Fully broken armour raises every type of hit; armour below zero raises physical hits only.
- **Added**: Mind Over Matter also halves mana recovery. Doryani's Prototype passes on the campaign's resistance penalty too. Coal Stoker in Path of Building skips "all Elemental Resistances" lines.
- **Blind spot**: Path of Building ignores the exposure and Withered settings when nothing in the build applies them, and gives no warning.
- **Tests**: 21 more multipliers and conversions are measured on every run, and two more rules are checked against game text.

## 1.0.1-15

A plan could win on bosses with gems nobody would map with, and it wore only rares.

- **Workflow**: one set of gems has to clear maps and kill bosses, and a finished build fills about two slots with uniques that do a job no rare can.
- **New lab verbs**: `BestUniques` tries every unique in each slot, shows the resistance a swap leaves short, and names the ones with effects Path of Building does not read. `Unique` wears one; `Supports` links supports chosen by hand.
- **New**: from level 80, `new` prints a `clear` line with radius, chains, overkill and the length of a cycle.
- **Notes**: spending overkill on reach, shorter waits, resistance pushed below zero, curses that travel.

## 1.0.1-14

Building the same engine out to a real endgame showed that the plan was unfinished, not the engine weak. The process now catches that.

- **New workflow** in `poe2-build-maker`: a build must be legal *and* finished, with a fill-in plan (`plan-skeleton.lua`), a table of lines to answer, and a yardstick to compare with.
- **New lab verbs**: `BestMods` and `Fill` choose modifiers for a slot, `Jewels` and `Anoint` spend the pieces plans forget, `Assumed` lists damage that rests on conditions.
- **New**: `MANA` counts only the casts the character can pay for. Plans used to chase damage that emptied the pool in two seconds.
- **New**: from level 80, `new` prints an `unfinished` line for open modifiers, empty sockets, missing runes, quality, anoint and supports, and spare Spirit.
- **Fixed**: `BestSupports` could pick a support that works only alone, and then stop.
- **Fixed**: a plan that called `SetConfig` was checked and saved with a different scenario.
- **Skills**: every step now has a checkable finish, and the longest references open with their contents.

## 1.0.1-13

An original caster designed from the skill's own notes, at four levels from Act 2 to endgame. These are the gaps it ran into.

- **New**: `CYCLE` tells the lab how a skill is really used, with a build-up, a ramp and a pause. Path of Building assumes nonstop use.
- **New**: `BestBuffs` shows what spare Spirit could buy and what it costs in mana.
- **New**: `BestSupports` can add up several parts of a skill and cap the support tier, and tries only supports that fit.
- **Fixed**: `BestSupports` rated Inexorable Critical as if no crit had happened for 10 seconds, and chose supports whose cost the character cannot pay.
- **Notes**: makers that the spender feeds, how to value build-up-and-release skills, supports that starve the other half of an engine, when support tiers arrive.

## 1.0.1-12

Four very different builds taken through the lab: a damage over time caster, a minion army, a two-set archer, and the mechanics that common guides rely on. The notes now hold parts to build with, not builds to copy.

- **Fixed**: damage over time counts. For a skill like Essence Drain, `item` and `nodes` called every option a 100% loss, `refunds` could not rank by damage, and `floors` read 0. Ailment damage now counts in all of them too.
- **Fixed**: `Grow` with weapon set points could report 4 spent and take 14, by routing around the other set's branch.
- **Fixed**: a debuff on a cooldown longer than itself was counted as always up. `summary` now warns, and plans judge supports by the real share.
- **Fixed**: `Grow` stopped with points unspent when nothing useful was within 4 steps. It now looks up to 8 away.
- **New**: spectres and tamed beasts. `lookup --kind spectre` shows their Spirit cost and skills, and a plan can summon them.
- **New**: `links` and `summary` list every part of a skill and every skill of a minion, and say when a figure is one minion's.
- **New**: `building-blocks.md` sorts pieces by what they do: what multiplies a hit, what sets up what, what makes and spends each resource, which stat turns into which, and what each ascendancy changes.
- **New**: `progression.md` covers each stage from Act 1 to five endgame tiers ranked by how hard pieces are to get, with a solo self-found order and a checklist for switching.
- **Removed**: the build recipes, the worked Comet guide and the leveling walkthrough. Their mechanics moved into the two files above and `early-pieces.md`.
- **Corrected**: enemies pinned by a Tactician with Right Where We Want Them cannot act. The notes said pinned enemies always can.

## 1.0.1-11

Weapon sets: how they work, what builds do with them, and how to play them.

- **New**: `weapon-sets.md` covers what a swap changes, what carries over, splitting passives, ten jobs for the second set, setup, play and troubleshooting, from the game's text, GGG's patch notes and 57 build guides.
- **New**: `summary` and `read` show which weapon set each skill is ticked for.
- **Corrected**: Path of Building counts an aura that is only on in the other weapon set. `summary` now warns, and `ThisSetOnly()` gives the true figure.
- **Corrected**: Blink and Sacrifice must also be active in every set. The notes named only Eternal Rage and Convalescence.
- **Fixed**: a plan can put a skill in the third weapon set.

## 1.0.1-10

The crafting notes compared with the tooltips of every orb, omen, bone, flux, alloy and forgemark.

- **Corrected**: corruption is not the end. Architect's Orbs and Orbs of Sacrifice still work on a corrupted item.
- **Corrected**: Orb of Alchemy also takes magic items, Crystallisation omens also steer alloys, and forgemarks for weapons also fit quivers.
- **New**: Essence of the Breach fractures the item, so it has to come after forgemarks and the Fracturing Orb.
- **New**: Hinekora's Lock, Vaal Infusers, catalysts for jewels, and the omens of Sanctification, Corruption, Chance, the Ancients and Homogenising. `lookup` finds them.
- Most lines that rested on guides are now checked against game text and marked so.

## 1.0.1-9

Forty-odd stacking rules measured one at a time on a bare character. Most held; these did not.

- **Corrected**: shock, Intimidate and broken armour are all *increased* damage taken, so they add together. The notes read as if each multiplied.
- **Corrected**: penetration can go below 0 with Leopold's Applause. The notes said never.
- **Corrected**: "gain X% of Physical Damage as extra" loses whatever the skill itself converts, while "of Damage" does not. The notes stated Path of Building's order for gear conversion as fact; the game leaves it open, and they now say so.
- **New**: below full ignite chance, more fire damage raises ignite twice over. Avatar of Fire deletes damage gained as any other type. Impale on a poisoned target erupts.

## 1.0.1-8

How much of each stat is enough, researched for softcore and hardcore.

- **New**: `floors` checks a build against minimum resistances, max hits, movement speed and damage, for softcore or hardcore, with its buffs on and off. `minimums.md` says where each number comes from and covers charms, flasks, item rarity, and freeze and pin as defence.
- **Corrected**: a used Thawing, Stone or other ailment charm gives full immunity while it lasts. The notes gave Pragmatism's weaker bonuses instead. `lookup` now shows what each charm does.

## 1.0.1-7

Gaps found by using the skills to plan a real craft.

- **Fixed**: `mods --slot` left out everything shared between slots, such as attack speed, critical chance and physical damage on a spear. It now follows each base's own tags, so `two_hand_weapon` and `dex_armour` work too.
- **New**: `lookup` finds bones, omens, catalysts, fluxes, alloys and forgemarks, and says what they do.
- **New**: `lookup GEM --level 27` shows a gem at that level, with the damage multiplier of each part. Glacial Lance's explosion grows faster than its lance, for example.
- **New**: `summary` lists every part of a skill, such as Glacial Lance's explosion, and `Main("Gem", 1, 2)` lets a plan measure one. Before, a plan could be built around the weaker part without saying so.
- **New**: `BestSupports` warns about supports that need a condition, such as Hit and Run, which works only after moving 10 metres.
- **New**: a search with no result tries the words in any order, then suggests names spelled almost the same.
- **Corrected**: Pain Attunement needs an enemy to hit you while on low life, and Lord of the Wilds also halves the reservation efficiency of non-minion skills.
- **Skill text**: a poe.ninja link opens a character, not an item, so the skills ask which piece is meant.
- **Safety**: the temporary file that holds results is created so that no other program can prepare it first.

## 1.0.1-6

Safety fixes from a review of the whole repository.

- **Fixed**: text given to `pob.py`, such as a search, could be written so that it ran as code. It is now always treated as text.
- **New**: `File("gloves.txt")` loads an item into a state file, plan or script. Use it in place of pasting item text into the Lua, which had the same problem.
- **Build codes** that unpack to more than 20 MB are refused, and a broken code gets a plain message.
- **Fixed**: `lookup` without `--kind`, and with `--kind quest`, stopped with an error on new setups. Campaign rewards now come from the current passive tree.
- **Skill text**: names and notes in builds and pages are treated as data, and state files, plans and scripts as code.

## 1.0.1-5

- **Crafting odds, with Craft of Exile.** `craft.py link` opens an item copied from the game on the site, and `craft.py odds` turns its weights into the chance per try, the average and the tries for 90%. A new page says which of its tools fits which craft, and where they stop.
- **Corrected**: the chance to reveal a desecrated modifier. The old rule of thumb was too hopeful, about 27% where Craft of Exile gives 11% for one of eleven.
- **Corrected**: the odds of each Bloodmark outcome are unknown. 1.0.1-2 gave them as equal in the game data, but the game files hold no weights. The list of outcomes has not changed.

## 1.0.1-4

From ten more videos by Alkaizer, Ben_, CaptainLance9, Palsteron and Zizaran. Item, gem and passive text was checked against the game data; what is only a player's experience says so.

- **New page: leveling a second character.** Gear by level for anyone, a one-button mace setup and a one-button caster setup.
- **Assassin**: keeping Eclipse up, where single-target damage comes from, and how to search every Prospero's Coin.
- **Mechanics**: what counts as an Opening Blow, as Boosted and as Empowered; detonation time; new pairs around impale, freeze and armour break.
- **Corrected**: Rage and Darkness can work together, through Inner Rage and Rageforged.

## 1.0.1-3

The Conquerors league, rebuilt from the community's tools and unit databases and checked up to 1.0.1 Hotfix 9.

- **New page: every Conquerors unit.** All 77 with Power, life, damage, weaknesses and traits, and what to bring against each kind of enemy.
- **Enemy Power**: how it follows your last five armies, how to bring it back down, and how much to bring to each battle.
- **Placing an army**: rows, what each support reaches, and where the siege weapon goes.
- **Player castles, commanders and supplies**: which castle to attack, what drains it, and what each battle costs.
- **Tools**: which site to use for counters, trying a formation, weak castles and building costs.
- **Corrected**: a burning war map does not always give Beckon Warlord, and Execratus Poleaxes no longer always come back.

## 1.0.1-2

Knowledge from launch and later videos by CaptainLance9, imexile, jungroan, Palsteron, Waggle and Zizaran. Item, passive and patch claims were checked against the game data; what is only a player's experience says so and links the video.

- **New page: Conquerors of Wraeclast.** The way to Sevira, opening castles again, winning battles and which troops are worth having.
- **Crafting**: Bloodmarks with the odds for every slot, Upgrading Forgemarks, several marks in one reforge, and a levelling weapon.
- **Corrected**: a Bloodvial replaces a suffix you choose; it does not add one. Plain forgemarks stop at item level 64.
- **Mechanics**: item and passive pairs that need each other, curse and crit defences, and what 1.0.0c and 1.0.1 changed.
- **Builds**: more on Titan, Infernalist, Acolyte of Chayula, Infiltrator, Assassin and the Squire. Expedition gets an easy and a hard setup.
- **Passives**: after opening Aspect of the Sisters, all but one of the small passives around it can be refunded.
- `pob.py lookup --kind passive` shows which passives open a hidden one.

## 1.0.1-1

Knowledge checked against the game data and the calculator, starting from Ruetoo's videos:

- **Exposure and Parried**: how each scales, and where the multipliers are. Parried reaches 111% more damage from the tree alone.
- **Placed or worn banners**: The Fallen Formation halves banners, Subjugation and Refraction need a banner you place, and Inspiring Leader counts per banner.
- **Squire**: which lines work on your gear and which on his, plus minion crit rings.
- **Expedition**: how to survive a heavily stacked one.
- **Releases are named for the game patch**, not for the skills' own version.
- Known gaps added: Path of Building still caps Subjugation at 80% exposure instead of 50%, and needs its banner option on for The Fallen Formation.

## 1.6.0

- **Optional Squire preview.** `pob.py setup --preview squire` adds a second engine that calculates a Knight's Squire: his attributes, gear, skills and what each piece is worth. It runs code from an open pull request that Path of Building has not reviewed, so it is off unless you ask for it, pinned to one version, and labelled in every result.
- **Fixed: minion builds.** `item`, `nodes`, `refunds`, `links`, `armour`, `summary` and new builds now count your minion's damage. Before, they read it as zero.
- **Fixed: items that grant a skill.** `item` kept the old item's granted aura or link when you swapped it away. It now swaps for real, and `links` prices the granted skill in its own row.
- Known gap added: Path of Building has the effects of Iron Will and Iron Grip swapped.
- Clearer install steps, and releases through GitHub.

## 1.5.0

- Ladder information is read live from the poe.ninja page you open. Stored percentages are gone.
- Removed `fetch --url`, which used a poe.ninja address closed to other tools.
- New `armour` command: how much boss armour matters to a build.

## 1.4.0

- The calculator runs on macOS and Linux, with `pob.py luajit` to build what it needs.

## 1.3.0

- Support for Codex, Cursor, Copilot, Gemini CLI, OpenCode and other agents. The README lists what each part needs.

## 1.2.1

- Fixed: a gem could be confused with an item's skill of the same name.

## 1.2.0

- The Path of Building engine updates itself, and a daily check compares the skills with it.

## 1.1.1 and 1.1.2

- Safer engine setup, passive search without a character, and the MIT license.

## 1.1.0

- New builds from scratch, build guides, reading other builds, and Omen of Light alternatives.

## 1.0.0

- First version, for patch 1.0.
