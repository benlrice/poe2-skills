"""Trial: the Lua lab against the Python one. python tests/same_as_python.py, with POE2_LUAJIT naming the program."""
import glob, os, subprocess, sys, tempfile, time

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
S = os.path.join(ROOT, "skills", "poe2-build-lab", "scripts")
bad = 0
with tempfile.TemporaryDirectory() as tmp:
    for code in sorted(glob.glob(os.path.join(ROOT, "tests", "data", "code-*.txt"))):
        xml = os.path.join(tmp, os.path.basename(code) + ".xml")
        subprocess.run([sys.executable, os.path.join(S, "pob.py"), "fetch", "--code", code, "-o", xml], check=True, capture_output=True)
        for cmd in ("summary", "hits", "read", "armour"):
            out, took = [], []
            for start in ([sys.executable, os.path.join(S, "pob.py")], [os.environ["POE2_LUAJIT"], os.path.join(S, "pob.lua")]):
                t = time.time(); r = subprocess.run(start + [cmd, "-b", xml], capture_output=True)
                out.append((r.returncode, sorted(r.stdout.replace(b"\r\n", b"\n").split(b"\n")))); took.append(time.time() - t); err = r.stderr
            same = out[0] == out[1]; bad += not same
            print("same " if same else "DIFF ", os.path.basename(code), cmd, len(out[0][1]), "lines", "python %.1f s, lua %.1f s" % tuple(took), flush=True)
            if not same:
                print([x for x in out[0][1] if x not in out[1][1]][:3], [x for x in out[1][1] if x not in out[0][1]][:3], err[-600:])
sys.exit(bool(bad))
