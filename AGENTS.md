# PoE2 skills

Ten [Agent Skills](https://agentskills.io/specification) for Path of Exile 2, one folder each under `skills/`.

**Answering a PoE2 question from a clone of this repo**: read the `description` at the top of each `skills/*/SKILL.md`, open the one that fits, and follow it. Paths inside a skill are relative to its own folder; a skill named in backticks is a sibling folder.

**Changing the skills**:

- `python skills/poe2-build-lab/scripts/pob.py setup --preview squire`, then `python tests/check_engine.py` (about 80 seconds; on macOS and Linux run `pob.py luajit` once first). It must end with "everything agrees".
- `gh skill publish --dry-run` checks the format.
- **Releasing**: set `version` in `.claude-plugin/plugin.json` and add a matching `## x.y.z` section at the top of `CHANGELOG.md`, in the same push to `main`. When every check passes, GitHub tags `vx.y.z` and publishes that section as the release. Without a new version, nothing is released.
- **Semver here**: major when a skill, command or plan verb is removed or renamed; minor for new abilities or knowledge; patch for corrections.
- Before moving a pin in `PREVIEWS` (`pob.py`), read the pull request's whole diff.
- Write for any agent: name the action ("read the page in a browser"), not one product's tool.
- Label each game claim with how it is known, in our own words. Keep account names, characters and players' builds out.
