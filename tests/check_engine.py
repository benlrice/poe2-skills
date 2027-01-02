"""Does this skillset still agree with the current Path of Building 2?

  python tests/check_engine.py            compare with baseline.json (needs `pob.py setup --preview squire` first)
  python tests/check_engine.py --update   accept the current numbers after reviewing them

Writes report.md next to where it is run. Exit code 1 means something needs a look.
"""
import json, os, re, subprocess, sys, tempfile
from concurrent.futures import ThreadPoolExecutor

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
POB = os.path.join(ROOT, "skills", "poe2-build-lab", "scripts", "pob.py")
PLAN = os.path.join(ROOT, "skills", "poe2-build-maker", "references", "example-plan.lua")
BASE = os.path.join(HERE, "baseline.json")
ENGINE = os.path.join(os.environ.get("POE2_LAB_DIR") or os.path.join(os.environ.get("LOCALAPPDATA") or os.path.expanduser("~/.local/share"), "poe2-build-lab"), "pob")
TOLERANCE = 0.02

# Facts the notes rely on. (what it is, where it is written down, command, text the output must hold)
FACTS = [
    ("Top cast speed on a ring needs item level 60", "progression.md", ["mods", "increased cast speed", "--slot", "ring"], r"(?m)^60\tSuffix\t\(19-20\)% increased Cast Speed"),
    ("Exposure lowers resistances by 30%", "interactions.md", ["lookup", "Exposure", "--kind", "keyword", "--full"], r"30%"),
    ("Energy is not gained from triggered skills", "interactions.md", ["lookup", "Energy", "--kind", "keyword", "--full"], r"Energy cannot be gained from direct effects of Triggered Skills"),
    ("Cast on Elemental Ailment reserves 100 Spirit", "progression.md", ["lookup", "Cast on Elemental Ailment", "--kind", "gem", "--full"], r"spiritReservationFlat 100"),
    ("The first +2 to minion levels needs item level 41", "progression.md", ["mods", "Level of all Minion Skills", "--slot", "amulet"], r"(?m)^41\tSuffix\t\+2 to Level of all Minion Skills"),
    ("Flat Spirit starts at item level 16", "progression.md", ["mods", "to Spirit", "--slot", "amulet"], r"(?m)^16\tPrefix\t\+\(30-33\) to Spirit"),
    ("The last campaign Spirit is 40 at area level 61", "progression.md", ["lookup", "Gemcrust Skull", "--kind", "quest"], r"\+40 to Spirit.*area level 61"),
    ("Dream Fragments stops chill and freeze", "immunities.md", ["lookup", "Dream Fragments", "--kind", "unique", "--full"], r"cannot be Chilled or Frozen"),
    ("The Hollowkeeper opens after two notables", "interactions.md", ["lookup", "The Hollowkeeper", "--kind", "passive", "--full"], r"50% reduced effect of Curses.*opens after: .* \+ "),
    ("Campaign Spirit comes from skulls", "gear-fit", ["lookup", "Spirit", "--kind", "quest"], r"Gemcrust Skull\t\+40 to Spirit \| Interlude 3, Kriar Village, area level 61"),
    ("Bloodmarks are suffixes with their own file", "currency.md", ["mods", "Engulf In Darkness", "--file", "ModBloodmarked.lua"], r"(?m)^65\tSuffix\tTrigger Engulf"),
    ("Attack speed on a spear reaches item level 77", "mods", ["mods", "increased Attack Speed", "--slot", "spear"], r"(?m)^77\tSuffix\t\(26-28\)% increased Attack Speed"),
    ("Rings do not list weapon or Genesis Tree modifiers", "mods", ["mods", " ", "--slot", "ring", "--limit", "900"], r"\A(?!.*\t(?:weapon|genesis_tree_\w+)\n)(?s:.*)FireResist"),
    ("Glacial Lance's explosion has its own multiplier", "SKILL.md", ["lookup", "Glacial Lance", "--kind", "gem", "--full", "--level", "27"], r"baseMultiplier 5\.71(?s:.*)-- Explosion \| baseMultiplier 12\.72"),
    ("Bones can be looked up", "currency.md", ["lookup", "Preserved Collarbone"], r"currency\tPreserved Collarbone\t.*amulets, rings and belts"),
    ("Omens can be looked up", "currency.md", ["lookup", "Omen of the Liege"], r"currency\tOmens\t.*Liege \(Amanamu\)"),
    ("Perfect Exalted Orbs start at modifier level 50", "currency.md", ["lookup", "Perfect Exalted Orb"], r"Regal, Exalted, Chaos.*Perfect 50"),
    ("Reaver Catalysts are for attack modifiers", "currency.md", ["lookup", "Reaver Catalyst"], r"Reaver Catalyst\tadds quality to attack modifiers on rings and amulets"),
    ("A misspelled name gets a suggestion", "lookup", ["lookup", "chaos innoculation"], r"did you mean: Chaos Inoculation"),
    ("Words in another order still match", "lookup", ["lookup", "Gain as Extra", "--kind", "affinity"], r"no exact match(?s:.*)as Extra"),
    ("A gem level that does not exist is refused", "lookup", ["lookup", "Glacial Lance", "--kind", "gem", "--level", "99"], r"no data for gem level 99"),
    ("A used Thawing Charm is a full immunity", "minimums.md", ["lookup", "Thawing Charm", "--kind", "base"], r"chargesUsed 40.*while active: Immune to Freeze"),
    ("Golden Charm gives item rarity", "minimums.md", ["lookup", "Golden Charm", "--kind", "base"], r"while active: 15% increased Rarity"),
    ("Leopold's Applause lets penetration pass 0", "damage.md", ["lookup", "Leopold's Applause", "--kind", "unique", "--full"], r"Penetrate Elemental Resistances down to a minimum of -50%"),
    ("Burning Strikes counts physical damage only", "damage.md", ["lookup", "Burning Strikes", "--kind", "passive", "--full"], r"Gain 12% of Physical Damage as Extra Fire"),
    ("A hit that can impale cannot extract", "interactions.md", ["lookup", "Impale", "--kind", "keyword", "--full"], r"Hits that can inflict Impale cannot Extract"),
    ("Armour below 0 is about physical hits", "building-blocks.md", ["lookup", "Armour Break below 0", "--kind", "keyword", "--full"], r"more Physical damage from Hits"),
    ("Impale on a poisoned target erupts", "ailments.md", ["lookup", "Impale", "--kind", "keyword", "--full"], r"Poisoned target.*erupt"),
    ("Gain and conversion share the same two steps", "damage.md", ["lookup", "Damage Gained as extra", "--kind", "keyword", "--full"], r"same two step process"),
    ("Essence of the Breach fractures the item", "currency.md", ["lookup", "Essence of the Breach"], r"crafted and fractured"),
    ("Hinekora's Lock can be looked up", "currency.md", ["lookup", "Hinekora's Lock"], r"result of the next currency"),
    ("Omen of Corruption is about Vaal Orbs", "currency.md", ["lookup", "Omen of Corruption"], r"Vaal: Omen of Corruption|never .no change"),
    ("Architect's Orb works on corrupted items", "currency.md", ["lookup", "Architect's Orb"], r"changes it again or destroys it"),
    ("Vaal Infusers can be looked up", "currency.md", ["lookup", "Infuser"], r"10% past the maximum"),
    ("Sanctification can be looked up", "currency.md", ["lookup", "Omen of Sanctification"], r"78% to 122%"),
    ("Spectres can be looked up, with their Spirit", "lookup", ["lookup", "Vaal Guard", "--kind", "spectre"], r"id VaalGuardMortarLiving \| 50 Spirit.*Explosive Grenade"),
    ("Forgemarks can be looked up", "currency.md", ["lookup", "Sovereign Iron"], r"currency\tSovereign Iron\t.*Weapon"),
]
# Path of Building gaps blind-spots.md warns about. If one disappears, the warning is out of date.
GAPS = [("Impale chance is fixed at 0", os.path.join("Modules", "CalcOffence.lua"), r"output\.ImpaleChance\s*=\s*0\b"),
        ("the Squire is not calculated (if so, retire --preview squire and its notes)", os.path.join("Data", "SkillStatMap.lua"), r"(?s)\A(?!.*tankiness)"),
        ("boss armour comes from Path of Exile 1", os.path.join("Data", "Bosses.lua"), r"Venarius")]

problems, notes, now = [], [], {}


def pob(*args):
    r = subprocess.run([sys.executable, POB, *args], capture_output=True, text=True, encoding="utf8", errors="replace", timeout=600)
    if r.returncode:
        problems.append(f"`pob.py {' '.join(os.path.basename(x) for x in args)}` failed: {(r.stderr or r.stdout).strip()[-600:]}")
    return r.stdout


def numbers(line):
    return {k: float(v) for k, v in re.findall(r"\b(dps|ehp|life|mana) (\d+)", line)}


version = re.search(r'<Version[^>]*number="([^"]+)"', open(os.path.join(ENGINE, "manifest.xml"), encoding="utf8").read()).group(1)


def level(tmp, n):
    """Build one stage, read it back, and send it through an export code and back."""
    xml, code, back = (os.path.join(tmp, n + x) for x in (".xml", ".txt", "-back.xml"))
    out = pob("new", PLAN, "-o", xml, "--level", n)
    if not re.search(r"(?m)^LEGAL\t", out):
        problems.append(f"The level {n} Comet example is no longer legal: " + "; ".join(re.findall(r"(?m)^PROBLEM\t(.*)$", out)))
    if not os.path.exists(xml):
        return
    now["comet " + n] = numbers(pob("summary", "-b", xml))
    pob("export", "-b", xml, "-o", code)
    pob("fetch", "--code", code, "-o", back)
    if numbers(pob("summary", "-b", back)) != now["comet " + n]:
        problems.append(f"The level {n} export code does not load back to the same build")


def command(xml, *cmd):
    if not pob(cmd[0], "-b", xml, *cmd[1:]).strip():
        problems.append(f"`pob.py {cmd[0]}` printed nothing")


def gems(tmp):
    script = os.path.join(tmp, "gems.lua")
    open(script, "w").write('for _, n in ipairs{"Spark", "Ember Fusillade", "Unleash"} do P(n, Gem(n).id, Gem(n).grantedEffect.fromItem) end')
    if pob("run", script, "-b", os.path.join(os.path.dirname(POB), "lua", "blank.xml")).count("\tnil") != 3:
        problems.append("Gem() picked an item's copy of a skill in place of the gem")


def find():
    if "19955" not in pob("find", "Endless Blizzard"):
        problems.append("Endless Blizzard moved or was renamed: check the passive names in the notes")


def squire(tmp):
    """The opt-in preview against hand calculations, and the warning when it is not asked for."""
    xml, here = os.path.join(tmp, "knight.xml"), lambda f: os.path.join(HERE, f)
    pob("new", here("knight.lua"), "-o", xml, "--preview", "squire")
    out = pob("run", here("squire.lua"), "-b", xml, "--preview", "squire")
    if out.count("OK\t") != 13 or "WRONG" in out:
        problems.append("The Squire preview disagrees with the hand calculation: " + " / ".join(x for x in out.splitlines() if x.startswith("WRONG")) + f" ({out.count('OK')} of 13 right)")
    if not re.search(r"(?m)^PREVIEW squire: unreviewed.*\n(?s:.*)^WORTH\t", pob("squire", "-b", xml, "--preview", "squire")):
        problems.append("`pob.py squire` lost its preview label or its table")
    plain, state = os.path.join(tmp, "plain.txt"), os.path.join(tmp, "linked.lua")
    open(plain, "w").write("Rarity: RARE\nPlain\nLavish Crown\n+50 to maximum Life")
    open(state, "w").write("CONFIG = { linkedToMinion = true }")
    if not re.search(r"dps -\d", pob("item", "Helmet", plain, "-b", xml, "-s", state, "--preview", "squire")):
        problems.append("`pob.py item` keeps the skill a swapped-out item granted")


def parts(tmp):
    """A skill with several parts shows each one, and a plan can choose which to measure."""
    plan, xml = os.path.join(tmp, "parts.lua"), os.path.join(tmp, "parts.xml")
    open(plan, "w").write('Start("Huntress", "Amazon") Put("Weapon 1", "Rarity: NORMAL\\nHardwood Spear") Skill{ "Glacial Lance" } Main("Glacial Lance", 1, 2)')
    pob("new", plan, "-o", xml, "--level", "20")
    hits = re.findall(r"(?m)^PART\t\d\t(\w+)\taverage hit (\d+)", pob("summary", "-b", xml))
    if [h[0] for h in hits] != ["Spear", "Explosion"] or not 0 < int(hits[0][1]) < int(hits[1][1]):
        problems.append(f"`pob.py summary` no longer lists the parts of Glacial Lance: {hits}")


def stacking(tmp):
    """What adds and what multiplies, on characters bare enough to work out by hand."""
    def bench(name, plan, script, rows):
        p, x, s = (os.path.join(tmp, name + e) for e in (".plan.lua", ".xml", ".run.lua"))
        open(p, "w").write(plan)
        open(s, "w").write(open(os.path.join(HERE, "stacking.lua")).read() + script)
        pob("new", p, "-o", x, "--level", "90")
        out = pob("run", s, "-b", x)
        if out.count("OK\t") != rows or "WRONG" in out:
            problems.append(f"the mechanics notes disagree on {name} ({out.count('OK')} of {rows} right): " + " / ".join(l for l in out.splitlines() if l.startswith("WRONG")))
    weapon = 'Put("Weapon 1", "Rarity: RARE\\nTest\\n%s\\nImplicits: 0\\nAdds 1000 to 1000 Physical Damage") Skill{ "%s" } Main("%s")'
    bench("club", 'Start("Warrior", "Titan") ' + weapon % ("Wooden Club", "Boneshatter", "Boneshatter"), "Club()", 20)
    bench("rules", 'Start("Warrior", "Titan") ' + weapon % ("Wooden Club", "Boneshatter", "Boneshatter"), "Rules()", 19)
    bench("fuse", 'Start("Warrior", "Titan") ' + weapon % ("Wooden Club", "Earthquake", "Earthquake"), "Fuse()", 2)
    bench("lance", 'Start("Huntress", "Amazon") ' + weapon % ("Hardwood Spear", "Glacial Lance", "Glacial Lance"), "Lance()", 2)
    swap = ' Put("Weapon 1 Swap", "Rarity: RARE\\nTest\\nWooden Club\\nImplicits: 0\\n100% increased Damage\\n50% increased Curse Magnitudes") '
    bench("sets", 'Start("Warrior", "Titan")' + swap + (weapon % ("Wooden Club", "Boneshatter", "Boneshatter")).replace('Skill{ "Boneshatter" }', 'Skill{ "Boneshatter", set = 1 } Skill{ "Elemental Weakness" } Skill{ "Trinity", set = 2 }'), "Sets()", 7)
    bench("counts", 'Start("Witch", "Lich") Skill{ "Essence Drain" } Skill{ "Summon Spectre", minion = "VaalGuardMortarLiving", count = 3 } Skill{ "Summon Spectre", minion = "Gargantuan Wasp" } Main("Essence Drain", 1, 2)',
          "ARGS[4] = '90' dofile([[" + os.path.join(os.path.dirname(POB), "lua", "make.lua").replace("\\", "/") + "]]) Counts()", 17)
    bench("choice", 'Start("Duelist", "Master at Arms") Ascend{ "Manifold Master", "Pit Fighter" } Ascend({ "Weapon Mastery: Ruin" }, 3)', "Choice()", 2)
    # a set's points may not run through the other set's branch: PoB refuses them, so Grow must not count them as spent
    bow = "".join(f'Put("{s}", "Rarity: NORMAL\\nCrude Bow") ' for s in ("Weapon 1", "Weapon 1 Swap"))
    p, x = os.path.join(tmp, "points.lua"), os.path.join(tmp, "points.xml")
    open(p, "w").write('Start("Ranger", "Deadeye") ' + bow + 'Skill{ "Lightning Arrow", set = 1 } Skill{ "Lightning Rod", set = 2 } Main("Lightning Arrow") Grow(4, 1, { max = 2 }) '
                       'local a = Grow(4, 1, { set = 1, max = 2 }) Main("Lightning Rod") local b = Grow(4, 1, { set = 2, max = 2 }) local _, _, _, _, x, y = B.spec:CountAllocNodes() P("SPENT", a == x and b == y and x == 4 and y > 0, x, y)')
    if "SPENT\ttrue" not in pob("new", p, "-o", x, "--level", "90"):
        problems.append("Grow miscounts weapon set points")


def floors(tmp):
    """The minimums and marks the command uses are the ones the page lists, and Chaos Inoculation skips the chaos rows."""
    page = open(os.path.join(ROOT, "skills", "poe2-build-review", "references", "minimums.md"), encoding="utf8").read()
    cells = lambda name: re.search(r"(?m)^\| " + name + r"[^|]*\|(.*)", page)[1].split("|")[:4]
    row = lambda name: [int(re.sub(r"\D", "", re.match(r" *([\d,]*\d|none)", c)[1]) or 0) for c in cells(name)]      # minimum, mark, then both for hardcore
    names = {"fire resistance": "Fire, cold, lightning resistance", "physical max hit": "Physical max hit", "cold max hit": "Fire, cold, lightning max hit", "chaos max hit": "Chaos max hit",
             "chaos resistance": "Chaos resistance", "movement speed %": "Movement speed", "damage per second": "Single-target", "item rarity %": "Item rarity"}
    blank, state = os.path.join(os.path.dirname(POB), "lua", "blank.xml"), os.path.join(tmp, "ci.lua")
    open(state, "w").write('APPLY = function() local n = Node("Chaos Inoculation") n.alloc = true B.spec.allocNodes[n.id] = n Refresh() end')
    for i, out in enumerate((pob("floors", "-b", blank), pob("floors", "-b", blank, "-s", state, "--hardcore"))):
        for stat, name in names.items():
            m = re.search(r"(?m)^\w+\t" + re.escape(stat) + r"\t(\d+)\t(\d+)", out)
            if not m or [int(m[1]), int(m[2])] != row(name)[2 * i:2 * i + 2]:
                problems.append(f"`pob.py floors` and minimums.md disagree on {stat}: {m and m.groups()} against {row(name)[2 * i:2 * i + 2]}")
        if len(re.findall(r"(?m)^SKIP\tchaos", out)) != 2 * i:
            problems.append("`pob.py floors` handles Chaos Inoculation wrongly")


def safety(tmp):
    """Text from strangers stays text: in an argument, in an item file, and as a build code."""
    import base64, zlib
    here = lambda f: os.path.join(tmp, f).replace("\\", "/")
    def attack(close, reopen, mark):
        return f"zz{close} (function() io.open('{here(mark)}','w'):close() return '' end)() {reopen}"
    text = attack("]==],", ",[==[", "ran1")
    if any(t.lower() not in pob("lookup", t).lower() for t in (text, "a\"b%d\u00e9")):
        problems.append("`pob.py lookup` changed the text it was given")
    open(here("odd item.txt"), "w").write("Rarity: RARE\nX\nLavish Crown\n+50 to maximum Life\n" + attack("]])", "print([[", "ran2"))
    open(here("odd.lua"), "w").write('APPLY = function() Put("Helmet", File("odd item.txt")) end')
    if "Lavish Crown" not in pob("read", "-b", os.path.join(os.path.dirname(POB), "lua", "blank.xml"), "-s", here("odd.lua")):
        problems.append("File() did not load an item saved beside the state file")
    if os.path.exists(here("ran1")) or os.path.exists(here("ran2")):
        problems.append("Text from an argument or an item file ran as code")
    for name, data, want in (("big", zlib.compress(b"A" * (21 << 20)), "more than 20 MB"), ("cut", zlib.compress(b"<Build/>" * 99)[:-9], "not a complete")):
        open(here(name), "w").write(base64.urlsafe_b64encode(data).decode())
        r = subprocess.run([sys.executable, POB, "fetch", "--code", here(name), "-o", here("out.xml")], capture_output=True, text=True, encoding="utf8")
        if want not in r.stderr or os.path.exists(here("out.xml")):
            problems.append(f"`pob.py fetch` accepted a {name} build code")


def fact(what, where, cmd, want):
    if not re.search(want, pob(*cmd)):
        problems.append(f"No longer found: {what} ({where})")


with tempfile.TemporaryDirectory() as tmp, ThreadPoolExecutor(4) as pool:   # each task is its own process
    jobs = [pool.submit(level, tmp, n) for n in ("90", "65", "45")]
    jobs += [pool.submit(gems, tmp), pool.submit(find), pool.submit(squire, tmp), pool.submit(safety, tmp), pool.submit(parts, tmp), pool.submit(floors, tmp), pool.submit(stacking, tmp)] + [pool.submit(fact, *f) for f in FACTS]
    [j.result() for j in jobs]
    last = os.path.join(tmp, "90.xml")
    if os.path.exists(last):
        cmds = (["links", "--group", "1", "--skill", "2", "--hit"], ["nodes", "--points", "2"], ["read"], ["refunds"], ["hits"], ["armour"])
        [j.result() for j in [pool.submit(command, last, *c) for c in cmds]]
for what, file, want in GAPS:
    if not re.search(want, open(os.path.join(ENGINE, file), encoding="utf8").read()):
        problems.append(f"Path of Building may have fixed this: {what}. Update blind-spots.md")

if "--update" in sys.argv:
    json.dump({"pob": version, "builds": now}, open(BASE, "w", encoding="utf8", newline="\n"), indent=2)
base = json.load(open(BASE, encoding="utf8"))
for build, was in base["builds"].items():
    for k, v in was.items():
        new = now.get(build, {}).get(k)
        if new is None or abs(new - v) > TOLERANCE * max(1, abs(v)):
            problems.append(f"{build}: {k} was {v:.0f}, now {'missing' if new is None else format(new, '.0f')}")

text = f"Path of Building 2 **{version}** (baseline {base['pob']}): " + ("everything agrees.\n" if not problems else f"{len(problems)} thing(s) to look at.\n\n" + "\n".join("- " + p for p in sorted(problems))
    + "\n\nReview each one, correct the notes it touches, then run `python tests/check_engine.py --update`.\n")
open("report.md", "w", encoding="utf8", newline="\n").write(text)
print(text)
sys.exit(1 if problems else 0)
