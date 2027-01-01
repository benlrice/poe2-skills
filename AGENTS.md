# PoE2 skills

Ten [Agent Skills](https://agentskills.io/specification) for Path of Exile 2, one folder each under `skills/`.

**Answering a PoE2 question from a clone of this repo**: read the `description` at the top of each `skills/*/SKILL.md`, open the one that fits, and follow it. Paths inside a skill are relative to its own folder; a skill named in backticks is a sibling folder.

**Changing the skills**:

- `python skills/poe2-build-lab/scripts/pob.py setup --preview squire`, then `python tests/check_engine.py` (about 80 seconds; on macOS and Linux run `pob.py luajit` once first). It must end with "everything agrees".
- `python tests/test_switchboard.py` checks the switchboard, and that the pinned knowledge graph answers through it.
- The knowledge graph lives in [poe2-knowledge-graph](https://github.com/benlrice/poe2-knowledge-graph). Change it there, then run `python tests/pin_graph.py COMMIT` here. To try a local copy first, set `POE2_GRAPH_DIR` to its folder. If you change a name or row it uses in `switchboard.py`, raise `API` in both.
- `python tests/test_craft.py` checks the crafting link and odds commands.
- `gh skill publish --dry-run` checks the format.
- **`main` takes pull requests only**, and only once every check passes.
- **Releasing**: set `version` in `.claude-plugin/plugin.json` to the live game patch plus the next number, `1.0.1-2`, and add a matching `## 1.0.1-2` section at the top of `CHANGELOG.md`, in the same pull request. A new patch starts again at 1. Once it is merged and every check passes, GitHub publishes that section as the release. Without a new version, nothing is released.
- Leave hotfix letters out of the patch, and raise it only after checking the skills against that patch's notes.
- Say so in the notes when a skill, command or plan verb is removed or renamed.
- Before moving a pin in `PREVIEWS` (`pob.py`), read the pull request's whole diff.
- Write for any agent: name the action ("read the page in a browser"), not one product's tool.
- Keep mechanics, interactions and process here. A finished build, however good, stays out: save what it taught.
- Write each step with a checkable "Done when", state what to do in place of what to avoid, and keep each fact in one file.
- Label each game claim with how it is known, in our own words. Keep account names, characters and players' builds out.
