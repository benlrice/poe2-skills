"""craft.py: the link keeps what the site needs and drops what it does not, and the odds match hand sums.

  python tests/test_craft.py
"""
import os, subprocess, sys, unittest, urllib.parse

CRAFT = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "skills", "poe2-crafting", "scripts", "craft.py")
ITEM = """Item Class: Gloves
Rarity: Rare
Test Loop
Stitched Gloves
--------
Energy Shield: 18
--------
Item Level: 80
--------
{ Prefix Modifier "Robust" (Tier: 4) \u2014 Life }
+85(80-99) to maximum Life
{ Suffix Modifier "of the Furnace" (Tier: 4) \u2014 Elemental, Fire, Resistance }
+28(26-30)% to Fire Resistance
--------
Note: ~price 5 divine
"""


def craft(*args, text=""):
    r = subprocess.run([sys.executable, CRAFT, *args], input=text.encode("utf8"), capture_output=True)
    return r.returncode, r.stdout.decode("utf8"), r.stderr.decode("utf8", "replace")


class Link(unittest.TestCase):
    def sent(self, text):
        code, out, err = craft("link", "-", text=text)
        self.assertEqual(code, 0, err)
        url = urllib.parse.urlsplit(out.strip())
        self.assertEqual(url.netloc, "beta.craftofexile.com")
        query = urllib.parse.parse_qs(url.query)
        self.assertEqual(query["game"], ["poe2"])
        return query["eimport"][0]

    def test_drops_name_and_note_and_keeps_the_rest(self):
        want = ITEM.replace("Test Loop", "Item").split("\n--------\nNote:")[0]
        self.assertEqual(self.sent(ITEM), want)

    def test_windows_line_ends_and_bom(self):
        self.assertEqual(self.sent("\ufeff" + ITEM.replace("\n", "\r\n")), self.sent(ITEM))

    def test_unidentified_or_normal_keeps_its_base(self):
        self.assertIn("Stitched Gloves", self.sent("Item Class: Gloves\nRarity: Normal\nStitched Gloves\n--------\nItem Level: 80\n"))

    def test_plain_copy_is_refused_with_the_fix(self):
        plain = "\n".join(x for x in ITEM.splitlines() if not x.startswith("{"))
        code, out, err = craft("link", "-", text=plain)
        self.assertEqual((code, out), (1, ""))
        self.assertIn("Ctrl+Alt+C", err)

    def test_not_an_item(self):
        self.assertEqual(craft("link", "-", text="hello")[0], 1)


class Odds(unittest.TestCase):
    def test_weight(self):
        code, out, _ = craft("odds", "7000", "--pool", "139950", "--blocked", "9000", "7000", "--tries", "20")
        self.assertEqual(code, 0)
        # 7000 / 123950; 1 / p = 17.7; ln(.1) / ln(1 - p) = 39.6; 1 - (1 - p) ^ 20 = 68.7%
        for line in ("weight 7000 of 123950", "chance per try 5.647%", "average tries 17.7", "50% sure after 12 tries", "90% sure after 40 tries", "within 20 tries 68.7%"):
            self.assertIn(line, out)

    def test_percent(self):
        out = craft("odds", "50%")[1]
        self.assertIn("50% sure after 1 tries", out)
        self.assertIn("90% sure after 4 tries", out)
        self.assertIn("95% sure after 1 tries", craft("odds", "100%")[1])

    def test_refuses_nonsense(self):
        for bad in (["7000"], ["0%"], ["101%"], ["abc"], ["9", "--pool", "5"], ["5", "--pool", "5", "--blocked", "5"], ["5%", "--pool", "9"], ["5%", "--tries", "0"], ["nan%"]):
            self.assertNotEqual(craft("odds", *bad)[0], 0, bad)


if __name__ == "__main__":
    unittest.main()
