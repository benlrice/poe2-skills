# PoE2 skills

Ten [Agent Skills](https://agentskills.io/specification) for Path of Exile 2, one folder each under `skills/`.

**Answering a PoE2 question from a clone of this repo**: read the `description` at the top of each `skills/*/SKILL.md`, open the one that fits, and follow it. Paths inside a skill are relative to its own folder; a skill named in backticks is a sibling folder.

**Changing the skills**:

- `python skills/poe2-build-lab/scripts/pob.py setup`, then `python tests/check_engine.py` (about 80 seconds; on macOS and Linux run `pob.py luajit` once first). It must end with "everything agrees".
- `gh skill publish --dry-run` checks the format.
- Write for any agent: name the action ("read the page in a browser"), not one product's tool.
- Label each game claim with how it is known, in our own words. Keep account names, characters and players' builds out.
