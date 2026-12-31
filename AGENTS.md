# PoE2 skills

Ten [Agent Skills](https://agentskills.io/specification) for Path of Exile 2, one folder each under `skills/`.

**Answering a PoE2 question from a clone of this repo**: read the `description` at the top of each `skills/*/SKILL.md`, open the one that fits, and follow it. Paths inside a skill are relative to its own folder; a skill named in backticks is a sibling folder.

**Changing the skills**:

- `python skills/poe2-build-lab/scripts/pob.py setup --preview squire`, then `python tests/check_engine.py` (about 80 seconds; on macOS and Linux run `pob.py luajit` once first). It must end with "everything agrees".
- `gh skill publish --dry-run` checks the format.
- **Releasing**: write the notes under `## Unreleased` at the top of `CHANGELOG.md` and commit. Then run `python .github/release.py 1.0.1` with the live game patch, which stamps `1.0.1-<commit>` into `plugin.json` and the changelog and commits that. Push both. When every check passes, GitHub publishes the section as that release. Without a new stamp, nothing is released.
- Leave hotfix letters out of the patch, and raise it only after checking the skills against that patch's notes.
- Say so in the notes when a skill, command or plan verb is removed or renamed.
- Before moving a pin in `PREVIEWS` (`pob.py`), read the pull request's whole diff.
- Write for any agent: name the action ("read the page in a browser"), not one product's tool.
- Label each game claim with how it is known, in our own words. Keep account names, characters and players' builds out.
