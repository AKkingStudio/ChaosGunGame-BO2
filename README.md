# Chaos Gun Game

A **Black Ops II** multiplayer mod for **[Plutonium](https://plutonium.pw/)** that turns Gun Game into chaos: random guns, random attachment builds for every player, random perks, care packages and a roulette wheel that picks random events faster and faster.

> Changes **Gun Game** and adds new modes: **Chaos TDM Draft**, **Cops and Robbers TDM** and an unfinished **Campaigns**. The full version also lets you use its custom guns in your own classes. Everything else about the normal modes stays the same.

**Website:** https://akkingstudio.github.io/ChaosGunGame-BO2/

---

> **New in 1.7:** a first **Campaigns** test, the new **Cops and Robbers TDM** mode, a Python that fires one shot per click, and the **Mag Of Holding** legendary in Chaos TDM Draft. See the **[full change list](CHANGELOG.md)**.
>
> **Campaigns is testable, but not playable.** It is unfinished and will break. [How to try it](#campaigns-testable-but-not-playable).

---

## Chaos TDM Draft (new game mode, test version)

Comes with the **Full** version, next to Gun Game. Two teams, **one life per round**, first team to **6 round wins**. Between rounds you pick cards to build your loadout: a pistol, attachments, modifiers, perks, then a primary. If a round goes on too long, the roulette wheel starts rolling events.

To play it, load **Chaos Gun Game** from the Mods menu, start a private match and set the game mode to **Chaos TDM Draft**.

- **Keyboard:** A / D to move between cards, Space to select. **Controller:** D-pad and the jump button.
- Bots fill the match up to 6 players. The host can type `seta cdraft_bots 0` in the console before starting to turn them off, or `seta cdraft_botdiff 1` for how good they are (0 easy, 1 normal, 2 hard, 3 veteran).
- **Blessings** (extra modifiers) go to your primary and your pistol in turns. From round 7 on, most rounds give you only a blessing. Only the team that lost the last round gets to choose a modifier or a blessing (after a draw, both teams do). Lose 4 rounds in a row and the third blessing is always a legendary one.
- Gun Game settings (everything starting with `cgg_`) don't change this mode.
- **Mag Of Holding** is a legendary only this mode has: 25% more bullets in your magazine.
- **Duelist** is a perk card for this mode: your pistol becomes a Python in the left hand and a Sawn-Off in the right.
- It is an early test, so expect bugs.

## Campaigns (testable, but not playable)

A new objective mode that is **still being made**. You can test it now, but it is **not ready for a real match**: parts are unfinished and things will break.

On the first map, **Bandits In Transit** (TranZit in multiplayer), attackers push from the Bus Depot to Town in six steps while the defenders try to stop them. Then the teams swap sides.

**How to test it**
1. Get the **Full** version and load **Chaos Gun Game** from the Mods menu. Campaigns is part of it, there is nothing extra to download.
2. Start a private match and open **Change Game Mode > MODDED GAMEMODES > CAMPAIGNS**. The map changes to **Bandits In Transit** by itself.
3. Start the match. Bots join by themselves.

It uses the TranZit map from your own game, so Zombies has to be installed (for everyone in the match). The campaign only works in this mode. Type `camp_skip 1` in the console to finish the current step.

## Cops and Robbers TDM (test version)

Also in the **Full** version, under MODDED GAMEMODES. Team Deathmatch where everybody plays a class: Demolitionist, Bandit, Desperado, Rustler or Vulture for the robbers, Deputy, Sheriff, Jailer, Rancher or Miner for the cops, and a few classes for both sides. Some classes can only be taken by one player per team. There are no scorestreaks, and bots fill the match up to 12 players (`seta cnr_bots 0` turns them off).

## Auto updater

Windows: download [Play-Chaos-Gun-Game.bat](Play-Chaos-Gun-Game.bat), close the game and double-click it. It installs the newest Full version from the latest release, keeps your previous copy as `chaos_gun_game_old`, then opens Plutonium.

**"Bad Image" or `XINPUT1_3.dll` error?** A Windows file on your PC is damaged or missing. Download [Fix-DirectX.bat](Fix-DirectX.bat), close Plutonium and double-click it. It repairs the old DirectX files with Microsoft's own installer. Restart your PC afterwards.

## Features

### Custom guns (full version)
Carcano M91/38, Ray Gun, Olympia, Sawn-Off, Winchester 1873, Winchester 1897, M1911, Barrett M82A1, Python and Gyrojet join the random gun pool, with their own animations, sounds and special attachments (**Double Trigger** on the Olympia and Sawn-Off, the **Bayonet** on the Sawn-Off, **Slam-Fire** on the Winchester 1897, a **Western scope** on the Winchester 1873, **Fan Fire** on the Python). The Gyrojet hits harder the farther its rocket flies: 10 damage under 30 feet, climbing to 65 at 150 to 165 feet, then falling off. Want stock weapons only? Use **Chaos Gun Game (Classic)**.

### Dynamite (full version)
A new lethal. It throws and sticks like C4, ticks for 7 seconds, then explodes with a bigger and stronger blast than C4. Pick it in the class creator, or find it in Gun Game and Chaos TDM Draft.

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
  - Some pairs of mods **combine** into a new one (turn it off with `cgg_allow_combine 0`)
  - The final gun always has every evil mod that fits it

| Mod | Type | What it does | Chance on a new gun | Setting |
|---|---|---|---|---|
| **Explosive Rounds** | Good | A small blast where bullets land | 3.9% | `cgg_mod_explosive 4` |
| **Vampire** | Good | Hits heal you, up to 150% health | 8.5% | `cgg_mod_vampire 10` |
| **Barrel Choke** | Good | Up to 35% more damage at long range | 9.1% | `cgg_mod_choke 10` |
| **Clean Barrel** | Good | 10% more damage | 9.1% | `cgg_mod_clean 10` |
| **Stabilizer** | Good | Less sway while aiming | 9.1% | `cgg_mod_stabilizer 10` |
| **Grippy** | Good | 25% less recoil | 7.1% | `cgg_mod_grippy 10` |
| **Uranium Tipped** | Good | Hits poison for 1 damage a second for 10 seconds, stacking | 3.9% | `cgg_mod_uranium 4` |
| **Burstfire** | Good | Ballistic Knife, Ray Gun: 3 shots in a row | 75% | `cgg_mod_burst 75` |
| **Spreadshot** | Good | Ballistic Knife, Ray Gun: 3 shots fanned out | 75% | `cgg_mod_spread 75` |
| **Double Trouble** | Good | SMAW, RPG: a second rocket | 75% | `cgg_mod_double 75` |
| **Fast Mag** | Good | War Machine: one grenade loads the whole drum | 75% | `cgg_mod_fastmag 75` |
| **Un-extended Mag** | Evil | Half the magazine | 9.1% | `cgg_mod_halfmag 10` |
| **Loudener** | Evil | A loud crack on every shot, and more kick | 3.8% | `cgg_mod_loud 4` |
| **Heavy** | Evil | You move slower | 8.5% | `cgg_mod_heavy 10` |
| **Slippery** | Evil | The gun slips when you pull it out | 8.5% | `cgg_mod_slippery 10` |
| **Full Rubber Jacket** | Evil | 25% less damage | 3.9% | `cgg_mod_rubber 4` |
| **Rusted Barrel** | Evil | 10% less damage at range | 9.1% | `cgg_mod_rusted 10` |
| **Un Penetrating Rounds** | Evil | Headshots only do chest damage (guns with a headshot bonus only) | 6.4% | `cgg_mod_unpenetrating 10` |
| **Uncomfortable** | Evil | Snipers only: shakes while aiming | 9.0% on snipers | `cgg_mod_uncomfortable 10` |
| **Marked** | Evil | You show on the map | Final gun only |  |
| **Knockback II** | Neutral | Bodies go flying on a kill | 5.6% | `cgg_mod_knockback 6` |
| **Cleanse** | Neutral | Removes itself and up to 2 other mods | 4.2% | `cgg_mod_cleanse 4` |
| **Mystery** | Neutral | Hides the names of your mods | 3.9% | `cgg_mod_mystery 4` |
| **Blood Bullets** | Neutral | 35% more damage, but every shot costs you 1 health | 8.5% | `cgg_mod_blood 10` |
| **Homing Rounds** | Legendary | Shots curve to an enemy | 0.25% per Pack-a-Punch mod |  |
| **Rocket Shots** | Legendary | Fires rockets instead of bullets | 0.25% per Pack-a-Punch mod |  |
| **Tri Barrel** | Legendary | Three shots at once | 0.25% per Pack-a-Punch mod |  |
| **Soul Reaping** | Legendary | Every kill with this gun: +50 max health until the match ends | 0.25% per Pack-a-Punch mod | `cgg_reaphealth 50` |

**Combinations:** when a gun has both mods, they turn into one. They are never rolled, sold or dropped on their own.

| Combination | Made from | What it does |
|---|---|---|
| **Unwieldy** | Slippery + Heavy | You move slower, and the gun takes longer to pull out and to reload. |
| **Dracula's Blessing** | Vampire + Blood Bullets | Your bullets do 35% more damage and heal you, and shooting no longer costs you health. Hurting someone also lets you run without getting tired for 5 seconds. |
| **Booming** | Loudener + Knockback II | Every shot makes a huge crack and sends out a sound wave you can see. Your gun no longer jumps more, and bodies go flying when you kill. |
| **Optimized** | Grippy + Fast Mag | Everything is faster: reloading, aiming, swapping guns, shooting, and getting ready after a sprint. Your gun also jumps 40% less, up from 25%. The normal Fast Mag attachment counts too. |
| **Reaper's Blessing** | Soul Reaping + Vampire | Hits heal you. Every kill gives you 75 more max health, and your bullets do 1 more damage, until the match ends. Legendary, so nothing can remove it. |
| **MOAB Mauler** | Booming + Rocket Shots | Your gun shoots rockets with Booming's crack and sound wave, and all of your explosions reach 25% farther. Legendary, so nothing can remove it. |
| **Damascus Barrel** | Barrel Choke + Clean Barrel | Every bullet does 20% more damage (up from 10%), and up to 50% more far away (up from 35%). |
| **Range Fixer** | Barrel Choke + Stabilizer | No damage drop-off: your bullets hit as hard far away as they do up close. Keeps Barrel Choke's bonus and the steadier aim. |

### Perks
- Every player gets **3 random perks** for the whole match.
- Custom perk **Turtle**: you also get a riot shield.
- Custom perk **Lung Extensions**: unlimited stamina. If you'd get unlimited stamina again (Staminup event or a care package), you run 20% faster instead.
- Custom perk **Tank**: you spawn with double health.
- Custom perk **Speedster**: you run 50% faster.

### Care packages
- One drops **at the start of the match** and then **every 60 seconds**.
- They land around the map and are marked on the minimap and on screen. Hold **Use** next to one for 1 second to open it. Unopened crates disappear after 40 seconds.
- Rewards and their default chances (change them with the `cgg_crate_*` settings: the numbers are weights, 0 = never):

| Reward | Chance | Setting (default) |
|---|---|---|
| **Skip A Gun** (never onto the final weapon) | 3.8% | `cgg_crate_skip 6` |
| **New Attachments** for your current gun | 9.0% | `cgg_crate_reroll 14` |
| **Bonus Perk** until you die | 9.0% | `cgg_crate_perk 14` |
| **Grenade** (one random lethal or tactical) | 9.6% | `cgg_crate_grenade 15` |
| **4 Grenades** (one random lethal, thrown 4 times) | 6.4% | `cgg_crate_grenades4 10` |
| **Fast Reload** for 30 seconds | 11.5% | `cgg_crate_fastreload 18` |
| **Invisible** for 20 seconds | 6.4% | `cgg_crate_invisible 10` |
| **Immortal** for 10 seconds | 6.4% | `cgg_crate_immortal 10` |
| **Unlimited Stamina** for 30 seconds | 10.9% | `cgg_crate_stamina 17` |
| **Good Modifier** (a good gun mod you don't have) | 10.9% | `cgg_crate_goodmod 17` |
| **Scorestreak**, saved until you crouch and hold Use: UAV, Counter-UAV, Orbital VSAT or EMP Systems | 6.4% | `cgg_crate_streak 10` |
| **Trap: BOOM** (the crate blows up) | 3.2% | `cgg_crate_boom 5` |
| **Trap: Mortars** (a mortar lands on you) | 6.4% | `cgg_crate_mortar 10` |

### Roulette wheel events
A **roulette wheel** spins at the top of the screen and picks a random event. The first spin is at **3:00**, and the last 3 events can't repeat. After that, each spin comes **5% sooner** than the last, down to one every **30 seconds**.

| Event | Lasts | Effect | Chance |
|---|---|---|---|
| **Leave A Gift** | 90 s | Every player who dies drops a live grenade | 4.9% |
| **Staminup** | 2 min | Unlimited sprint for everyone | 4.9% |
| **Headshot223** | 20 s | Only headshots do damage (knives and explosives still kill) | 4.9% |
| **Supply Drops** | 30 s | 10 extra care packages rain down | 4.9% |
| **Clankers!!!** | 1 min | Up to 4 bots join (only as many as the server has room for) | 4.9% |
| **Watch The Skies** | 2 min | A mortar strike every 8 seconds, anywhere on the map (target shown on the minimap) | 4.9% |
| **Rocket Rifle** | 10 s | Every shot also fires a rocket | 4.9% |
| **One Shot** | 10 s | Every bullet kills in one hit | 4.9% |
| **Lightning Rounds** | 30 s | Every hit zaps players standing near the target (with the Tranzit lightning effects in the full version) | 4.9% |
| **Unlimited Lethals** | 30 s | A new random lethal after every throw | 4.9% |
| **Damn Its Got Some Kick!** | 30 s | Recoil is 10x stronger | 4.9% |
| **Humiliated** | 30 s | Humiliations knock you back 2 guns | 4.9% |
| **Zombie Horde** | rest of match | Up to 20 knife-only zombie bots join, the fewer that fit the tougher they are. 3 hits kill you, and each zombie has one life. Once per match | 4.9% |
| **Hellhounds** | until killed | 2 attack dogs per player (8 at most) hunt everyone. Every 2nd hound death knocks you back a gun | 4.9% |
| **Leroy** | about 2 min | He charges anyone he sees and kills on touch. Kill him for a bonus perk and 3 buffs | 4.9% |
| **Elasticity** | 30 s | Bodies go flying | 4.9% |
| **Ice Rink** | 30 s | The floor turns slippery | 4.9% |
| **Juggernaut** | until they die | Last place gets 30x health, with an icon over their head | 0.5% |
| **Marked** | 30 s | First place shows on everyone's minimap | 4.9% |
| **Mulligan** | instant | Everyone gets new attachments and perks | 4.9% |
| **BOOM** | instant | A quarter of the lobby explodes, at least 1 player (no penalty) | 1.5% |
| **Sticks and Stones** | 20 s | No reserve ammo, everyone gets 2 one-hit tomahawks, and tomahawk kills humiliate | 4.9% |
| **Legendary Jackpot** | instant | Everyone's gun gets a legendary mod. Once per match at most | 1% |

A timer at the bottom left shows how long some events have left.

### Callouts
Get a **5-kill streak** (and again at 10) and everyone sees **CAUTION** with your name, and you're pinged on the minimap for 10 seconds.

### Bots
BO2 normally doesn't allow bots in Gun Game. This mod can add them (off by default, see settings). When they have nobody to fight, they open care packages and use the Pack-a-Punch.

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

Change any setting in-game: open the console with the **`~`** key, type the command, press Enter, then start (or restart) a match. `seta` saves the value for next time. Or use the **[settings builder](https://akkingstudio.github.io/ChaosGunGame-BO2/#builder)** on the website: pick your settings, copy the code it makes, and save presets to edit later.

| Command | Default | What it does |
|---|---|---|
| `seta cgg_bots 0` | 0 | Number of bots (0 to 17) |
| `seta cgg_botdiff 1` | 1 | Bot difficulty: 0 easy, 1 normal, 2 hard, 3 veteran |
| `seta cgg_randomguns 1` | 1 | 1 = random guns, 0 = normal Gun Game list |
| `seta cgg_guncount 20` | 20 | Number of guns in the ladder (including the final weapon) |
| `seta cgg_minatt 1` | 1 | Fewest attachments per gun |
| `seta cgg_maxatt 4` | 4 | Most attachments per gun (0 = no limit, may crash) |
| `seta cgg_unique 1` | 1 | 1 = try to give every player a different build |
| `seta cgg_mod_vampire 10` | 10 | How often each mod is picked, 0 = never (all names and defaults are in the gun mods table) |
| `seta cgg_mod_burst 75` | 75 | % chance of a gun-only mod: burst, spread, double, fastmag |
| `seta cgg_modchance 75` | 75 | % chance of a custom gun mod, rolled again for each extra (stacking) |
| `seta cgg_perks 3` | 3 | Random perks per player |
| `seta cgg_cratestart 1` | 1 | 1 = care package at the start of the match |
| `seta cgg_crateinterval 60` | 60 | Seconds between care packages |
| `seta cgg_cratelife 40` | 40 | Seconds before an unopened care package disappears |
| `seta cgg_crate_skip 6` (etc.) | see above | Care package reward chances (weights, 0 = never) |
| `seta cgg_roulette 1` | 1 | 1 = the wheel spins to show each event, 0 = events just start |
| `seta cgg_events 1` | 1 | 1 = the wheel and its random events are on, 0 = off |
| `seta cgg_eventinterval 180` | 180 | Seconds before the first spin |
| `seta cgg_eventspeedup 5` | 5 | Each next event comes this % sooner (0 = no speed-up) |
| `seta cgg_allow_finalgun 1` | 1 | 1 = the extra penalty gun comes last, 0 = the Ballistic Knife is last |
| `seta cgg_allow_mods 1` | 1 | All gun modifiers: 1 = on, 0 = off |
| `seta cgg_allow_goodmods 1` | 1 | Good modifiers: 1 = on, 0 = off |
| `seta cgg_allow_evilmods 1` | 1 | Evil modifiers: 1 = on, 0 = off |
| `seta cgg_allow_legendary 1` | 1 | Legendary modifiers: 1 = on, 0 = off |
| `seta cgg_allow_combine 1` | 1 | Pairs of mods combine: 1 = on, 0 = off |
| `seta cgg_allow_duplicates 0` | 0 | 1 = a gun can get the same mod more than once (up to 5), and the copies add up |
| `seta cgg_legendchance 1` | 1 | % chance a Pack-a-Punch mod is legendary |
| `seta cgg_reaphealth 50` | 50 | Max health gained for each Soul Reaping kill |
| `seta cgg_jackpotchance 1` | 1 | % chance an event becomes the Legendary Jackpot |
| `seta cgg_juggernautweight 1` | 1 | How often the wheel picks Juggernaut (normal events count as 10) |
| `seta cgg_boomweight 3` | 3 | How often the wheel picks BOOM (normal events count as 10) |
| `seta cgg_leroyhealth 1500` | 1500 | Leroy's health |
| `seta cgg_sameladder 0` | 0 | 1 = everyone gets the same guns, attachments and mods |
| `seta cgg_ownguns 0` | 0 | 1 = every player gets their own random list of guns |
| `seta cgg_allow_bots 1` | 1 | Bots (Clankers, Zombie Horde, lobby bots): 1 = on, 0 = off |
| `seta cgg_allow_dogs 1` | 1 | Hellhounds: 1 = on, 0 = off |
| `seta cgg_allow_leroy 1` | 1 | Leroy: 1 = on, 0 = off |
| `seta cgg_allow_voicelines 1` | 1 | Custom voice lines (Leroy, hellhounds, headshots only, 10 kills): 1 = on, 0 = off |
| `seta cgg_allow_wheelsound 1` | 1 | Slot machine sounds on the roulette wheel: 1 = on, 0 = off |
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

These models are used in this mod and are licensed under [Creative Commons Attribution 4.0 (CC BY 4.0)](http://creativecommons.org/licenses/by/4.0/):

- ["Model 1891/1938 Carcano Rifle"](https://skfb.ly/ptzMu) by **Arquebus**
- ["Bullet 7.35×51mm carcano"](https://skfb.ly/oxFNS) by **CN08**
- ["Earl 07"](https://sketchfab.com/3d-models/earl-07-797ca9a782f648a7adbe6c77ce434000) by [**RCoryCollins**](https://sketchfab.com/RCoryCollins) (Leroy)
- ["Winchester 1873 - free model"](https://sketchfab.com/3d-models/winchester-1873-free-model-c781f7f4ad8042f789b979ebbbe75944) by **Danya** (Winchester 1873)
- ["Winchester Model 1897"](https://sketchfab.com/3d-models/winchester-model-1897-6194ecd23344442fb23f5820f895a0d8) by **buh** (Winchester 1897)
- ["Dual Shotguns"](https://sketchfab.com/3d-models/dual-shotguns-free-download-53c853edd6a141fa90914118cf1bfa0f) by **JonParrish** (Sawn-Off and Bayonet)
- ["Dynamite"](https://sketchfab.com/3d-models/dynamite-a197f6156ec949f5808d6c5e25f22784) by **Danila Ivankov** (Dynamite lethal)
- Campaigns bomb: ["Atomic Bomb | Trinity Nuclear Test"](https://sketchfab.com/3d-models/atomic-bomb-trinity-nuclear-test-49205a3213964b83998b3263a180cf07) by [**Sameer.Rayeen**](https://sketchfab.com/Sameer.Usman) on Sketchfab ([CC BY 4.0](https://creativecommons.org/licenses/by/4.0/)). Simplified, with one texture.
- Campaigns ammo crate: ["Ammo box"](https://sketchfab.com/3d-models/ammo-box-05df245c7a7d4db1b6303ce57a9b0529) by [**Hurricane**](https://sketchfab.com/pavelsmith15) on Sketchfab ([CC BY 4.0](https://creativecommons.org/licenses/by/4.0/)). Resized.
- ["Gyrojet Extras"](https://sketchfab.com/3d-models/gyrojet-extras-e2927b53318c4bee8df29681ed28521b) by [**Vasily**](https://sketchfab.com/3D-Models-Geek) (Gyrojet pistol)

These models were resized, re-rigged and animated for use in Black Ops II. The GPL-3.0 license above covers this mod's code; the 3D models stay under their own CC BY 4.0 licenses.

### Audio credits

- Leroy's yell uses the audio from ["Leeroy Jenkins - Sound Effect HD"](https://www.youtube.com/watch?v=yOMj7WttkOA).
- The Gyrojet's shot was made with the help of ["Shoot 1 HZA 01-08-2021"](https://freesound.org/people/hz37/sounds/581773/) by [**hz37**](https://freesound.org/people/hz37/) on Freesound (CC0).
- The legendary mod sound is ["Fantasy Achievement Unlock - Magical Stinger"](https://freesound.org/people/TommasoMotteran/sounds/859080/) by [**TommasoMotteran**](https://freesound.org/people/TommasoMotteran/) on Freesound ([CC BY 4.0](https://creativecommons.org/licenses/by/4.0/)), trimmed and made louder.
- Thanks to the YouTube video ["COD Zombies Ray Gun Sounds"](https://www.youtube.com/watch?v=T7r0OtXcnTs) for helping get the right audio for the Ray Gun.

### Font credits

The names in the game and on the website are pictures made with these fonts. The font files are not included.

- Legendary mod names use **"Chentenario"** by Mauricio Deer Olague. Combination names use **"Magic School"** by Michael Hagemann ([FontMesa](https://www.fontspace.com/magic-school-font-f3161)). Good mod names use **"Meistersinger"** by Renn Crump ([FontSpace](https://www.fontspace.com/meistersinger-font-f9405)). Evil mod names use **"Ghost Of The Wild West"** by Jason Nolan ([1001 Free Fonts](https://www.fontspace.com/ghost-of-the-wild-west-font-f19936)). The roulette wheel uses [**"Lobster"**](https://github.com/impallari/The-Lobster-Font) by Pablo Impallari ([SIL Open Font License](https://openfontlicense.org)). Mystery's scrambled names use **"Thors Hammer"** by BoltCutterDesign (Copyright © 2008 BCD/MFA, [GPL-3.0](https://www.gnu.org/licenses/gpl-3.0.html)).

