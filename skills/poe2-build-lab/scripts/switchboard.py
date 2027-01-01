"""The switchboard (`pob.py toggle`): flips every piece of a build, or every piece it could have, one at a time, and says what moved.

The knowledge graph (github.com/benlrice/poe2-knowledge-graph) measures through this file. Raise API when a name or a row it uses changes.
"""
import collections, os, re, subprocess, sys, threading
from concurrent.futures import ThreadPoolExecutor

API = 1
HERE = os.path.dirname(os.path.abspath(__file__))
LUA = os.path.join(HERE, "lua")
POB = os.path.join(HERE, "pob.py")
MAKE = os.path.join(LUA, "make.lua").replace("\\", "/")
TOGGLE = os.path.join(LUA, "cmd_toggle.lua")
OFF = ["item,line", "ascendancy,keystone,notable,small,quest", "support,skill,config"]
ON = ["unique", "support,skill,main", "ascendancy,otherclass,notable,keystone,config", "mod,desecrated,corruption,base,rune"]
SPLIT = {"unique": 4, "support,skill,main": 2, "ascendancy,otherclass,notable,keystone,config": 2, "mod,desecrated,corruption,base,rune": 2}
WORKERS = max(1, min(12, (os.cpu_count() or 2) // 2))
ENGINES = threading.Semaphore(WORKERS)        # however many things ask at once, only this many engines run
Row = collections.namedtuple("Row", "side kind place name dps ehp how waits unread needs gives note text")


def run(script, build, state, *args, timeout=900):
    """One engine process. Returns its lines, split on tabs."""
    # options first: Python 3.9 rejects them between the script and its arguments
    cmd = [sys.executable, POB, "run", "-b", build] + (["-s", state] if state else []) + [script] + [str(a) for a in args]
    with ENGINES:
        r = subprocess.run(cmd, capture_output=True, text=True, encoding="utf8", errors="replace", timeout=timeout)
    if r.returncode:
        raise RuntimeError((r.stderr or r.stdout).strip()[-900:])
    return [line.split("\t") for line in r.stdout.split("\n") if line]


def many(jobs, workers=WORKERS):
    with ThreadPoolExecutor(workers) as pool:
        return list(pool.map(lambda job: job(), jobs))


def jobs_for(build, state, side, kinds=None):
    groups = OFF if side == "off" else ON
    if kinds:
        groups = [k for g in groups if (k := ",".join(x for x in g.split(",") if x in kinds))]
    return [lambda g=g, i=i, n=n: (side, run(TOGGLE, build, state, "measure", side, g, f"{i}/{n}", "x", MAKE))
            for g in groups for n in [SPLIT.get(g, 1)] for i in range(1, n + 1)]


def rows_from(results):
    base, rows, skipped = None, [], []
    for side, lines in results:
        for f in lines:
            if f[0] == "BASE":
                base = (float(f[1]), float(f[2]), f[3])
            elif f[0] == "SKIP":
                skipped.append(f[1])
            elif f[0] == "ROW":
                f += [""] * (11 - len(f))
                kind, place, name = f[1].split("|", 2)
                rows.append(Row(side, kind, place, name, float(f[2]), float(f[3]), f[4], f[5], f[6], f[7], f[8], f[9], f[10]))
    return base, rows, skipped


def share(x):
    return f"{x:+.1f}%" if abs(x) < 1e5 else "from nothing"


def show(rows, top, key):
    for r in sorted(rows, key=key)[:top]:
        flags = "; ".join(x for x in (r.note, "waits on " + r.waits if r.waits else "", "partly UNREAD" if r.unread else "") if x)
        print(f"{share(r.dps)}\t{share(r.ehp)}\t{r.kind}\t{r.place + ': ' if r.place else ''}{r.name}\t{r.how}" + (f"\t[{flags}]" if flags else ""))


def toggle(a):
    """Everything in the build switched off, or everything else switched on, in one table."""
    if a.what == "explain":
        kinds = a.kind or ",".join(OFF if a.side == "off" else ON)
        for line in run(TOGGLE, a.build, a.state, "explain", a.side, kinds, "1/1", a.name, MAKE):
            print("\t".join(line))
        return
    base, rows, skipped = rows_from(many(jobs_for(a.build, a.state, a.what, a.kind.split(",") if a.kind else None)))
    if not base:
        sys.exit("Nothing was measured: " + ", ".join(skipped[:3]))
    print(f"{base[2]}: damage {base[0]:,.0f}, effective health {base[1]:,.0f}. {len(rows)} switches, each flipped alone. Columns: damage, effective health, kind, piece, what moved.")
    if a.by:
        hit = [(float(m[1]), r) for r in rows if (m := re.search(r"(?:^|, )" + re.escape(a.by) + r" ([+-][\d.]+)", r.how))]
        print(f"== what moves {a.by}")
        for v, r in sorted(hit, key=lambda x: -abs(x[0]))[:a.top]:
            print(f"{v:+g}\t{r.kind}\t{r.place + ': ' if r.place else ''}{r.name}\tdamage {share(r.dps)}, effective health {share(r.ehp)}")
        return
    sign = 1 if a.what == "off" else -1
    print("== damage"); show([r for r in rows if abs(r.dps) >= 0.3], a.top, lambda r: sign * r.dps)
    print("== effective health"); show([r for r in rows if abs(r.ehp) >= 0.3], a.top, lambda r: sign * r.ehp)
    quiet = [r for r in rows if abs(r.dps) < 0.3 and abs(r.ehp) < 0.3]
    print(f"== neither, but it moves something else ({sum(bool(r.how) for r in quiet)})"); show([r for r in quiet if r.how], a.top, lambda r: (-len(r.how), r.name))
    dead = [r for r in quiet if not r.how]
    for title, pick in (("Path of Building cannot read it: unknown, not zero", lambda r: r.unread), ("waits on something that is off", lambda r: r.waits and not r.unread),
                        ("does nothing here", lambda r: not r.waits and not r.unread)):
        names = [r.name + (f" ({r.waits})" if r.waits and not r.unread else "") for r in dead if pick(r)]
        print(f"== {title} ({len(names)})"); print("; ".join(names[:a.top * 2]))
    if skipped:
        print(f"== could not be measured ({len(skipped)})"); print("; ".join(skipped[:10]))
