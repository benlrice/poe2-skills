# Knight and Squire

Patch 1.0. The Squire comes from the Knight notable Esteemed Mentor.

## Rules, from the gem's text

- A reviving **companion**: fills the companion limit, and companion modifiers apply.
- Wears its own equipment and uses its own socketed skills, both set in the Skills Panel.
- One level below you. 120 of each attribute, plus 25 per socketed gem that needs that attribute, 50 if the gem needs only that one. **Its gems decide what it can wear.**
- Melee martial weapons only, no talismans. Melee attacks, warcries and marks only. **Skills granted by its equipment do not work.**
- **20% more damage for each different skill it used in the last 8 seconds.** Variety beats one perfect skill.
- Takes 80% less damage and has +30% to elemental resistances.
- Increased maximum life becomes **Toughness** instead. 100% toughness is half the damage taken, 200% a third.

## What Knights run

Common pieces in late December 2026; read the live page for current use.

| Piece | Link |
|---|---|
| The Hallowed Monarch (you) | Grants Holyflame Link |
| Holyflame Link | The linked Squire gains fire damage from **your maximum life** and takes about half the damage |
| Gigantic Following, anointed | Gigantic: 20% more damage and 20% more life, for 25% reduced reservation efficiency |
| The Fallen Formation (you) | Banners without planting them, and shares your armour and weapon damage with allies |
| War, Defiance and Dread Banner | Different banners work together |
| Bannerlord, Lead the Crusade | Banner passives |
| Astramentis | Attributes to pay for everything |
| Sceptre and shield | Spirit for the banners |

On the Squire: Irongrasp with Crown of Eyes most of all, then Trampletoe, The Master's Reach, Pillar of the Caged God, Wake of Destruction, Brutus' Lead Sprinkler.

- **Irongrasp with Crown of Eyes** is one engine. Irongrasp has 100 Strength and Iron Will (1% increased spell damage per 2 Strength); Crown of Eyes makes spell damage increases apply to attacks. So every 2 Strength on the Squire is 1% increased attack damage, and gems that need only Strength add 50 each.
- **Pillar of the Caged God** scales with all three attributes, and socketed gems give the Squire attributes.

Two styles show up: **support Knight** (sceptre, banners, link; the Squire does the damage) and **duelling Knight** (dual swords; the Squire is a helper).

## Working on one

1. **Get the Squire's gear by asking or from poe.ninja's character page.** The page shows it, but the Path of Building export **drops it**, keeping only the gem and the skills socketed in it.
2. **Path of Building does not calculate the Squire.** Its code has no Squire logic in 0.28.1. Its number for a support Knight is the Knight's own damage and says nothing about the build. Tell the player that before quoting any figure.
3. Judge Squire upgrades by relative change, by hand:
   - weapon damage per second × speed
   - number of *different* skills it cycles inside 8 s, at 20% more each
   - Holyflame Link: 2% of your maximum life as added fire per attack at gem level 20, plus a flat range
   - banners, Warlord Leader (40% increased for allies) and added damage from your own weapon
4. Check attributes: 120 + 25 or 50 per gem, against each item's requirement.
5. Spirit is the usual limit: banners and curses at 60 each, before efficiency.
6. In game, a fair test is the same rare or boss on the same map, timed before and after.
