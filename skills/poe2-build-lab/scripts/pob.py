"""Headless Path of Building 2: evaluate gear and passives without opening the app.

  pob.py setup                              copy your PoB2 install into a private work folder
  pob.py fetch --url https://poe.ninja/poe2/builds/LEAGUE/character/ACCOUNT/NAME -o build.xml
  pob.py fetch --account A --name N --overview conquerors-of-wraeclast -o build.xml
  pob.py fetch --code code.txt -o build.xml
  pob.py summary  -b build.xml [-s state.lua]
  pob.py read     -b build.xml               every item, passive and gem group with its text
  pob.py links    -b build.xml [-s state.lua] [--group N] [--skill K] [--hit]
                                            damage per skill, and what each piece is worth
  pob.py nodes    -b build.xml [-s state.lua] [--points 3] [--top 12]
  pob.py refunds  -b build.xml [-s state.lua]
  pob.py new plan.lua -o build.xml [--level N]  write a build from nothing and check it is legal
  pob.py export   -b build.xml [-o code.txt] a code to paste into PoB's Import screen
  pob.py find TEXT -b build.xml [-s state.lua]
  pob.py item SLOT item.txt [more.txt ...] -b build.xml [-s state.lua]
  pob.py hits     -b build.xml [-s state.lua]        per-element hit ranges
  pob.py affinity Fire=118-193 Cold=69-196 Lightning=2-235   Trinity affinity those hits sustain
                                            (--gain: affinity per hit, from the gem at your level; 13 at 20)
  pob.py run script.lua -b build.xml [-s state.lua]
  pob.py lookup TEXT [--kind K] [--full]    any gem, support, unique, base, rune, essence, emotion,
                                            affinity, charm, passive, keyword, area or quest
  pob.py mods TEXT [--slot gloves] [--file ModItem.lua]

Windows only: it loads PoB's own lua51.dll. The installed copy is read, never written.
"""
import argparse, base64, ctypes, os, re, shutil, subprocess, sys, tempfile, urllib.error, urllib.parse, urllib.request, zlib

HERE = os.path.dirname(os.path.abspath(__file__))
WORK = os.environ.get("POE2_LAB_DIR") or os.path.join(os.environ.get("LOCALAPPDATA", tempfile.gettempdir()), "poe2-build-lab")
ENGINE = os.path.join(WORK, "pob")
# poe.ninja's address-bar league name -> the name its export endpoint wants
OVERVIEWS = {"conquerorsofwraeclast": "conquerors-of-wraeclast"}
INSTALLED = os.path.join(os.environ.get("APPDATA", ""), "Path of Building Community (PoE2)")


def stamp(src):
    """What the installed copy looks like, pending update included."""
    out = [src]
    for f in ("manifest.xml", os.path.join("Update", "opFile.txt")):
        p = os.path.join(src, f)
        out.append(f"{f} {os.path.getsize(p)} {int(os.path.getmtime(p))}" if os.path.exists(p) else f"{f} -")
    return "\n".join(out)


def setup(a):
    src = os.path.abspath(a.pob)
    if not os.path.exists(os.path.join(src, "Launch.lua")):
        sys.exit(f"No PoB2 install at {src}. Pass --pob FOLDER (the one holding Launch.lua).")
    if os.path.exists(ENGINE):
        if not os.path.exists(os.path.join(ENGINE, "Launch.lua")):
            sys.exit(f"{ENGINE} exists but is not a PoB copy; move it or set POE2_LAB_DIR.")
        mark = os.path.join(ENGINE, "lab-stamp.txt")
        if not a.force and os.path.exists(mark) and open(mark, encoding="utf8").read() == stamp(src):
            print(f"Engine already matches the installed PoB2: {ENGINE}")
            return
    # build beside the live copy, then swap, so commands running meanwhile keep a whole engine
    new = tempfile.mkdtemp(prefix="pob-new-", dir=os.makedirs(WORK, exist_ok=True) or WORK)
    shutil.copytree(src, new, dirs_exist_ok=True, ignore=shutil.ignore_patterns("Update", "Builds", "Settings.xml", "poe_api_response.json", "*.exe"))
    n, ops, base = 0, os.path.join(src, "Update", "opFile.txt"), src.replace("\\", "/")
    if os.path.exists(ops):  # an update PoB downloaded but has not applied yet
        for line in open(ops, encoding="utf8"):
            m = re.match(r'move "([^"]+)" "([^"]+)"$', line.strip())
            if m and m.group(2).startswith(base + "/") and os.path.exists(m.group(1)):
                out = os.path.normpath(os.path.join(new, m.group(2)[len(base) + 1:]))
                if out.startswith(new + os.sep) and not out.endswith(".exe"):
                    os.makedirs(os.path.dirname(out), exist_ok=True)
                    shutil.copyfile(m.group(1), out)
                    n += 1
    with open(os.path.join(new, "lab-stamp.txt"), "w", encoding="utf8", newline="\n") as f:
        f.write(stamp(src))
    old = new + "-old"
    try:
        if os.path.exists(ENGINE):
            os.rename(ENGINE, old)
        os.rename(new, ENGINE)
    except OSError:
        shutil.rmtree(new, ignore_errors=True)
        sys.exit("The engine is in use by another pob.py command. Run setup again when it finishes.")
    shutil.rmtree(old, ignore_errors=True)
    v = re.search(r'<Version[^>]*number="([^"]+)"', open(os.path.join(ENGINE, "manifest.xml"), encoding="utf8").read())
    print(f"Engine ready: PoB2 {v.group(1) if v else '?'} at {ENGINE} ({n} pending update files applied)")


def fetch(a):
    if a.code:
        code = open(a.code, encoding="utf8").read()
    else:
        if a.url:
            m = re.search(r"/builds/([^/]+)/character/([^/]+)/([^/?#]+)", a.url)
            if not m:
                sys.exit("--url must be a poe.ninja character page: .../builds/LEAGUE/character/ACCOUNT/NAME")
            a.account, a.name = urllib.parse.unquote(m.group(2)), urllib.parse.unquote(m.group(3))
            a.overview = a.overview or OVERVIEWS.get(m.group(1), m.group(1))
        if not (a.account and a.name and a.overview):
            sys.exit("Give --code FILE, --url, or all of --account --name --overview.")
        q = urllib.parse.urlencode({"account": a.account, "name": a.name, "overview": a.overview})
        r = urllib.request.Request("https://poe.ninja/poe2/pob/raw/overview/code?" + q, headers={"User-Agent": "poe2-build-lab"})
        try:
            code = urllib.request.urlopen(r, timeout=40).read().decode()
        except urllib.error.HTTPError as e:
            sys.exit(f"poe.ninja answered {e.code} for overview '{a.overview}'. The overview is the hyphenated name in the "
                     "page's own 'Open in PoB' link (conquerors-of-wraeclast), not the one in the address bar. Pass it with --overview, "
                     "or use the page's 'Copy PoB code' button and --code FILE.")
    code = code.strip()
    xml = zlib.decompress(base64.urlsafe_b64decode(code + "=" * (-len(code) % 4))).decode("utf8")
    open(a.out, "w", encoding="utf8", newline="\n").write(xml)
    m = re.search(r'<Build[^>]*>', xml)
    print(f"Wrote {a.out} ({len(xml)} chars)\n{m.group(0) if m else ''}")


def export(a):
    code = base64.urlsafe_b64encode(zlib.compress(open(a.build, "rb").read(), 9)).decode()
    if a.out:
        open(a.out, "w", encoding="ascii").write(code)
        print(f"Wrote {a.out} ({len(code)} characters). In Path of Building: Import/Export, paste, Import.")
    else:
        print(code)


def mods(a):
    d = os.path.join(ENGINE, "Data", a.file)
    if not os.path.exists(d):
        sys.exit(f"{d} not found. Run setup first; mod files are Data/Mod*.lua.")
    rows = []
    for line in open(d, encoding="utf8"):
        m = re.match(r'\s*\["([^"]+)"\] = \{(.*)', line)
        if not m:
            continue
        body = m.group(2)
        text = " / ".join(t for t in re.findall(r'(?:^|, )"([^"]*)"(?=,)', body.split("statOrder")[0]))
        if a.text.lower() not in text.lower():
            continue
        keys = re.search(r"weightKey = \{([^}]*)\}", body)
        vals = re.search(r"weightVal = \{([^}]*)\}", body)
        k = re.findall(r'"([^"]+)"', keys.group(1)) if keys else []
        v = re.findall(r"\d+", vals.group(1)) if vals else []
        on = [x for x, y in zip(k, v) if y != "0"]
        if a.slot and a.slot not in on:
            continue
        f = lambda p: (re.search(p, body) or [None, "?"])[1]
        rows.append((int(f(r"level = (\d+)") if f(r"level = (\d+)") != "?" else 0), f(r'type = "([^"]+)"'), text, f(r'group = "([^"]+)"'), m.group(1), ",".join(on[:6])))
    print("level\tkind\ttext\tgroup\tid\trolls on")
    for r in sorted(rows, key=lambda r: (r[3], r[0]))[: a.limit]:
        print("\t".join(map(str, r)))
    if len(rows) > a.limit:
        print(f"... {len(rows) - a.limit} more; narrow the text or pass --slot")


def affinity(a):
    """Trinity: each hit gives --gain to its highest element and takes 3 from the others; each element caps at 100."""
    import random
    rng, names, r = random.Random(1), [], []
    for x in a.ranges:
        n, lo, hi = re.fullmatch(r"(\w+)=([\d.]+)-([\d.]+)", x).groups()
        names.append(n); r.append((float(lo), float(hi)))
    lead, aff, total, n = [0] * len(r), [50.0] * len(r), 0, 60000
    for k in range(n + 500):
        v = [rng.uniform(*x) for x in r]
        i = v.index(max(v))
        aff = [min(100, y + a.gain) if j == i else max(0, y - 3) for j, y in enumerate(aff)]
        if k >= 500:
            lead[i] += 1
            total += sum(aff)
    print("leads: " + "  ".join(f"{x} {100 * y / n:.0f}%" for x, y in zip(names, lead)))
    print(f"average total affinity {total / n:.0f} of {100 * len(r)}")


def lua(script, a, args):
    if not os.path.exists(os.path.join(ENGINE, "Launch.lua")):
        sys.exit("No engine yet. Run: pob.py setup")
    if a.state and not os.path.exists(a.state):
        sys.exit(f"State file not found: {a.state}")
    env = dict(os.environ, POE2_LAB_CHILD="1")
    cmd = [sys.executable, os.path.abspath(__file__), "_child", os.path.abspath(script), os.path.abspath(a.build), os.path.abspath(a.state) if a.state else ""]
    r = subprocess.run(cmd + [str(x) for x in args], env=env, timeout=600)
    sys.exit(r.returncode)


def child(script, build, state, *args):
    out = tempfile.mktemp(suffix=".txt", prefix="poe2lab_")
    user = os.path.join(WORK, "user")
    os.makedirs(user, exist_ok=True)
    os.chdir(ENGINE)
    os.add_dll_directory(ENGINE)
    L = ctypes.CDLL(os.path.join(ENGINE, "lua51.dll"))
    L.luaL_newstate.restype = ctypes.c_void_p
    L.luaL_openlibs.argtypes = [ctypes.c_void_p]
    L.luaL_loadstring.argtypes = [ctypes.c_void_p, ctypes.c_char_p]
    L.lua_pcall.argtypes = [ctypes.c_void_p, ctypes.c_int, ctypes.c_int, ctypes.c_int]
    L.lua_tolstring.argtypes = [ctypes.c_void_p, ctypes.c_int, ctypes.c_void_p]
    L.lua_tolstring.restype = ctypes.c_char_p
    st = L.luaL_newstate()
    L.luaL_openlibs(st)
    q = lambda s: "[==[" + s.replace("\\", "/") + "]==]"
    boot = f"""USERDIR={q(user + '/')} OUTFILE={q(out)} BUILD={q(build)} STATE={q(state)} ARGS={{{','.join(q(x) for x in args)}}}
local ok,e=xpcall(function() dofile({q(HERE + '/lua/head.lua')}) dofile({q(HERE + '/lua/lab.lua')}) dofile({q(script)}) end, debug.traceback)
if not ok then error(e,0) end"""
    bad = L.luaL_loadstring(st, boot.encode()) or L.lua_pcall(st, 0, 0, 0)
    err = (L.lua_tolstring(st, -1, None) or b"?").decode("utf8", "replace")[:3000] if bad else ""
    if os.path.exists(out):
        text = open(out, encoding="utf8", errors="replace").read()
        sys.stdout.buffer.write(text.encode("utf8"))
        sys.stdout.flush()
    if err:
        print("LUA ERROR: " + err, file=sys.stderr, flush=True)
    os._exit(1 if err else 0)  # skip PoB's DLL teardown


def main():
    if len(sys.argv) > 4 and sys.argv[1] == "_child" and os.environ.get("POE2_LAB_CHILD"):
        return child(*sys.argv[2:])
    p = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    s = p.add_subparsers(dest="cmd", required=True)
    c = s.add_parser("setup"); c.add_argument("--pob", default=INSTALLED); c.add_argument("--force", action="store_true", help="rebuild even if current")
    c = s.add_parser("fetch")
    for x in ("--url", "--account", "--name", "--overview", "--code"): c.add_argument(x)
    c.add_argument("-o", "--out", default="build.xml")
    c = s.add_parser("mods"); c.add_argument("text"); c.add_argument("--slot"); c.add_argument("--file", default="ModItem.lua"); c.add_argument("--limit", type=int, default=60)
    def b(name):
        c = s.add_parser(name); c.add_argument("-b", "--build", required=True); c.add_argument("-s", "--state"); return c
    c = s.add_parser("lookup"); c.add_argument("text"); c.add_argument("--full", action="store_true"); c.add_argument("--limit", type=int, default=15)
    c.add_argument("--kind", default="any", choices="any gem support unique base rune essence emotion affinity charm passive keyword area quest".split())
    c = s.add_parser("affinity"); c.add_argument("ranges", nargs="+"); c.add_argument("--gain", type=float, default=14)
    b("summary"); b("refunds"); b("hits"); b("read")
    c = b("links"); c.add_argument("--group", default=""); c.add_argument("--skill", default=""); c.add_argument("--hit", action="store_true")
    c = b("nodes"); c.add_argument("--points", type=int, default=3); c.add_argument("--top", type=int, default=12)
    c = s.add_parser("find"); c.add_argument("-b", "--build", default=os.path.join(HERE, "lua", "blank.xml")); c.add_argument("-s", "--state"); c.add_argument("text")
    c = b("item"); c.add_argument("slot"); c.add_argument("files", nargs="+")
    c = b("run"); c.add_argument("script"); c.add_argument("args", nargs="*")
    c = b("export"); c.add_argument("-o", "--out")
    c = s.add_parser("new"); c.add_argument("plan"); c.add_argument("-o", "--out", default="build.xml"); c.add_argument("--level", default="")
    a = p.parse_args()
    if a.cmd in ("setup", "fetch", "mods", "affinity", "export"):
        return globals()[a.cmd](a)
    if a.cmd == "run":
        return lua(a.script, a, a.args)
    if a.cmd == "new":
        a.build, a.state = os.path.join(HERE, "lua", "blank.xml"), None
        return lua(os.path.join(HERE, "lua", "cmd_new.lua"), a, [os.path.abspath(a.plan), os.path.abspath(a.out), os.path.join(HERE, "lua", "make.lua"), a.level])
    if a.cmd == "lookup":
        a.build, a.state = os.path.join(HERE, "lua", "blank.xml"), None
        return lua(os.path.join(HERE, "lua", "cmd_lookup.lua"), a, [a.kind, a.text, "full" if a.full else "", a.limit])
    extra = {"links": lambda: [a.group, a.skill, "hit" if a.hit else ""], "nodes": lambda: [a.points, a.top], "find": lambda: [a.text], "item": lambda: [a.slot] + [os.path.abspath(f) for f in a.files]}.get(a.cmd, lambda: [])()
    lua(os.path.join(HERE, "lua", f"cmd_{a.cmd}.lua"), a, extra)


main()