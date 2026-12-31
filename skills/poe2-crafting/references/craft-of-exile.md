# Odds from Craft of Exile

Path of Building only knows whether a modifier *can* roll. [Craft of Exile](https://beta.craftofexile.com/?game=poe2) also has **weights**, which say how often. Checked against its beta on patch 1.0.1.1.

**Weights are community estimates**, not game data: the PoE2 files hold none. Krakenbul and the Prohibited Library Discord measured them with recombinators; charms, jewels, tablets and waystones come from trade listings and are [rougher](https://www.craftofexile.com/weightings). Say "about" and name the site when quoting odds.

## Open the item there

1. Have the player hover the item in game, press **Ctrl+Alt+C** and paste it. A plain Ctrl+C has no `{ Prefix Modifier … }` lines, and the site then shows an empty base.
2. Save it as UTF-8 and run `python scripts/craft.py link item.txt`.
3. Open the link in a browser you can read, or give it to the player. Compare the item shown with the pasted one before using any number.

The site has no API, so read numbers from the open page. The weights are its authors' work: use the ones the question needs, and link the site.

## Pick the tool

| Question | Use |
|---|---|
| One plain Exalted Orb, one side or both | the weights and `craft.py odds` |
| Greater or Perfect orbs, Chaos, two modifiers at once | the site's calculator: method, omens, then requirements |
| Several steps, retries, average cost | the site's simulator |
| A desecration reveal | the Reveal % column and `craft.py odds` |
| Bloodmarks, forgemark reforging | no known odds: list the outcomes |

- **Calculator gaps** on its [roadmap](https://beta.craftofexile.com/roadmap): Divine, Fracturing and Vaal Orbs, Desecration, Reveal, temple crafts, and the Omens of Dextral and Sinistral Alchemy, Greater Annulment and Corruption.
- **Simulator gap**: forgemarks. Price the other steps there and the marks by hand.
- For one Exalted Orb, hand sums gave 7.26%, a million simulated runs 7.27% and the calculator 7.42%. Settle a close or rare case with the simulator.

## Read the weights

The table lists each modifier with tiers, item level, weight and totals per side. `7000(8000)` means 7000 at this item level and 8000 with every tier; use the first. Click a row for its tiers, and add up only the tiers that are good enough.

```
python scripts/craft.py odds 7000 --pool 139950 --blocked 9000 7000
```

- **Weight**: the wanted modifier, or the sum of several if any of them will do.
- **`--pool`**: both side totals. With a Sinistral or Dextral omen, or when the other side is full, only the side that can roll.
- **`--blocked`**: the full weight of every modifier already on that side or sides. Rows with the same number in the link column block each other.

Do the blocking yourself: the page's *Weight %* column kept an ordinary modifier the item already had and dropped only a fractured one.

**Reveal %** is the chance that a modifier is among the three choices. Pass it on as it is: `craft.py odds 10.9%`. The site assumes most reveals show one desecrated modifier and two ordinary ones, which is also an estimate.

## Set up a simulation

1. In the calculator, choose the method, omens and requirements, then **Create simulation**. It becomes step 1.
2. Add the other steps. Give each one a route for success and one for failure: back to an earlier step, or restart.
3. Set *Generation Type* to **Fixed** and the target to at least 10,000 runs, or 1,000,000 for chances under 1%. Check that the finished run count matches; the field can ignore typed text until you leave it.
4. Report the success chance, the average cost and the costliest run. Prices are poe.ninja's, so compare them with today's.

## Tell the player

Give the chance per try, the average, and the tries for 90%: about one craft in ten takes longer than that. The figures hold only if each try starts from the same item, so add the cost of getting back there.
