# Changelog

## 1.1 — custom guns, Pack-a-Punch and stacking gun mods

Compared with 1.0. Two downloads now:
- **Chaos Gun Game** (`mod/chaos_gun_game`): everything below, needs the included `mod.ff`, `mod.all.sabl` and `mod.all.sabs`.
- **Chaos Gun Game (Classic)** (`mod/chaos_gun_game_classic`): the same mod with **no custom guns** and no `mod.ff` (stock weapons only).

### New: custom guns (full version only)
All six are in the random gun pool, each with its own textures, class-menu picture and a gun-bash melee.

| Gun | Type | Highlights |
|---|---|---|
| **Carcano M91/38** | Sniper (bolt action) | WW2 cavalry carbine. Custom-made model and animations: clip reload from empty, one-at-a-time top-ups, bolt cycling, empty clip ping. Recorded real gunshot and bolt sounds. 1-shot headshot, 2-shot chest, 3-shot legs. Suppressed version with its own sound. |
| **Ray Gun** | Pistol (Zombies) | Exploding green bolts with no damage drop-off: 2 hits to kill (direct hit + blast). 20-round mag. Akimbo, custom melee, sounds made from Zombies recordings. |
| **Olympia** | Shotgun (Zombies) | Double barrel. Normal reload is one shell at a time; **Fast Mag** loads both shells together with a custom animation. **Double Trigger** attachment fires both barrels at once (two blasts, one above the other). |
| **M1911** | Pistol (Zombies) | .45, 3 hits up close, 1.5x headshots. |
| **Barrett M82A1** | Sniper (Zombies) | .50 cal semi-auto, one-shot chest kills. Very wide hip-fire spread and heavy recoil. |
| **Python** | Pistol (Zombies) | .357 revolver, hold the trigger to keep firing. One-at-a-time reload that shows the loaded rounds turning in the cylinder; **Fast Mag** = speed loader (all 6 at once). **Fan Fire** attachment: gunslinger-style fanning from the hip (no aiming down sights), custom animation. Akimbo. |

- Custom guns use fixed, crash-tested attachment builds (exactly 3 attachments) so unusual combos can't crash the game.
- Double Trigger and Fan Fire work with every other attachment except akimbo.

### New: Pack-a-Punch
- The Pack-a-Punch machine drops onto the map at the start of the match, always somewhere players can reach (a spawn point near the middle).
- Press **Use** at it: your gun gets a custom mod it doesn't have yet (**75% good, 25% evil**). If your gun already has every mod, nothing happens.
- After it's used it flies away and lands somewhere else 30 seconds later.
- Shown on the minimap and with a floating on-screen marker (visible through walls).

### Gun mods: more of them, and they stack
- Chance raised from **25% to 75%**, and mods now **stack**: after one is rolled, there's another 75% chance of another, and so on.
- New **good** mods: **Barrel Choke** (more range), **Stabilizer** (less sway), **Grippy** (25% less recoil). (Explosive Rounds and Vampire are still in.)
- New **evil** mods (shown in red): **Un-extended Mag** (half the mag), **Loudener** (louder, more kick), **Heavy** (move slower), **Full Rubber Jacket** (25% less damage), **Slippery** (takes longer to raise).
- Mods only change when you move to the next gun, not when you die.

### Care packages
- Open in **1 second** (was 1.5) with a progress bar and "Opening care package..." text.
- New reward: **Good Modifier** (a good gun mod you don't have yet).
- More rewards: Fast Reload, Invisible, Immortal, Unlimited Stamina, and two traps (a blast or a mortar strike).
- They now land near the **middle of the map**, and show on everyone's **minimap** until opened.

### Events
- New: **Unlimited Lethals** (a new random lethal after every throw) and **Damn Its Got Some Kick!** (huge recoil).
- Mortar strikes and supply drops land near the middle of the map.
- Unlimited Lethals now gives you a lethal the moment it starts (previously only after respawning).

### HUD
- Hold **TAB** (scoreboard) to see your perks and everything on your gun: attachments plus custom mods (good in green, evil in red).

### Other changes
- Attachments per gun now max out at **4** by default (`cgg_maxatt 4`, was unlimited) to stop crashes from very long weapon names.
- The final gun is always the Ballistic Knife (unchanged, double-checked).
- Performance: the background checks for mods, reload fixes and spawn points do much less work (noticeable in full lobbies with bots).
- `cgg_modchance` default is now 75.

## 1.0 — first release
- Random 20-gun ladder (19 random guns + Ballistic Knife), new every match
- Random legal attachment builds per player (3+ attachments, no upper limit, one optic max)
- Gun mods: Explosive Rounds and Vampire (25% chance per build)
- 3 random perks per player for the whole match
- Care packages at match start and every 60 seconds (skip a gun, new attachments, bonus perk, random grenade)
- Roulette wheel every 3 minutes: Juggernaut, Marked, Mulligan, BOOM, Sticks And Stones
- 9 random events that come 10% faster each time (minimum 30 seconds)
- Kill-streak callouts
- Optional bots in Gun Game
- Every setting adjustable from the in-game console (`cgg_*`)
