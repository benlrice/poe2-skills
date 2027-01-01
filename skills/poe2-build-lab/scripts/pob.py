"""Headless Path of Building 2: evaluate gear and passives without opening the app.

  pob.py setup                              fetch or update the engine, in a private work folder
  pob.py setup --preview squire             also fetch the optional Squire preview (see below)
  pob.py luajit                             macOS and Linux: build the LuaJIT the engine runs on
  pob.py fetch --code code.txt -o build.xml   open an export code (PoB, or poe.ninja's 'Copy PoB code' button)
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
  pob.py armour   -b build.xml [-s state.lua]        damage against a range of enemy armour
  pob.py hits     -b build.xml [-s state.lua]        per-element hit ranges
  pob.py affinity Fire=118-193 Cold=69-196 Lightning=2-235   Trinity affinity those hits sustain
                                            (--gain: affinity per hit, from the gem at your level; 13 at 20)
  pob.py run script.lua -b build.xml [-s state.lua]
  pob.py lookup TEXT [--kind K] [--full]    any gem, support, unique, base, rune, essence, emotion,
                                            affinity, charm, passive, keyword, spectre, area or quest
  pob.py mods TEXT [--slot gloves] [--file ModItem.lua]
  pob.py toggle off|on -b build.xml [-s state.lua] [--kind K] [--by STAT]   what each piece is worth, one switch at a time
  pob.py toggle explain NAME -b build.xml [-s state.lua]    why a piece moves the numbers
  pob.py graph --help                       what makes, spends and needs what, across the whole game (fetched on first use)
  pob.py squire   -b build.xml [-s state.lua] --preview squire   a Knight's Squire: his stats, skills and gear

`--preview squire` runs a command on a second engine that can calculate a Knight's Squire. That code is an open
pull request which Path of Building has not reviewed, so it is opt-in, pinned to one commit, kept apart from the
normal engine, and named at the top of every result.

Needs Python 3.9+ and no packages. On 64-bit Windows it runs PoB's own lua51.dll. On macOS and Linux
it needs a recent LuaJIT: `brew install luajit`, or `pob.py luajit`. An installed PoB is read, never written.
"""
import argparse, base64, glob, os, re, shutil, subprocess, sys, tempfile, time, urllib.error, urllib.parse, urllib.request, zlib

HERE = os.path.dirname(os.path.abspath(__file__))
CRAFTING = os.path.join(os.path.dirname(os.path.dirname(HERE)), "poe2-crafting", "references", "currency.md")   # a sibling skill, so it may be missing
WORK = os.environ.get("POE2_LAB_DIR") or os.path.join(os.environ.get("LOCALAPPDATA") or os.path.expanduser("~/.local/share"), "poe2-build-lab")
ENGINE = os.path.join(WORK, "pob")
LUAJIT = "b82d612fe6d4d9901e63cb9fb9d7ddd201b03180"  # the LuaJIT v2.1 commit `luajit` builds; on Windows PoB brings its own
INSTALLED = os.path.join(os.environ.get("APPDATA", ""), "Path of Building Community (PoE2)")


# Unmerged Path of Building work this tool can run on request. Read the whole diff before moving a pin.
PREVIEWS = {"squire": ("3009", "3bbbd44ada3f2b6961de205ada1ed659e2a57979")}
PREVIEW = None
# The knowledge graph is a project of its own. One commit of it is fetched, and each file must match its fingerprint (sha256).
# `python tests/pin_graph.py` rewrites these lines; read the change you are moving to first.
GRAPH = "9d182b5ac0d201854effae0b36a9fc4d68d354e5"
GRAPH_FILES = {"graph.py": "c6a4cb3dfd2b02762f169c004d6b1f1758a7a5e6bf28af44248020b882366c09",
               "entities.lua": "126a01e02732e28ad573358a98ba17637ba14f52b8e1e6b2f2e5550162e712b3",
               "benches.lua": "339625d60167587988ca05e8632fba17d0ea1ff4108f3de180eb65ebcf022b78",
               "graph.html": "6df602a68891a1f8a3709ddd85499debe4e0c82d08902a1446f10361d1a2d19a",
               "docs/reading.md": "0321851c254a1c5fc7c62a8db4dedffea71b3685cbfeccc54236384255cc0a3b"}
BUILD_LIMIT = 20 << 20  # bytes; real builds are well under 1 MB

REMOTE = "https://raw.githubusercontent.com/PathOfBuildingCommunity/PathOfBuilding-PoE2/{branch}/"
PICTURES = (".png", ".jpg", ".tga", ".tgf", ".dds", ".zst", ".webp", ".exe") + (() if os.name == "nt" else (".dll",))  # never needed without a window


def manifest(text):
    """{path: (sha1, part)} and the version, from PoB's own update manifest."""
    import xml.etree.ElementTree as ET
    root = ET.fromstring(text)
    files = {f.get("name").replace("{space}", " "): (f.get("sha1"), f.get("part")) for f in root.iter("File") if f.get("platform") in (None, "win32")}
    return root.find("Version").get("number"), files


def intact(path, sha1):
    """PoB accepts a file with either line ending; so do we."""
    import hashlib
    if not os.path.exists(path):
        return False
    data = open(path, "rb").read()
    return sha1 in (hashlib.sha1(data).hexdigest(), hashlib.sha1(data.replace(b"\n", b"\r\n")).hexdigest())


def download(url, headers={}):
    for left in (2, 1, 0):
        try:
            return urllib.request.urlopen(urllib.request.Request(url, headers={"User-Agent": "poe2-build-lab", **headers}), timeout=60).read()
        except OSError:
            if not left:
                raise
            time.sleep(4 - left)


def from_install(src, new):
    """The player's own copy, with any update PoB downloaded but has not applied yet."""
    shutil.copytree(src, new, dirs_exist_ok=True, ignore=shutil.ignore_patterns("Update", "Builds", "Settings.xml", "poe_api_response.json", "*.exe"))
    base = src.replace("\\", "/") + "/"
    for ops in ("opFile.txt", "opFileRuntime.txt"):
        path = os.path.join(src, "Update", ops)
        for line in open(path, encoding="utf8") if os.path.exists(path) else ():
            m = re.match(r'(move|delete) "([^"]+)"(?: "([^"]+)")?$', line.strip())
            target = m and (m.group(3) if m.group(1) == "move" else m.group(2)).replace("{space}", " ")
            if not m or not target.startswith(base) or target.endswith(".exe"):
                continue
            out = os.path.normpath(os.path.join(new, target[len(base):]))
            if not out.startswith(new + os.sep):
                continue
            if m.group(1) == "delete":
                if os.path.exists(out): os.remove(out)
            elif os.path.exists(m.group(2)):
                os.makedirs(os.path.dirname(out), exist_ok=True)
                shutil.copyfile(m.group(2), out)


def setup(a):
    """Bring the engine up to date the way PoB does: compare every file's hash with the manifest on its release branch."""
    import functools, socket
    from concurrent.futures import ThreadPoolExecutor
    socket.getaddrinfo = functools.lru_cache(None)(socket.getaddrinfo)  # one name lookup, not one per file: a burst of them breaks WSL
    os.makedirs(WORK, exist_ok=True)
    src, have = os.path.abspath(a.pob), os.path.exists(ENGINE) and not a.force
    if os.path.exists(ENGINE) and not os.path.exists(os.path.join(ENGINE, "Launch.lua")):
        sys.exit(f"{ENGINE} exists but is not a PoB copy; move it or set POE2_LAB_DIR.")
    installed = os.path.exists(os.path.join(src, "Launch.lua"))
    if a.offline and not have and not installed:
        sys.exit(f"No PoB2 install at {src}. Pass --pob FOLDER (the one holding Launch.lua), or drop --offline.")
    if a.offline and have:
        return print(f"Engine kept as it is: {ENGINE}")
    text = None
    if not a.offline:
        try:
            text = download(REMOTE.format(branch=a.branch) + "manifest.xml")
        except OSError as e:
            if have:
                return print(f"Could not reach GitHub ({e}). Keeping the engine as it is, possibly out of date.")
            if not installed:
                sys.exit(f"Could not reach GitHub ({e}) and there is no PoB2 install to copy.")
            print(f"Could not reach GitHub ({e}). Using the installed copy as it is.")
    # work beside the live copy, then swap, so commands running meanwhile keep a whole engine
    new = tempfile.mkdtemp(prefix="pob-new-", dir=WORK)
    try:
        start = ENGINE if have else None
        if not have and installed:
            from_install(src, new)
            start = new
        n = 0
        if text:
            version, files = manifest(text)
            files = {f: v for f, v in files.items() if not f.lower().endswith(PICTURES)}
            stale = [f for f, (h, _) in files.items() if not (start and intact(os.path.join(start, f), h))]
            old = manifest(open(os.path.join(start, "manifest.xml"), encoding="utf8").read())[1] if start else {}
            gone = [f for f in old if f not in files and not f.lower().endswith(PICTURES)]
            for at, _, names in os.walk(start or new):  # leftovers PoB dropped long ago; a new install would not have them
                gone += [f for f in (os.path.relpath(os.path.join(at, x), start or new).replace(os.sep, "/") for x in names if x.endswith(".lua")) if f not in files and f not in old]
            if have and not stale and not gone:
                print(f"Engine is current: PoB2 {version}")
                return
            if have:
                shutil.copytree(ENGINE, new, dirs_exist_ok=True)
            folder = {"runtime": "runtime/", "program": "src/", "tree": "src/"}

            def get(f):
                h, part = files[f]
                out = os.path.normpath(os.path.join(new, f))
                if not out.startswith(new + os.sep):
                    raise OSError(f"unexpected path {f}")
                os.makedirs(os.path.dirname(out), exist_ok=True)
                open(out, "wb").write(download(REMOTE.format(branch=a.branch) + folder.get(part, "") + urllib.parse.quote(f)))
                if not intact(out, h):
                    raise OSError(f"{f} does not match its hash; PoB may be publishing an update right now")
            with ThreadPoolExecutor(16) as pool:
                list(pool.map(get, stale))
            for f in gone:
                p = os.path.normpath(os.path.join(new, f))
                if p.startswith(new + os.sep) and os.path.exists(p): os.remove(p)
            open(os.path.join(new, "manifest.xml"), "wb").write(text)
            n = len(stale) + len(gone)
        old = new + "-old"
        if os.path.exists(ENGINE):
            os.rename(ENGINE, old)
        os.rename(new, ENGINE)
        shutil.rmtree(old, ignore_errors=True)
    except OSError as e:
        sys.exit(f"The engine was not changed: {e}. Run setup again in a moment.")
    finally:
        shutil.rmtree(new, ignore_errors=True)
    v = manifest(open(os.path.join(ENGINE, "manifest.xml"), encoding="utf8").read())[0]
    print(f"Engine ready: PoB2 {v} at {ENGINE} ({n} files updated from GitHub)")


def use_preview(name):
    """Point every command at the preview's own engine."""
    global ENGINE, PREVIEW
    PREVIEW, ENGINE = name, os.path.join(WORK, "pob-" + name)


def setup_preview(name):
    """A copy of the normal engine with the source files of one pinned pull-request commit, each checked against its git hash."""
    import hashlib, json
    from concurrent.futures import ThreadPoolExecutor
    pr, commit = PREVIEWS[name]
    normal, target, mark = ENGINE, os.path.join(WORK, "pob-" + name), "PREVIEW"
    marker = os.path.join(target, mark)
    if os.path.exists(marker) and open(marker).read() == commit:
        return print(f"Preview is ready: {name}, pull request {pr} at {commit[:7]}")
    if os.path.exists(target) and not os.path.exists(marker):
        sys.exit(f"{target} exists but is not a preview engine; move it.")
    same = lambda data, sha: hashlib.sha1(b"blob %d\0" % len(data) + data).hexdigest() == sha
    new = tempfile.mkdtemp(prefix="pob-new-", dir=WORK)
    try:
        token = os.environ.get("POE2_LAB_GITHUB_TOKEN")  # optional: anonymous calls are limited per address, which shared CI machines hit
        tree = json.loads(download(f"https://api.github.com/repos/PathOfBuildingCommunity/PathOfBuilding-PoE2/git/trees/{commit}?recursive=1", {"Authorization": "Bearer " + token} if token else {}))
        if tree.get("truncated"):
            raise OSError("GitHub sent an incomplete file list")
        want = {f["path"][4:]: f["sha"] for f in tree["tree"] if f["type"] == "blob" and f["path"].startswith("src/")
                and not f["path"].startswith("src/Export/") and not f["path"].lower().endswith(PICTURES)}
        shutil.copytree(normal, new, dirs_exist_ok=True)

        def get(f):
            out = os.path.normpath(os.path.join(new, f))
            if not out.startswith(new + os.sep):
                raise OSError(f"unexpected path {f}")
            if os.path.exists(out):
                data = open(out, "rb").read()
                if same(data, want[f]) or same(data.replace(b"\r\n", b"\n"), want[f]):
                    return 0
            data = download(REMOTE.format(branch=commit) + "src/" + urllib.parse.quote(f))
            if not same(data, want[f]):
                raise OSError(f"{f} does not match its hash")
            os.makedirs(os.path.dirname(out), exist_ok=True)
            open(out, "wb").write(data)
            return 1
        with ThreadPoolExecutor(16) as pool:
            n = sum(pool.map(get, want))
        for f, (_, part) in manifest(open(os.path.join(new, "manifest.xml"), encoding="utf8").read())[1].items():
            p = os.path.normpath(os.path.join(new, f))
            if part in ("program", "tree") and f not in want and p.startswith(new + os.sep) and os.path.exists(p):
                os.remove(p)  # released after the pinned commit
        open(os.path.join(new, mark), "w").write(commit)
        shutil.rmtree(target, ignore_errors=True)
        os.rename(new, target)
    except OSError as e:
        sys.exit(f"The preview was not installed: {e}. The normal engine is unaffected.")
    finally:
        shutil.rmtree(new, ignore_errors=True)
    print(f"Preview ready: {name}, pull request {pr} at {commit[:7]} ({n} files differ from the normal engine).\n"
          "Path of Building has not reviewed this code. It is used only by commands given --preview " + name + ".")


def knowledge_graph(args):
    """Run the pinned knowledge graph on this lab, fetching it the first time. POE2_GRAPH_DIR runs a local copy in its place."""
    folder = os.environ.get("POE2_GRAPH_DIR")
    if not folder:
        import hashlib
        folder = os.path.join(WORK, "graph-" + GRAPH[:12])
        same = lambda data, name: hashlib.sha256(data).hexdigest() == GRAPH_FILES[name]
        for name in GRAPH_FILES:
            out = os.path.join(folder, *name.split("/"))
            if os.path.exists(out) and same(open(out, "rb").read(), name):
                continue
            try:
                data = download(f"https://raw.githubusercontent.com/benlrice/poe2-knowledge-graph/{GRAPH}/{name}")
            except OSError as e:
                sys.exit(f"The knowledge graph could not be fetched: {e}. Everything else in the lab works without it.")
            if not same(data, name):
                sys.exit(f"The knowledge graph was not installed: {name} does not match its fingerprint.")
            os.makedirs(os.path.dirname(out), exist_ok=True)
            part = out + f".{os.getpid()}"
            open(part, "wb").write(data)
            os.replace(part, out)
    sys.path.insert(0, folder)
    import graph
    return graph.main(args, lab=HERE, work=WORK)


def fetch(a):
    code = open(a.code, encoding="utf8").read()
    code = code.strip()
    try:
        z = zlib.decompressobj()
        data = z.decompress(base64.urlsafe_b64decode(code + "=" * (-len(code) % 4)), BUILD_LIMIT)
        if z.unconsumed_tail:
            sys.exit(f"This code unpacks to more than {BUILD_LIMIT >> 20} MB, so it is not a normal build. Nothing was written.")
        if not z.eof:
            raise ValueError
        xml = data.decode("utf8")
    except (ValueError, zlib.error):
        sys.exit("This is not a complete Path of Building code. Copy it again, whole.")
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


def bases(slot):
    """The tag sets of every base in a slot. A modifier takes the weight of the first of its keys that the base has."""
    slot = {"body": "body_armour", "quarterstaff": "warstaff", "crestshield": "shield", "buckler": "shield"}.get(slot.lower(), slot.lower())
    sets, seen = set(), set()
    for f in glob.glob(os.path.join(ENGINE, "Data", "Bases", "*.lua")):
        for t in re.findall(r"tags = \{([^}]*)\}", open(f, encoding="utf8").read()):
            tags = frozenset(x for x in re.findall(r"(\w+) = true", t) if not x.startswith("genesis_tree"))   # those need the Genesis Tree
            seen |= tags
            if slot in tags and "not_for_sale" not in tags:
                sets.add(tags)
    if not sets:
        sys.exit(f"No base has the tag '{slot}'. Tags: " + " ".join(sorted(t for t in seen if not t.endswith("_basetype"))))
    return sets


def mods(a):
    d = os.path.join(ENGINE, "Data", a.file)
    if not os.path.exists(d):
        sys.exit(f"{d} not found. Run setup first; mod files are Data/Mod*.lua.")
    rows, sets = [], bases(a.slot) if a.slot else None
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
        if sets and not any(next((y for x, y in zip(k, v) if x in tags), "0") != "0" for tags in sets):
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
    if os.name == "nt" and sys.maxsize < 2**32:
        sys.exit("Path of Building's library is 64-bit, so this command needs 64-bit Python.")
    if os.name != "nt" and not find_luajit():
        sys.exit("This command needs LuaJIT from mid-2026 or newer; most Linux packages are older. Run `pob.py luajit` to build a private copy "
                 "(needs make and a C compiler), or `brew install luajit`, or set POE2_LUAJIT to one. "
                 "These work without it: setup, fetch, export, mods, affinity.")
    if not os.path.exists(os.path.join(ENGINE, "Launch.lua")):
        sys.exit(f"No engine yet. Run: pob.py setup{' --preview ' + PREVIEW if PREVIEW else ''}")
    if PREVIEW and open(os.path.join(ENGINE, "PREVIEW")).read() != PREVIEWS[PREVIEW][1]:
        sys.exit(f"The {PREVIEW} preview has moved to a newer commit. Run: pob.py setup --preview {PREVIEW}")
    if a.state and not os.path.exists(a.state):
        sys.exit(f"State file not found: {a.state}")
    env = dict(os.environ, POE2_LAB_CHILD="1", POE2_LAB_PREVIEW=PREVIEW or "")
    cmd = [sys.executable, os.path.abspath(__file__), "_child", os.path.abspath(script), os.path.abspath(a.build), os.path.abspath(a.state) if a.state else ""]
    r = subprocess.run(cmd + [str(x) for x in args], env=env, timeout=600)
    sys.exit(r.returncode)


def child(script, build, state, *args):
    if os.environ.get("POE2_LAB_PREVIEW"):
        use_preview(os.environ["POE2_LAB_PREVIEW"])
        print("PREVIEW {}: unreviewed code from Path of Building pull request {}, commit {:.7}. Not a Path of Building result.".format(PREVIEW, *PREVIEWS[PREVIEW]), flush=True)
    fd, out = tempfile.mkstemp(suffix=".txt", prefix="poe2lab_")  # made here, private to this user, so nobody can plant one
    os.close(fd)
    user = os.path.join(WORK, "user" + ("-" + PREVIEW if PREVIEW else ""))
    os.makedirs(user, exist_ok=True)
    os.chdir(ENGINE)
    # every byte as an escape, so no text can end the string and run as Lua
    q = lambda s: '"' + "".join(f"\\{b:03d}" for b in (s.replace("\\", "/") if os.name == "nt" else s).encode("utf8", "surrogateescape")) + '"'
    boot = f"""USERDIR={q(user + '/')} OUTFILE={q(out)} BUILD={q(build)} STATE={q(state)} ARGS={{{','.join(q(x) for x in args)}}}
local ok,e=xpcall(function() dofile({q(HERE + '/lua/head.lua')}) dofile({q(HERE + '/lua/lab.lua')}) dofile({q(script)}) end, debug.traceback)
if OUT then OUT:close() end
if not ok then error(e,0) end"""
    err = run_dll(boot) if os.name == "nt" else run_luajit(boot)
    if os.path.exists(out):
        text = open(out, encoding="utf8", errors="replace").read()
        os.remove(out)
        sys.stdout.buffer.write(text.encode("utf8"))
        sys.stdout.flush()
    if err:
        print("LUA ERROR: " + err, file=sys.stderr, flush=True)
    os._exit(1 if err else 0)  # skip PoB's DLL teardown


def find_luajit():
    """The first LuaJIT that knows the syntax PoB uses (`+=`, `?.`)."""
    for exe in (os.environ.get("POE2_LUAJIT"), os.path.join(WORK, "luajit"), shutil.which("luajit")):
        try:
            if exe and subprocess.run([exe, "-e", "local a, b = 1 a += 1 b = b?.c"], capture_output=True).returncode == 0:
                return exe
        except OSError:
            pass


def luajit(a):
    """Build LuaJIT from its official source into the work folder. Nothing is installed system-wide."""
    import io, tarfile
    if os.name == "nt":
        return print("Not needed on Windows: Path of Building brings its own.")
    if find_luajit() and not a.force:
        return print(f"Already have a LuaJIT that works: {find_luajit()}")
    if not shutil.which("make") or not (shutil.which("cc") or shutil.which("gcc")):
        sys.exit("Building LuaJIT needs make and a C compiler (Debian and Ubuntu: build-essential; macOS: xcode-select --install).")
    os.makedirs(WORK, exist_ok=True)
    with tempfile.TemporaryDirectory() as tmp:
        tarfile.open(fileobj=io.BytesIO(download(f"https://codeload.github.com/LuaJIT/LuaJIT/tar.gz/{LUAJIT}"))).extractall(tmp)
        src = os.path.join(tmp, f"LuaJIT-{LUAJIT}")
        env = dict(os.environ, MACOSX_DEPLOYMENT_TARGET=os.environ.get("MACOSX_DEPLOYMENT_TARGET", "11.0"))
        b = subprocess.run(["make", "-C", src, f"-j{min(4, os.cpu_count() or 1)}"], env=env, capture_output=True, text=True)
        if b.returncode:
            sys.exit("LuaJIT did not build:\n" + b.stderr[-1500:])
        shutil.copy2(os.path.join(src, "src", "luajit"), os.path.join(WORK, "luajit"))
    print(f"Built {find_luajit()}")


def run_luajit(boot):
    r = subprocess.run([find_luajit(), "-"], input=boot.encode("utf8"), stdout=subprocess.DEVNULL, stderr=subprocess.PIPE)
    return (r.stderr.decode("utf8", "replace")[:3000] or f"luajit stopped with code {r.returncode}") if r.returncode else ""


def run_dll(boot):
    import ctypes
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
    bad = L.luaL_loadstring(st, boot.encode()) or L.lua_pcall(st, 0, 0, 0)
    return (L.lua_tolstring(st, -1, None) or b"?").decode("utf8", "replace")[:3000] if bad else ""


def main():
    if len(sys.argv) > 4 and sys.argv[1] == "_child" and os.environ.get("POE2_LAB_CHILD"):
        return child(*sys.argv[2:])
    if sys.argv[1:2] == ["graph"]:
        return knowledge_graph(sys.argv[2:])
    p = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    s = p.add_subparsers(dest="cmd", required=True)
    c = s.add_parser("setup"); c.add_argument("--pob", default=INSTALLED); c.add_argument("--force", action="store_true", help="start again from the installed copy"); c.add_argument("--offline", action="store_true", help="use only the installed copy"); c.add_argument("--branch", default="master", help="PoB's release branch")
    c = s.add_parser("luajit"); c.add_argument("--force", action="store_true")
    c = s.add_parser("fetch")
    c.add_argument("--code", required=True, help="a file holding the export code")
    c.add_argument("-o", "--out", default="build.xml")
    c = s.add_parser("mods"); c.add_argument("text"); c.add_argument("--slot"); c.add_argument("--file", default="ModItem.lua"); c.add_argument("--limit", type=int, default=60)
    def b(name):
        c = s.add_parser(name); c.add_argument("-b", "--build", required=True); c.add_argument("-s", "--state"); return c
    c = s.add_parser("lookup"); c.add_argument("text"); c.add_argument("--full", action="store_true"); c.add_argument("--limit", type=int, default=15)
    c.add_argument("--level", type=int, default=20, help="gem level to show")
    c.add_argument("--kind", default="any", choices="any gem support unique base rune essence emotion affinity charm passive keyword area quest currency spectre".split())
    c = s.add_parser("affinity"); c.add_argument("ranges", nargs="+"); c.add_argument("--gain", type=float, default=14)
    b("summary"); b("refunds"); b("hits"); b("read"); b("armour"); b("squire")
    c = b("floors"); c.add_argument("--hardcore", action="store_true")
    c = b("links"); c.add_argument("--group", default=""); c.add_argument("--skill", default=""); c.add_argument("--hit", action="store_true")
    c = b("nodes"); c.add_argument("--points", type=int, default=3); c.add_argument("--top", type=int, default=12)
    c = s.add_parser("find"); c.add_argument("-b", "--build", default=os.path.join(HERE, "lua", "blank.xml")); c.add_argument("-s", "--state"); c.add_argument("text")
    c = b("item"); c.add_argument("slot"); c.add_argument("files", nargs="+")
    c = b("run"); c.add_argument("script"); c.add_argument("args", nargs="*")
    c = b("export"); c.add_argument("-o", "--out")
    c = b("toggle"); c.add_argument("what", choices=["off", "on", "explain"], help="remove each piece, try each piece it lacks, or trace one"); c.add_argument("name", nargs="?"); c.add_argument("--side", choices=["off", "on"], default="on"); c.add_argument("--kind", help="comma separated, such as unique,support"); c.add_argument("--by", help="rank by what moves this, such as 'mana regen'"); c.add_argument("--top", type=int, default=15)
    s.add_parser("graph", help="the knowledge graph, a project of its own: `graph --help`")
    c = s.add_parser("new"); c.add_argument("plan"); c.add_argument("-o", "--out", default="build.xml"); c.add_argument("--level", default="")
    for name, c in s.choices.items():
        if name not in ("luajit", "fetch", "affinity", "export"):
            c.add_argument("--preview", choices=PREVIEWS, help="use the optional engine that can calculate this; its code is not reviewed by Path of Building")
    a = p.parse_args()
    if a.cmd == "setup":
        setup(a)
        return a.preview and setup_preview(a.preview)
    if a.cmd == "squire" and not a.preview:
        sys.exit("Path of Building does not calculate the Squire yet. An optional preview does, using code it has not reviewed. If the player "
                 "agrees, run `pob.py setup --preview squire`, then this command again with `--preview squire`.")
    if getattr(a, "preview", None):
        use_preview(a.preview)
    if a.cmd in ("luajit", "fetch", "mods", "affinity", "export"):
        return globals()[a.cmd](a)
    if a.cmd == "toggle":
        import switchboard
        if a.what == "explain" and not a.name:
            sys.exit("toggle explain needs the name of a piece")
        return switchboard.toggle(a)
    if a.cmd == "run":
        return lua(a.script, a, a.args)
    if a.cmd == "new":
        a.build, a.state = os.path.join(HERE, "lua", "blank.xml"), None
        return lua(os.path.join(HERE, "lua", "cmd_new.lua"), a, [os.path.abspath(a.plan), os.path.abspath(a.out), os.path.join(HERE, "lua", "make.lua"), a.level])
    if a.cmd == "lookup":
        a.build, a.state = os.path.join(HERE, "lua", "blank.xml"), None
        page = open(CRAFTING, encoding="utf8").read() if a.kind in ("any", "currency") and os.path.exists(CRAFTING) else ""
        return lua(os.path.join(HERE, "lua", "cmd_lookup.lua"), a, [a.kind, a.text, "full" if a.full else "", a.limit, a.level, page])
    extra = {"floors": lambda: ["hardcore" if a.hardcore else ""], "links": lambda: [a.group, a.skill, "hit" if a.hit else ""], "nodes": lambda: [a.points, a.top], "find": lambda: [a.text], "item": lambda: [a.slot] + [os.path.abspath(f) for f in a.files]}.get(a.cmd, lambda: [])()
    lua(os.path.join(HERE, "lua", f"cmd_{a.cmd}.lua"), a, extra)


main()