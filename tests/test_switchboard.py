"""The switchboard, and the pinned knowledge graph running on it: python tests/test_switchboard.py (needs `pob.py setup`, about a minute)."""
import os, re, subprocess, sys, tempfile
from concurrent.futures import ThreadPoolExecutor

HERE = os.path.dirname(os.path.abspath(__file__))
SCRIPTS = os.path.join(os.path.dirname(HERE), "skills", "poe2-build-lab", "scripts")
sys.path.insert(0, SCRIPTS)
import switchboard

failed = []


def check(name, ok, detail=""):
    print(("ok    " if ok else "FAIL  ") + name + ("" if ok else f": {detail}"))
    if not ok:
        failed.append(name)


def pob(*args):
    r = subprocess.run([sys.executable, switchboard.POB, *args], capture_output=True, text=True, encoding="utf8", timeout=600)
    return r.stdout + r.stderr


with tempfile.TemporaryDirectory() as tmp:
    at = lambda name: os.path.join(tmp, name)
    pob("fetch", "--code", os.path.join(HERE, "data", "code-90.txt"), "-o", at("b.xml"))
    quick = [("on", "unique", "1/24"), ("on", "support,skill", "1/24"), ("on", "config", "1/12"), ("on", "mod,desecrated,corruption,base,rune", "1/60"), ("off", "item,line,support,skill,config", "1/6"),
             ("on", "ascendancy,otherclass,notable,keystone", "1/40"), ("off", "ascendancy,keystone,notable,small", "1/6")]
    with ThreadPoolExecutor(4) as pool:
        built = pool.submit(pob, "graph", "build", "--bench", "none", "--db", at("g.db"))
        checks = list(pool.map(lambda q: switchboard.run(switchboard.TOGGLE, at("b.xml"), None, "check", *q, "x", switchboard.MAKE), quick))
        off = pool.submit(pob, "toggle", "off", "-b", at("b.xml"))
        why = pool.submit(pob, "toggle", "explain", "Resolute Technique", "-b", at("b.xml"))
        worn = pool.submit(switchboard.run, os.path.join(HERE, "measuring.lua"), at("b.xml"), None)
        # two notables are called Devastation: the processes that share the work must not measure one twice and skip the other
        twins = {r.text for r in switchboard.rows_from(switchboard.many(switchboard.jobs_for(at("b.xml"), None, "on", ["notable"]), 2))[1] if r.name.startswith("Devastation")}
        check("pieces of one name are each measured once", len(twins) == 2, twins)
        for row in worn.result():
            check(f"comparing an item equals wearing it: {row[0].lower()}", row[1] == "same", row)
        built, off, why = built.result(), off.result(), why.result()
    for (side, kinds, _), lines in zip(quick, checks):
        rows = [f for f in lines if f[0] == "CHECK"]
        bad = [f[2:] for f in rows if f[1] != "same"]
        if "support" in kinds and side == "on":
            check("two supports at once both count", any("both: support|" in f[2] and "+ support|" in f[2] for f in rows), len(rows))
        check(f"quick measurement equals a full recalculation: {side} {kinds} ({len(rows)})", rows and not bad, bad[:3])
    check("removing pieces is measured", "== damage" in off and "switches" in off, off[-300:])
    check("a piece is explained", "damage is the product of" in why, why[-300:])
    check("the graph is built", os.path.exists(at("g.db")), built[-400:])
    whole = pob("graph", "check", "-b", at("b.xml"), "--db", at("g.db"))
    check("a whole build is checked", "== joined" in whole and "made by" in whole, whole[-300:])
    answer = pob("graph", "term", "Rage", "--db", at("g.db"))
    check("a term lists makers and spenders", re.search(r"== makes it: [1-9]", answer) and "== spends it" in answer, answer[:300])
print(f"{len(failed)} failed" if failed else "everything agrees")
sys.exit(bool(failed))
