# Chaos Gun Game

A **Black Ops II** multiplayer mod for **[Plutonium](https://plutonium.pw/)** that turns Gun Game into chaos: random guns, random attachment builds for every player, random perks, care packages, a roulette wheel and escalating random events.

> Only changes **Gun Game**. Every other mode plays normally, even with the mod loaded.

**Website:** https://akkingstudio.github.io/ChaosGunGame-BO2/

---

> **New in 1.1:** six custom guns (Carcano, Ray Gun, Olympia, M1911, Barrett, Python), the Pack-a-Punch machine, stacking good and evil gun mods, minimap markers and a TAB info panel. See the **[full change list](CHANGELOG.md)**.

---

## Features

### Custom guns (full version)
Carcano M91/38, Ray Gun, Olympia, M1911, Barrett M82A1 and Python join the random gun pool, with their own animations, sounds and special attachments (**Double Trigger** on the Olympia, **Fan Fire** on the Python). Want stock weapons only? Use **Chaos Gun Game (Classic)**.

### Pack-a-Punch
Drops onto the map at the start of the match (shown on the minimap and on screen). Press **Use** to give your gun a random custom mod it doesn't have (75% good, 25% evil). It then flies away and lands somewhere new 30 seconds later.

### Hold TAB
Shows your perks and everything on your gun (attachments + custom mods).

### Random guns
- Every match picks **19 random guns** from the whole game: pistols, SMGs, assault rifles, shotguns, LMGs, snipers, launchers and the crossbow.
- The **final gun is always the Ballistic Knife**.
- A new ladder is rolled every time a match starts.

### Random attachment builds
- Every player gets **their own random build** for every gun: **at least 3 attachments**, up to as many as the gun can take.
- Builds are always **legal**: only attachments that gun can use, at most one optic, and no conflicting fire modes, so nothing can crash the game.
- The mod tries to give **every player a different build** on the same gun.
- Your build stays the same if you die, and changes only when you move to the next gun.
- **Gun mods:** a 75% chance of a custom mod, and they stack (another 75% roll for each extra). Good: Explosive Rounds, Vampire, Barrel Choke, Stabilizer, Grippy. Evil (red): Un-extended Mag, Loudener, Heavy, Full Rubber Jacket, Slippery.

### Perks
- Every player gets **3 random perks** for the whole match.

### Care packages
- One drops **at the start of the match** and then **every 60 seconds**.
- They land near the middle of the map and show on the minimap. Hold **Use** next to it for 1 second to open it. Rewards include:
  - **Skip a gun** (not onto the final weapon)
  - **New attachments** for your current gun
  - **Bonus perk** until you die
  - **Random grenade** (Frag, Semtex, Combat Axe, C4, Claymore, Bouncing Betty, Concussion, Flashbang, EMP, Smoke or Shock Charge)
  - **Good Modifier**, Fast Reload, Invisible, Immortal, Unlimited Stamina... or a trap

### Roulette wheel (every 3 minutes)
| Result | Effect |
|---|---|
| **Juggernaut** | The player in last place gets **30x health** until they die |
| **Marked** | The player in first place shows on everyone's minimap for 30 seconds |
| **Mulligan** | Everyone gets new attachments and new perks |
| **BOOM** | A random number of players explode (doesn't knock anyone down a gun) |
| **Sticks And Stones** | All reserve ammo set to 0, everyone gets a tomahawk. **Tomahawk kills humiliate** |

### Random events
The first event fires at **2:00**. After that, each event comes **10% sooner** than the last, down to one every **30 seconds**.

| Event | Lasts | Effect |
|---|---|---|
| **Leave A Gift** | 3 min | Every player who dies drops a live grenade |
| **Staminup** | 2 min | Unlimited sprint for everyone |
| **Headshot223** | 1 min | Only headshots (and knives) do damage |
| **Supply Drops** | 2 min | 10 extra care packages rain down |
| **Clankers!!!** | permanent | A bot joins the match |
| **Watch The Skies** | 2 min | A mortar strike every 15 seconds (target shown on the minimap) |
| **Rocket Rifle** | 10 s | Every shot also fires a rocket |
| **One Shot** | 10 s | Every bullet kills in one hit |
| **Lightning Rounds** | 30 s | Every hit zaps players standing near the target |
| **Unlimited Lethals** | 30 s | A new random lethal after every throw |
| **Damn Its Got Some Kick!** | 30 s | Huge recoil on every shot |

### Callouts
Get a **5-kill streak** and everyone is told your name, and you're pinged on the minimap for 10 seconds.

### Bots
BO2 normally doesn't allow bots in Gun Game. This mod can add them (off by default, see settings).

---

## Install

1. Download the latest version: **[Code → Download ZIP](https://github.com/AKkingStudio/ChaosGunGame-BO2/archive/refs/heads/main.zip)**, or grab it from **Releases**.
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
| `seta cgg_minatt 3` | 3 | Fewest attachments per gun |
| `seta cgg_maxatt 4` | 4 | Most attachments per gun (0 = no limit, may crash) |
| `seta cgg_unique 1` | 1 | 1 = try to give every player a different build |
| `seta cgg_modchance 75` | 75 | % chance of a custom gun mod, rolled again for each extra (stacking) |
| `seta cgg_perks 3` | 3 | Random perks per player |
| `seta cgg_cratestart 1` | 1 | 1 = care package at the start of the match |
| `seta cgg_crateinterval 60` | 60 | Seconds between care packages |
| `seta cgg_cratelife 90` | 90 | Seconds before an unopened care package disappears |
| `seta cgg_roulette 1` | 1 | 1 = roulette wheel on |
| `seta cgg_rouletteinterval 180` | 180 | Seconds between roulette spins |
| `seta cgg_events 1` | 1 | 1 = random events on |
| `seta cgg_eventinterval 120` | 120 | Seconds before the first event |
| `seta cgg_eventspeedup 10` | 10 | Each next event comes this % sooner (0 = no speed-up) |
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

- Explosive Rounds and Lightning Rounds shake the screen but don't show an explosion/lightning effect yet.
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

