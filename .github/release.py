"""Stamp a release: python .github/release.py 1.0.1

Run it with everything committed and an "## Unreleased" section in CHANGELOG.md. It names the release after the
Path of Exile 2 patch and the commit you are on, writes that into plugin.json and the changelog, and commits.
A commit cannot contain its own hash, so the stamp is a commit of its own. Push afterwards to release.
"""
import io, re, subprocess, sys

def git(*a): return subprocess.run(["git", *a], check=True, capture_output=True, text=True).stdout.strip()
def swap(path, pattern, new):
    text = io.open(path, encoding="utf8", newline="").read()
    text, n = re.subn(pattern, lambda m: new, text, flags=re.M)
    if n != 1: sys.exit(f"{path}: expected one match for {pattern}, found {n}. Nothing was committed.")
    return path, text

if len(sys.argv) != 2 or not re.fullmatch(r"\d+\.\d+\.\d+", sys.argv[1]): sys.exit("usage: python .github/release.py 1.0.1  (the game patch, without a hotfix letter)")
if git("status", "--porcelain"): sys.exit("commit your changes first")
version = f"{sys.argv[1]}-{git('rev-parse', 'HEAD')[:7]}"
edits = [swap(".claude-plugin/plugin.json", r'"version": "[^"]*"', f'"version": "{version}"'), swap("CHANGELOG.md", r"^## Unreleased(?=\r?$)", f"## {version}")]
for path, text in edits: io.open(path, "w", encoding="utf8", newline="").write(text)
git("commit", "-q", "-m", f"Release {version}", "--", *[p for p, _ in edits])
print(version)
