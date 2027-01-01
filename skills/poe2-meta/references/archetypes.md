# What makes each ascendancy work

Patch 1.0. The engines behind the common builds, from item and passive text; *(inferred)* marks a reason the text does not spell out. These pieces were common together on the ladder in late December 2026. **For how common they are now, read the live page** (step 1 of the skill).

## Contents
Across everyone · Duelist · Shadow · Monk · Ranger · Huntress · Mercenary · Warrior · Witch · Sorceress · Druid

## Across everyone

| Pattern | Why |
|---|---|
| Heart of the Well (jewel) | Four chosen desecrated modifiers on one jewel |
| Pale Sovereign's Demand (jewel) | Grants affinities; look each up with `--kind affinity` |
| Giant's Blood | Two two-handers, or one with a shield |
| Iron Reflexes | Lets armour builds use evasion gear and auras |
| Berserk, War Banner | Rage effect; attack aura |
| Wind Dancer, Ghost Dance | More evasion until hit; energy shield from evasion after a hit |
| Nascent Hope (charm) | Being frozen starts energy shield recharge |
| Magnified Area II | Clear speed, invisible in single-target numbers |
| Anoints: Bestial Rage, Honed Blade, Zarokh's Gift, Gigantic Following | Rage per hit; 50% increased hit damage to rares and uniques; a jewel socket; minions |

Most characters are not crit builds. Crit is now something a specific source gives you, not a default.

## Duelist

**Master at Arms.** Engage, Eviscerate, Sandblast; Greentusk, dual two-handed swords, Giant's Blood.
- The loop: **Greentusk in the off-hand makes Engage apply Parried**. Engage consumes Parried for 3 Frenzy Charges, and Eviscerate spends them for 3 strikes each. Every Engage sets up the next one.
- Sandblast charges from Glory gained by hitting, so the strikes pay for the area damage.
- Blood of the Arena leeches from Blood Loss; Berserk with Rage III; anoint Bestial Rage.
- Needs: Greentusk, attributes for tripled requirements, a second big sword.

**Knight.** Squire support, banners and links. See [squire.md](squire.md). Two where the Knight hits [guides]:
- **Charged Slash and Eviscerate**: hold Bloodied Blade for Ready Stance, then Charged Slash spins and throws chaining lightning. The Squire uses Engage with Greentusk in the off hand for Frenzy Charges, and Lochtonial Caress on him shares them with you to spend on Eviscerate. Charge Inhibitor on Bloodied Blade keeps it from eating them.
- **Sandblast**: the Squire wears Doryani's Prototype, which gives enemies near him his own low lightning resistance. Karui Standard drops earthen protrusions from placed banners, and a warcry (his Intimidate) shatters them for single target.

## Shadow

**Infiltrator.** Blazing Vortex, Gas Arrow, Frost Bomb; The Flame of Hope, Beira's Anguish, Nascent Hope.
- **Vortex copies projectiles shot into it, 7 at a time**, and copies can be copied by the next Vortex.
- Remnants of Kalguur with Cadigan's Forge: body armour becomes Runic Ward, topped up by kills.
- A second style: Whirling Blades to apply impales, Ravenous Swarm to extract them ([Waggle](https://www.youtube.com/watch?v=4Ax-NBZk_wE)). The Bloodmark that triggers Engulf In Darkness on chaos hits feeds its Darkness.
- Expert Planning gives cooldown skills an extra use. Arcane Archery appears with bow and wand together.

- **Freezing Trap** [guide]: drop traps out of Shroud, then Concussive Trap shatters the frozen ones. Dart Traps add poison and maim whenever a hazard detonates. The guide reports Concussive Trap missing several endgame bosses in 1.0.1, so check that first.

**Assassin.** Shroud, Bloodstalker, dual daggers. Darkness spent by ambushing attacks; Into the Shadows for stealth with guaranteed deflects; Prospero's Coins from bosses; Ghost Dance.
- Eclipse needs full Glory and then burns Darkness. **Rage pushes Darkness out**, so leave Rage off gear and tree unless Inner Rage makes it from spent Darkness ([Zizaran's build](https://www.youtube.com/watch?v=OnQTm3eenUs) learned it the hard way).
- Keeping Eclipse up: it drains 7 Darkness a second after the first 3, twice that a second later, and gains are cut by 80%. Dark Fortune and Grim Bargain add 3 a second each; with both, one player reports about 80% uptime in maps ([video](https://www.youtube.com/watch?v=rvEY1J6qD64)).
- **Single target is Shadow Assault with extra Shades**, not Blade of Night, which is weak outside an ambush. Shades made before the boss appears still count. Clear needs one-hit kills, since a kill resets Shroud, so the weapon comes first (same video).
- A Reckoner Jacket gives Tailwind each time you enter stealth, which Shroud resets do constantly.
- **Prospero's Coins copy lines of other ascendancies**, two at a time. List them with `pob.py mods TEXT --file ModAssassinCoin.lua`. Ones that change a build: Final Strikes twice in a row, Strikes deal Splash Damage, Empowered Attacks impale, 40 to 50% chance to ignore physical damage reduction, Hulking Form.
- Shroud can be used during another skill, so start the slow attack first, then Shroud ([Waggle](https://www.youtube.com/watch?v=XmoJVtDoZ8c)).

## Monk

**Acolyte of Chayula.** Into the Breach, Lucid Dreaming, Chayula's Gift.
- **Flames of Chayula spawn by themselves; Lucid Dreaming makes them 50% stronger and easier to reach.** Remnant supports multiply that.
- Chayula's Gift doubles chaos resistance and moves 20% of physical to chaos.
- A second style: Herald of Chayula fed by many small attack hits ([jungroan](https://www.youtube.com/watch?v=4z_gFRkc6FI)); why it works is in `interactions.md` of `poe2-mechanics`.
- Weapon hardly matters to the engine: daggers, bow and wand all appear. Withering Disintegration for chaos *hits*.

**Martial Artist.** Hollow Focus, Charged Staff, Tempest Bell, usually a quarterstaff. Way of the Stonefist upgrades glove modifiers; Runic Meridians adds rune sockets on the body. Chaos Inoculation is one of the main defences.

**Invoker.** Elemental Expression, several Heralds, Trinity, Hinekora's Sight (inevitable crits, which trigger Elemental Expression and Sunder my Enemies ignoring positive resistances). Lead me through Grace turns body armour into Spirit for the Heralds.

## Ranger

**Deadeye.** Blazing Vortex, Ice Shot, Freezing Mark, Snipe, Barrage; The Flame of Hope, Mirage Deadeye, Point Blank.
- Same Vortex copying as Infiltrator, plus one more projectile (Endless Munitions) and mirages firing too. The Flame of Hope carries Avatar of Fire, so ice skills are likely fired from the other weapon set. *(inferred)*

**Pathfinder.** Poison bows: Gas Arrow, Poisonburst Arrow, Herald of Plague. Overwhelming Toxicity doubles the poison limit for half the duration, so hit rate matters. Relentless Pursuit ignores slows.

## Huntress

**Ritualist.** Third ring, 25% stronger rings and amulet, Queen's Procession, Gloomform, Nightscale. A gear-driven class: every good ring counts three times. Weapons vary, two-handed mace with shield or sceptre leading.

- **Thorns** [guide]: Prized Pain gives melee hits up to 25% chance to also deal your Thorns damage. Three of them (Unfurled Finger adds the ring slot) with Mystic Attunement's 25% reach 94%. Use skills that hit often, such as Volcanic Fissure and Sandblast. It needs the rings, so level as something else.

**Spirit Walker.** Companions: Wild Protector, Zekoa the Headcrusher (a tamed unique beast), Azmerian Wolf; Treefingers, The Hammer of Faith, Sylvan's Effigy.
- **The Mórrigan's Balance gives companions 60% of your main-hand damage**, so players carry the hardest-hitting two-handed mace they can. Treefingers waives its Strength requirement and leaves a hand for the sceptre, which removes the companion limit. The clearest engine on the ladder.

**Amazon.** Accuracy converts: excess hit chance to crit, weapon accuracy to physical damage. Predatory Instinct 25% more against Open Weaknesses. Lightning Spear, Storm Lance.

## Mercenary

**Gemling Legionnaire.** Oil Grenade, Incendiary Shot, crossbow. **Oil gives exposure and 200% more Flammability; Incendiary Shot lights it.** Ignite III, Searing Flame III. Implanted Gems adds levels by attribute; Virtuous Barrier rewards many skills of varied attributes.

**Tactician.** Auras at half reservation (A Solid Plan): War, Defiance and Dread Banner, Berserk, Trinity, often with The Fallen Formation. Widest weapon spread of any class. Three banners with Inspiring Leader can cover most elemental resistance, and a hand-planted War Banner with Subjugation turns armour into exposure (`interactions.md` in `poe2-mechanics`). Polish That Gear turns armour into deflection.

- **Stormblast Bolts** [guide]: stick bolts around the boss, then set them off with one detonator, such as a mirage's Explosive Shot; Galvanic Rounds clear. Right Where We Want Them makes projectile damage pin, and **stops pinned enemies acting at all**. Deadeye plays the same skills.

**Witchhunter.** Fragmentation Rounds with Permafrost Bolts: one freezes, the other profits from it. Sorcery Ward with Ceremonial Ablution makes a rebuilding shield against every hit type, but halves armour and evasion.

## Warrior

**Titan.** Slams: Sunder, Earthshatter, Infernal Cry, Herald of Ash. Hulking Form raises small passives by half, so trees full of small nodes suit it. Chernobog's Pillar turns block into fire damage. Blood Magic is common.
- **Fissures and aftershocks multiply.** Earthbreaker is 35% surpassing chance for an aftershock; Devastation, Splitting Ground and Clawed Hammer add 30, 20 and 15% for another fissure. Surpassing chance keeps counting past 100%.
- **Shield Wall** [guides, also Warbringer]: the wall explodes when your slam, warcry or Shield Charge breaks it, for 100% more damage, and its damage comes from armour on the shield. Ahn's Citadel turns the wall into a fissure, which Kaom's Madness then multiplies.
- Earthshatter for rares and bosses, Sunder for clear ([Palsteron](https://www.youtube.com/watch?v=jQqzPKIVfio)). While levelling: Rolling Slam and Boneshatter, then Sunder ([imexile](https://www.youtube.com/watch?v=eMjwcaMdCJA)).

**Smith of Kitava.** Normal body armour, required by Smith's Masterwork, with every defence granted through it. Oro's Sacrifice, two-handed sword with shield, Avatar of Fire. Stack fire resistance; Coal Stoker shares half with cold and lightning.

**Warbringer.** Warcries without cooldown cost, corpse explosions, Shield Wall. Anvil's Weight and Imploding Impacts break armour below zero, raising *all* hit damage taken.

## Witch

**Infernalist.** Two families: casters with Archmage, Eldritch Battery and Mind Over Matter; and minions with sceptre and shield. Beidat nodes reserve a third of life each for Spirit, mana or energy shield, so life is a currency here.
- Fire casters: Pyromantic Pact with Archmage on a large mana pool, Lundara's Gale on a storm for the hits ([Palsteron](https://www.youtube.com/watch?v=64PzrjWURIQ)).

- **Minion army** [guides; also Lich, Shaman, Chayula]: Raging Spirits and Skeletal Arsonists while leveling, then **spectres**: Vaal Guard for its grenades, later Bladelash Transcendent. Pain Offering, Elemental Weakness and plus-level gear for all minions scale every one of them. Beidat's Will and reservation efficiency buy more bodies. A Lich adds Necromantic Conduit, which gives minions near you Unholy Might.

**Blood Mage.** Dark Consequences, Archmage, The Vertex. **Sunder the Flesh sets spell base crit to 15%**, making crit cheap; Vitality Siphon leeches 20% of spell damage. Crimson Power turns body armour energy shield into life. The Vertex drops gem attribute requirements.

**Lich.** Curses and chaos: Despair, Blasphemy, Withering Presence, Contagion with Essence Drain, Dark Effigy. Eternal Life freezes life while energy shield holds, so Convalescence is the panic button. The phylactery doubles a good rare jewel.
- **Essence Drain** [guide]: Contagion first, then Essence Drain, and the debuffs spread on death. Almost all its damage is the debuff, so use `Main("Essence Drain", 1, 2)` in the lab. Curse from weapon set II with its own curse passives. Eldritch Empowerment is 30% more spell damage for 5% of energy shield per cast, so it needs recharge. Soulless Form lets 10% of damage bypass energy shield, and with Eternal Life that share does nothing.

**Abyssal Lich.** Rarely played. Same shell, more plants: Entangle and Thrashing Vines.

## Sorceress

**Stormweaver.** Frost Bomb, Comet, Cast on Elemental Ailment, Mana Remnants. Refracted Infusion turns each infusion into two; Storm's Recollection makes remnants reappear. Shaper of Storms lets any damage shock. Elemental Equilibrium turns Frost Bomb's cold infusion into fire. Staff, anoint Dominion to keep Archon buffs running.

**Chronomancer.** Curse and slow control, Sigil of Power, Comet and Ice Nova. Phased Form 30% less damage now, paid 4 s later. Whispers of Doom.

**Disciple of Varashta.** Energy shield casters: Chaos Inoculation, The Fourth Teaching (recharge a second sooner), staff with focus, since only it allows both.

## Druid

**Shaman.** Elemental damage reduction by adaptation, Bonded rune and idol bonuses, 40 Spirit per empty charm slot. Radiance, Flameblast and Thunderstorm, or Rage-scaled spells through Druidic Champion.

- **Walking Calamity** [guide]: Rage gained while already at maximum Rage becomes Glory, and 50 Glory starts a long meteor shower that runs only in Bear form. Reactive Growth with Avatar of Evolution handles defence.
- **Tornado** [guide]: Lundara's Gale makes storm skills fire twisters for their whole duration; cooldown recovery makes it faster.

**Oracle.** Lunar Assault freezes in Werewolf form and Shred finishes [guide]. Entwined Realities takes passives near a keystone without a path to them. Forced Outcome (inevitable crits) with Cast on Critical: every hit crits, so every hit feeds the trigger. Plants: Entangle, Thrashing Vines. The Lesser Harm makes enemy damage rolls unlucky.
