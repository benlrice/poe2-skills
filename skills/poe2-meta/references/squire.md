# Knight and Squire

Patch 1.0. The Squire comes from the Knight notable Esteemed Mentor.

## Rules, from the gem's text

- A reviving **companion**: fills the companion limit, and companion modifiers apply.
- Wears its own equipment and uses its own socketed skills, both set in the Skills Panel.
- One level below you. 120 of each attribute with the gem at level 20 (114 at 19), plus 25 per socketed gem that needs that attribute, 50 if the gem needs only that one. **Its gems decide what it can wear.**
- Melee martial weapons only, no talismans. Melee attacks, warcries and marks only. **Skills granted by its equipment do not work.**
- **20% more damage for each different skill it used in the last 8 seconds.** Variety beats one perfect skill.
- Takes 80% less damage and has +30% to elemental resistances.
- Increased maximum life becomes **Toughness** instead. 100% toughness is half the damage taken, 200% a third.

## Pieces that link to him

| Piece | Link |
|---|---|
| The Hallowed Monarch (you) | Grants Holyflame Link. When you kill a rare, a random linked minion gains its modifiers for 60 seconds |
| Holyflame Link | The linked Squire gains fire damage from **your maximum life** and takes about half the damage |
| Gigantic Following, anointed | Gigantic: 20% more damage and 20% more life, for 25% reduced reservation efficiency |
| The Fallen Formation (you) | Banners without planting them, at half strength, and shares your armour and weapon damage with allies. See the banner rules in `interactions.md` of `poe2-mechanics` |
| War, Defiance and Dread Banner | Different banners work together |
| Bannerlord, Lead the Crusade | Banner passives |
| Astramentis | Attributes to pay for everything |
| Sceptre and shield | Spirit for the banners |

On the Squire: Irongrasp with Crown of Eyes most of all, then Trampletoe, The Master's Reach, Pillar of the Caged God, Wake of Destruction, Brutus' Lead Sprinkler.

- **Irongrasp with Crown of Eyes** is one engine. Irongrasp has 100 Strength, Iron Grip and Iron Will (the last is 1% increased spell damage per 2 Strength); Crown of Eyes makes spell damage increases apply to attacks. So every 2 Strength on the Squire is 1% increased attack damage, and gems that need only Strength add 50 each.
- **Sturdy Ally** (you): companions gain your Strength, so Strength on your gear feeds the same engine.
- **Brutus' Lead Sprinkler** gets added fire damage and Molten Shower chance per 25 Strength. Zizaran gives him [two of them](https://www.youtube.com/watch?v=wCa9HD6rx64) with Irongrasp and Crown of Eyes.
- **Pillar of the Caged God** scales with all three attributes, and socketed gems give the Squire attributes.

- **Greentusk in his off hand** makes his Engage apply Parried and then consume it, for Frenzy Charges without your help. Lochtonial Caress on him shares them with you *(player)*.
- **Doryani's Prototype on him** gives enemies near him *his* lightning resistance, so make it low.
- **His warcry** shatters Karui Standard's protrusions *(player)*.

Decide first who deals the damage: he does (sceptre, banners and link on you), or you do and he applies debuffs and charges.

## Your gear or his

| Line | On your item | On his |
|---|---|---|
| Minions deal / Allies in your Presence deal increased damage | works [preview] | |
| + to Level of Melee Skills | nothing [preview] | works [guide] |
| Increased Attack Speed | nothing [preview] | works |

- **Rings can carry minion crit**: up to 52% increased chance and 35% increased damage bonus. These suffixes come from the Breach Genesis Tree, not from ordinary drops.
- Blasphemy is an aura, so aura magnitude strengthens its curse [guide].

From [Ruetoo's Squire guide](https://www.youtube.com/watch?v=syL5cxlIqXc) (20 December 2026; one player's experience, not measured here):

- He aims placed slams such as Sunder poorly; skills that hit around him lose less.
- The Squire's weak spot is getting to enemies. Movement speed (Defiance Banner) and a larger body and area (Gigantic, companion area passives) help more than their numbers suggest.
- Rage on hit is a good line on his boots.
- He parries with Greentusk so that the Squire hits Parried enemies.

From Zizaran's Knight videos ([1](https://www.youtube.com/watch?v=4rjapcy1TdM), [2](https://www.youtube.com/watch?v=wCa9HD6rx64)), before 1.0.1 improved his behaviour *(one source)*: a *notable* anointed on the Squire's helmet did nothing, a keystone did work.

## Working on one

1. **Get the Squire's gear by asking or from poe.ninja's character page.** The page shows it, but the Path of Building export **drops it**, keeping only the gem and the skills socketed in it.
2. **Path of Building does not calculate the Squire** (0.28.1). Its number for a support Knight is the Knight's own damage and says nothing about the build. Tell the player that before quoting any figure.
3. **Offer the preview.** An open pull request adds the Squire, and `poe2-build-lab` can run it as a separate, opt-in engine: read [squire-preview.md](../../poe2-build-lab/references/squire-preview.md). Path of Building has not reviewed that code, so install it only once the player says yes, and call its figures a preview.
4. Without it, judge Squire upgrades by relative change, by hand:
   - weapon damage per second × speed
   - number of *different* skills it cycles inside 8 s, at 20% more each
   - Holyflame Link: 2% of your maximum life as added fire per attack at gem level 20, plus a flat range
   - banners, Warlord Leader (40% increased for allies) and added damage from your own weapon
5. Check attributes: 120 + 25 or 50 per gem, against each item's requirement.
6. Spirit is the usual limit: banners and curses at 60 each, before efficiency.
7. In game, a fair test is the same rare or boss on the same map, timed before and after.
