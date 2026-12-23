# Chaos Gun Game

A **Black Ops II** multiplayer mod for **[Plutonium](https://plutonium.pw/)** that turns Gun Game into chaos: random guns, random attachment builds for every player, random perks, care packages, a roulette wheel and escalating random events.

> Only changes **Gun Game**. Every other mode plays normally, even with the mod loaded.

**Website:** https://akkingstudio.github.io/ChaosGunGame-BO2/

---

> **New in 1.3:** Leroy, legendary gun mods, six more gun mods, the Turtle perk, host switches, and Zombie Horde and Hellhound upgrades. See the **[full change list](CHANGELOG.md)**.

---

## Auto updater

Windows: download [Play-Chaos-Gun-Game.bat](Play-Chaos-Gun-Game.bat), close the game and double-click it. It installs the newest Full version from the latest release, keeps your previous copy as `chaos_gun_game_old`, then opens Plutonium.

## Features

### Custom guns (full version)
Carcano M91/38, Ray Gun, Olympia, M1911, Barrett M82A1 and Python join the random gun pool, with their own animations, sounds and special attachments (**Double Trigger** on the Olympia, **Fan Fire** on the Python). Want stock weapons only? Use **Chaos Gun Game (Classic)**.

### Pack-a-Punch
Drops onto the map at the start of the match (shown on the minimap and on screen). Press **Use** to give your gun up to 2 random custom mods it doesn't have (each 75% good, 25% evil). It then flies away and lands somewhere new 30 seconds later.

### Hold TAB
Prints your perks, attachments and every custom mod on your gun as on-screen messages.

### Random guns
- Every match picks **19 random guns** from the whole game: pistols, SMGs, assault rifles, shotguns, LMGs, snipers, launchers and the crossbow.
- The second to last gun is the **Ballistic Knife**. The **final gun is the evil one**: any gun except a launcher, with no attachments and every evil mod.
- A new ladder is rolled every time a match starts.

### Random attachment builds
- Every player gets **their own random build** for every gun: **1 to 4 attachments** by default (see `cgg_minatt` / `cgg_maxatt`).
- Builds are always **legal**: only attachments that gun can use, at most one optic, and no conflicting fire modes, so nothing can crash the game.
- The mod tries to give **every player a different build** on the same gun.
- Your build stays the same if you die, and changes only when you move to the next gun.
- **Gun mods:** a 75% chance of a custom mod, and a second 75% roll for another (at most 2 per gun; Pack-a-Punch and care packages can add more). Mods you had on your last gun are less likely to come up again.
  - Good: **Explosive Rounds** (a small explosion where bullets land), **Vampire** (hits heal you), **Barrel Choke** (more range), **Stabilizer** (less sway), **Grippy** (less recoil), **Uranium Tipped** (every hit poisons for 1 damage a second for 10 seconds, stacking)
  - Neutral: **Knockback II** (bodies fly on a kill), **Cleanse** (removes itself and 2 other mods), **Mystery** (hides mod names), **Blood Bullets** (35% more damage, each shot costs 1 health)
  - Evil (red): **Un-extended Mag**, **Loudener**, **Heavy**, **Full Rubber Jacket**, **Slippery**, **Un-Select Fire** (one shot per trigger pull, automatic guns only), **Uncomfortable** (snipers shake while aiming), **Marked** (final gun only)
  - Legendary (Pack-a-Punch only, 1% chance): **Homing Rounds**, **Rocket Shots**, **Tri Barrel**
  - Gun-only: **Burstfire** (Ballistic Knife, 3 knives in a row), **Spreadshot** (Ballistic Knife, 3 knives fanned out). The Ray Gun can roll both too, **Double Trouble** (SMAW and RPG, a second rocket)
  - Explosive Rounds, Uranium Tipped, Full Rubber Jacket and Loudener are rarer than the rest

### Perks
- Every player gets **3 random perks** for the whole match.
- Custom perk **Turtle**: you also get a riot shield.
- Custom perk **Lung Extensions**: unlimited stamina. If you'd get unlimited stamina again (Staminup event or a care package), you run 20% faster instead.

### Care packages
- One drops **at the start of the match** and then **every 60 seconds**.
- They land around the map and are marked on the minimap and on screen. Hold **Use** next to one for 1 second to open it. Unopened crates disappear after 40 seconds.
- Rewards and their default chances (change them with the `cgg_crate_*` settings: the numbers are weights, 0 = never):

| Reward | Chance | Setting (default) |
|---|---|---|
| **Skip A Gun** (never onto the final weapon) | 3.7% | `cgg_crate_skip 6` |
| **New Attachments** for your current gun | 8.7% | `cgg_crate_reroll 14` |
| **Bonus Perk** until you die | 8.7% | `cgg_crate_perk 14` |
| **Grenade** (one random lethal or tactical) | 9.3% | `cgg_crate_grenade 15` |
| **4 Grenades** (one random lethal, thrown 4 times) | 6.2% | `cgg_crate_grenades4 10` |
| **Fast Reload** for 30 seconds | 11.2% | `cgg_crate_fastreload 18` |
| **Invisible** for 20 seconds | 6.2% | `cgg_crate_invisible 10` |
| **Immortal** for 10 seconds | 6.2% | `cgg_crate_immortal 10` |
| **Unlimited Stamina** for 30 seconds | 10.6% | `cgg_crate_stamina 17` |
| **Good Modifier** (a good gun mod you don't have) | 10.6% | `cgg_crate_goodmod 17` |
| **Scorestreak**, saved until you crouch and hold Use: UAV, Counter-UAV, Orbital VSAT, EMP Systems or Swarm | 6.2% | `cgg_crate_streak 10` |
| **Trap: BOOM** (the crate blows up) | 6.2% | `cgg_crate_boom 10` |
| **Trap: Mortars** (a mortar lands on you) | 6.2% | `cgg_crate_mortar 10` |

### Roulette wheel (every 3 minutes)

| Result | Effect |
|---|---|
| **Juggernaut** | The player in last place gets **30x health** until they die |
| **Marked** | The player in first place shows on everyone's minimap for 30 seconds |
| **Mulligan** | Everyone gets new attachments and new perks |
| **BOOM** | A quarter of the lobby explodes, rounded down, at least 1 (doesn't knock anyone down a gun) |
| **Sticks And Stones** | No reserve ammo for 20 seconds, everyone gets 2 tomahawks that kill in one hit. **Tomahawk kills humiliate** |

### Random events
The first event fires at **1:30**, and the last 3 events can't repeat. After that, each event comes **10% sooner** than the last, down to one every **30 seconds**.

| Event | Lasts | Effect |
|---|---|---|
| **Leave A Gift** | 90 s | Every player who dies drops a live grenade |
| **Staminup** | 2 min | Unlimited sprint for everyone |
| **Headshot223** | 20 s | Only headshots do damage (knives and explosives still kill) |
| **Supply Drops** | 30 s | 10 extra care packages rain down |
| **Clankers!!!** | 1 min | Up to 4 bots join (only as many as the server has room for) |
| **Watch The Skies** | 2 min | A mortar strike every 8 seconds, anywhere on the map (target shown on the minimap) |
| **Rocket Rifle** | 10 s | Every shot also fires a rocket |
| **One Shot** | 10 s | Every bullet kills in one hit |
| **Lightning Rounds** | 30 s | Every hit zaps players standing near the target (with the Tranzit lightning effects in the full version) |
| **Unlimited Lethals** | 30 s | A new random lethal after every throw |
| **Damn Its Got Some Kick!** | 30 s | Recoil is 10x stronger |
| **Humiliated** | 30 s | Humiliations knock you back 2 guns |
| **Zombie Horde** | rest of match | Up to 20 knife-only zombie bots join, the fewer that fit the tougher they are. 3 hits kill you, and each zombie has one life. Once per match |
| **Hellhounds** | until killed | 2 attack dogs per player (8 at most) hunt everyone. Every 2nd hound death knocks you back a gun |
| **Leroy** | about 1 min | He charges anyone he sees and kills on touch. Kill him for a bonus perk and 3 buffs |
| **Elasticity** | 30 s | Bodies go flying |

A timer under the event shows how long it has left.

### Callouts
Get a **5-kill streak** (and again at 10) and everyone sees **CAUTION** with your name, and you're pinged on the minimap for 10 seconds.

### Bots
BO2 normally doesn't allow bots in Gun Game. This mod can add them (off by default, see settings).

---

## Install

1. Download the latest version from **[Releases](https://github.com/AKkingStudio/ChaosGunGame-BO2/releases/latest)** (or **Code → Download ZIP**).
2. Open the ZIP and copy **one** of these folders:
   - **`mod/chaos_gun_game`**: full version with the custom guns (keep `mod.ff`, `mod.all.sabl` and `mod.all.sabs` inside it)
   - **`mod/chaos_gun_game_classic`**: stock weapons only

   into:
   ```
   %localappdata%\Plutonium\storage\t6\mods\
   ```
   (Press **Win + R**, paste that path, press Enter.) You should end up with:
   ```
   ...\Plutonium\storage\t6\mods\chaos_gun_game\mod.json
   ...\Plutonium\storage\t6\mods\chaos_gun_game\scripts\mp\chaos_gun_game.gsc
   ```
3. Start Plutonium Black Ops II multiplayer, open **Mods** and pick **Chaos Gun Game**.
4. Start a private match and set the game mode to **Gun Game**.

To turn the mod off, just load no mod (or a different one) from the Mods menu.

---

## Settings

Change any setting in-game: open the console with the **`~`** key, type the command, press Enter, then start (or restart) a match. `seta` saves the value for next time.

| Command | Default | What it does |
|---|---|---|
| `seta cgg_bots 0` | 0 | Number of bots (0 to 17) |
| `seta cgg_botdiff 1` | 1 | Bot difficulty: 0 easy, 1 normal, 2 hard, 3 veteran |
| `seta cgg_randomguns 1` | 1 | 1 = random guns, 0 = normal Gun Game list |
| `seta cgg_guncount 20` | 20 | Number of guns in the ladder (including the final weapon) |
| `seta cgg_minatt 1` | 1 | Fewest attachments per gun |
| `seta cgg_maxatt 4` | 4 | Most attachments per gun (0 = no limit, may crash) |
| `seta cgg_unique 1` | 1 | 1 = try to give every player a different build |
| `seta cgg_mod_vampire 10` | 10 (4 for explosive, uranium, rubber, loud) | How often each mod is picked, 0 = never. Names: explosive, vampire, choke, stabilizer, grippy, uranium, halfmag, loud, heavy, rubber, slippery |
| `seta cgg_mod_burst 75` | 75 | % chance of a gun-only mod: burst, spread, double |
| `seta cgg_modchance 75` | 75 | % chance of a custom gun mod, rolled again for each extra (stacking) |
| `seta cgg_perks 3` | 3 | Random perks per player |
| `seta cgg_cratestart 1` | 1 | 1 = care package at the start of the match |
| `seta cgg_crateinterval 60` | 60 | Seconds between care packages |
| `seta cgg_cratelife 40` | 40 | Seconds before an unopened care package disappears |
| `seta cgg_crate_skip 6` (etc.) | see above | Care package reward chances (weights, 0 = never) |
| `seta cgg_roulette 1` | 1 | 1 = roulette wheel on |
| `seta cgg_rouletteinterval 180` | 180 | Seconds between roulette spins |
| `seta cgg_events 1` | 1 | 1 = random events on |
| `seta cgg_eventinterval 90` | 90 | Seconds before the first event |
| `seta cgg_eventspeedup 10` | 10 | Each next event comes this % sooner (0 = no speed-up) |
| `seta cgg_allow_finalgun 1` | 1 | 1 = the extra penalty gun comes last, 0 = the Ballistic Knife is last |
| `seta cgg_allow_mods 1` | 1 | All gun modifiers: 1 = on, 0 = off |
| `seta cgg_allow_goodmods 1` | 1 | Good modifiers: 1 = on, 0 = off |
| `seta cgg_allow_evilmods 1` | 1 | Evil modifiers: 1 = on, 0 = off |
| `seta cgg_allow_legendary 1` | 1 | Legendary modifiers: 1 = on, 0 = off |
| `seta cgg_allow_bots 1` | 1 | Bots (Clankers, Zombie Horde, lobby bots): 1 = on, 0 = off |
| `seta cgg_allow_dogs 1` | 1 | Hellhounds: 1 = on, 0 = off |
| `seta cgg_allow_leroy 1` | 1 | Leroy: 1 = on, 0 = off |
| `seta cgg_eventmin 30` | 30 | Shortest gap between events (seconds) |
| `seta cgg_calloutstreak 5` | 5 | Kill streak that triggers a callout (0 = off) |
| `seta cgg_announce 1` | 1 | 1 = show "Your build" / perk messages |
| `seta cgg_debug 0` | 0 | 1 = write troubleshooting notes to `games_mp.log` |

---

## Troubleshooting

- **Nothing changed in Gun Game:** make sure **Chaos Gun Game** is selected in the Mods menu and the folder is at `...\storage\t6\mods\chaos_gun_game\`.
- **Something seems wrong:** set `seta cgg_debug 1`, play a match, and include `...\storage\t6\mods\chaos_gun_game\games_mp.log` when you open an [issue](https://github.com/AKkingStudio/ChaosGunGame-BO2/issues).
- **Crash with lots of attachments:** keep `cgg_maxatt` at 4 (the default). Very long builds can crash BO2.
- **Custom guns missing / crash on start:** use the full version folder with `mod.ff`, `mod.all.sabl` and `mod.all.sabs` next to `mod.json`, or switch to Classic.

## Known limitations

- Bots don't open care packages.
- Right after a kill, the plain gun shows for a split second before your build replaces it.

---

## License

Chaos Gun Game is free software under the **[GNU General Public License v3.0](LICENSE)**. You may use, change and share it, but versions you share must stay open source under the same license.

Black Ops II is © Activision / Treyarch. This is an unofficial fan mod and is not affiliated with or endorsed by Activision, Treyarch or Plutonium.

## Credits

- Made by **AKkingStudio**
- Built for [Plutonium T6](https://plutonium.pw/)
- Thanks to [OpenAssetTools](https://github.com/Laupetin/OpenAssetTools) and the [plutoniummod t6-scripts dump](https://github.com/plutoniummod/t6-scripts) for documenting how BO2's Gun Game works

### 3D model credits

These models are used for the custom weapons and are licensed under [Creative Commons Attribution 4.0 (CC BY 4.0)](http://creativecommons.org/licenses/by/4.0/):

- ["Model 1891/1938 Carcano Rifle"](https://skfb.ly/ptzMu) by **Arquebus**
- ["Bullet 7.35×51mm carcano"](https://skfb.ly/oxFNS) by **CN08**

These models were resized, re-rigged and animated for use in Black Ops II. The GPL-3.0 license above covers this mod's code; the 3D models stay under their own CC BY 4.0 licenses.

### Audio credits

- Thanks to the YouTube video ["COD Zombies Ray Gun Sounds"](https://www.youtube.com/watch?v=T7r0OtXcnTs) for helping get the right audio for the Ray Gun.

