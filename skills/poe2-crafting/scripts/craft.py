"""Craft of Exile links, and the odds behind one craft.

  craft.py link item.txt                    a link that opens a copied item on craftofexile.com
  craft.py odds 7000 --pool 139950 --blocked 9000 7000
                                            one roll: the wanted weight, the weight of everything that can roll,
                                            and the part of it the item already blocks
  craft.py odds 5.6%                        the same from a chance you already have
      --tries 20                            also the chance of a hit within 20 tries

`link` needs the item copied in game with Ctrl+Alt+C, saved as UTF-8; `-` reads standard input. It takes out a
rare's name and any price note, and only prints the link: nothing is sent until someone opens it.

Needs Python 3.9+ and no packages.
"""
import argparse, math, sys, urllib.parse

SITE = "https://beta.craftofexile.com/?game=poe2&eimport="
RULE = "--------"


def link(a):
    try:
        raw = sys.stdin.buffer.read() if a.item == "-" else open(a.item, "rb").read()
        text = raw.decode("utf-8-sig")
    except OSError as e:
        sys.exit(f"Cannot read {a.item}: {e.strerror}")
    except UnicodeDecodeError:
        sys.exit("The item text is not UTF-8. Save it again as UTF-8.")
    parts = [[line.strip() for line in part.strip().splitlines()] for part in text.strip().split(RULE)]
    head = parts[0]
    rarity = next((line[8:].strip() for line in head if line.startswith("Rarity: ")), None)
    if rarity is None:
        sys.exit("This is not an item copied from the game in English: it has no Rarity line.")
    if rarity != "Normal" and not any(line.startswith("{ ") for part in parts for line in part):
        sys.exit("The modifiers have no { } lines, so the site would show an empty base. Hover the item in game and copy it with Ctrl+Alt+C.")
    if rarity == "Rare" and len(head) > 3:   # class, rarity, name, base
        head[-2] = "Item"
    parts = [part for part in parts if part and not part[0].startswith("Note:")]
    print(SITE + urllib.parse.quote(f"\n{RULE}\n".join("\n".join(part) for part in parts), safe=""))


def odds(a):
    try:
        percent = a.chance.endswith("%")
        value = float(a.chance.rstrip("%"))
    except ValueError:
        sys.exit("Give a weight, such as 7000 with --pool, or a chance, such as 5.6%.")
    if percent:
        if a.pool is not None or a.blocked:
            sys.exit("--pool and --blocked go with a weight, not with a chance.")
        p = value / 100
    else:
        if a.pool is None:
            sys.exit("A weight needs --pool, the total weight of everything that can roll.")
        left = a.pool - sum(a.blocked)
        if min(a.blocked, default=0) < 0 or left <= 0:
            sys.exit("--blocked must be weights that add up to less than --pool.")
        p = value / left
        print(f"weight {value:g} of {left:g}")
    if not 0 < p <= 1:
        sys.exit("The chance must be above 0 and at most 100%. Is the wanted weight part of the pool, and not blocked?")
    print(f"chance per try {p:.3%}")
    print(f"average tries {1 / p:.1f}")
    for sure in (0.5, 0.9, 0.95):
        print(f"{sure:.0%} sure after {1 if p == 1 else math.ceil(math.log(1 - sure) / math.log1p(-p) - 1e-9)} tries")
    if a.tries is not None:
        if a.tries < 1:
            sys.exit("--tries must be 1 or more.")
        print(f"a hit within {a.tries} tries {1 - (1 - p) ** a.tries:.1%}")
    print("These hold when every try starts from the same item.")


def main():
    if hasattr(sys.stdout, "reconfigure"):
        sys.stdout.reconfigure(encoding="utf8")
    p = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    s = p.add_subparsers(dest="cmd", required=True)
    c = s.add_parser("link"); c.add_argument("item"); c.set_defaults(go=link)
    c = s.add_parser("odds"); c.add_argument("chance"); c.set_defaults(go=odds)
    c.add_argument("--pool", type=float); c.add_argument("--blocked", type=float, nargs="+", default=[]); c.add_argument("--tries", type=int)
    a = p.parse_args()
    a.go(a)


if __name__ == "__main__":
    main()
