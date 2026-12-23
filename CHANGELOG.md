# Changelog

## 1.3 - Leroy, legendary mods and host switches

- **New event: Leroy.** He wanders, charges anyone he sees and kills on touch. Kill him for a bonus perk and 3 care package buffs.
- **Zombie Horde:** zombies have claws, no longer attack each other, and head for players.
- **Hellhounds:** bodies disappear after they die.
- **New gun mods:** Knockback, Cleanse, Mystery, Blood Bullets, Un-Select Fire, Uncomfortable.
- **Legendary mods** (Pack-a-Punch only, rare): Homing Rounds, Rocket Shots, Tri Barrel.
- **Ray Gun** can roll Burstfire and Spreadshot, and one-shots zombies and hellhounds.
- **Vampire** heals more. **New perk:** Turtle (riot shield).
- **Final gun:** adds Marked (you show on the map).
- **Roulette wheel:** BOOM takes a quarter of the lobby; Juggernaut is rarer; no quick repeats.
- **Events:** the first now comes at 90 seconds; recent events are not repeated.
- **Host switches:** turn off modifiers, bots, dogs, Leroy or the evil final gun (see Settings in the README).
- Extra duplicate guns are removed automatically.

## 1.2 updated download (fixes)

- **Full version:** replaced `mod.ff`, which differed by one byte from the host's working copy and is the suspected cause of black screens and mod mismatch errors.
- **Unlimited Lethals** now gives a new lethal after you respawn.
- **"overflow" crash:** TAB now prints your perks, attachments and gun mods as messages instead of on-screen columns.

- **Zombie Horde:** zombies keep only their knife, kill in 3 hits, have one life, and bots that join late are counted. Full version: zombie heads.
- **Hellhounds:** 2 per player, 8 at most.

- **New gun mods:** Burstfire and Spreadshot (Ballistic Knife), Double Trouble (SMAW, RPG).
- **New ending:** the Ballistic Knife is now second to last. The final gun has no attachments and every evil mod.
- **Care package scorestreaks** are saved: crouch and hold Use to call one in.
- **Gun mod chances** can be set per mod. Explosive, Uranium, Full Rubber Jacket and Loudener are rarer.
- **Hellhounds** look like Zombies hellhounds (full version).

Host and friends should all download again.

## 1.2 — Zombies, Hellhounds and a calmer server

Compared with 1.1. Same two downloads: **Chaos Gun Game** (with the custom guns and `mod.ff`) and **Chaos Gun Game (Classic)** (stock weapons only). Everyone in a lobby needs the same version: scripts run on the host, but the full version's `mod.ff` has to match.

### Fixes
- **Server crash fixed: "G_FindConfigstringIndex: overflow".** Holding TAB built a new on-screen sentence every time, and the server ran out of room for text and disconnected everyone. The TAB panel now shows one name per line in three columns (Perks, Attachments, Gun mods), so the same names are reused.
- **TAB shows every mod** on your gun, not just the first few.
- **Explosive Rounds work again**, and now show a small explosion where each bullet lands.
- **Un-extended Mag no longer loops reloads forever** on guns that load one round at a time (Carcano, Python, Olympia).
- **Bots no longer lose their gun** after getting a kill.
- **Map markers work** for Marked, kill-streak callouts, mortar strikes, care packages and Pack-a-Punch.
- **Care packages and mortars land all over the map**, not just in a few spots.
- **Sticks And Stones** now gives 2 tomahawks right away and empties everyone's reserve ammo.
- Staminup ending (or the stamina care package running out) no longer takes away a Lung Extensions player's sprint.

### New events (15 in total)
| Event | Lasts | Effect |
|---|---|---|
| **Humiliated** | 30 s | Humiliations knock you back 2 guns |
| **Zombie Horde** | rest of the match | Up to 20 knife-only zombie bots join (only as many as fit on the server). They're fast and sprint forever, and the fewer that fit, the more health each has (60 to 600). Dying to one is a humiliation; killing one doesn't move you up. Once per match; if no zombie fits, a different event is picked |
| **Hellhounds** | until killed | 10 AI attack dogs (the scorestreak dogs) spawn and hunt everyone. A hound kill is half a humiliation: every 2nd hound death knocks you back a gun |
| **Elasticity** | 30 s | Bodies get launched hard in the direction they were shot |

### Event changes
- **Event timer:** a countdown just above your score shows each running event and how long it has left.
- The event title shows higher up on the screen.
- The first event comes after **60 seconds** (was 2 minutes).
- **Leave A Gift:** 90 seconds (was 3 minutes).
- **Headshot223:** 20 seconds (was 1 minute), and explosives can kill too.
- **Supply Drops:** all 10 crates drop within 30 seconds (was 2 minutes).
- **Clankers!!!:** up to 4 bots for 1 minute, never over the server's player limit (was 1 bot for the rest of the match). If the server is full, a different event happens.
- **Watch The Skies:** a strike every 8 seconds (was 15), spread around the map; only the first one is announced.
- **Lightning Rounds:** Tranzit's electric trap and shock effects (full version).

### Gun mods
- New good mod: **Uranium Tipped**. Every hit poisons the target for 1 damage a second for 10 seconds, and poisons stack. Poison kills count as kills with your gun.
- A gun now rolls **at most 2 custom mods** (Pack-a-Punch and care packages can still add more).
- Mods you had on your previous gun are much less likely to come up again.
- **Pack-a-Punch** gives **2 mods** when your gun has room for them.

### Perks
- New custom perk: **Lung Extensions** (unlimited stamina). If you have it and get unlimited stamina again from Staminup or a care package, you run **20% faster** instead.

### Care packages
- New rewards: a **Scorestreak** that goes off right away (UAV, Counter-UAV, Orbital VSAT, EMP Systems or Swarm; Gun Game would wipe a held one on your next gun) and **4 Grenades** (one random lethal you can throw 4 times).
- **Every reward's chance can be changed** with the `cgg_crate_*` settings (see the README). New defaults: Skip A Gun is rarer (3.7%); Fast Reload, Unlimited Stamina and Good Modifier are the most common.
- Unopened crates disappear after **40 seconds** (was 90) and stay marked on the map until then.

### Custom guns (full version)
- **Ray Gun** hits harder: 35 per direct hit, plus a blast of 55 to 25 damage around the impact.
- **Barrett M82A1** is pinpoint accurate when scoped (hip fire is still wild).

### Callouts
- Kill-streak callouts say **CAUTION** and trigger at 5 kills and again at 10.

### Settings
| Setting | 1.1 default | 1.2 default |
|---|---|---|
| `cgg_minatt` | 3 | **1** |
| `cgg_eventinterval` | 120 | **60** |
| `cgg_cratelife` | 90 | **40** |
| `cgg_crate_skip` … `cgg_crate_mortar` | new | see README |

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
