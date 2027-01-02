# Changelog

## 1.7 - Campaigns test, one-shot Python and Mag Of Holding

Two downloads: **ChaosGunGame-v1.7.zip** (full, with the custom guns and all the new modes) and **ChaosGunGame-v1.7-Classic.zip** (normal guns, Gun Game only). Host and friends should all update: everyone's files have to match.

### Campaigns: testable, but not playable
The new objective mode can be tried for the first time. It is **testable, but not playable**: parts are unfinished, things will break, and it isn't ready for a real match yet.
- **Bandits In Transit** is TranZit in multiplayer. Attackers push from the Bus Depot to the Diner, the Farm, the Power Station, down the road and into Town, then the teams swap sides.
- **Six steps:** capture the station, steal the bomb, hold the farm, charge the bomb, ride the bus and blow the safe. After that comes Last Stand.
- **Attackers** have 10 lives each and travel on the bus. **Defenders** come back in waves.
- Both teams have at least 4 players, and bots fill the empty places.
- Build and break boards on windows, refill at ammo crates, climb through windows and over fences.
- A short cutscene shows all six places at the start. Everyone can vote to skip it.
- **It has its own game mode:** pick CAMPAIGNS under MODDED GAMEMODES. The map changes by itself, and the campaign only works there. Zombies has to be installed, because it uses the TranZit map from your own game.
- The Diner: bring the bomb to the bus. Bots can deliver it too.
- The Farm: the barn and the house each have their own progress bar.
- The Power Station: the bomb slowly loses its charge while nobody charges it.
- The Road to Town: both teams spawn close to the bus and move along with it.

### Cops and Robbers TDM (test version)
- New mode under MODDED GAMEMODES: Team Deathmatch where everybody plays a Cops n Robbers class. No scorestreaks.

### Sawn-Off (full version)
- More reserve ammo: 40 shells instead of 28, and 36 instead of 24 when you hold two.

### Python (full version)
- **One shot for every click.** Holding the trigger doesn't keep firing any more.
- **Fan Fire** is the exception: hold the trigger to fan the hammer from the hip. While you aim it is one shot per click.

### Chaos TDM Draft
- **New legendary: Mag Of Holding.** 25% more bullets in your magazine. The extra ones are used first and show in gold near your ammo.
- **Blessings take turns.** Once you have a primary they go primary, pistol, primary, and the title says which gun it is for.
- **First card:** more often one of the weaker good blessings.
- **Second card:** now one good and one evil blessing, and the good one is often one of the strongest.
- **Rounds are shorter:** 1 minute 30 seconds before overtime, instead of 3 minutes. You can still change it in the game settings.
- **Duelist:** Range Fixer and Un-extended Mag now work right on the Python in your left hand.

### Dynamite (full version)
- You can throw it back: stand close to burning dynamite and press your lethal button. The fuse keeps its time.

### Fixes
- Chaos TDM Draft: a gun you weren't holding could start a round with no ammo. Every gun is full now.

### Credits
Campaigns bomb by Sameer.Rayeen and ammo crate by Hurricane (both CC BY 4.0). Links are in the README.

## 1.6 - Western guns, Dynamite and the Duelist

Two downloads: **ChaosGunGame-v1.6.zip** (full, with the custom guns and Chaos TDM Draft) and **ChaosGunGame-v1.6-Classic.zip** (normal guns, Gun Game only). Host and friends should all update: everyone's files have to match.

> **Campaigns is not playable yet.** You will see it in the new MODDED GAMEMODES menu, but you can't pick it. It is a new objective mode that is still being made, and its first map will be Bandits In Transit.

### New guns (full version)
Pick them in the class creator, or find them in Gun Game and Chaos TDM Draft. All of them have custom animations.
- **Winchester 1873:** a lever-action rifle. Work the lever after every shot.
- **Winchester 1897:** a pump-action trench gun.
- **Sawn-Off:** a cut-down double barrel with two shells and a huge kick. You can hold two.

### New attachments
- **Western scope** (Winchester 1873): a long old-time sniper scope with a thin crosshair and three zoom levels. It is called Variable Zoom in the class creator.
- **Slam-Fire** (Winchester 1897): hold the trigger to keep pumping and firing.
- **Bayonet** (Sawn-Off): your melee becomes a quick stab.
- **Double Trigger** now works on the Sawn-Off too, with a wide, side-to-side blast.
- **Fast Mag** on the Sawn-Off loads both shells at once.

### New lethal: Dynamite (full version)
- Throws and sticks like C4, ticks for 7 seconds, then explodes with a bigger and stronger blast.
- Pick it in the class creator, or find it in Gun Game care packages and as a Chaos TDM Draft card.

### Chaos TDM Draft
- **New perk: Duelist.** Your pistol becomes a Python in your left hand and a Sawn-Off in your right.
- **Combo window:** when a card would finish a combination with a mod already on your gun, a small window shows the two mods, the result and what it does.
- Only the team that lost the last round chooses a passive (a gun mod or a blessing). After a draw, both teams do.
- Lose 4 rounds in a row and your third passive card is a random legendary one.
- Dead players can still choose their attachments, perks and guns for the next round. Passives wait until the round has a winner.
- Percentages on the cards show correctly now.

### New combinations
| Combination | Made from | What it does |
|---|---|---|
| **Reaper's Blessing** | Soul Reaping + Vampire | Every kill gives 75 max health and 1 more bullet damage |
| **MOAB Mauler** (Gun Game only) | Booming + Rocket Shots | All of your explosions reach 25% farther |
| **Damascus Barrel** | Barrel Choke + Clean Barrel | 20% more damage, and up to 50% more far away |
| **Range Fixer** | Barrel Choke + Stabilizer | No damage drop-off |

### Other changes
- **New MODDED GAMEMODES category** in the Change Game Mode menu, with Chaos Gun Game and Chaos TDM Draft.
- **Modded attachments work in normal modes** when you use the custom guns in your own classes.
- **Gyrojet:** its rockets speed up as they fly. 10 damage under 30 feet, climbing to 65 at 150 to 165 feet, then falling to 20 by 330 feet. Long Barrel keeps full damage out to 200 feet.
- **Fan Fire** (Python) only speeds up shooting from the hip. Aiming goes back to the Python's normal speed.
- **New Gun Game setting: `cgg_allow_duplicates`** (off by default). Set it to 1 and a gun can get the same mod more than once, up to 5, and the copies add up.

### Fixes
- Dual Pythons no longer have a loose speedloader and rounds floating beside them.

### Credits
Winchester 1873 model by Danya, Winchester 1897 by buh, Sawn-Off and Bayonet by JonParrish, Dynamite by Danila Ivankov (all CC BY 4.0). Links are in the README.

## 1.5.1 - Draft bot fix

Two downloads: **ChaosGunGame-v1.5.1.zip** (full) and **ChaosGunGame-v1.5.1-Classic.zip** (normal guns, same as 1.5).

- **Chaos TDM Draft:** Gun Game's bot difficulty no longer carries over. The mode has its own setting, `cdraft_botdiff`.

## 1.5 - Chaos TDM Draft

Two downloads: **ChaosGunGame-v1.5.zip** (full, with the custom guns and the new mode) and **ChaosGunGame-v1.5-Classic.zip** (normal guns, Gun Game only). Host and friends should all update: everyone's files have to match.

- **New game mode: Chaos TDM Draft (test version, Full only).** Two teams, one life per round, first to 6 round wins. You draft your loadout from cards between rounds. Pick it from the game mode list in a private match.
- **New perk: Tank.** You spawn with double health.
- **New perk: Speedster.** You run 50% faster.

## 1.4 - Gyrojet, combinations and the new roulette wheel

Compared with 1.3.2. Two downloads: **ChaosGunGame-v1.4.zip** (full, with the custom guns) and **ChaosGunGame-v1.4-Classic.zip** (normal guns only). Host and friends should all download again: in the full version, everyone's `mod.ff` and `mod.all.sabl` have to match.

### Highlights
- New gun: the **Gyrojet**
- **Four new gun mods**, including the legendary **Soul Reaping**
- **Combinations:** some pairs of mods turn into a new one
- The **roulette wheel** now picks every event, with slot machine sounds
- New event: **Ice Rink**
- A **[settings builder](https://akkingstudio.github.io/ChaosGunGame-BO2/#builder)** on the website

### New gun
- **Gyrojet:** a pistol that shoots tiny rockets. No recoil, terrible aim, and two hits kill from any distance.

### New gun mods
| Mod | Type | What it does |
|---|---|---|
| **Clean Barrel** | Good | 10% more damage |
| **Rusted Barrel** | Evil | 10% less damage at range |
| **Un Penetrating Rounds** | Evil | Headshots only do as much as a chest shot |
| **Soul Reaping** | Legendary | Every kill with the gun gives +50 max health until the match ends (`cgg_reaphealth`) |

### Combinations
Get both mods on one gun and they become one. Turn it off with `cgg_allow_combine 0`.

| Combination | Made from | What it does |
|---|---|---|
| **Unwieldy** | Slippery + Heavy | You move slower, and the gun is slower to pull out and reload |
| **Dracula's Blessing** | Vampire + Blood Bullets | 35% more damage that heals you, shooting costs no health, and hits let you sprint freely for 5 seconds |
| **Booming** | Loudener + Knockback II | A huge crack and a sound wave on every shot, and bodies go flying |
| **Optimized** | Grippy + Fast Mag | Faster reloading, aiming, swapping and shooting, and 40% less recoil |

### Events and the roulette wheel
- The wheel and the random events are now the same thing: the wheel picks what happens.
- **Ice Rink:** the floor turns slippery for 30 seconds.
- Event names are green (good), red (bad), blue (neutral) or gold (legendary), and the wheel plays a different sound for each kind of result.
- The big "RANDOM EVENT" text is gone.
- The first spin is at 3 minutes, and spins speed up more slowly (5% each time).
- **Leroy** has a new look and stays for up to 2 minutes.
- **Juggernaut** is rarer.

### Looks and sound
- Mod names pop up in their own fonts on the left side of the screen, once per gun.
- Mod names have colors: green good, red evil, blue neutral, gold legendary, pink combinations.
- New sounds: legendary mods, the wheel, a headshots only voice line, and louder announcer lines.

### Bots
- When they have nobody to fight, bots open care packages and use the Pack-a-Punch.

### New settings
| Setting | Default | What it does |
|---|---|---|
| `cgg_allow_combine` | 1 | Mods can combine |
| `cgg_allow_voicelines` | 1 | Custom voice lines |
| `cgg_allow_wheelsound` | 1 | Wheel sounds |
| `cgg_reaphealth` | 50 | Max health for each Soul Reaping kill |
| `cgg_jackpotchance` | 1 | Chance of the Legendary Jackpot |
| `cgg_ownguns` | 0 | Everyone gets their own list of guns |
| `cgg_sameladder` | 0 | Everyone gets the same guns, attachments and mods |

Changed defaults: `cgg_eventinterval` 90 to 180, `cgg_eventspeedup` 10 to 5, `cgg_juggernautweight` 3 to 1. `cgg_rouletteinterval` is gone, because the wheel now uses the event timer.

### Fixes and balance
- Fixed the reload being skipped on the M1911 and Ray Gun with Fast Mag.
- Fixed players sometimes holding extra guns.
- Fixed a clicking noise after some custom sounds.
- **C4** can no longer be given as a random lethal.
- The **Swarm** scorestreak was removed from care packages.

## 1.3.2 - War Machine Fast Mag and fixes

- **War Machine:** new gun mod, **Fast Mag**. The first grenade you load fills the whole drum.
- **Care packages** no longer land on top of each other.
- **Overhead icons:** fixed a possible error when a player leaves and another takes their slot.

Host and friends should all update.

## 1.3.1 - Overhead icons and fixes

- **Overhead icons:** the Juggernaut and Leroy now have an icon over their heads, visible only while you can see them.
- **Un-Select Fire** has been removed because it did not work properly.
- **Grippy** no longer pulls on your sideways aim, only against upward recoil.
- **Classic:** Leroy now has his charge attack.
- **Stuck buttons:** shooting, aiming, grenades and weapon switching are now reset every time you spawn.
- **BOOM** is rarer, both on the roulette wheel (`cgg_boomweight`) and as a care package trap.
- **Events** that are still running can no longer be rolled again.

Host and friends should all update.

## 1.3 - Leroy, legendary mods and host switches

Compared with 1.2. Two downloads: **ChaosGunGame-v1.3.zip** (full, with the custom guns) and **ChaosGunGame-v1.3-Classic.zip** (stock guns only). Host and friends should all download again: in the full version, everyone's `mod.ff` has to match.

### Highlights
- New event: **Leroy**
- **Legendary gun mods** from Pack-a-Punch
- **9 new gun mods** (6 regular, 3 legendary)
- **Host switches** to turn features off
- Zombie Horde and Hellhound upgrades

### New event: Leroy (16 events in total)
| | |
|---|---|
| **How he acts** | Wanders until he sees someone, turns to face them, charges in a straight line, then rests for 2 seconds |
| **Danger** | Touching him kills you |
| **Health** | 1500 (`cgg_leroyhealth`) |
| **Reward for killing him** | A bonus perk until you die, plus 3 random care package buffs |
| **How long** | Goes home after about a minute |

### New gun mods
| Mod | Type | What it does |
|---|---|---|
| **Knockback II** | Neutral | Bodies go flying on a kill |
| **Cleanse** | Neutral | Removes itself and 2 other random mods |
| **Mystery** | Neutral | Hides the names of your gun's mods |
| **Blood Bullets** | Neutral | 35% more damage, but each shot costs you 1 health |
| **Un-Select Fire** | Evil | One shot per trigger pull, with a short delay. Full-auto and Select Fire guns only |
| **Uncomfortable** | Evil | The view shakes while aiming. Snipers only |

### Legendary mods (Pack-a-Punch only, 1% chance)
| Mod | What it does |
|---|---|
| **Homing Rounds** | Shots seek a visible enemy near your crosshair |
| **Rocket Shots** | Your gun fires rockets instead of bullets |
| **Tri Barrel** | Fires extra shots to the left and right |

### Guns and perks
- **Vampire** now heals for the damage you deal (at least 15) and can overheal to 150%.
- **New perk: Turtle.** You also get a riot shield.
- **Ray Gun** (full version) can roll Burstfire and Spreadshot, and one-shots zombies and hellhounds.
- Extra duplicate guns are now removed automatically.

### Final gun
- Adds **Marked**: anyone on the final gun shows on the map.

### Events
- The first event comes after **90 seconds** (was 60).
- The last 3 events can't be picked again right away.
- **Sticks And Stones** now lasts **20 seconds** with a timer and an end message. Reserve ammo shows 0, tomahawks kill in one hit (not Leroy), and you get new ones when you respawn or change guns.

### Zombie Horde
- Zombies have **claws** (full version).
- They no longer attack each other, and they head for players.
- Maximum health is now **300** (was 600).

### Hellhounds
- Bodies disappear shortly after they die.

### Roulette wheel
- **BOOM** now takes a quarter of the lobby, rounded down (always at least 1 player).
- **Juggernaut** comes up less often (`cgg_juggernautweight`).
- The last 3 results can't be landed on again.

### Host switches
Type these in the console (`~`) before a match. `1` = on, `0` = off. All start on.

| Command | Turns off |
|---|---|
| `seta cgg_allow_mods 0` | All gun mods |
| `seta cgg_allow_goodmods 0` | Good mods |
| `seta cgg_allow_evilmods 0` | Evil mods |
| `seta cgg_allow_legendary 0` | Legendary mods |
| `seta cgg_allow_bots 0` | All bots, including Clankers and Zombie Horde |
| `seta cgg_allow_dogs 0` | Hellhounds |
| `seta cgg_allow_leroy 0` | Leroy |
| `seta cgg_allow_finalgun 0` | The evil final gun (the Ballistic Knife becomes last) |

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
