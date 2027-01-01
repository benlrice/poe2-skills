"""Move the lab to another commit of the knowledge graph: python tests/pin_graph.py COMMIT (all 40 characters)."""
import hashlib, os, re, sys, urllib.request

FILES = ["graph.py", "entities.lua", "benches.lua", "graph.html", "docs/reading.md"]
POB = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "skills", "poe2-build-lab", "scripts", "pob.py")
commit = sys.argv[1] if len(sys.argv) == 2 else ""
if not re.fullmatch("[0-9a-f]{40}", commit):
    sys.exit(__doc__)
sums = {f: hashlib.sha256(urllib.request.urlopen(f"https://raw.githubusercontent.com/benlrice/poe2-knowledge-graph/{commit}/{f}", timeout=60).read()).hexdigest() for f in FILES}
text = open(POB, encoding="utf8", newline="").read()
text, a = re.subn(r'(?m)^GRAPH = "[0-9a-f]{40}"', f'GRAPH = "{commit}"', text)
text, b = re.subn(r"(?m)^GRAPH_FILES = \{[^}]*\}", "GRAPH_FILES = {" + ",\n               ".join(f'"{f}": "{s}"' for f, s in sums.items()) + "}", text)
if (a, b) != (1, 1):
    sys.exit("The pin was not found in pob.py.")
open(POB, "w", encoding="utf8", newline="").write(text)
print(f"Pinned {commit[:12]}. Read the difference, then run python tests/test_switchboard.py")
