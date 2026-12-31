# Squire preview

Path of Building 2 has no Squire. [Pull request 3009](https://github.com/PathOfBuildingCommunity/PathOfBuilding-PoE2/pull/3009) adds him, and is still open. This tool can run it as a second engine.

**Ask first.** Tell the player that the code is a contributor's work Path of Building has not reviewed or merged, that it is pinned to one version whose changes were read in full, and that it sits beside the normal engine without touching it. On a yes:

```
pob.py setup --preview squire
```

Then add `--preview squire` to any command. Every result opens with a `PREVIEW` line; keep that label when you report. Use the normal engine for everyone but Knights.

## Load him

1. Fetch the Knight's export code as usual. It holds the skills in Summon Squire but **not his gear**.
2. Get his gear from the player, save each piece as a text file beside the state file, and load them there:

```lua
CONFIG = { enemyIsBoss = "Pinnacle", linkedToMinion = true, squireSkillsUsed = 3 }
APPLY = function()
  SquireGear{ ["Weapon 1"] = File("weapon1.txt"), ["Weapon 2"] = File("weapon2.txt"), Helmet = File("helmet.txt"),
              ["Body Armour"] = File("body.txt"), Gloves = File("gloves.txt"), Boots = File("boots.txt") }
  B.mainSocketGroup = SquireGroup() Refresh()     -- so item, nodes and refunds count his damage
end
```

- `linkedToMinion`: on when Holyflame Link is on him. It is off by default.
- `squireSkillsUsed`: how many different skills he really uses inside 8 seconds, at 20% more each. Unset, the preview assumes all of them.
- Banner and charge options work as for the player.

3. Run `pob.py squire -b build.xml -s state.lua --preview squire`: his attributes, anything he cannot wear, each skill, and what each piece adds.

Done when every slot he fills is listed, no line says `CANNOT WEAR`, and the skills match what the player sees him use.

## Compare

- **Your items, for him**: `item`, `nodes` and `refunds` count his damage while Summon Squire is the main skill, as the state file above sets it.
- **His items**: call `SquireGear` with the new piece in a `run` script, and read `Damage(Out())` before and after.
- **Whole builds**: in a plan, `Skill{ "Summon Squire", ... }`, then `SquireGear{...}`, then `Main("Summon Squire")`.

## Limits

- Each figure is one skill repeated. He really rotates through them, so judge changes in percent and don't add the skills up.
- Skills with several parts show the first part only.
- Checked by hand here: attributes, weapon hits, damage per different skill, Holyflame Link's life part, Toughness, Irongrasp with Crown of Eyes. Not checked in game.
- The preview keeps its pinned version, so later Path of Building fixes are missing from it.
