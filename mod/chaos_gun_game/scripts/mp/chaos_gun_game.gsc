/*
    =====================================================================
     Chaos Gun Game  -  Black Ops II (Plutonium T6) multiplayer mod
     https://github.com/AKkingStudio/ChaosGunGame-BO2
    =====================================================================
     Copyright (C) 2026 AKkingStudio

     This program is free software: you can redistribute it and/or modify
     it under the terms of the GNU General Public License as published by
     the Free Software Foundation, either version 3 of the License, or
     (at your option) any later version. See the LICENSE file.

     Gun Game (g_gametype "gun") gets everything; other modes only get the modded attachments.
     Install: copy the "chaos_gun_game" folder into
       %localappdata%\Plutonium\storage\t6\mods\
     The full version needs mod.ff, mod.all.sabl and mod.all.sabs in the same
     folder (custom guns, Pack-a-Punch model, sounds, Zombies effects).
     Settings: the cgg_* dvars (see init()).
    =====================================================================
*/

#include maps\mp\_utility;
#include common_scripts\utility;
#include maps\mp\gametypes\_hud_util;

init()
{
    precacheitem( "burstknife_mp" );   // Burstfire Ballistic Knife: usable in your classes in every mode
    precacheitem( "win97slam_mp" );    // Slam-Fire from the class creator
    precacheitem( "sawnoffbayo_mp" );  // the Sawn-Off with the Bayonet
    precacheitem( "pythonfan_mp" );    // the Python with Fan Fire
    precacheitem( "dynamite_mp" );     // the Dynamite lethal
    level._effect[ "rgg_dynamite" ] = loadfx( "weapon/c4/fx_c4_light_red" );
    level thread slamfireconnect();
    // Only touch the rest in Gun Game.
    if ( getdvar( "g_gametype" ) != "gun" )
        return;

    // Gun Game refills your ammo 10 times a second; use our copy so Sticks and
    // Stones can switch that off.
    replacefunc( maps\mp\gametypes\gun::infiniteammo, ::rgg_infiniteammo );

    // ============================ SETTINGS ============================
    // Every number below can be changed IN GAME from the console (~ key), e.g.
    //     seta cgg_bots 8
    // then start (or restart) a match. The number written here is only the
    // default used when you haven't set one in the console.
    level.rgg_min      = rgg_setting( "cgg_minatt", 1 );   // fewest attachments a gun gets
    level.rgg_max      = rgg_setting( "cgg_maxatt", 4 );   // most attachments a gun can get (the game only keeps a few anyway; long names crash it)
    if ( level.rgg_max <= 0 || level.rgg_max > 4 )
        level.rgg_max = 4;   // more than 4 makes weapon names long enough to crash the game
    level.rgg_chaos    = 0;   // 1 = any attachments, illegal combos (CRASHED THE GAME), 0 = only legal builds
    level.rgg_unique   = rgg_setting( "cgg_unique", 1 );   // 1 = try to give every player a different build, 0 = pure random
    level.rgg_announce = rgg_setting( "cgg_announce", 1 );   // 1 = print "Your build: ..." when you get a new gun, 0 = silent

    // Attachments that are never given.
    //   gl        = grenade launcher (its kills would not count as a gun kill)
    //   dualoptic = hybrid optic (switches to a separate "alt" weapon)
    //   dw        = dual wield (changes the gun itself)
    level.rgg_banned = strtok( "gl dualoptic dw", " " );

    // Random weapon ladder
    level.rgg_randomguns = rgg_setting( "cgg_randomguns", 1 );              // 1 = pick random guns from the whole game, 0 = normal Gun Game list
    level.rgg_guncount   = rgg_setting( "cgg_guncount", 20 );             // total tiers, INCLUDING the final weapon
    level.rgg_finalgun   = "knife_ballistic_mp";   // last weapon, always

    // Every gun the random ladder can pick from. Delete a name to stop it showing up.
    level.rgg_gunpool = strtok(
        "fiveseven_mp fnp45_mp beretta93r_mp judge_mp kard_mp m1911_mp python_mp gyrojet_mp "                        // pistols
      + "mp7_mp pdw57_mp vector_mp insas_mp qcw05_mp evoskorpion_mp peacekeeper_mp "   // SMGs
      + "tar21_mp sig556_mp sa58_mp hk416_mp scar_mp saritch_mp an94_mp " // assault rifles
      + "870mcs_mp saiga12_mp ksg_mp srm1216_mp olympia_mp win97_mp sawnoff_mp "                                      // shotguns
      + "mk48_mp qbb95_mp lsat_mp hamr_mp "                                            // LMGs
      + "svu_mp dsr50_mp ballista_mp as50_mp carcano_mp barrett_mp win73_mp "                                         // snipers
      + "smaw_mp usrpg_mp m32_wager_mp crossbow_mp raygun_mp",                                   // launchers + crossbow
        " " );

    // Random perks (3 per player, kept for the whole match)
    level.rgg_perkcount = rgg_setting( "cgg_perks", 3 );
    // Each entry: Display name|specialty,specialty
    level.rgg_perkpool = [];
    level.rgg_perkpool[ level.rgg_perkpool.size ] = "Lightweight|specialty_movefaster,specialty_fallheight";
    level.rgg_perkpool[ level.rgg_perkpool.size ] = "Extreme Conditioning|specialty_longersprint";
    level.rgg_perkpool[ level.rgg_perkpool.size ] = "Dexterity|specialty_fastmantle,specialty_fastladderclimb,specialty_sprintrecovery";
    level.rgg_perkpool[ level.rgg_perkpool.size ] = "Fast Hands|specialty_fastweaponswitch,specialty_fasttoss";
    level.rgg_perkpool[ level.rgg_perkpool.size ] = "Toughness|specialty_bulletflinch";
    level.rgg_perkpool[ level.rgg_perkpool.size ] = "Flak Jacket|specialty_flakjacket";
    level.rgg_perkpool[ level.rgg_perkpool.size ] = "Tactical Mask|specialty_stunprotection,specialty_flashprotection";
    level.rgg_perkpool[ level.rgg_perkpool.size ] = "Dead Silence|specialty_quieter";
    level.rgg_perkpool[ level.rgg_perkpool.size ] = "Awareness|specialty_loudenemies";
    level.rgg_perkpool[ level.rgg_perkpool.size ] = "Turtle|turtle";   // riot shield secondary
    level.rgg_perkpool[ level.rgg_perkpool.size ] = "Scavenger|specialty_scavenger";
    level.rgg_perkpool[ level.rgg_perkpool.size ] = "Ghost|specialty_gpsjammer";
    level.rgg_perkpool[ level.rgg_perkpool.size ] = "Engineer|specialty_detectexplosive,specialty_showenemyequipment";
    level.rgg_perkpool[ level.rgg_perkpool.size ] = "^5Lung Extensions|specialty_unlimitedsprint";   // custom: unlimited stamina
    level.rgg_perkpool[ level.rgg_perkpool.size ] = "^5Tank|tank";             // custom: spawn with double health
    level.rgg_perkpool[ level.rgg_perkpool.size ] = "^5Speedster|speedster";   // custom: run 50% faster

    // Care packages
    // Bots (BO2 normally doesn't allow bots in Gun Game)
    level.rgg_botcount      = rgg_setting( "cgg_bots", 0 );     // how many bots to add (0 = none)
    level.rgg_botdifficulty = rgg_setting( "cgg_botdiff", 1 );     // 0 = easy, 1 = normal, 2 = hard, 3 = veteran

    // Host on/off switches (1 = on, 0 = off)
    rgg_setting( "cgg_allow_mods", 1 );
    rgg_setting( "cgg_allow_finalgun", 1 );   // 0 = the match ends on the Ballistic Knife
    rgg_setting( "cgg_allow_goodmods", 1 );
    rgg_setting( "cgg_allow_evilmods", 1 );
    rgg_setting( "cgg_allow_wheelsound", 1 );
    rgg_setting( "cgg_allow_combine", 1 );   // Slippery + Heavy = Unwieldy, and the other pairs
    rgg_setting( "cgg_allow_legendary", 1 );
    rgg_setting( "cgg_allow_duplicates", 0 );   // 1 = a gun can get the same mod more than once, and the copies add up
    rgg_setting( "cgg_reaphealth", 50 );     // max health per Soul Reaping kill
    rgg_setting( "cgg_allow_bots", 1 );
    rgg_setting( "cgg_allow_dogs", 1 );
    rgg_setting( "cgg_allow_leroy", 1 );
    rgg_setting( "cgg_allow_voicelines", 1 );
    level.rgg_ownguns = rgg_setting( "cgg_ownguns", 0 );   // 1 = every player gets their own random list of guns
    level.rgg_sameladder = rgg_setting( "cgg_sameladder", 0 );   // 1 = everyone gets the same guns, attachments and mods (beats cgg_ownguns)

    // Custom gun mods (rolled with each new build)
    level.rgg_modchance = rgg_setting( "cgg_modchance", 75 );   // % chance a build gets a custom mod, then the same chance for each extra one (0 = never)

    // Callouts
    level.rgg_calloutstreak = rgg_setting( "cgg_calloutstreak", 5 );   // kills in a row that trigger a callout (0 = off)
    level.rgg_callouttime   = 10;    // seconds the player stays pinged on the map
    level.rgg_calloutobj    = 20;    // first of 8 objective slots used for callouts (20-27)

    // Random events
    level.rgg_events        = rgg_setting( "cgg_events", 1 );             // 1 = on, 0 = off
    level.rgg_eventinterval = rgg_setting( "cgg_eventinterval", 180 );
    // care package reward chances (weights: higher = more likely, 0 = never)
    level.rgg_cratekeys = strtok( "skip reroll perk grenade fastreload invisible immortal boom stamina mortar goodmod streak grenades4", " " );
    level.rgg_cratedefaults = strtok( "6 14 14 15 18 10 10 5 17 10 17 10 10", " " );
    for ( i = 0; i < level.rgg_cratekeys.size; i++ )
        rgg_setting( "cgg_crate_" + level.rgg_cratekeys[ i ], int( level.rgg_cratedefaults[ i ] ) );    // seconds before the first event
    level.rgg_eventspeedup  = rgg_setting( "cgg_eventspeedup", 5 );     // each next event comes this % sooner
    level.rgg_eventmin      = rgg_setting( "cgg_eventmin", 30 );          // fastest gap between events (seconds)

    // Roulette wheel
    level.rgg_roulette         = rgg_setting( "cgg_roulette", 1 );            // 1 = the wheel spins to show the next event, 0 = events just start
    level.rgg_jugmult          = 30;    // Juggernaut health multiplier
    level.rgg_marktime         = 30;    // seconds Marked lasts
    level.rgg_markshader       = "waypoint_kill";

    level.rgg_cratestart    = rgg_setting( "cgg_cratestart", 1 );     // 1 = drop a crate as soon as the match starts, 0 = no
    level.rgg_crateinterval = rgg_setting( "cgg_crateinterval", 60 );   // seconds between drops
    level.rgg_cratelifetime = rgg_setting( "cgg_cratelife", 40 );    // seconds an unopened crate stays before vanishing
    level.rgg_cratemodel    = "t6_wpn_supply_drop_ally";

    // Grenades a care package can give. Format: Display name|weapon|lethal or tactical|how many
    level.rgg_grenadepool = [];
    level.rgg_grenadepool[ level.rgg_grenadepool.size ] = "Frag|frag_grenade_mp|lethal|2";
    level.rgg_grenadepool[ level.rgg_grenadepool.size ] = "Semtex|sticky_grenade_mp|lethal|2";
    level.rgg_grenadepool[ level.rgg_grenadepool.size ] = "Combat Axe|hatchet_mp|lethal|1";
    level.rgg_grenadepool[ level.rgg_grenadepool.size ] = "Claymore|claymore_mp|lethal|1";
    level.rgg_grenadepool[ level.rgg_grenadepool.size ] = "Dynamite|dynamite_mp|lethal|1";
    level.rgg_grenadepool[ level.rgg_grenadepool.size ] = "Bouncing Betty|bouncingbetty_mp|lethal|1";
    level.rgg_grenadepool[ level.rgg_grenadepool.size ] = "Concussion|concussion_grenade_mp|tactical|2";
    level.rgg_grenadepool[ level.rgg_grenadepool.size ] = "Flashbang|flash_grenade_mp|tactical|2";
    level.rgg_grenadepool[ level.rgg_grenadepool.size ] = "EMP Grenade|emp_grenade_mp|tactical|1";
    level.rgg_grenadepool[ level.rgg_grenadepool.size ] = "Smoke|willy_pete_mp|tactical|1";
    level.rgg_grenadepool[ level.rgg_grenadepool.size ] = "Shock Charge|proximity_grenade_mp|tactical|2";
    // ==================================================================

    // Scopes/sights. A gun only ever gets ONE of these.
    level.rgg_optics = strtok( "acog dualoptic holo ir is mms rangefinder reflex vzoom", " " );

    // Alphabetical order of every BO2 attachment code (used as a 2nd way to
    // order attachments in the weapon name, in case the first one is refused).
    level.rgg_order = strtok( "acog dualclip dualoptic dw extbarrel extclip fastads fmj gl grip holo ir is mms rangefinder reflex rf sf silencer stackfire stalker steadyaim swayreduc tacknife vzoom", " " );

    // Only used if the game's weapon table can't be read for some reason.
    level.rgg_fallbackpool = strtok( "reflex holo acog extclip dualclip fmj grip silencer fastads steadyaim extbarrel stalker", " " );

    level.rgg_taken = [];   // builds already handed out, per tier
    level.rgg_debug = rgg_setting( "cgg_debug", 0 );
    rgg_log( "init at " + gettime() + " tbl_weaponids defined=" + isdefined( level.tbl_weaponids ) );
    level.rgg_matchtoken = gettime() + "_" + randomint( 1000000 );   // new every match

    // Keep console values sensible.
    if ( level.rgg_min < 1 )
        level.rgg_min = 1;
    if ( level.rgg_max > 0 && level.rgg_max < level.rgg_min )
        level.rgg_max = level.rgg_min;
    if ( level.rgg_guncount < 2 )
        level.rgg_guncount = 2;
    if ( level.rgg_crateinterval < 10 )
        level.rgg_crateinterval = 10;
    if ( level.rgg_botdifficulty < 0 )
        level.rgg_botdifficulty = 0;
    if ( level.rgg_botdifficulty > 3 )
        level.rgg_botdifficulty = 3;
    if ( level.rgg_botcount > 17 )
        level.rgg_botcount = 17;
    if ( level.rgg_eventinterval < 15 )
        level.rgg_eventinterval = 15;

    rgg_randomizeprogression();

    // Replace Gun Game's "give the player their gun" function with ours.
    level.givecustomloadout = ::rgg_givecustomloadout;
    precachemodel( level.rgg_cratemodel );
    level.rgg_papmodel = "p6_anim_zm_buildable_pap_on";   // Pack-a-Punch from Tranzit (packed in mod.ff)
    precachemodel( level.rgg_papmodel );
    // Zombie and hellhound looks (in mod.ff)
    precachemodel( "zombie_wolf" );
    precachemodel( "zombie_body01_rig" );
    // 1 = mod.ff holds the Earl model. 0 = Leroy wears an ordinary soldier.
    level.rgg_leroymodel = 1;
    if ( level.rgg_leroymodel )
        precachemodel( "rgg_earl" );
    precachemodel( "zombie_claws_le" );
    precachemodel( "zombie_claws_ri" );
    precacheitem( "zombie_claws_mp" );
    precachemodel( "zombie_body02_rig" );
    precachemodel( "c_zom_zombie_head_a" );
    precachemodel( "c_zom_zombie_head_k" );
    precacheshader( level.rgg_markshader );
    precacheshader( "compass_waypoint_kill" );
    precacheshader( "compass_waypoint_bomb" );
    // Zombies (Tranzit) electric effects for Lightning Rounds (packed in mod.ff)
    level.rgg_fx_zapblast = loadfx( "maps/zombie/fx_zmb_tranzit_electrap_explo" );
    setdvar( "friction", 5.5 );    // in case the last match ended on the ice
    level.rgg_fx_soundwave  = loadfx( "weapon/sensor_grenade/fx_sensor_exp_scan_friendly" );   // Booming mod
    level.rgg_fx_bulletboom = loadfx( "explosions/fx_grenadeexp_default" );
    level.rgg_fx_zapbody  = loadfx( "electrical/fx_elec_player_torso" );
    level.rgg_fx_zapsmall = loadfx( "electrical/fx_elec_player_md" );
    level.rgg_fx_zapspark = loadfx( "electrical/fx_elec_spark_bounce_blue" );
    level.rgg_crateicon = "compass_supply_drop_green";   // minimap icon for care packages
    level.rgg_papicon   = "compass_waypoint_target";     // minimap icon for the Pack-a-Punch
    precacheshader( level.rgg_crateicon );
    precacheshader( "waypoint_circle_arrow_green" );
    precacheshader( level.rgg_papicon );
    level.rgg_papwaypoint = "waypoint_circle_arrow_yellow";   // floating on-screen marker (like CTF flags)
    precacheshader( level.rgg_papwaypoint );
    // 1 = mod.ff holds the font pictures. 0 = plain text only.
    level.rgg_fontart = 1;
    precacheshader( "cgg_legend_homing" );
    precacheshader( "cgg_legend_rockets" );
    precacheshader( "cgg_legend_tribarrel" );
    precacheshader( "cgg_legend_reaping" );
    precacheshader( "cgg_combo_unwieldy" );
    precacheshader( "cgg_combo_dracula" );
    precacheshader( "cgg_combo_booming" );
    precacheshader( "cgg_combo_optimized" );
    precacheshader( "cgg_combo_reaper" );
    precacheshader( "cgg_combo_mauler" );
    precacheshader( "cgg_combo_damascus" );
    precacheshader( "cgg_combo_fixer" );
    evilpics = strtok( "halfmag loud heavy slippery rubber rusted uncomfortable marked unpenetrating", " " );
    for ( i = 0; i < evilpics.size; i++ )
        precacheshader( "cgg_evil_" + evilpics[ i ] );
    goodpics = strtok( "explosive vampire choke clean stabilizer grippy uranium burst spread double fastmag", " " );
    for ( i = 0; i < goodpics.size; i++ )
        precacheshader( "cgg_good_" + goodpics[ i ] );
    precacheshader( "cgg_wheel_title" );
    for ( i = 0; i < 24; i++ )
        if ( i != 16 )
            precacheshader( "cgg_wheel_" + i );
    for ( i = 1; i < 6; i++ )
        precacheshader( "cgg_scramble_" + i );
    precacheshellshock( "flashbang" );
    precacheitem( "usrpg_mp" );     // rockets fired by the script
    precacheitem( "riotshield_mp" );   // Turtle perk
    precacheitem( "python_mp" );
    precacheitem( "knife_held_mp" );
    precacheitem( "barrett_mp" );
    precacheitem( "m1911_mp" );
    precacheitem( "gyrojet_mp" );
    precacheitem( "olympia_mp" );
    precacheitem( "win73_mp" );
    precacheitem( "win97_mp" );
    precacheitem( "win97slam_mp" );     // the Winchester 1897 with the Slam-Fire attachment
    precacheitem( "sawnoff_mp" );
    precacheitem( "sawnoff_dw_mp" );    // one in each hand
    precacheitem( "sawnoff_lh_mp" );
    precacheitem( "carcano_mp" );
    precacheitem( "raygun_mp" );    // Ray Gun from Zombies (needs mod.ff in this mod folder)   // custom WW2 Carcano (needs mod.ff in this mod folder)

    level thread rgg_onplayerconnect();
    level thread rgg_holdloadouthook();
    level thread rgg_carepackageloop();
    level thread rgg_paploop();
    level thread rgg_addbots();
    level thread rgg_eventloop();
}

rgg_onplayerconnect()
{
    for ( ;; )
    {
        level waittill( "connected", player );
        if ( !player istestclient() )
            player thread rgg_jugsign();
        // bots joining during a Zombie Horde are zombies
        if ( isdefined( level.rgg_hordepending ) && level.rgg_hordepending > 0 && player istestclient() )
        {
            level.rgg_hordepending--;
            player.rgg_zombie = 1;
            player.pers[ "rgg_zombie" ] = 1;
        }
        // the bot that joins for the Leroy event (a kind of zombie: no guns, one life)
        else if ( isdefined( level.rgg_leroypending ) && level.rgg_leroypending && player istestclient() )
        {
            level.rgg_leroypending = 0;
            player.rgg_leroy = 1;
            player.rgg_zombie = 1;
            player.pers[ "rgg_zombie" ] = 1;
        }
        // bots joining during Clankers!!! leave again after a minute
        else if ( isdefined( level.rgg_clankpending ) && level.rgg_clankpending > 0 && player istestclient() )
        {
            level.rgg_clankpending--;
            player.rgg_clanker = 1;
        }
        player thread olympiafastmagfix();
        player thread rgg_tabinfo();
        player thread olympiadoublebarrel();
        player thread sawnoffbayonet();
        player thread pythonfanfirewatch();

        // Set it again in case gun.gsc set its own version after our init() ran.
        level.givecustomloadout = ::rgg_givecustomloadout;
        rgg_randomizeprogression();   // only does anything the first time

        // Step in front of Gun Game's kill scoring (for BOOM and tomahawks).
        if ( !isdefined( level.rgg_killhooked ) && isdefined( level.onplayerkilled ) )
        {
            level.rgg_killhooked = 1;
            level.rgg_origonplayerkilled = level.onplayerkilled;
            level.onplayerkilled = ::rgg_onplayerkilled;
        }

        // Step in front of player damage (for Headshot223).
        if ( !isdefined( level.rgg_damagehooked ) && isdefined( level.callbackplayerdamage ) )
        {
            level.rgg_damagehooked = 1;
            level.rgg_origplayerdamage = level.callbackplayerdamage;
            level.callbackplayerdamage = ::rgg_playerdamage;
        }

        if ( !isdefined( player.rgg_builds ) )
            player.rgg_builds = [];
        player thread rgg_firewatch();
        player thread rgg_spawnwatch();
        if ( player istestclient() )
        {
            player thread rgg_botgunwatch();
            player thread rgg_botloot();
        }
        player thread rgg_streakuse();
        player thread rgg_tierwatch();
        player setclientdvar( "friction", getdvarfloat( "friction" ) );
        player thread rgg_lethalwatch();
        player thread rgg_carcanoclipfix();
        player thread rgg_fastmagwatch();
        player thread rgg_evilmodwatch();
        player thread rgg_uncomfortablewatch();
        player thread rgg_bloodwatch();
        player thread rgg_optimizedwatch();
        player thread rgg_maulerwatch();
        player thread rgg_turtlewatch();
        player thread rgg_dupewatch();
        player thread rgg_speedwatch();
        player thread rgg_carcanoping();
    }
}

// ---------------------------------------------------------------------
//  Replaces Gun Game's weapon list with random guns + the final weapon
// ---------------------------------------------------------------------
rgg_randomizeprogression()
{
    if ( !level.rgg_randomguns || isdefined( level.rgg_shuffleddone ) )
        return;
    if ( !isdefined( level.gunprogression ) || level.gunprogression.size == 0 )
        return;   // Gun Game hasn't built its list yet; we'll try again when a player connects

    level.rgg_shuffleddone = 1;

    // Shuffle the pool, keeping only real guns, and never the final weapon.
    shuffled = rgg_shuffle( level.rgg_gunpool );
    picks = [];
    for ( i = 0; i < shuffled.size; i++ )
    {
        if ( picks.size >= level.rgg_guncount - 2 )
            break;
        if ( shuffled[ i ] == level.rgg_finalgun )
            continue;
        if ( !isweaponprimary( shuffled[ i ] ) )
            continue;
        picks[ picks.size ] = shuffled[ i ];
    }
    picks[ picks.size ] = level.rgg_finalgun;

    // The very last gun: any gun that isn't a launcher (or the knife), with no
    // attachments and every evil mod.
    notfinal = strtok( "smaw_mp usrpg_mp m32_wager_mp", " " );
    if ( rgg_setting( "cgg_allow_finalgun", 1 ) )
    {
        for ( i = 0; i < shuffled.size; i++ )
        {
            if ( rgg_inarray( picks, shuffled[ i ] ) || rgg_inarray( notfinal, shuffled[ i ] ) || !isweaponprimary( shuffled[ i ] ) )
                continue;
            level.rgg_eviltier = picks.size;
            level thread rgg_finalmarks();
            picks[ picks.size ] = shuffled[ i ];
            break;
        }
    }

    // Build the new ladder.
    newlist = [];
    for ( i = 0; i < picks.size; i++ )
    {
        tier = spawnstruct();
        tier.names = [];
        tier.names[ 0 ] = picks[ i ];
        newlist[ newlist.size ] = tier;
    }
    level.gunprogression = newlist;
}

// The gun this player gets on this tier. With cgg_ownguns 1 each player has
// their own random list; the final Ballistic Knife is the same for everyone.
rgg_tiergun( tier )
{
    shared = level.gunprogression[ tier ].names[ 0 ];
    if ( level.rgg_sameladder || !level.rgg_ownguns || !level.rgg_randomguns || shared == level.rgg_finalgun )
        return shared;
    self rgg_checkpers();
    if ( !isdefined( self.pers[ "rgg_guns" ] ) )
    {
        notfinal = strtok( "smaw_mp usrpg_mp m32_wager_mp", " " );
        shuffled = rgg_shuffle( level.rgg_gunpool );
        guns = [];
        for ( i = 0; i < shuffled.size && guns.size < level.gunprogression.size; i++ )
        {
            if ( shuffled[ i ] == level.rgg_finalgun || !isweaponprimary( shuffled[ i ] ) )
                continue;
            // the last all-evil-mods gun is never a launcher
            if ( isdefined( level.rgg_eviltier ) && guns.size == level.rgg_eviltier && rgg_inarray( notfinal, shuffled[ i ] ) )
                continue;
            guns[ guns.size ] = shuffled[ i ];
        }
        self.pers[ "rgg_guns" ] = guns;
    }
    if ( isdefined( self.pers[ "rgg_guns" ][ tier ] ) )
        return self.pers[ "rgg_guns" ][ tier ];
    return shared;
}

// ---------------------------------------------------------------------
//  Copy of gun.gsc's givecustomloadout(), but gives the player's random build
// ---------------------------------------------------------------------
rgg_givecustomloadout( takeallweapons, alreadyspawned )
{
    self rgg_log( "loadout called (ours) time " + gettime() );
    chooserandombody = 0;
    if ( !isdefined( alreadyspawned ) || !alreadyspawned )
        chooserandombody = 1;

    if ( !isdefined( self.gunprogress ) )
        self.gunprogress = 0;

    tier = self.gunprogress;
    defaultweapon = self rgg_tiergun( tier );

    if ( isdefined( self.rgg_zombie ) && self.rgg_zombie )
    {
        self maps\mp\gametypes\_wager::setupblankrandomplayer( 1, chooserandombody, "knife_mp" );
        self thread rgg_zombiesetup();
        return;
    }
    self maps\mp\gametypes\_wager::setupblankrandomplayer( takeallweapons, chooserandombody, defaultweapon );
    self rgg_applyperks();
    if ( isdefined( self.rgg_jugpending ) && self.rgg_jugpending )
        self thread rgg_makejuggernaut();
    self disableweaponcycling();

    currentweapon = self rgg_giveprogressionweapon( tier, defaultweapon );

    self switchtoweapon( currentweapon );
    self giveweapon( "knife_mp" );

    if ( !isdefined( alreadyspawned ) || !alreadyspawned )
        self setspawnweapon( currentweapon );

    if ( isdefined( takeallweapons ) && !takeallweapons )
        self thread rgg_takeoldweapons( currentweapon );
    else
        self enableweaponcycling();

    return currentweapon;
}

// Same as gun.gsc's takeoldweapons(): once the new gun is out, remove the old one.
rgg_takeoldweapons( currentweapon )
{
    self endon( "disconnect" );
    self endon( "death" );
    self thread rgg_cyclesafety();

    for ( ;; )
    {
        self waittill( "weapon_change", newweapon );
        if ( newweapon != "none" )
            break;
    }

    weapons = self getweaponslist();
    for ( i = 0; i < weapons.size; i++ )
    {
        if ( weapons[ i ] != currentweapon && weapons[ i ] != "knife_mp" && weapons[ i ] != "riotshield_mp"
            && !( weapons[ i ] == "hatchet_mp" && isdefined( level.rgg_sticks ) && level.rgg_sticks ) )
            self takeweapon( weapons[ i ] );
    }

    self enableweaponcycling();
}

// ---------------------------------------------------------------------
//  Gives the player their build for this tier (makes one if needed)
// ---------------------------------------------------------------------
rgg_giveprogressionweapon( tier, defaultweapon )
{
    // Builds are kept in self.pers, which survives death and respawn.
    self rgg_checkpers();
    if ( !isdefined( self.pers[ "rgg_builds" ] ) )
        self.pers[ "rgg_builds" ] = [];
    self.rgg_builds = self.pers[ "rgg_builds" ];
    if ( !isdefined( self.pers[ "rgg_buildmods" ] ) )
        self.pers[ "rgg_buildmods" ] = [];

    // Already have a build for this gun? Give the exact same one again.
    // (It was accepted by the game when it was first made, so no re-check.)
    if ( isdefined( self.rgg_builds[ tier ] ) )
    {
        self giveweapon( self.rgg_builds[ tier ] );
        return self.rgg_builds[ tier ];
    }

    // Last gun: plain, with every evil mod.
    if ( isdefined( level.rgg_eviltier ) && tier == level.rgg_eviltier )
    {
        self giveweapon( defaultweapon );
        self rgg_registerbuild( tier, defaultweapon );
        self.rgg_builds[ tier ] = defaultweapon;
        self.pers[ "rgg_builds" ] = self.rgg_builds;
        evilmods = "";
        list = strtok( "halfmag loud heavy rubber slippery uncomfortable rusted unpenetrating marked", " " );
        for ( i = 0; i < list.size; i++ )
        {
            if ( !self rgg_modfits( list[ i ], tier ) )
                continue;
            if ( evilmods != "" )
                evilmods += " ";
            evilmods += list[ i ];     // "marked" shows you on the map (rgg_finalmarks)
        }
        self.pers[ "rgg_buildmods" ][ tier ] = self rgg_combinemods( evilmods, tier );
        if ( level.rgg_announce )
            self thread rgg_announce( defaultweapon );
        return defaultweapon;
    }

    // Same ladder: copy what the first player to reach this tier got.
    if ( level.rgg_sameladder && isdefined( level.rgg_ladderbuild ) && isdefined( level.rgg_ladderbuild[ tier ] ) )
    {
        weapon = level.rgg_ladderbuild[ tier ];
        self giveweapon( weapon );
        self rgg_registerbuild( tier, weapon );
        self.rgg_builds[ tier ] = weapon;
        self.pers[ "rgg_builds" ] = self.rgg_builds;
        self rgg_laddermods( tier );
        if ( level.rgg_announce )
            self thread rgg_announce( weapon );
        return weapon;
    }

    // Try random builds until the game accepts one.
    candidates = rgg_buildcandidates( tier, defaultweapon );
    dparts = strtok( defaultweapon, "+" );
    pool = rgg_getpool( dparts[ 0 ] );
    self rgg_log( "build tier " + tier + " gun " + defaultweapon + " time " + gettime() + " tbl=" + isdefined( level.tbl_weaponids ) + " pool=" + pool.size + " candidates=" + candidates.size );
    before = self getweaponslist();
    for ( i = 0; i < candidates.size; i++ )
    {
        if ( i > 0 )
            self rgg_takeleftovers( before );
        self giveweapon( candidates[ i ] );
        if ( self hasweapon( candidates[ i ] ) )
        {
            self rgg_registerbuild( tier, candidates[ i ] );
            self.rgg_builds[ tier ] = candidates[ i ];
            self rgg_rollgunmod( tier );
            self rgg_laddersave( tier, candidates[ i ] );
            self.pers[ "rgg_builds" ] = self.rgg_builds;

            self rgg_log( "gave " + candidates[ i ] );
            if ( level.rgg_announce )
                self thread rgg_announce( candidates[ i ] );

            return candidates[ i ];
        }
    }

    self rgg_takeleftovers( before );
    self rgg_log( "NO BUILD ACCEPTED, giving plain " + defaultweapon );
    // Nothing worked (launchers, ballistic knife, etc.) - give the normal gun.
    self giveweapon( defaultweapon );
    rgg_addname( tier, defaultweapon );   // so kills with it count
    self.rgg_builds[ tier ] = defaultweapon;
    self rgg_rollgunmod( tier );
    self rgg_laddersave( tier, defaultweapon );
    self.pers[ "rgg_builds" ] = self.rgg_builds;
    if ( level.rgg_announce )
        self thread rgg_announce( defaultweapon );
    return defaultweapon;
}

// Same ladder: remember the first build and mods made for a tier...
rgg_laddersave( tier, weapon )
{
    if ( !level.rgg_sameladder )
        return;
    if ( !isdefined( level.rgg_ladderbuild ) )
    {
        level.rgg_ladderbuild = [];
        level.rgg_laddermodlist = [];
    }
    level.rgg_ladderbuild[ tier ] = weapon;
    level.rgg_laddermodlist[ tier ] = self.pers[ "rgg_buildmods" ][ tier ];
}

// ...and give those same mods to everyone else (your own legendary mods stay).
rgg_laddermods( tier )
{
    mods = level.rgg_laddermodlist[ tier ];
    if ( !isdefined( mods ) )
        mods = "";
    if ( isdefined( self.pers[ "rgg_buildmods" ][ tier ] ) )
    {
        old = strtok( self.pers[ "rgg_buildmods" ][ tier ], " " );
        for ( i = 0; i < old.size; i++ )
        {
            if ( !rgg_islegendary( old[ i ] ) || rgg_inarray( strtok( mods, " " ), old[ i ] ) )
                continue;
            if ( mods != "" )
                mods += " ";
            mods += old[ i ];
        }
    }
    self.pers[ "rgg_buildmods" ][ tier ] = self rgg_combinemods( rgg_reaperonly( mods ), tier );
}

// Makes a list of random weapon names to try, wildest options first.
// Pass 1 (chaos): ANY attachments from the whole game, any amount, several scopes allowed.
// Pass 2: only attachments this gun normally supports, still no scope limit.
// Pass 3: normal rules (one scope). Used only if the game refused everything wilder.
rgg_buildcandidates( tier, defaultweapon )
{
    parts = strtok( defaultweapon, "+" );
    base = parts[ 0 ];                  // e.g. "an94_mp"
    if ( base == "carcano_mp" )
        return rgg_safebuilds( tier, base, "acog extbarrel fastads fmj silencer steadyaim vzoom", "acog vzoom" );
    if ( base == "raygun_mp" )
        return rgg_safebuilds( tier, base, "dualclip extbarrel extclip rf silencer steadyaim tacknife", "dualclip extclip" );
    if ( base == "m1911_mp" )
        return rgg_safebuilds( tier, base, "dualclip extbarrel extclip fmj silencer steadyaim", "dualclip extclip" );
    if ( base == "gyrojet_mp" )
        return rgg_safebuilds( tier, base, "dualclip extbarrel extclip fmj silencer steadyaim", "dualclip extclip" );
    if ( base == "barrett_mp" )
        return rgg_safebuilds( tier, base, "extbarrel fastads fmj silencer steadyaim swayreduc", "swayreduc" );
    if ( base == "olympia_mp" )
        return rgg_safebuilds( tier, base, "dualclip extbarrel fastads longbreath silencer steadyaim", "" );
    if ( base == "win97_mp" )
    {
        // Slam-Fire is a modded attachment: hold the trigger and every pump fires the next shell.
        // The game needs a full auto copy of the gun for it, so builds with it use win97slam_mp.
        // It takes up one of the gun's 3 attachments, and half of the possible builds have it.
        builds = rgg_safebuilds( tier, base, "extbarrel fastads fmj silencer steadyaim", "" );
        atts = strtok( "extbarrel fastads fmj silencer steadyaim", " " );
        for ( a = 0; a < atts.size; a++ )
            for ( b = a + 1; b < atts.size; b++ )
                builds[ builds.size ] = "win97slam_mp+" + atts[ a ] + "+" + atts[ b ];
        return rgg_shuffle( builds );
    }
    if ( base == "sawnoff_mp" )
    {
        builds = rgg_safebuilds( tier, base, "dualclip extbarrel fastads fastreload longbreath silencer steadyaim", "" );
        // the Bayonet is its own copy of the gun
        for ( i = 0; i < builds.size; i++ )
        {
            if ( !issubstr( builds[ i ], "+fastreload" ) )
                continue;
            parts = strtok( builds[ i ], "+" );
            name = "sawnoffbayo_mp";
            for ( k = 1; k < parts.size; k++ )
                if ( parts[ k ] != "fastreload" )
                    name += "+" + parts[ k ];
            builds[ i ] = name;
        }
        // one build in five is a Sawn-Off in each hand
        if ( randomint( 5 ) )
            return builds;
        dual[ 0 ] = "sawnoff_dw_mp";
        for ( i = 0; i < builds.size; i++ )
            dual[ dual.size ] = builds[ i ];
        return dual;
    }
    if ( base == "win73_mp" )
        return rgg_safebuilds( tier, base, "extbarrel fastads fmj silencer steadyaim vzoom", "" );
    if ( base == "python_mp" )
    {
        builds = rgg_safebuilds( tier, base, "dualclip extbarrel fmj mk silencer steadyaim", "" );
        // Fan Fire is its own copy of the gun
        for ( i = 0; i < builds.size; i++ )
            if ( issubstr( builds[ i ], "+mk" ) )
                builds[ i ] = "pythonfan_mp" + getsubstr( builds[ i ], 9 );
        return builds;
    }
    gunpool = rgg_getpool( base );

    allpool = [];
    for ( i = 0; i < level.rgg_order.size; i++ )
    {
        if ( !rgg_inarray( level.rgg_banned, level.rgg_order[ i ] ) )
            allpool[ allpool.size ] = level.rgg_order[ i ];
    }

    fresh = [];   // builds no other player has on this gun
    dupes = [];   // builds someone else already has

    if ( level.rgg_chaos )
    {
        rgg_addrolls( tier, base, allpool, 0, 60, fresh, dupes );
        fresh = level.rgg_tmpfresh;
        dupes = level.rgg_tmpdupes;
    }
    if ( gunpool.size > 0 )
    {
        rgg_addrolls( tier, base, gunpool, !level.rgg_chaos, 30, fresh, dupes );
        fresh = level.rgg_tmpfresh;
        dupes = level.rgg_tmpdupes;
        rgg_addrolls( tier, base, gunpool, 1, 20, fresh, dupes );
        fresh = level.rgg_tmpfresh;
        dupes = level.rgg_tmpdupes;
    }

    for ( i = 0; i < dupes.size; i++ )
        fresh[ fresh.size ] = dupes[ i ];

    return fresh;
}

// Rolls random builds from "pool" and adds the ones the game accepts to fresh/dupes.
// (Results are handed back through level.rgg_tmpfresh / level.rgg_tmpdupes.)
rgg_addrolls( tier, base, pool, oneoptic, rolls, fresh, dupes )
{
    for ( roll = 0; roll < rolls; roll++ )
    {
        picks = rgg_pickattachments( pool, oneoptic );
        if ( picks.size < level.rgg_min )
            continue;

        // Two ways of ordering the same attachments: pool order, then alphabetical.
        options = [];
        options[ 0 ] = base + rgg_join( rgg_sortby( picks, pool ) );
        alpha = base + rgg_join( rgg_sortby( picks, level.rgg_order ) );
        if ( alpha != options[ 0 ] )
            options[ 1 ] = alpha;

        taken = rgg_istaken( tier, rgg_signature( alpha ) );

        for ( o = 0; o < options.size; o++ )
        {
            // Very long weapon names overflow the game's name buffer and crash it.
            if ( options[ o ].size > 48 )
                continue;
            // Skip names the game refuses to load as a gun.
            if ( !isweaponprimary( options[ o ] ) )
                continue;
            if ( rgg_inarray( fresh, options[ o ] ) || rgg_inarray( dupes, options[ o ] ) )
                continue;

            if ( taken && level.rgg_unique )
                dupes[ dupes.size ] = options[ o ];
            else
                fresh[ fresh.size ] = options[ o ];
        }
    }

    level.rgg_tmpfresh = fresh;
    level.rgg_tmpdupes = dupes;
}

// Picks a random number of attachments (at least rgg_min, at most rgg_max, 0 = no cap).
// oneoptic = 1 keeps it to a single scope; 0 allows any number of scopes.
rgg_pickattachments( pool, oneoptic )
{
    maxcount = level.rgg_max;
    if ( maxcount <= 0 || maxcount > pool.size )
        maxcount = pool.size;
    if ( maxcount < level.rgg_min )
        return [];

    want = level.rgg_min + randomint( maxcount - level.rgg_min + 1 );

    shuffled = rgg_shuffle( pool );
    picks = [];
    hasoptic = 0;

    for ( i = 0; i < shuffled.size; i++ )
    {
        if ( picks.size >= want )
            break;

        att = shuffled[ i ];
        isoptic = rgg_inarray( level.rgg_optics, att );
        if ( oneoptic && isoptic && hasoptic )
            continue;
        // legal builds: Select Fire and Rapid Fire can't be on the same gun
        if ( oneoptic && ( ( att == "sf" && rgg_inarray( picks, "rf" ) ) || ( att == "rf" && rgg_inarray( picks, "sf" ) ) ) )
            continue;

        picks[ picks.size ] = att;
        if ( isoptic )
            hasoptic = 1;
    }

    return picks;
}

// Every attachment this gun is allowed to use (read from the game's own weapon table).
rgg_getpool( base )
{
    pool = [];

    if ( getsubstr( base, base.size - 3, base.size ) != "_mp" )
        return pool;

    ref = getsubstr( base, 0, base.size - 3 );     // "an94_mp" -> "an94"
    list = rgg_lookupattachments( ref );

    // "kard_dw" -> "kard"
    if ( !isdefined( list ) && issubstr( ref, "_dw" ) )
        list = rgg_lookupattachments( getsubstr( ref, 0, ref.size - 3 ) );

    if ( isdefined( list ) )
        raw = strtok( list, " " );
    else if ( !isdefined( level.tbl_weaponids ) )
        raw = level.rgg_fallbackpool;
    else
        return pool;   // gun has no attachments (launchers etc.)

    for ( i = 0; i < raw.size; i++ )
    {
        if ( raw[ i ] == "" )
            continue;
        // the weapon table uses internal variant names like "extclip_sniper" or
        // "steadyaim_smg"; weapon names only accept the plain name ("extclip")
        bits = strtok( raw[ i ], "_" );
        att = bits[ 0 ];
        if ( rgg_inarray( level.rgg_banned, att ) )
            continue;
        if ( rgg_inarray( pool, att ) )
            continue;
        pool[ pool.size ] = att;
    }

    return pool;
}

rgg_lookupattachments( ref )
{
    if ( !isdefined( level.tbl_weaponids ) )
        return undefined;

    if ( !isdefined( level.rgg_attachmap ) )
    {
        level.rgg_attachmap = [];
        keys = getarraykeys( level.tbl_weaponids );
        for ( i = 0; i < keys.size; i++ )
        {
            entry = level.tbl_weaponids[ keys[ i ] ];
            if ( isdefined( entry[ "reference" ] ) && isdefined( entry[ "attachment" ] ) )
                level.rgg_attachmap[ entry[ "reference" ] ] = entry[ "attachment" ];
        }
    }

    return level.rgg_attachmap[ ref ];
}

// Lets kills with this exact build promote the player, and marks the build as used.
rgg_registerbuild( tier, weapon )
{
    rgg_addname( tier, weapon );

    // The game may report the gun's name slightly differently, so also
    // register whatever name the player is actually holding.
    parts = strtok( weapon, "+" );
    base = parts[ 0 ];
    held = self getweaponslist();
    for ( i = 0; i < held.size; i++ )
    {
        hparts = strtok( held[ i ], "+" );
        if ( hparts[ 0 ] == base )
            rgg_addname( tier, held[ i ] );
    }

    if ( !isdefined( level.rgg_taken[ tier ] ) )
        level.rgg_taken[ tier ] = [];
    sig = rgg_signature( weapon );
    if ( !rgg_inarray( level.rgg_taken[ tier ], sig ) )
        level.rgg_taken[ tier ][ level.rgg_taken[ tier ].size ] = sig;
}

rgg_addname( tier, name )
{
    if ( !rgg_inarray( level.gunprogression[ tier ].names, name ) )
        level.gunprogression[ tier ].names[ level.gunprogression[ tier ].names.size ] = name;
}

rgg_istaken( tier, sig )
{
    if ( !isdefined( level.rgg_taken[ tier ] ) )
        return 0;
    return rgg_inarray( level.rgg_taken[ tier ], sig );
}

// Same attachments in any order -> same signature.
rgg_signature( weapon )
{
    parts = strtok( weapon, "+" );
    atts = [];
    for ( i = 1; i < parts.size; i++ )
        atts[ atts.size ] = parts[ i ];
    return rgg_join( rgg_sortby( atts, level.rgg_order ) );
}

rgg_announce( weapon )
{
    self endon( "disconnect" );
    self endon( "death" );
    wait 0.5;

    parts = strtok( weapon, "+" );
    text = "";
    if ( parts[ 0 ] == "win97slam_mp" )
        text = "^2Slam-Fire^7";
    if ( parts[ 0 ] == "sawnoff_dw_mp" )
        text = "Dual Wield";
    if ( parts[ 0 ] == "sawnoffbayo_mp" )
        text = "^2Bayonet^7";
    for ( i = 1; i < parts.size; i++ )
    {
        if ( text != "" )
            text += ", ";
        text += rgg_prettyname( parts[ i ] );
    }

    // mods of your current gun level (works even mid weapon-switch)
    tiermods = "";
    if ( isdefined( self.gunprogress ) && isdefined( self.pers[ "rgg_buildmods" ] ) && isdefined( self.pers[ "rgg_buildmods" ][ self.gunprogress ] ) )
        tiermods = self.pers[ "rgg_buildmods" ][ self.gunprogress ];
    mods = strtok( tiermods, " " );
    names = rgg_modnames( mods );
    for ( m = 0; m < names.size; m++ )
        text += " ^6+ " + names[ m ];

    if ( text != "" )
        self iprintln( "^3Your build: ^7" + text );
    // the names pop up once per gun, not on every respawn
    if ( self rgg_firstlook() )
        self rgg_showmods( mods, rgg_inarray( mods, "mystery" ) );
}

rgg_prettyname( att )
{
    switch ( att )
    {
        case "acog":        return "ACOG";
        case "dualclip":    return "Fast Mag";
        case "extbarrel":   return "Long Barrel";
        case "extclip":     return "Extended Clip";
        case "fastads":     return "Quickdraw";
        case "fmj":         return "FMJ";
        case "longbreath":  return "Double Trigger";
        case "extramags":   return "^2Slam-Fire^7";
        case "fastreload":  return "^2Bayonet^7";
        case "mk":          return "Fan Fire";
        case "grip":        return "Foregrip";
        case "holo":        return "EOTech";
        case "ir":          return "Dual Band";
        case "is":          return "Iron Sights";
        case "mms":         return "MMS";
        case "rangefinder": return "Target Finder";
        case "reflex":      return "Reflex";
        case "rf":          return "Rapid Fire";
        case "sf":          return "Select Fire";
        case "silencer":    return "Suppressor";
        case "stackfire":   return "Tri-Bolt";
        case "stalker":     return "Stock";
        case "steadyaim":   return "Laser Sight";
        case "swayreduc":   return "Ballistics CPU";
        case "tacknife":    return "Tactical Knife";
        case "vzoom":       return "Variable Zoom";
    }
    return att;
}

// ---------------------------------------------------------------------
//  Small helpers
// ---------------------------------------------------------------------
rgg_inarray( list, value )
{
    for ( i = 0; i < list.size; i++ )
    {
        if ( list[ i ] == value )
            return 1;
    }
    return 0;
}

rgg_shuffle( list )
{
    out = [];
    for ( i = 0; i < list.size; i++ )
        out[ i ] = list[ i ];

    for ( i = out.size - 1; i > 0; i-- )
    {
        j = randomint( i + 1 );
        tmp = out[ i ];
        out[ i ] = out[ j ];
        out[ j ] = tmp;
    }
    return out;
}

// Puts "picks" in the same order they appear in "order".
rgg_sortby( picks, order )
{
    out = [];
    for ( i = 0; i < order.size; i++ )
    {
        if ( rgg_inarray( picks, order[ i ] ) )
            out[ out.size ] = order[ i ];
    }
    for ( i = 0; i < picks.size; i++ )
    {
        if ( !rgg_inarray( out, picks[ i ] ) )
            out[ out.size ] = picks[ i ];
    }
    return out;
}

rgg_join( list )
{
    s = "";
    for ( i = 0; i < list.size; i++ )
        s += "+" + list[ i ];
    return s;
}

// =====================================================================
//  RANDOM PERKS
// =====================================================================

// Picks the player's perks once, then re-applies them every spawn/promotion
// (Gun Game wipes perks whenever it hands out a new gun).
rgg_applyperks()
{
    self rgg_checkpers();
    if ( isdefined( self.pers[ "rgg_perks" ] ) )
        self.rgg_perks = self.pers[ "rgg_perks" ];

    if ( !isdefined( self.rgg_perks ) )
    {
        self.rgg_perks = [];
        shuffled = rgg_shuffle( level.rgg_perkpool );
        for ( i = 0; i < shuffled.size && i < level.rgg_perkcount; i++ )
            self.rgg_perks[ self.rgg_perks.size ] = shuffled[ i ];

        self.pers[ "rgg_perks" ] = self.rgg_perks;

        if ( level.rgg_announce )
            self thread rgg_announceperks();
    }

    for ( i = 0; i < self.rgg_perks.size; i++ )
        self rgg_setperkbundle( self.rgg_perks[ i ] );

    // Staminup event
    if ( isdefined( level.rgg_event_stamina ) && level.rgg_event_stamina )
        self setperk( "specialty_unlimitedsprint" );

    // Crate bonus perk lasts until you die.
    if ( isdefined( self.rgg_bonusperk ) )
        self rgg_setperkbundle( self.rgg_bonusperk );
}

// Does the player have this custom perk (match perk or care package bonus)?
rgg_hascustomperk( entry )
{
    if ( isdefined( self.rgg_perks ) && rgg_inarray( self.rgg_perks, entry ) )
        return 1;
    return isdefined( self.rgg_bonusperk ) && self.rgg_bonusperk == entry;
}

// Tank: double max health for this life. The Juggernaut keeps his own health.
rgg_givetank()
{
    if ( self rgg_iszombie() || !self rgg_hascustomperk( "^5Tank|tank" ) )
        return;
    if ( isdefined( self.rgg_isjug ) && self.rgg_isjug )
        return;
    self.maxhealth = self.maxhealth * 2;
    self.health = self.maxhealth;
    self rgg_restartregen();
}

rgg_setperkbundle( entry )
{
    parts = strtok( entry, "|" );
    specs = strtok( parts[ 1 ], "," );
    for ( i = 0; i < specs.size; i++ )
        if ( specs[ i ] != "turtle" && specs[ i ] != "tank" && specs[ i ] != "speedster" )      // not a real perk: rgg_turtlewatch gives the shield
            self setperk( specs[ i ] );
}

rgg_perkname( entry )
{
    parts = strtok( entry, "|" );
    return parts[ 0 ];
}

rgg_announceperks()
{
    self endon( "disconnect" );
    wait 1.5;
    text = "";
    for ( i = 0; i < self.rgg_perks.size; i++ )
    {
        if ( i > 0 )
            text += ", ";
        text += rgg_perkname( self.rgg_perks[ i ] );
    }
    self iprintln( "^5Your perks this match: ^7" + text );
}

// =====================================================================
//  CARE PACKAGES
// =====================================================================

rgg_carepackageloop()
{
    level endon( "game_ended" );

    // Wait until the pre-match countdown is over.
    wait 1;
    while ( isdefined( level.inprematchperiod ) && level.inprematchperiod )
        wait 0.5;

    // One crate right when the match starts.
    if ( level.rgg_cratestart )
        rgg_dropcrate();

    for ( ;; )
    {
        wait level.rgg_crateinterval;
        rgg_dropcrate();
    }
}

rgg_dropcrate()
{
    // Land on a random player spawn point.
    spawns = rgg_centralspawns();
    if ( spawns.size == 0 )
        return;

    // never on top of another crate (falling ones count too)
    used = [];
    if ( isdefined( level.rgg_crates ) )
        for ( i = 0; i < level.rgg_crates.size; i++ )
            if ( isdefined( level.rgg_crates[ i ] ) )
                used[ used.size ] = level.rgg_crates[ i ];
    free = [];
    for ( i = 0; i < spawns.size; i++ )
    {
        clear = 1;
        for ( j = 0; j < used.size; j++ )
            if ( distancesquared( spawns[ i ].origin, used[ j ].rgg_spot ) < 22500 )   // 150 units
                clear = 0;
        if ( clear )
            free[ free.size ] = spawns[ i ];
    }
    if ( free.size == 0 )
        return;     // every spot has a crate already
    spot = free[ randomint( free.size ) ];
    ground = spot.origin;

    // Start up high, or just under the ceiling if the spot is indoors.
    trace = bullettrace( ground + ( 0, 0, 16 ), ground + ( 0, 0, 1500 ), 0, undefined );
    top = trace[ "position" ] - ( 0, 0, 30 );
    if ( top[ 2 ] < ground[ 2 ] + 40 )
        top = ground + ( 0, 0, 40 );

    crate = spawn( "script_model", top );
    crate setmodel( level.rgg_cratemodel );
    crate.rgg_spot = ground;
    used[ used.size ] = crate;
    level.rgg_crates = used;
    crate.angles = ( 0, randomint( 360 ), 0 );

    rgg_msgall( "^3Care package incoming!" );

    falltime = 2.5;
    if ( top[ 2 ] - ground[ 2 ] < 300 )
        falltime = 0.75;
    crate moveto( ground, falltime, falltime * 0.5, 0 );
    wait falltime;

    crate.rgg_landed = 1;
    crate thread rgg_crateuse();
    crate thread rgg_cratetimeout();
    level thread rgg_cratemarker( crate, ground );
}

rgg_msgall( text )
{
    for ( i = 0; i < level.players.size; i++ )
        level.players[ i ] iprintlnbold( text );
}

rgg_cratetimeout()
{
    self endon( "rgg_opened" );
    wait level.rgg_cratelifetime;
    self notify( "rgg_gone" );
    self delete();
}

// Stand next to the crate and hold Use (Square / X / F) for 1.5 seconds to open it.
rgg_crateuse()
{
    self endon( "rgg_gone" );
    level endon( "game_ended" );

    // hold time is tracked per crate, so two crates on the map can't reset each other
    self.rgg_holds = [];
    for ( ;; )
    {
        wait 0.1;
        for ( i = 0; i < level.players.size; i++ )
        {
            p = level.players[ i ];
            key = p getentitynumber();
            if ( !isalive( p ) || distancesquared( p.origin, self.origin ) > 6400 )
            {
                self.rgg_holds[ key ] = 0;
                p rgg_cratebar_hide();
                continue;
            }

            if ( !isdefined( p.rgg_crateprompt ) || gettime() - p.rgg_crateprompt > 3000 )
            {
                p.rgg_crateprompt = gettime();
                p iprintln( "Hold ^3[{+activate}]^7 to open the care package" );
            }

            if ( !isdefined( self.rgg_holds[ key ] ) )
                self.rgg_holds[ key ] = 0;

            if ( p rgg_wantsuse( self ) )
            {
                self.rgg_holds[ key ] += 0.1;
                p rgg_cratebar_show( self.rgg_holds[ key ] / 1.0 );
                if ( self.rgg_holds[ key ] >= 1.0 )
                {
                    p rgg_cratebar_hide();
                    self notify( "rgg_opened" );
                    p thread rgg_givecratereward();
                    self delete();
                    return;
                }
            }
            else
            {
                self.rgg_holds[ key ] = 0;
                p rgg_cratebar_hide();
            }
        }
    }
}

// Progress bar + "Opening care package..." text while holding the use button.
rgg_cratebar_show( frac )
{
    if ( frac > 1 )
        frac = 1;
    if ( !isdefined( self.rgg_cratebar ) )
    {
        self.rgg_cratebar = self createprimaryprogressbar();
        self.rgg_cratebartext = self createprimaryprogressbartext();
        self.rgg_cratebartext settext( "Opening care package..." );
    }
    self.rgg_cratebar updatebar( frac, 1 );   // fills on its own at 1 bar per second
}

rgg_cratebar_hide()
{
    if ( isdefined( self.rgg_cratebar ) )
    {
        self.rgg_cratebar destroyelem();
        self.rgg_cratebartext destroyelem();
        self.rgg_cratebar = undefined;
        self.rgg_cratebartext = undefined;
    }
}

rgg_givecratereward()
{
    self endon( "disconnect" );

    lasttiers = level.gunprogression.size - 2;   // no skipping onto / past the final weapon
    roll = rgg_cratepick();     // weighted by the cgg_crate_* settings
    if ( roll == 0 && self.gunprogress >= lasttiers )
        roll = 1 + randomint( 9 );

    // Good Modifier: a positive custom mod this gun doesn't have yet.
    if ( roll == 10 )
    {
        if ( self rgg_givegoodmod() )
            return;
        roll = 1;   // already has every good mod: new attachments instead
    }

    if ( roll >= 4 )
    {
        self rgg_cratebonus( roll );
        return;
    }

    tier = self.gunprogress;

    if ( roll == 0 )
    {
        // Skip a gun: counts as a normal promotion (points included).
        self iprintlnbold( "^2Care package: SKIP A GUN!" );
        held = self.rgg_builds[ tier ];
        if ( !isdefined( held ) )
            held = self rgg_tiergun( tier );
        self maps\mp\gametypes\gun::promoteplayer( held );
    }
    else if ( roll == 1 )
    {
        // Re-roll attachments on the current gun.
        self rgg_rerollcurrent();
        self iprintlnbold( "^2Care package: NEW ATTACHMENTS!" );
    }
    else if ( roll == 2 )
    {
        // Bonus perk until you die.
        options = [];
        for ( i = 0; i < level.rgg_perkpool.size; i++ )
        {
            if ( !rgg_inarray( self.rgg_perks, level.rgg_perkpool[ i ] ) )
                options[ options.size ] = level.rgg_perkpool[ i ];
        }
        if ( options.size > 0 )
        {
            self.rgg_bonusperk = options[ randomint( options.size ) ];
            self rgg_setperkbundle( self.rgg_bonusperk );
            if ( self.rgg_bonusperk == "^5Tank|tank" )
                self rgg_givetank();
            self iprintlnbold( "^2Care package: BONUS PERK - " + rgg_perkname( self.rgg_bonusperk ) + " (until you die)" );
            self thread rgg_clearbonusondeath();
        }
        else
            roll = 3;
    }

    if ( roll == 3 )
    {
        // Random grenade / equipment. Stays until you die or move up a gun.
        pick = level.rgg_grenadepool[ randomint( level.rgg_grenadepool.size ) ];
        parts = strtok( pick, "|" );
        weapon = parts[ 1 ];
        count = int( parts[ 3 ] );

        if ( parts[ 2 ] == "lethal" )
            self setoffhandprimaryclass( weapon );
        else
            self setoffhandsecondaryclass( weapon );

        self giveweapon( weapon );
        self setweaponammoclip( weapon, count );
        self iprintlnbold( "^2Care package: " + parts[ 0 ] + " x" + count + "!" );
    }
}

rgg_clearbonusondeath()
{
    self endon( "disconnect" );
    self notify( "rgg_bonuswatch" );
    self endon( "rgg_bonuswatch" );
    self waittill( "death" );
    self.rgg_bonusperk = undefined;
}

// =====================================================================
//  BOTS
// =====================================================================

rgg_bot_gametype_void()
{
}

rgg_addbots()
{
    level endon( "game_ended" );

    if ( level.rgg_botcount <= 0 || !rgg_setting( "cgg_allow_bots", 1 ) )
        return;

    // Wait for the host (a real player) to join first.
    for ( ;; )
    {
        humans = 0;
        for ( i = 0; i < level.players.size; i++ )
        {
            if ( !isdefined( level.players[ i ].pers[ "isBot" ] ) || !level.players[ i ].pers[ "isBot" ] )
                humans++;
        }
        if ( humans > 0 )
            break;
        wait 1;
    }
    wait 2;

    rgg_botsetup();

    // Don't add more if bots are already here (e.g. after a restart).
    existing = 0;
    for ( i = 0; i < level.players.size; i++ )
    {
        if ( isdefined( level.players[ i ].pers[ "isBot" ] ) && level.players[ i ].pers[ "isBot" ] )
            existing++;
    }

    for ( i = existing; i < level.rgg_botcount; i++ )
    {
        if ( !maps\mp\bots\_bot::spawn_bot( "autoassign" ) )
            break;   // server is full
        wait 0.5;
    }
}

// Reads a console setting; if it was never set, creates it with the default.
// Has the host left this modifier's kind switched on?
rgg_modallowed( mod )
{
    if ( !rgg_setting( "cgg_allow_mods", 1 ) )
        return 0;
    if ( rgg_inarray( strtok( "halfmag loud heavy rubber slippery semiauto uncomfortable rusted unpenetrating unwieldy marked", " " ), mod ) )
        return rgg_setting( "cgg_allow_evilmods", 1 );
    if ( rgg_inarray( strtok( "explosive vampire choke stabilizer grippy uranium clean burst spread double fastmag", " " ), mod ) )
        return rgg_setting( "cgg_allow_goodmods", 1 );
    if ( rgg_inarray( strtok( "homing rockets tribarrel reaping", " " ), mod ) )
        return rgg_setting( "cgg_allow_legendary", 1 );
    return 1;   // neutral mods only follow the master switch
}

// Has the host left this random event switched on?
rgg_eventallowed( which )
{
    if ( which == 17 )
        return rgg_setting( "cgg_allow_legendary", 1 );
    if ( which == 4 || which == 12 )
        return rgg_setting( "cgg_allow_bots", 1 );
    if ( which == 13 )
        return rgg_setting( "cgg_allow_dogs", 1 );
    if ( which == 15 )
        return rgg_setting( "cgg_allow_leroy", 1 );
    return 1;
}

rgg_setting( name, def )
{
    if ( getdvar( name ) == "" )
    {
        setdvar( name, def );
        return def;
    }
    return getdvarint( name );
}

// self.pers can carry over into the next match, so wipe our saved builds/perks
// whenever a new match has started.
rgg_checkpers()
{
    if ( isdefined( self.pers[ "rgg_token" ] ) && self.pers[ "rgg_token" ] == level.rgg_matchtoken )
        return;

    self.pers[ "rgg_token" ] = level.rgg_matchtoken;
    self.pers[ "rgg_builds" ] = undefined;
    self.pers[ "rgg_buildmods" ] = undefined;
    self.pers[ "rgg_seenmods" ] = undefined;
    self.pers[ "rgg_souls" ] = undefined;
    self.pers[ "rgg_perks" ] = undefined;
    self.pers[ "rgg_guns" ] = undefined;
    self.rgg_builds = undefined;
    self.rgg_perks = undefined;
}

// The game can turn an attachment combo it doesn't like into a simpler gun instead
// of refusing it. Take that gun back before trying the next combo.
rgg_takeleftovers( before )
{
    list = self getweaponslist();
    for ( i = 0; i < list.size; i++ )
        if ( !rgg_inarray( before, list[ i ] ) )
            self takeweapon( list[ i ] );
}

// Gives the player a brand-new random build for the gun they're on.
rgg_rerollcurrent()
{
    tier = self.gunprogress;
    old = self.rgg_builds[ tier ];
    self.rgg_builds[ tier ] = undefined;
    self.pers[ "rgg_builds" ] = self.rgg_builds;
    if ( !isalive( self ) )
        return;   // they'll get the new build when they respawn
    if ( isdefined( old ) )
        self takeweapon( old );
    newweapon = self rgg_giveprogressionweapon( tier, self rgg_tiergun( tier ) );
    self switchtoweapon( newweapon );
}

// =====================================================================
//  KILL HOOK  (runs before Gun Game scores a death)
// =====================================================================
// Did this kill come from the Soul Reaping gun itself? (not a knife, grenade or scorestreak)
rgg_reapsoul( sweapon, smeansofdeath )
{
    if ( !isalive( self ) || self rgg_iszombie() || !isdefined( sweapon ) || !isdefined( smeansofdeath ) || smeansofdeath == "MOD_MELEE" )
        return;
    reaper = self rgg_hasgunmod( "reaper" );
    if ( !reaper && !self rgg_hasgunmod( "reaping" ) )
        return;
    // the start of the name is the same for underbarrel and left-hand versions (gl_an94_mp, fnp45_lh_mp)
    name = strtok( self.rgg_builds[ self.gunprogress ], "_" );
    fromrocket = sweapon == "usrpg_mp" && isdefined( self.rgg_rockettime ) && gettime() - self.rgg_rockettime < 5000;
    if ( !issubstr( sweapon, name[ 0 ] ) && !fromrocket && !( name[ 0 ] == "crossbow" && sweapon == "explosive_bolt_mp" ) )
        return;

    add = rgg_setting( "cgg_reaphealth", 50 );
    if ( !reaper )
        add = add * self rgg_modcount( "reaping" );
    // Reaper's Blessing: half as much health again (75), and every bullet you
    // fire does 1 more damage until the match ends.
    if ( reaper )
    {
        add = int( add * 1.5 );
        if ( !isdefined( self.pers[ "rgg_souldamage" ] ) )
            self.pers[ "rgg_souldamage" ] = 0;
        self.pers[ "rgg_souldamage" ]++;
    }
    if ( add <= 0 )
        return;
    if ( !isdefined( self.pers[ "rgg_souls" ] ) )
        self.pers[ "rgg_souls" ] = 0;
    self.pers[ "rgg_souls" ] += add;
    full = self.health >= self.maxhealth;
    self.maxhealth += add;
    self.health += add;
    if ( full )
        self rgg_restartregen();
    if ( reaper )
        self iprintlnbold( "^6Reaper's Blessing: ^7+" + add + " max health, +" + self.pers[ "rgg_souldamage" ] + " damage" );
    else
        self iprintlnbold( "^3Soul Reaping: ^7+" + add + " max health! (now " + self.maxhealth + ")" );
}

// Soul Reaping health comes back on every spawn until the match ends.
rgg_givesouls()
{
    if ( self rgg_iszombie() || !isdefined( self.pers[ "rgg_souls" ] ) || self.pers[ "rgg_souls" ] <= 0 )
        return;
    self.maxhealth += self.pers[ "rgg_souls" ];
    self.health = self.maxhealth;
    self rgg_restartregen();
}

// The game remembers your full health when healing starts up, so start it again.
rgg_restartregen()
{
    self notify( "end_healthregen" );
    self thread maps\mp\gametypes\_healthoverlay::playerhealthregen();
}

rgg_onplayerkilled( einflictor, attacker, idamage, smeansofdeath, sweapon, vdir, shitloc, psoffsettime, deathanimduration )
{
    // Dying ends your kill streak.
    self.rgg_streak = 0;

    // Leave A Gift: drop a live grenade where you died.
    if ( isdefined( level.rgg_event_gift ) && level.rgg_event_gift )
        self thread rgg_dropgift( self.origin );

    // BOOM deaths don't count: no demotion, no humiliation.
    if ( isdefined( self.rgg_boom ) && self.rgg_boom )
    {
        self.rgg_boom = 0;
        return;
    }

    // Mortar deaths (no player behind them) don't count either.
    if ( isdefined( level.rgg_mortaractive ) && level.rgg_mortaractive && ( !isdefined( attacker ) || !isplayer( attacker ) ) )
        return;

    // Tomahawk kills count as knife kills = humiliation.
    if ( isdefined( sweapon ) && sweapon == "hatchet_mp" && isdefined( attacker ) && isplayer( attacker ) && attacker != self )
        smeansofdeath = "MOD_MELEE";

    // Leroy: whoever kills him gets a new perk until death. His own kills
    // never knock anyone back a gun.
    if ( isdefined( attacker ) && isdefined( attacker.rgg_leroy ) && attacker != self )
        return;
    if ( isdefined( self.rgg_leroy ) )
    {
        if ( isdefined( attacker ) && isplayer( attacker ) && attacker != self )
            attacker rgg_leroyreward();
        return;
    }

    // Soul Reaping: every kill with the gun gives max health for the rest of the match.
    if ( isdefined( attacker ) && isplayer( attacker ) && attacker != self )
        attacker rgg_reapsoul( sweapon, smeansofdeath );

    // Kill streak callouts.
    if ( isdefined( attacker ) && isplayer( attacker ) && attacker != self )
    {
        if ( !isdefined( attacker.rgg_streak ) )
            attacker.rgg_streak = 0;
        attacker.rgg_streak++;
        if ( attacker.rgg_streak == 10 )
            attacker rgg_voiceline( "cgg_ten_kills" );   // only they hear it
        // callout at the streak setting (5) and again at double it (10)
        if ( level.rgg_calloutstreak > 0 && ( attacker.rgg_streak == level.rgg_calloutstreak || attacker.rgg_streak == level.rgg_calloutstreak * 2 ) )
            attacker thread rgg_callout( attacker.rgg_streak );
    }

    if ( isdefined( self.rgg_zombie ) && self.rgg_zombie )
        return;     // zombie kills don't move anyone up a gun

    // Hellhound kills: half a humiliation. Every 2nd hound death knocks you back a gun.
    if ( ( isdefined( sweapon ) && sweapon == "dog_bite_mp" ) || ( isdefined( attacker ) && isdefined( attacker.rgg_hound ) ) )
    {
        if ( !isdefined( self.pers[ "rgg_houndbites" ] ) )
            self.pers[ "rgg_houndbites" ] = 0;
        self.pers[ "rgg_houndbites" ]++;
        if ( self.pers[ "rgg_houndbites" ] % 2 == 0 )
        {
            before = self.gunprogress;
            self thread maps\mp\gametypes\gun::demoteplayer();
            if ( isdefined( level.rgg_event_humiliated ) && level.rgg_event_humiliated && isdefined( before ) && self.gunprogress < before && self.gunprogress > 0 )
                self.gunprogress--;
            self iprintlnbold( "^1HOUND HUMILIATION! ^7Two hound deaths knocked you back a gun!" );
        }
        else
            self iprintlnbold( "^3HALF HUMILIATED! ^7One more hound death knocks you back a gun." );
        return;
    }

    // Rocket Rifle kills count for your gun: Gun Game only moves you up for the
    // gun you're on, so report the kill as that gun.
    if ( isdefined( sweapon ) && sweapon == "usrpg_mp" && isdefined( attacker ) && isplayer( attacker ) && attacker != self
        && isdefined( attacker.rgg_rockettime ) && gettime() - attacker.rgg_rockettime < 5000
        && isdefined( attacker.gunprogress ) && isdefined( attacker.rgg_builds ) && isdefined( attacker.rgg_builds[ attacker.gunprogress ] ) )
        sweapon = attacker.rgg_builds[ attacker.gunprogress ];

    before = self.gunprogress;
    self [[ level.rgg_origonplayerkilled ]]( einflictor, attacker, idamage, smeansofdeath, sweapon, vdir, shitloc, psoffsettime, deathanimduration );

    // Humiliated event: a humiliation knocks you back one extra gun
    if ( isdefined( level.rgg_event_humiliated ) && level.rgg_event_humiliated && isdefined( before ) && isdefined( self.gunprogress )
        && self.gunprogress < before && self.gunprogress > 0 )
    {
        self.gunprogress--;
        self iprintlnbold( "^1HUMILIATED! ^7Knocked back 2 guns!" );
    }
}

// Announces a player's kill streak and pings them on everyone's map.
rgg_callout( streak )
{
    if ( !isdefined( streak ) )
        streak = level.rgg_calloutstreak;
    rgg_msgall( "^1CAUTION: ^7" + self.name + " is on a " + streak + " kill streak!" );

    if ( !isdefined( level.rgg_calloutnext ) )
        level.rgg_calloutnext = 0;
    objid = level.rgg_calloutobj + level.rgg_calloutnext;
    level.rgg_calloutnext = ( level.rgg_calloutnext + 1 ) % 8;

    rgg_objadd( objid, self.origin, "compass_waypoint_kill" );
    objective_onentity( objid, self );

    self rgg_waitcallout();

    objective_delete( objid );
}

rgg_waitcallout()
{
    self endon( "disconnect" );
    wait level.rgg_callouttime;
}

// =====================================================================
//  ROULETTE WHEEL
// =====================================================================
// The wheel picks every random event: rgg_eventloop() chooses the winner, this
// shows the wheel spinning through the event names and landing on it.
rgg_eventnames()
{
    return strtok( "^5Leave A Gift|^2Staminup|^2Headshot223|^2Supply Drops|^5Clankers!!!|^1Watch The Skies|^2Rocket Rifle|^5One Shot|^2Lightning Rounds|^2Unlimited Lethals|^1Damn Its Got Some Kick!|^1Humiliated|^1Zombie Horde|^1Hellhounds|^5Elasticity|^5Leroy|^1Face Huggers|^3Legendary Jackpot|^1Ice Rink|^5Juggernaut|^1Marked|^2Mulligan|^1BOOM|^1Sticks and Stones", "|" );
}

rgg_spinwheel( result )
{
    level endon( "game_ended" );

    names = rgg_eventnames();
    if ( result < 0 || result >= names.size )
        return;
    rgg_toplock();

    // Names are pictures in the Lobster font (mod.ff), or plain text without them.
    if ( level.rgg_fontart )
    {
        header = rgg_toppic( 70 );
        header setshader( "cgg_wheel_title", 200, 25 );
        slot = rgg_toppic( 100 );
    }
    else
    {
        header = createserverfontstring( "objective", 1.6 );
        header setpoint( "CENTER", "TOP", 0, 70 );
        header settext( "^7ROULETTE WHEEL" );
        header.hidewheninmenu = 1;
        slot = createserverfontstring( "objective", 2.4 );
        slot setpoint( "CENTER", "TOP", 0, 100 );
        slot.hidewheninmenu = 1;
    }

    // events to spin past, in a random order
    order = [];
    for ( i = 0; i < names.size; i++ )
        if ( i != result && i != 16 && rgg_eventallowed( i ) )
            order[ order.size ] = i;
    order = rgg_shuffle( order );

    // Ba-da-ba-da-ba: the wheel spins up.
    rgg_wheelsound( "cgg_wheel_start" );
    n = 0;
    up = strtok( "4 3 3 2 2 1 1 1 1", " " );       // game steps (1/20 s) per name
    for ( i = 0; i < up.size; i++ )
    {
        if ( order.size > 0 )
            rgg_wheelshow( slot, order[ n % order.size ], names );
        n++;
        wait int( up[ i ] ) * 0.05;
    }
    // 12 ticks (tick-tick-tick, 4 times), every tick slower than the last ones.
    ticks = strtok( "3 3 3 4 4 5 5 6 7 8 9 11", " " );
    for ( i = 0; i < ticks.size; i++ )
    {
        if ( order.size > 0 )
            rgg_wheelshow( slot, order[ n % order.size ], names );
        n++;
        rgg_wheelsound( "cgg_wheel_tick" + ( i % 3 + 1 ) );
        wait int( ticks[ i ] ) * 0.05;
    }

    // Flash the result. The name color picks the sound: red = bad (Da-Ba-Da),
    // blue = neutral (Ba-Ding), the rest = good (Ba-Da-Ba).
    rgg_wheelshow( slot, result, names );
    kind = getsubstr( names[ result ], 0, 2 );
    if ( kind == "^1" )
        rgg_wheelsound( "cgg_wheel_bad" );
    else if ( kind == "^5" )
        rgg_wheelsound( "cgg_wheel_neutral" );
    else
        rgg_wheelsound( "cgg_wheel_good" );
    for ( i = 0; i < 4; i++ )
    {
        slot.alpha = 0;
        wait 0.2;
        slot.alpha = 1;
        wait 0.2;
    }

    if ( level.rgg_fontart )
    {
        header destroy();
        slot destroy();
    }
    else
    {
        header destroyelem();
        slot destroyelem();
    }
    level.rgg_topbusy = undefined;
}

// Slot machine sounds, heard by everyone (in mod.all.sabl).
rgg_wheelsound( alias )
{
    if ( !rgg_setting( "cgg_allow_wheelsound", 1 ) )
        return;
    for ( i = 0; i < level.players.size; i++ )
        level.players[ i ] playlocalsound( alias );
}

// One name on the wheel, as a picture or as text.
rgg_wheelshow( slot, index, names )
{
    if ( level.rgg_fontart )
        slot setshader( "cgg_wheel_" + index, 304, 38 );
    else
        slot settext( names[ index ] );
}

// An empty picture spot at the top middle of everyone's screen.
rgg_toppic( y )
{
    pic = newhudelem();
    pic.horzalign = "center"; pic.vertalign = "top";
    pic.alignx = "center"; pic.aligny = "middle";
    pic.x = 0; pic.y = y;
    pic.alpha = 1; pic.archived = 0; pic.hidewheninmenu = 1;
    return pic;
}

// Adds value to a "last 3" list and returns the new list.
rgg_remember( past, value )
{
    out = [];
    if ( isdefined( past ) )
    {
        first = 0;
        if ( past.size >= 3 )
            first = past.size - 2;
        for ( i = first; i < past.size; i++ )
            out[ out.size ] = past[ i ];
    }
    out[ out.size ] = value;
    return out;
}

rgg_applywheel( result )
{
    if ( result == 0 )
        rgg_wheel_juggernaut();
    else if ( result == 1 )
        rgg_wheel_marked();
    else if ( result == 2 )
        rgg_wheel_mulligan();
    else if ( result == 3 )
        rgg_wheel_boom();
    else
        rgg_wheel_sticksandstones();
}

// ---- rankings: first = furthest along the gun ladder, last = least ----
rgg_rankvalue( p )
{
    prog = 0;
    if ( isdefined( p.gunprogress ) )
        prog = p.gunprogress;
    sc = 0;
    if ( isdefined( p.pers[ "score" ] ) )
        sc = p.pers[ "score" ];
    return prog * 100000 + sc;
}

rgg_findplace( wantfirst )
{
    best = undefined;
    ties = [];
    for ( i = 0; i < level.players.size; i++ )
    {
        p = level.players[ i ];
        if ( !isdefined( p.gunprogress ) )
            continue;
        v = rgg_rankvalue( p );
        if ( !isdefined( best ) || ( wantfirst && v > best ) || ( !wantfirst && v < best ) )
        {
            best = v;
            ties = [];
            ties[ 0 ] = p;
        }
        else if ( v == best )
            ties[ ties.size ] = p;
    }
    if ( ties.size == 0 )
        return undefined;
    return ties[ randomint( ties.size ) ];
}

// ---- JUGGERNAUT ----
rgg_wheel_juggernaut()
{
    p = rgg_findplace( 0 );
    if ( !isdefined( p ) )
        return;
    rgg_msgall( "^1JUGGERNAUT: ^7" + p.name + " has " + level.rgg_jugmult + "x health!" );
    if ( isalive( p ) )
        p thread rgg_makejuggernaut();
    else
        p.rgg_jugpending = 1;   // happens when they respawn
}

rgg_makejuggernaut()
{
    self endon( "disconnect" );
    self.rgg_jugpending = 0;
    wait 0.05;
    self.maxhealth = 100 * level.rgg_jugmult;
    self.health = self.maxhealth;
    self iprintlnbold( "^1You are the JUGGERNAUT! (until you die)" );
    level thread rgg_nameplate( self, "JUGGERNAUT" );
    self.rgg_isjug = 1;

    self waittill( "death" );
    self.rgg_isjug = 0;
    self.maxhealth = 100;
}

// Floating icon over a JUGGERNAUT or LEROY. One icon per viewer, shown only while
// that player can see him, so it doesn't give him away through walls.
rgg_nameplate( jug, label )
{
    level endon( "game_ended" );
    plates = [];
    owners = [];
    while ( isdefined( jug ) && isalive( jug ) )
    {
        for ( i = 0; i < level.players.size; i++ )
        {
            p = level.players[ i ];
            if ( p == jug || p istestclient() )
                continue;
            n = p getentitynumber();
            // new player in a slot someone left: their icon needs making again
            if ( !isdefined( plates[ n ] ) || !isdefined( owners[ n ] ) || owners[ n ] != p )
            {
                plate = newclienthudelem( p );
                plate.x = 0;
                plate.y = 0;
                plate.z = 82;       // height above his feet
                plate.alpha = 0;
                // the game won't draw text that follows a player, so it's an icon
                plate setshader( "compass_waypoint_kill", 8, 8 );
                plate setwaypoint( 1 );
                plate settargetent( jug );
                plates[ n ] = plate;
                owners[ n ] = p;
            }
            if ( isalive( p ) && bullettracepassed( p geteye(), jug.origin + ( 0, 0, 55 ), 0, p ) )
                plates[ n ].alpha = 1;
            else
                plates[ n ].alpha = 0;
        }
        wait 0.1;
    }
    keys = getarraykeys( plates );
    for ( i = 0; i < keys.size; i++ )
        if ( isdefined( plates[ keys[ i ] ] ) )
            plates[ keys[ i ] ] destroy();
}

// Bottom left, under the event timers: tells you if you are the JUGGERNAUT.
rgg_jugsign()
{
    self endon( "disconnect" );
    level endon( "game_ended" );
    self waittill( "spawned_player" );
    sign = newclienthudelem( self );
    sign.horzalign = "left"; sign.vertalign = "bottom";
    sign.alignx = "left"; sign.aligny = "bottom";
    sign.x = 12; sign.y = -112;
    sign.font = "objective"; sign.fontscale = 1.3;
    sign.alpha = 1; sign.archived = 0; sign.hidewheninmenu = 1;
    shown = -1;
    for ( ;; )
    {
        has = 0;
        if ( isalive( self ) && isdefined( self.rgg_isjug ) && self.rgg_isjug )
            has = 1;
        if ( has != shown )
        {
            shown = has;
            if ( has )
            {
                sign.color = ( 1, 0.25, 0.2 );
                sign settext( "JUGGERNAUT: YES" );
            }
            else
            {
                sign.color = ( 0.7, 0.7, 0.7 );
                sign settext( "JUGGERNAUT: NO" );
            }
        }
        wait 0.25;
    }
}

// Weapon switching is off while the next gun comes out. If the game never says
// the gun changed, switch it back on anyway.
rgg_cyclesafety()
{
    self endon( "disconnect" );
    self endon( "death" );
    wait 2;
    self enableweaponcycling();
}

// Fast Mag (War Machine): the first grenade you load fills the whole drum.
rgg_fastmagwatch()
{
    self endon( "disconnect" );
    lastclip = -1;
    laststock = -1;
    for ( ;; )
    {
        wait 0.05;
        weapon = self getcurrentweapon();
        if ( !isalive( self ) || !( self rgg_hasgunmod( "fastmag" ) || ( self rgg_hasgunmod( "optimized" ) && getsubstr( weapon, 0, 12 ) == "m32_wager_mp" ) ) )
        {
            lastclip = -1;
            wait 0.2;
            continue;
        }
        clip = self getweaponammoclip( weapon );
        stock = self getweaponammostock( weapon );
        // one more in the gun and one fewer in reserve = a grenade just went in
        if ( lastclip >= 0 && clip == lastclip + 1 && stock < laststock )
        {
            add = weaponclipsize( weapon ) - clip;
            if ( add > stock )
                add = stock;
            if ( add > 0 )
            {
                clip += add;
                stock -= add;
                self setweaponammoclip( weapon, clip );
                self setweaponammostock( weapon, stock );
            }
        }
        lastclip = clip;
        laststock = stock;
    }
}

rgg_islegendary( mod )
{
    return mod == "homing" || mod == "rockets" || mod == "tribarrel" || mod == "reaping" || mod == "reaper" || mod == "mauler";
}

// ---- MARKED ----
rgg_wheel_marked()
{
    p = rgg_findplace( 1 );
    if ( !isdefined( p ) )
        return;
    rgg_msgall( "^3MARKED: ^7" + p.name + " is on everyone's map for " + level.rgg_marktime + " seconds!" );
    p thread rgg_markplayer();
}

rgg_markplayer()
{
    objid = 31;   // high objective slot so it doesn't clash with Gun Game's own
    rgg_objadd( objid, self.origin, "compass_waypoint_kill" );
    objective_onentity( objid, self );

    self rgg_waitmarked();

    objective_delete( objid );
}

rgg_waitmarked()
{
    self endon( "disconnect" );
    wait level.rgg_marktime;
}

// ---- MULLIGAN ----
rgg_wheel_mulligan()
{
    rgg_msgall( "^5MULLIGAN: ^7everyone gets new attachments and perks!" );
    for ( i = 0; i < level.players.size; i++ )
    {
        p = level.players[ i ];
        if ( !isdefined( p.gunprogress ) )
            continue;

        // New perks
        p clearperks();
        p.rgg_perks = undefined;
        p.pers[ "rgg_perks" ] = undefined;
        p.rgg_bonusperk = undefined;
        p rgg_applyperks();

        // New attachments on the current gun
        p rgg_rerollcurrent();
    }
}

// ---- BOOM ----
rgg_wheel_boom()
{
    alive = [];
    for ( i = 0; i < level.players.size; i++ )
    {
        if ( isalive( level.players[ i ] ) )
            alive[ alive.size ] = level.players[ i ];
    }
    if ( alive.size == 0 )
        return;

    // a quarter of the lobby, rounded down, but always at least one
    count = int( level.players.size / 4 );
    if ( count < 1 )
        count = 1;
    if ( count > alive.size )
        count = alive.size;
    if ( count < 1 )
    {
        rgg_msgall( "^1BOOM: ^7nobody alive to explode!" );
        return;
    }
    victims = rgg_shuffle( alive );

    names = "";
    for ( i = 0; i < count; i++ )
    {
        if ( i > 0 )
            names += ", ";
        names += victims[ i ].name;
    }
    rgg_msgall( "^1BOOM: ^7" + count + " player(s) explode! (" + names + ")" );

    for ( i = 0; i < count; i++ )
        victims[ i ] thread rgg_explode();
}

rgg_explode()
{
    self endon( "disconnect" );
    wait randomfloat( 1.5 );
    if ( !isalive( self ) )
        return;

    self.rgg_boom = 1;
    // Visible explosion right on them.
    self magicgrenadetype( "frag_grenade_mp", self.origin + ( 0, 0, 20 ), ( 0, 0, 0 ), 0.05 );
    wait 0.15;
    if ( isalive( self ) )
    {
        self.rgg_boom = 1;
        self dodamage( self.health + 100000, self.origin );
    }
    wait 0.5;
    self.rgg_boom = 0;
}

// ---- STICKS AND STONES ----
rgg_wheel_sticksandstones()
{
    rgg_msgall( "^2STICKS AND STONES: ^7no reserve ammo for 20 seconds, everyone gets a tomahawk! Tomahawk kills humiliate!" );
    level thread rgg_sticksammo();
    for ( i = 0; i < level.players.size; i++ )
    {
        p = level.players[ i ];
        if ( !isalive( p ) )
            continue;

        p rgg_emptyreserves();
        p rgg_givetomahawks();
    }
    wait 0.5;   // check again: anyone who didn't get them (or lost them) gets them now
    for ( i = 0; i < level.players.size; i++ )
    {
        p = level.players[ i ];
        if ( !isalive( p ) )
            continue;
        p rgg_emptyreserves();
        if ( !p hasweapon( "hatchet_mp" ) || p getweaponammoclip( "hatchet_mp" ) + p getweaponammostock( "hatchet_mp" ) < 1 )
            p rgg_givetomahawks();
    }
}

// Gun Game keeps topping up reserve ammo, so keep emptying it for 20 seconds
// (this also covers new guns and respawns), then give it back.
rgg_sticksammo()
{
    level notify( "rgg_sticksammo" );
    level endon( "rgg_sticksammo" );
    level endon( "game_ended" );
    level thread rgg_eventtimer( "^2Sticks and Stones", 20 );
    level thread rgg_eventbanner( "^1STICKS AND STONES", "^7No reserve ammo for 20 seconds!" );
    level.rgg_sticks = 1;
    for ( i = 0; i < level.players.size; i++ )
    {
        level.players[ i ].rgg_needaxe = 0;     // the living already got one
        level.players[ i ].rgg_axetier = level.players[ i ].gunprogress;
    }
    for ( t = 0; t < 400; t++ )     // 400 x 0.05 s = 20 s
    {
        for ( i = 0; i < level.players.size; i++ )
        {
            p = level.players[ i ];
            if ( !isalive( p ) )
            {
                p.rgg_needaxe = 10;     // give one 0.5 s after they respawn
                continue;
            }
            p rgg_emptyreserves();
            if ( !isdefined( p.rgg_needaxe ) )
                p.rgg_needaxe = 10;
            // new gun (promoted or knocked back): another tomahawk
            if ( isdefined( p.gunprogress ) )
            {
                if ( isdefined( p.rgg_axetier ) && p.rgg_axetier != p.gunprogress )
                    p.rgg_needaxe = 10;
                p.rgg_axetier = p.gunprogress;
            }
            if ( p.rgg_needaxe > 0 )
            {
                p.rgg_needaxe--;
                if ( p.rgg_needaxe == 0 && !( isdefined( p.rgg_zombie ) && p.rgg_zombie ) )
                    p rgg_givetomahawks();
            }
        }
        wait 0.05;
    }
    level.rgg_sticks = 0;
    for ( i = 0; i < level.players.size; i++ )
        if ( isalive( level.players[ i ] ) )
            level.players[ i ] rgg_restorereserves();
    level thread rgg_eventbanner( "^2STICKS AND STONES OVER", "^2Sticks and Stones ^7is over: ammo is back!" );
}

rgg_infiniteammo()
{
    self endon( "death" );
    self endon( "disconnect" );
    for ( ;; )
    {
        wait 0.1;
        if ( isdefined( level.rgg_sticks ) && level.rgg_sticks )
            continue;
        self givemaxammo( self getcurrentweapon() );
    }
}

rgg_restorereserves()
{
    weapons = self getweaponslist();
    lethals = rgg_lethalpool();
    for ( w = 0; w < weapons.size; w++ )
    {
        skip = ( weapons[ w ] == "knife_mp" );
        for ( j = 0; j < lethals.size && !skip; j++ )
            if ( weapons[ w ] == lethals[ j ][ 1 ] )
                skip = 1;
        if ( !skip )
            self givemaxammo( weapons[ w ] );
    }
}

// Every gun's reserve ammo to 0 (all guns, not just ones the game calls primary,
// and without asking the engine about custom builds, which can crash it).
rgg_emptyreserves()
{
    weapons = self getweaponslist();
    lethals = rgg_lethalpool();
    for ( w = 0; w < weapons.size; w++ )
    {
        skip = ( weapons[ w ] == "knife_mp" );
        for ( j = 0; j < lethals.size && !skip; j++ )
            if ( weapons[ w ] == lethals[ j ][ 1 ] )
                skip = 1;
        if ( !skip )
            self setweaponammostock( weapons[ w ], 0 );
    }
}

// Two tomahawks, usable right away (swaps out whatever lethal you had).
rgg_givetomahawks()
{
    pool = rgg_lethalpool();
    for ( j = 0; j < pool.size; j++ )
        if ( pool[ j ][ 1 ] != "hatchet_mp" && self hasweapon( pool[ j ][ 1 ] ) )
            self takeweapon( pool[ j ][ 1 ] );
    self enableoffhandweapons();
    self giveweapon( "hatchet_mp" );
    self setoffhandprimaryclass( "hatchet_mp" );
    // grenades count from both clip and reserve: 1 + 1 = 2 tomahawks
    self setweaponammoclip( "hatchet_mp", 1 );
    self setweaponammostock( "hatchet_mp", 1 );
    self iprintln( "^2Lethal: ^7Combat Axe x2" );
}

// Gun Game skips the bot setup, so do the parts the bots need (only once).
rgg_botsetup()
{
    if ( isdefined( level.rgg_botsetupdone ) )
        return;
    level.rgg_botsetupdone = 1;
    level.bot_gametype = ::rgg_bot_gametype_void;
    setdvar( "bot_difficulty", level.rgg_botdifficulty );
    level.bot_difficulty = maps\mp\bots\_bot::bot_get_difficulty();
    maps\mp\bots\_bot::bot_set_difficulty();
}

// =====================================================================
//  DAMAGE HOOK  (Headshot223)
// =====================================================================
rgg_playerdamage( einflictor, eattacker, idamage, idflags, smeansofdeath, sweapon, vpoint, vdir, shitloc, psoffsettime, boneindex )
{
    // zombies never hurt each other
    if ( isdefined( eattacker ) && isplayer( eattacker ) && eattacker != self && self rgg_iszombie() && eattacker rgg_iszombie() )
        return;

    // Ray Gun: one shot on zombies (not Leroy).
    if ( isdefined( eattacker ) && isplayer( eattacker ) && eattacker != self && self rgg_iszombie()
        && !isdefined( self.rgg_leroy ) && rgg_israygun( sweapon ) )
    {
        self [[ level.rgg_origplayerdamage ]]( einflictor, eattacker, self.maxhealth + 1000, idflags, smeansofdeath, sweapon, vpoint, vdir, shitloc, psoffsettime, boneindex );
        return;
    }

    // Sticks and Stones: a thrown tomahawk always kills in one hit (not Leroy).
    if ( isdefined( level.rgg_sticks ) && level.rgg_sticks && isdefined( sweapon ) && sweapon == "hatchet_mp"
        && isdefined( eattacker ) && isplayer( eattacker ) && eattacker != self && !isdefined( self.rgg_leroy ) )
    {
        self [[ level.rgg_origplayerdamage ]]( einflictor, eattacker, self.maxhealth + 1000, idflags, smeansofdeath, sweapon, vpoint, vdir, shitloc, psoffsettime, boneindex );
        return;
    }

    if ( isdefined( level.rgg_event_headshots ) && level.rgg_event_headshots
        && isdefined( eattacker ) && isplayer( eattacker ) && eattacker != self )
    {
        headshot = 0;
        if ( isdefined( smeansofdeath ) && smeansofdeath == "MOD_HEAD_SHOT" )
            headshot = 1;
        if ( isdefined( shitloc ) && ( shitloc == "head" || shitloc == "helmet" ) )
            headshot = 1;
        melee = ( isdefined( smeansofdeath ) && smeansofdeath == "MOD_MELEE" );
        // explosives (grenades, rockets, launchers, Explosive Rounds blasts) still kill
        if ( isdefined( smeansofdeath ) && ( smeansofdeath == "MOD_GRENADE" || smeansofdeath == "MOD_GRENADE_SPLASH"
            || smeansofdeath == "MOD_PROJECTILE" || smeansofdeath == "MOD_PROJECTILE_SPLASH" || smeansofdeath == "MOD_EXPLOSIVE" ) )
            melee = 1;

        // Uranium Tipped poison ticks still hurt
        if ( isdefined( self.rgg_dottick ) && self.rgg_dottick )
            melee = 1;
        if ( !headshot && !melee )
            return;   // no damage
    }

    // Zombie swipes: three hits kill, whatever your health is.
    if ( isdefined( eattacker ) && isplayer( eattacker ) && eattacker != self && eattacker rgg_iszombie()
        && isdefined( smeansofdeath ) && smeansofdeath == "MOD_MELEE" )
    {
        self [[ level.rgg_origplayerdamage ]]( einflictor, eattacker, int( self.maxhealth / 3 ) + 1, idflags, smeansofdeath, sweapon, vpoint, vdir, shitloc, psoffsettime, boneindex );
        return;
    }

    isbullet = isdefined( smeansofdeath ) && ( smeansofdeath == "MOD_RIFLE_BULLET" || smeansofdeath == "MOD_PISTOL_BULLET" || smeansofdeath == "MOD_HEAD_SHOT" );
    byplayer = isdefined( eattacker ) && isplayer( eattacker ) && eattacker != self;

    // MOAB Mauler: rocket kills send bodies flying too.
    if ( byplayer && !isbullet && eattacker rgg_hasgunmod( "mauler" ) )
    {
        self.rgg_knocktime = gettime();
        rgg_ragdollhook();
    }

    if ( byplayer && isbullet )
    {
        // Rocket Shots: the gun's bullets are replaced, only the rockets hurt.
        if ( eattacker rgg_hasgunmod( "rockets" ) )
            return;

        // Knockback II: the body goes flying if this hit kills.
        if ( eattacker rgg_hasgunmod( "knockback" ) || eattacker rgg_hasgunmod( "booming" ) )
        {
            self.rgg_knocktime = gettime();
            rgg_ragdollhook();
        }

        // Gyrojet: more damage the farther the rocket flies.
        if ( isdefined( sweapon ) && issubstr( sweapon, "gyrojet_mp" ) )
        {
            head = smeansofdeath == "MOD_HEAD_SHOT" || ( isdefined( shitloc ) && ( shitloc == "head" || shitloc == "helmet" ) );
            dist = distance( eattacker.origin, self.origin );
            if ( dist > 1980 && eattacker rgg_hasgunmod( "fixer" ) )
                dist = 1980;    // 165 feet: it never gets past its best range
            idamage = rgg_gyrojetdamage( idamage, dist, head, sweapon );
        }

        // Range Fixer: no damage drop-off.
        if ( isdefined( sweapon ) && eattacker rgg_hasgunmod( "fixer" ) )
            idamage = rgg_nofalloff( idamage, sweapon, smeansofdeath == "MOD_HEAD_SHOT" || ( isdefined( shitloc ) && ( shitloc == "head" || shitloc == "helmet" ) ) );

        // Un Penetrating Rounds: a headshot only does as much as a chest shot.
        if ( isdefined( shitloc ) && ( shitloc == "head" || shitloc == "helmet" ) && isdefined( sweapon ) && eattacker rgg_hasgunmod( "unpenetrating" ) )
        {
            parts = strtok( sweapon, "+" );
            idamage = int( idamage * 100 / rgg_headbonus( parts[ 0 ] ) + 0.5 );
            if ( idamage < 1 )
                idamage = 1;
        }

        // One Shot event: any bullet kills.
        if ( isdefined( level.rgg_event_oneshot ) && level.rgg_event_oneshot )
            idamage = self.health + 100000;

        // Barrel Choke mod: less damage drop-off at range (up to +35% far away)
        // Damascus Barrel: the same, but up to +50%. Range Fixer keeps the +35%.
        damascus = eattacker rgg_hasgunmod( "damascus" );
        chokes = eattacker rgg_modcount( "choke" ) + eattacker rgg_hasgunmod( "fixer" );
        dist = distance( eattacker.origin, self.origin );
        if ( dist > 600 && ( damascus || chokes ) )
        {
            far = ( dist - 600 ) / 3000;
            extra = far;
            if ( extra > 0.35 )
                extra = 0.35;
            boost = 1 + extra * chokes;
            if ( damascus )
            {
                if ( far > 0.5 )
                    far = 0.5;
                boost += far;
            }
            idamage = int( idamage * boost );
        }

        // Rusted Barrel: 10% less damage at range
        rust = eattacker rgg_modcount( "rusted" );
        if ( rust && dist > 600 )
        {
            for ( i = 0; i < rust; i++ )
                idamage = idamage * 0.9;
            idamage = int( idamage + 0.5 );
            if ( idamage < 1 )
                idamage = 1;
        }

        // Clean Barrel: 10% more damage at any range. Damascus Barrel: 20%.
        cleans = eattacker rgg_modcount( "clean" ) + damascus * 2;
        if ( cleans )
            idamage = int( idamage * ( 1 + cleans * 0.1 ) + 0.5 );

        // Blood Bullets: 35% more damage (the shooter pays in rgg_bloodwatch)
        // Dracula's Blessing: the same, for free, plus Vampire's healing below
        dracula = eattacker rgg_hasgunmod( "dracula" );
        if ( dracula )
            eattacker thread rgg_draculastamina();
        bloods = eattacker rgg_modcount( "blood" ) + dracula;
        if ( bloods )
            idamage = int( idamage * ( 1 + bloods * 0.35 ) );

        // Full Rubber Jacket mod: the shooter's gun does 25% less damage.
        rubbers = eattacker rgg_modcount( "rubber" );
        if ( rubbers )
        {
            for ( i = 0; i < rubbers; i++ )
                idamage = idamage * 0.75;
            idamage = int( idamage );
            if ( idamage < 1 )
                idamage = 1;
        }

        // Reaper's Blessing: 1 more damage for every kill it got this match.
        if ( isdefined( eattacker.pers[ "rgg_souldamage" ] ) )
            idamage += eattacker.pers[ "rgg_souldamage" ];

        // Vampire mod: heal the shooter by all the damage dealt (at least 15),
        // and allow overheal up to 150% of max health.
        vampires = eattacker rgg_modcount( "vampire" ) + eattacker rgg_hasgunmod( "reaper" ) + dracula;
        if ( vampires )
        {
            heal = idamage;
            if ( heal > self.health )
                heal = self.health;     // only what they actually had
            if ( heal < 15 )
                heal = 15;
            heal = heal * vampires;
            cap = int( eattacker.maxhealth * 1.5 );
            eattacker.health += heal;
            if ( eattacker.health > cap )
                eattacker.health = cap;
        }

        // Lightning Rounds event: zap players near whoever got hit.
        if ( isdefined( level.rgg_event_lightning ) && level.rgg_event_lightning && !isdefined( level.rgg_zapping ) )
            self thread rgg_lightningzap( eattacker );

        // Uranium Tipped mod: every hit poisons for 1 damage a second for 10 seconds (stacks).
        poisons = eattacker rgg_modcount( "uranium" );
        for ( i = 0; i < poisons; i++ )
            self thread rgg_uraniumdot( eattacker, sweapon );
    }

    self [[ level.rgg_origplayerdamage ]]( einflictor, eattacker, idamage, idflags, smeansofdeath, sweapon, vpoint, vdir, shitloc, psoffsettime, boneindex );
}

// =====================================================================
//  RANDOM EVENTS
// =====================================================================
rgg_eventloop()
{
    level endon( "game_ended" );

    if ( !level.rgg_events )
        return;

    wait 1;
    while ( isdefined( level.inprematchperiod ) && level.inprematchperiod )
        wait 0.5;

    // each event comes 5% sooner (cgg_eventspeedup) than the last, down to a minimum gap
    gap = level.rgg_eventinterval;
    for ( ;; )
    {
        wait gap;
        // never one of the last 3 events (or one that can't run right now)
        options = [];
        for ( i = 0; i < 24; i++ )      // 19-23 = Juggernaut, Marked, Mulligan, BOOM, Sticks and Stones
        {
            if ( i == 16 || i == 17 )
                continue;       // not part of the normal roll
            if ( isdefined( level.rgg_pastevents ) && rgg_inarray( level.rgg_pastevents, i ) )
                continue;
            if ( ( i == 4 || i == 12 || i == 15 ) && rgg_zombieroom() <= 0 )
                continue;
            if ( i == 12 && isdefined( level.rgg_hordedone ) )
                continue;
            if ( i == 15 && isdefined( level.rgg_leroyactive ) )
                continue;
            if ( !rgg_eventallowed( i ) )
                continue;
            // still running: don't start it a second time
            if ( isdefined( level.rgg_until ) && isdefined( level.rgg_until[ i ] ) && gettime() < level.rgg_until[ i ] )
                continue;
            if ( i == 13 && isdefined( level.rgg_houndsalive ) && level.rgg_houndsalive > 0 )
                continue;
            if ( i == 23 && isdefined( level.rgg_sticks ) && level.rgg_sticks )
                continue;
            tickets = 10;
            if ( i == 19 )       // Juggernaut is rarer
                tickets = rgg_setting( "cgg_juggernautweight", 1 );
            if ( i == 22 )       // so is BOOM
                tickets = rgg_setting( "cgg_boomweight", 3 );
            for ( t = 0; t < tickets; t++ )
                options[ options.size ] = i;
        }
        if ( options.size == 0 && ( getdvar( "cgg_testevent" ) == "" || getdvarint( "cgg_testevent" ) < 0 ) )
            continue;       // everything is running or switched off: wait for the next turn
        which = 0;
        if ( options.size > 0 )
            which = options[ randomint( options.size ) ];
        // Legendary Jackpot (17): very rare, once a match (cgg_jackpotchance, percent)
        if ( !isdefined( level.rgg_jackpotdone ) && rgg_eventallowed( 17 ) && randomint( 100 ) < rgg_setting( "cgg_jackpotchance", 1 ) )
            which = 17;
        if ( getdvar( "cgg_testevent" ) != "" && getdvarint( "cgg_testevent" ) >= 0 )
            which = getdvarint( "cgg_testevent" );    // testing: always this event
        level.rgg_pastevents = rgg_remember( level.rgg_pastevents, which );
        if ( level.rgg_roulette )
            rgg_spinwheel( which );
        level thread rgg_runevent( which );
        gap = gap * ( 1.0 - level.rgg_eventspeedup / 100.0 );
        if ( gap < level.rgg_eventmin )
            gap = level.rgg_eventmin;
    }
}

// Only one big message at the top of the screen at a time, so they never overlap.
rgg_toplock()
{
    while ( isdefined( level.rgg_topbusy ) )
        wait 0.1;
    level.rgg_topbusy = 1;
}

rgg_eventbanner( name, desc )
{
    // The roulette wheel already showed the name: only say what the event does.
    // The big title is just for when the wheel is switched off (cgg_roulette 0).
    if ( level.rgg_roulette )
    {
        rgg_msgall( desc );
        return;
    }
    rgg_toplock();
    header = createserverfontstring( "objective", 1.6 );
    header setpoint( "CENTER", "TOP", 0, 55 );
    header settext( "^7RANDOM EVENT" );
    header.hidewheninmenu = 1;

    title = createserverfontstring( "objective", 2.2 );
    title setpoint( "CENTER", "TOP", 0, 82 );
    title settext( name );
    title.hidewheninmenu = 1;

    rgg_msgall( desc );
    wait 4;
    header destroyelem();
    title destroyelem();
    level.rgg_topbusy = undefined;
}

rgg_runevent( which )
{
    // on-screen timer for the event (above your score)
    names = rgg_eventnames();
    times = strtok( "90 120 20 30 60 120 10 10 30 30 30 30 0 0 30 120 0 0 30 0 0 0 0 0", " " );
    // Zombie Horde only happens once a match
    // ...and needs room on the server for at least one zombie, otherwise roll something else
    if ( which == 12 && ( isdefined( level.rgg_hordedone ) || rgg_zombieroom() <= 0 ) )
        which = randomint( 12 );
    // Clankers needs room for at least one bot
    if ( which == 4 && rgg_zombieroom() <= 0 )
        which = 0;
    // Leroy: one at a time, and he needs a free player slot
    if ( which == 15 && ( isdefined( level.rgg_leroyactive ) || rgg_zombieroom() <= 0 ) )
        which = 0;
    // switched off by the host (cgg_testevent, or a fallback above): run a harmless one
    if ( !rgg_eventallowed( which ) )
        which = 0;
    if ( which >= 0 && which < names.size && int( times[ which ] ) > 0 )
        level thread rgg_eventtimer( names[ which ], int( times[ which ] ) );
    // remember how long it runs, so it can't be rolled again until it's over
    if ( !isdefined( level.rgg_until ) )
        level.rgg_until = [];
    if ( which >= 0 && which < times.size && int( times[ which ] ) > 0 )
        level.rgg_until[ which ] = gettime() + int( times[ which ] ) * 1000;

    level endon( "game_ended" );

    if ( which >= 19 )
    {
        rgg_applywheel( which - 19 );
        return;
    }

    if ( which == 17 )
    {
        level thread rgg_legendjackpot();
        return;
    }

    if ( which == 0 )
    {
        level thread rgg_eventbanner( "^5LEAVE A GIFT", "^7For 90 seconds, everyone who dies drops a live grenade!" );
        level.rgg_event_gift = 1;
        wait 90;
        level.rgg_event_gift = 0;
        rgg_msgall( "^7Leave A Gift is over." );
    }
    else if ( which == 1 )
    {
        level thread rgg_eventbanner( "^2STAMINUP", "^7Unlimited sprint for everyone for 2 minutes!" );
        level.rgg_event_stamina = 1;
        for ( i = 0; i < level.players.size; i++ )
            level.players[ i ] setperk( "specialty_unlimitedsprint" );
        wait 120;
        level.rgg_event_stamina = 0;
        for ( i = 0; i < level.players.size; i++ )
            if ( !level.players[ i ] rgg_haslung() )
                level.players[ i ] unsetperk( "specialty_unlimitedsprint" );
        rgg_msgall( "^7Staminup is over." );
    }
    else if ( which == 2 )
    {
        level thread rgg_eventbanner( "^2HEADSHOT223", "^7Headshots only for 20 seconds! (knives and explosives still work)" );
        for ( i = 0; i < level.players.size; i++ )
            level.players[ i ] rgg_voiceline( "cgg_headshots" );
        level.rgg_event_headshots = 1;
        wait 20;
        level.rgg_event_headshots = 0;
        rgg_msgall( "^7Headshot223 is over." );
    }
    else if ( which == 3 )
    {
        level thread rgg_eventbanner( "^2SUPPLY DROPS", "^710 care packages are raining down over the next 30 seconds!" );
        for ( i = 0; i < 10; i++ )
        {
            level thread rgg_dropcrate();
            wait 3;
        }
    }
    else if ( which == 4 )
    {
        level thread rgg_clankers();
    }
    else if ( which == 6 )
    {
        level thread rgg_eventbanner( "^2ROCKET RIFLE", "^7For 10 seconds, every shot also fires a rocket!" );
        level.rgg_event_rockets = 1;
        wait 10;
        level.rgg_event_rockets = 0;
        rgg_msgall( "^7Rocket Rifle is over." );
    }
    else if ( which == 7 )
    {
        level thread rgg_eventbanner( "^5ONE SHOT", "^7For 10 seconds, every bullet kills in one hit!" );
        level.rgg_event_oneshot = 1;
        wait 10;
        level.rgg_event_oneshot = 0;
        rgg_msgall( "^7One Shot is over." );
    }
    else if ( which == 9 )
    {
        level thread rgg_eventbanner( "^2UNLIMITED LETHALS", "^7For 30 seconds, every lethal you throw is replaced with a new random one!" );
        level.rgg_event_lethals = 1;
        level thread rgg_lethalkeeper();
        for ( i = 0; i < level.players.size; i++ )
        {
            if ( isalive( level.players[ i ] ) )
                level.players[ i ] rgg_giverandomlethal();
        }
        wait 0.5;
        for ( i = 0; i < level.players.size; i++ )     // check again: give one to anyone who lost it
        {
            p = level.players[ i ];
            if ( !isalive( p ) )
                continue;
            has = 0; pool = rgg_lethalpool();
            for ( j = 0; j < pool.size; j++ )
                if ( p hasweapon( pool[ j ][ 1 ] ) && p getweaponammostock( pool[ j ][ 1 ] ) + p getweaponammoclip( pool[ j ][ 1 ] ) > 0 )
                    has = 1;
            if ( !has )
                p rgg_giverandomlethal();
        }
        wait 29.5;
        level.rgg_event_lethals = 0;
        rgg_msgall( "^7Unlimited Lethals is over." );
    }
    else if ( which == 10 )
    {
        level thread rgg_eventbanner( "^1DAMN ITS GOT SOME KICK!", "^7Recoil is 10x stronger for 30 seconds!" );
        level.rgg_event_kick = 1;
        wait 30;
        level.rgg_event_kick = 0;
        rgg_msgall( "^7Damn Its Got Some Kick! is over." );
    }
    else if ( which == 11 )
    {
        level thread rgg_eventbanner( "^1HUMILIATED", "^7For 30 seconds, humiliations knock you back 2 guns!" );
        level.rgg_event_humiliated = 1;
        wait 30;
        level.rgg_event_humiliated = 0;
        rgg_msgall( "^7Humiliated is over." );
    }
    else if ( which == 18 )
        level thread rgg_icerink();
    else if ( which == 15 )
        level thread rgg_leroyevent();
    else if ( which == 14 )
    {
        level thread rgg_eventbanner( "^5ELASTICITY", "^7For 30 seconds, bodies go flying 10x harder!" );
        rgg_ragdollhook();
        if ( !isdefined( level.rgg_elastic ) )
            level.rgg_elastic = 0;
        level.rgg_elastic++;
        wait 30;
        level.rgg_elastic--;
        rgg_msgall( "^7Elasticity is over." );
    }
    else if ( which == 13 )
        level thread rgg_hellhounds();
    else if ( which == 12 )
        rgg_zombiehorde();
    else if ( which == 8 )
    {
        level thread rgg_eventbanner( "^2LIGHTNING ROUNDS", "^7For 30 seconds, every hit zaps players nearby!" );
        level.rgg_event_lightning = 1;
        wait 30;
        level.rgg_event_lightning = 0;
        rgg_msgall( "^7Lightning Rounds is over." );
    }
    else
    {
        level thread rgg_eventbanner( "^1WATCH THE SKIES", "^7Mortar strikes every 8 seconds for 2 minutes!" );
        for ( i = 0; i < 15; i++ )
        {
            level thread rgg_mortarstrike( undefined, i > 0 );   // only the first one is announced
            wait 8;
        }
    }
}

rgg_dropgift( origin )
{
    wait 0.1;
    self magicgrenadetype( "frag_grenade_mp", origin + ( 0, 0, 16 ), ( 0, 0, 0 ), 2.5 );
}

rgg_mortarstrike( forced, quiet )
{
    level endon( "game_ended" );

    spawns = rgg_centralspawns();
    if ( spawns.size == 0 )
        return;

    // Prefer a spot with open sky above it (or use the given spot).
    target = undefined;
    sky = undefined;
    if ( isdefined( forced ) )
    {
        trace = bullettrace( forced + ( 0, 0, 16 ), forced + ( 0, 0, 2000 ), 0, undefined );
        target = forced;
        sky = trace[ "position" ] - ( 0, 0, 10 );
    }
    for ( tries = 0; tries < 15 && !isdefined( forced ); tries++ )
    {
        spot = spawns[ randomint( spawns.size ) ].origin;
        // land somewhere around the spawn point, not right on it
        a = randomfloat( 360 ); r = randomfloatrange( 0, 450 );
        moved = spot + ( cos( a ) * r, sin( a ) * r, 0 );
        down = bullettrace( moved + ( 0, 0, 200 ), moved - ( 0, 0, 600 ), 0, undefined );
        if ( down[ "fraction" ] < 1 && abs( down[ "position" ][ 2 ] - spot[ 2 ] ) < 200 )
            spot = down[ "position" ];
        trace = bullettrace( spot + ( 0, 0, 16 ), spot + ( 0, 0, 2000 ), 0, undefined );
        target = spot;
        sky = trace[ "position" ] - ( 0, 0, 10 );
        if ( trace[ "fraction" ] >= 0.99 )
            break;
    }

    // Warning: show the target on the minimap for 3 seconds.
    objid = 30;
    rgg_objadd( objid, target, "compass_waypoint_bomb" );
    if ( !isdefined( quiet ) || !quiet )
        rgg_msgall( "^1Mortar strike incoming! Check your map!" );
    wait 3;

    level.rgg_mortaractive = 1;
    for ( i = 0; i < 5; i++ )
    {
        offset = ( randomintrange( -250, 250 ), randomintrange( -250, 250 ), 0 );
        magicbullet( "usrpg_mp", sky + offset, target + offset );
        wait 0.35;
    }
    wait 2;
    level.rgg_mortaractive = 0;
    objective_delete( objid );
}

// =====================================================================
//  CUSTOM GUN MODS  (Explosive Rounds, Vampire)
// =====================================================================
rgg_rollgunmod( tier )
{
    mods = self.pers[ "rgg_buildmods" ];
    if ( !isdefined( mods ) )
        mods = [];

    // Roll once; every success adds another different mod and rolls again,
    // so mods can stack (good and evil mixed). Stored as "explosive heavy".
    mod = "";
    all = rgg_shuffle( strtok( "explosive vampire choke stabilizer grippy uranium clean halfmag loud heavy rubber slippery rusted unpenetrating knockback cleanse mystery uncomfortable blood", " " ) );
    // fewer repeats: mods you had on the previous gun are dropped 75% of the time
    prev = [];
    if ( tier > 0 && isdefined( mods[ tier - 1 ] ) )
        prev = rgg_modlist( mods[ tier - 1 ] );
    pool = [];
    for ( i = 0; i < all.size; i++ )
        if ( self rgg_modfits( all[ i ], tier ) && ( !rgg_inarray( prev, all[ i ] ) || randomint( 100 ) < 25 ) )
            pool[ pool.size ] = all[ i ];
    // each pick is weighted by cgg_mod_<name> (default 10, 0 = never)
    for ( count = 0; count < 2; count++ )      // at most 2 custom mods per gun
    {
        if ( randomint( 100 ) >= level.rgg_modchance )
            break;
        total = 0;
        for ( i = 0; i < pool.size; i++ )
            if ( rgg_canadd( strtok( mod, " " ), pool[ i ] ) )
                total += rgg_modweight( pool[ i ] );
        if ( total <= 0 )
            break;
        roll = randomint( total );
        for ( i = 0; i < pool.size; i++ )
        {
            if ( !rgg_canadd( strtok( mod, " " ), pool[ i ] ) )
                continue;
            roll -= rgg_modweight( pool[ i ] );
            if ( roll < 0 )
                break;
        }
        if ( mod != "" )
            mod += " ";
        mod += pool[ i ];
    }
    // gun-only mods get their own roll on top
    special = rgg_specialmods( tier );
    for ( i = 0; i < special.size; i++ )
    {
        // percent chance, cgg_mod_burst / cgg_mod_spread / cgg_mod_double
        if ( randomint( 100 ) >= rgg_setting( "cgg_mod_" + special[ i ], level.rgg_modchance ) )
            continue;
        if ( mod != "" )
            mod += " ";
        mod += special[ i ];
    }
    if ( issubstr( " " + mod + " ", " cleanse " ) )
        mod = self rgg_cleanse( mod );
    mod = self rgg_combinemods( mod, tier );
    // a re-rolled gun (Mulligan, New Attachments) keeps its legendary mods
    if ( isdefined( mods[ tier ] ) )
    {
        old = strtok( mods[ tier ], " " );
        for ( i = 0; i < old.size; i++ )
        {
            if ( !rgg_islegendary( old[ i ] ) )
                continue;
            if ( mod != "" )
                mod += " ";
            mod += old[ i ];
        }
        mod = self rgg_combinemods( rgg_reaperonly( mod ), tier );
    }
    mods[ tier ] = mod;
    self.pers[ "rgg_buildmods" ] = mods;
}

// Modifier combining: when a gun has both mods of a pair, they turn into one new
// mod. Combined mods are never rolled, sold or dropped: this is the only way.
//   Slippery + Heavy       = Unwieldy
//   Vampire + Blood Bullets = Dracula's Blessing
//   Loudener + Knockback II = Booming
//   Grippy + Fast Mag       = Optimized (the attachment or the War Machine mod)
//   Soul Reaping + Vampire  = Reaper's Blessing (legendary: nothing can remove it)
//   Booming + Rocket Shots  = MOAB Mauler (legendary too)
//   Barrel Choke + Clean Barrel = Damascus Barrel
//   Barrel Choke + Stabilizer   = Range Fixer
// Host setting: seta cgg_allow_combine 0 keeps them separate.
rgg_comborecipes()
{
    return strtok( "slippery heavy unwieldy|vampire blood dracula|loud knockback booming|grippy fastmag optimized|reaping vampire reaper|booming rockets mauler|choke clean damascus|choke stabilizer fixer", "|" );
}

rgg_combinemods( modstring, tier )
{
    if ( !rgg_setting( "cgg_allow_combine", 1 ) )
        return modstring;
    recipes = rgg_comborecipes();
    for ( r = 0; r < recipes.size; r++ )
    {
        part = strtok( recipes[ r ], " " );
        list = strtok( modstring, " " );
        if ( !rgg_inarray( list, part[ 0 ] ) )
            continue;
        if ( rgg_inarray( list, part[ 2 ] ) )
            continue;       // already has this combination: a second one would do nothing
        hassecond = rgg_inarray( list, part[ 1 ] );
        // Fast Mag is usually an attachment, not a mod
        if ( !hassecond && part[ 1 ] == "fastmag" && isdefined( self.rgg_builds ) && isdefined( self.rgg_builds[ tier ] ) )
            hassecond = rgg_inarray( strtok( self.rgg_builds[ tier ], "+" ), "dualclip" );
        if ( !hassecond )
            continue;
        out = "";
        used0 = 0;
        used1 = 0;
        for ( i = 0; i < list.size; i++ )
        {
            // only one copy of each part is used up
            if ( !used0 && list[ i ] == part[ 0 ] )
                used0 = 1;
            else if ( !used1 && list[ i ] == part[ 1 ] )
                used1 = 1;
            else
                out += list[ i ] + " ";
        }
        modstring = out + part[ 2 ];
        if ( !rgg_inarray( list, "mystery" ) )
        {
            self iprintln( rgg_gunmodname( part[ 0 ] ) + " ^7+ " + rgg_gunmodname( part[ 1 ] ) + " ^7= " + rgg_gunmodname( part[ 2 ] ) + "^7!" );
            if ( isdefined( self.gunprogress ) && self.gunprogress == tier )
                self rgg_showmods( strtok( part[ 2 ], " " ), 0 );
        }
    }
    return modstring;
}

// A gun with Reaper's Blessing or MOAB Mauler never also holds the mods they are made of.
rgg_reaperonly( modstring )
{
    list = strtok( modstring, " " );
    parts = "";
    if ( rgg_inarray( list, "reaper" ) )
        parts += " vampire reaping";
    if ( rgg_inarray( list, "mauler" ) )
        parts += " loud knockback booming rockets";
    if ( parts == "" )
        return modstring;
    parts = strtok( parts, " " );
    out = "";
    for ( i = 0; i < list.size; i++ )
    {
        if ( rgg_inarray( parts, list[ i ] ) )
            continue;
        if ( out != "" )
            out += " ";
        out += list[ i ];
    }
    return out;
}

// The mods a gun counts as having: a combined mod also counts as both of its
// parts, so neither can be added to it again.
rgg_modlist( modstring )
{
    list = strtok( modstring, " " );
    recipes = rgg_comborecipes();
    for ( r = recipes.size - 1; r >= 0; r-- )     // backwards: MOAB Mauler holds Booming, which holds two more
    {
        part = strtok( recipes[ r ], " " );
        if ( !rgg_inarray( list, part[ 2 ] ) )
            continue;
        list[ list.size ] = part[ 0 ];
        list[ list.size ] = part[ 1 ];
    }
    return list;
}

// Can this mod go on a gun that holds these ones? Normally only if it isn't there
// yet. With cgg_allow_duplicates 1, mods whose copies add up can repeat, up to 5.
rgg_canadd( havelist, mod )
{
    if ( !rgg_inarray( havelist, mod ) )
        return 1;
    if ( !rgg_setting( "cgg_allow_duplicates", 0 ) )
        return 0;
    if ( !rgg_inarray( strtok( "explosive vampire choke clean grippy uranium blood halfmag loud heavy slippery rubber rusted reaping tribarrel", " " ), mod ) )
        return 0;       // a second copy would do nothing
    return rgg_countin( havelist, mod ) < 5;
}

rgg_countin( list, mod )
{
    n = 0;
    for ( i = 0; i < list.size; i++ )
        if ( list[ i ] == mod )
            n++;
    return n;
}

// How many copies of this mod does the gun in your hands have?
rgg_modcount( mod )
{
    return rgg_countin( strtok( self rgg_currentgunmod(), " " ), mod );
}

// "Vampire, Vampire" is shown as "Vampire x2".
rgg_modnames( mods )
{
    names = [];
    for ( i = 0; i < mods.size; i++ )
    {
        first = 1;
        for ( k = 0; k < i; k++ )
            if ( mods[ k ] == mods[ i ] )
                first = 0;
        if ( !first )
            continue;
        name = rgg_modlabel( mods[ i ], rgg_inarray( mods, "mystery" ) );
        n = rgg_countin( mods, mods[ i ] );
        if ( n > 1 )
            name += " x" + n;
        names[ names.size ] = name;
    }
    return names;
}

// Dracula's Blessing: hurting someone gives unlimited stamina for 5 seconds.
rgg_draculastamina()
{
    self notify( "rgg_draculastamina" );
    self endon( "rgg_draculastamina" );
    self endon( "disconnect" );
    self setperk( "specialty_unlimitedsprint" );
    self.rgg_dracstamina = 1;
    self rgg_waitalive( 5 );
    self.rgg_dracstamina = 0;
    if ( isalive( self ) && !( isdefined( level.rgg_event_stamina ) && level.rgg_event_stamina )
        && !( isdefined( self.rgg_cratestamina ) && self.rgg_cratestamina ) && !self rgg_haslung() )
        self unsetperk( "specialty_unlimitedsprint" );
}

// Optimized: while the gun is in your hands, reloading, aiming, swapping, shooting
// and recovering from a sprint are all faster.
rgg_optimizedwatch()
{
    self endon( "disconnect" );
    list = strtok( "specialty_fastreload specialty_fastads specialty_fastweaponswitch specialty_sprintrecovery specialty_rof", " " );
    given = [];     // only the ones we handed out (not the player's own perks)
    for ( ;; )
    {
        wait 0.2;
        if ( !isalive( self ) )
        {
            given = [];     // perks are wiped on death
            continue;
        }
        if ( self rgg_hasgunmod( "optimized" ) )
        {
            for ( i = 0; i < list.size; i++ )
            {
                if ( self hasperk( list[ i ] ) )
                    continue;
                self setperk( list[ i ] );
                if ( !rgg_inarray( given, list[ i ] ) )
                    given[ given.size ] = list[ i ];
            }
        }
        else if ( given.size > 0 )
        {
            for ( i = 0; i < given.size; i++ )
                if ( !self rgg_ownsspecialty( given[ i ] ) )
                    self unsetperk( given[ i ] );
            given = [];
        }
    }
}

// Bots and loot: when a bot has nobody to fight, it walks to a nearby care package
// or the Pack-a-Punch and uses it. Spotting an enemy always comes first. Only one
// bot goes for each care package, so they don't all crowd around it.
rgg_botloot()
{
    self endon( "disconnect" );
    self.rgg_lootgoal = 0;
    self.rgg_lootnext = 0;
    self.rgg_botpapnext = 0;
    for ( ;; )
    {
        wait 0.5;
        if ( !isalive( self ) || !self rgg_botfree() )
        {
            self rgg_botdroploot();
            continue;
        }
        if ( self.rgg_lootgoal )
        {
            // opened or gone, or it can't get there: look for something else later
            if ( !isdefined( self.rgg_loot ) || gettime() > self.rgg_lootuntil )
            {
                self rgg_botdroploot();
                self.rgg_lootnext = gettime() + randomintrange( 5000, 12000 );
            }
            continue;
        }
        if ( gettime() < self.rgg_lootnext )
            continue;
        loot = self rgg_botfindloot();
        if ( !isdefined( loot ) )
            continue;
        self.rgg_loot = loot;
        self.rgg_lootgoal = 1;
        self.rgg_lootuntil = gettime() + 20000;
        self addgoal( loot.origin, 24, 2, "rgg_loot" );     // 1 = wandering, 3-4 = more important things
    }
}

rgg_botdroploot()
{
    if ( isdefined( self.rgg_lootgoal ) && self.rgg_lootgoal )
        self cancelgoal( "rgg_loot" );
    self.rgg_lootgoal = 0;
    self.rgg_loot = undefined;
}

// A normal bot with no enemy in mind?
rgg_botfree()
{
    if ( self rgg_iszombie() || !isdefined( self.bot ) )
        return 0;
    return !( isdefined( self.bot.threat ) && isdefined( self.bot.threat.entity ) );
}

rgg_botfindloot()
{
    best = undefined;
    bestd = 1500 * 1500;
    if ( isdefined( level.rgg_crates ) )
    {
        for ( i = 0; i < level.rgg_crates.size; i++ )
        {
            crate = level.rgg_crates[ i ];
            if ( !isdefined( crate ) || !isdefined( crate.rgg_landed ) || rgg_lootclaimed( crate ) )
                continue;
            d = distancesquared( self.origin, crate.origin );
            if ( d < bestd )
            {
                best = crate;
                bestd = d;
            }
        }
    }
    if ( isdefined( level.rgg_papent ) && gettime() > self.rgg_botpapnext && !rgg_lootclaimed( level.rgg_papent ) )
        if ( distancesquared( self.origin, level.rgg_papent.origin ) < bestd )
            best = level.rgg_papent;
    return best;
}

rgg_lootclaimed( loot )
{
    for ( i = 0; i < level.players.size; i++ )
        if ( isdefined( level.players[ i ].rgg_loot ) && level.players[ i ].rgg_loot == loot )
            return 1;
    return 0;
}

// Is this player holding Use? Bots "hold" it when they came for this loot.
rgg_wantsuse( loot )
{
    if ( !self istestclient() )
        return self usebuttonpressed();
    return isdefined( self.rgg_loot ) && self.rgg_loot == loot && self rgg_botfree();
}

// Does one of the player's own perks include this?
rgg_ownsspecialty( spec )
{
    entries = [];
    if ( isdefined( self.rgg_perks ) )
        for ( i = 0; i < self.rgg_perks.size; i++ )
            entries[ entries.size ] = self.rgg_perks[ i ];
    if ( isdefined( self.rgg_bonusperk ) )
        entries[ entries.size ] = self.rgg_bonusperk;
    for ( i = 0; i < entries.size; i++ )
        if ( issubstr( entries[ i ], spec ) )
            return 1;
    return 0;
}

// Cleanse: removes itself and 2 other random custom mods.
rgg_cleanse( modstring )
{
    list = strtok( modstring, " " );
    rest = [];
    out = "";       // legendary mods start here: nothing can remove them
    for ( i = 0; i < list.size; i++ )
    {
        if ( rgg_islegendary( list[ i ] ) )
        {
            if ( out != "" )
                out += " ";
            out += list[ i ];
        }
        else if ( list[ i ] != "cleanse" )
            rest[ rest.size ] = list[ i ];
    }
    rest = rgg_shuffle( rest );
    for ( i = 2; i < rest.size; i++ )
    {
        if ( out != "" )
            out += " ";
        out += rest[ i ];
    }

    gone = "nothing else to remove";
    if ( rest.size > 0 )
    {
        hidden = rgg_inarray( rest, "mystery" );
        gone = "removed " + rgg_modlabel( rest[ 0 ], hidden );
        if ( rest.size > 1 )
            gone += " ^7and " + rgg_modlabel( rest[ 1 ], hidden );
    }
    self iprintln( "^2Cleanse: ^7" + gone );
    return out;
}

// Names drawn as pictures (mod.ff): legendary mods in the Chentenario font, and
// combinations in Magic School, evil mods in Ghost Of The Wild West,
// good mods in Meistersinger, and scrambled runes in the Thors Hammer font for names hidden by Mystery.
rgg_showmods( mods, hidden )
{
    if ( !level.rgg_fontart || self istestclient() )
        return;
    pics = [];
    evil = strtok( "halfmag loud heavy slippery rubber rusted uncomfortable marked unpenetrating", " " );
    good = strtok( "explosive vampire choke clean stabilizer grippy uranium burst spread double fastmag", " " );
    start = randomint( 5 );
    for ( i = 0; i < mods.size && pics.size < 8; i++ )
    {
        if ( mods[ i ] == "mystery" )
            continue;
        if ( hidden )
            pics[ pics.size ] = "cgg_scramble_" + ( ( start + pics.size ) % 5 + 1 );
        else if ( rgg_iscombo( mods[ i ] ) )
            pics[ pics.size ] = "cgg_combo_" + mods[ i ];
        else if ( rgg_islegendary( mods[ i ] ) )
            pics[ pics.size ] = "cgg_legend_" + mods[ i ];
        else if ( rgg_inarray( evil, mods[ i ] ) )
            pics[ pics.size ] = "cgg_evil_" + mods[ i ];
        else if ( rgg_inarray( good, mods[ i ] ) )
            pics[ pics.size ] = "cgg_good_" + mods[ i ];
    }
    if ( pics.size > 0 )
        self thread rgg_showpics( pics );
}

// 1 the first time you hold this gun with these mods, then 0 until the mods change.
rgg_firstlook()
{
    if ( !isdefined( self.gunprogress ) || !isdefined( self.pers[ "rgg_buildmods" ] ) || !isdefined( self.pers[ "rgg_buildmods" ][ self.gunprogress ] ) )
        return 0;
    now = self.pers[ "rgg_buildmods" ][ self.gunprogress ];
    seen = self.pers[ "rgg_seenmods" ];
    if ( !isdefined( seen ) )
        seen = [];
    if ( isdefined( seen[ self.gunprogress ] ) && seen[ self.gunprogress ] == now )
        return 0;
    seen[ self.gunprogress ] = now;
    self.pers[ "rgg_seenmods" ] = seen;
    return 1;
}

// Shows newly added mods. A new mod may have just turned into a combination,
// so only what is really on the gun now is shown.
rgg_shownew( got, now, hidden )
{
    show = got;
    if ( !hidden )
    {
        show = [];
        for ( i = 0; i < now.size; i++ )
            if ( !rgg_inarray( show, now[ i ] ) && ( rgg_inarray( got, now[ i ] ) || rgg_iscombo( now[ i ] ) ) )
                show[ show.size ] = now[ i ];
    }
    self rgg_firstlook();      // counts as seen
    self rgg_showmods( show, hidden );
}

rgg_iscombo( mod )
{
    return mod == "unwieldy" || mod == "dracula" || mod == "booming" || mod == "optimized" || mod == "reaper" || mod == "mauler" || mod == "damascus" || mod == "fixer";
}

rgg_showpics( pics )
{
    self endon( "disconnect" );
    self notify( "rgg_newpics" );
    self endon( "rgg_newpics" );
    if ( isdefined( self.rgg_pics ) )
        for ( i = 0; i < self.rgg_pics.size; i++ )
            if ( isdefined( self.rgg_pics[ i ] ) )
                self.rgg_pics[ i ] destroy();
    self.rgg_pics = [];
    // small list on the left edge, between the minimap and the messages
    for ( i = 0; i < pics.size; i++ )
    {
        pic = newclienthudelem( self );
        pic.horzalign = "left"; pic.vertalign = "middle";
        pic.alignx = "left"; pic.aligny = "middle";
        pic.x = 12; pic.y = -60 + i * 16;
        pic.alpha = 1; pic.archived = 0; pic.hidewheninmenu = 1;
        pic setshader( pics[ i ], 120, 15 );
        self.rgg_pics[ i ] = pic;
    }
    wait 3.5;
    for ( i = 0; i < self.rgg_pics.size; i++ )
    {
        self.rgg_pics[ i ] fadeovertime( 0.5 );
        self.rgg_pics[ i ].alpha = 0;
    }
    wait 0.5;
    for ( i = 0; i < self.rgg_pics.size; i++ )
        self.rgg_pics[ i ] destroy();
    self.rgg_pics = undefined;
}

// Mystery: every other mod on the gun is shown as gibberish.
rgg_modlabel( mod, hidden )
{
    if ( !hidden || mod == "mystery" )
        return rgg_gunmodname( mod );
    if ( level.rgg_fontart )
        return "^7???";     // the scrambled name is shown as a picture
    letters = "#@$?!=+XZQVKJ";
    out = "";
    for ( i = 0; i < 9; i++ )
    {
        n = randomint( letters.size );
        out += getsubstr( letters, n, n + 1 );
    }
    return out;
}

// How often a mod is picked: cgg_mod_<name>. Some are rarer by default.
rgg_modweight( mod )
{
    def = 10;
    if ( mod == "explosive" || mod == "uranium" || mod == "rubber" || mod == "loud" )
        def = 4;
    if ( mod == "knockback" )
        def = 6;
    if ( mod == "cleanse" || mod == "mystery" )
        def = 4;
    return rgg_setting( "cgg_mod_" + mod, def );
}

// While you hold this level's gun, any other Gun Game gun is a leftover: remove it.
// Knife, grenades, riot shield and scorestreaks are not Gun Game guns.
rgg_dupewatch()
{
    self endon( "disconnect" );
    for ( ;; )
    {
        wait 0.5;
        if ( !isalive( self ) || ( isdefined( self.rgg_zombie ) && self.rgg_zombie ) )
            continue;
        if ( !isdefined( self.gunprogress ) || !isdefined( level.gunprogression[ self.gunprogress ] ) )
            continue;
        held = self getcurrentweapon();
        if ( !rgg_inarray( level.gunprogression[ self.gunprogress ].names, held ) )
            continue;
        list = self getweaponslist();
        for ( i = 0; i < list.size; i++ )
        {
            if ( list[ i ] == held || !rgg_isguntiergun( list[ i ] ) )
                continue;
            logprint( "CGG: " + self.name + ": removed extra gun " + list[ i ] + " (holding " + held + ")\n" );
            self takeweapon( list[ i ] );
        }
    }
}

rgg_isguntiergun( weapon )
{
    parts = strtok( weapon, "+" );
    if ( parts.size == 0 || parts[ 0 ] == "knife_mp" || parts[ 0 ] == "riotshield_mp" )
        return 0;
    for ( i = 0; i < level.gunprogression.size; i++ )
    {
        other = strtok( level.gunprogression[ i ].names[ 0 ], "+" );
        if ( other[ 0 ] == parts[ 0 ] )
            return 1;
        other = strtok( self rgg_tiergun( i ), "+" );
        if ( other[ 0 ] == parts[ 0 ] )
            return 1;
    }
    return 0;
}

// Marked (final gun only): everyone on the last gun shows on the map. Each one
// gets their own marker (slots 8-15), removed on death, demotion or leaving.
rgg_finalmarks()
{
    level notify( "rgg_finalmarks" );
    level endon( "rgg_finalmarks" );
    level endon( "game_ended" );
    owners = [];
    for ( ;; )
    {
        wait 0.5;
        for ( k = 0; k < 8; k++ )
        {
            if ( !isdefined( owners[ k ] ) )
            {
                objective_delete( 8 + k );     // free slot (or its owner left)
                continue;
            }
            if ( !rgg_onfinalgun( owners[ k ] ) )
            {
                objective_delete( 8 + k );
                owners[ k ] = undefined;
            }
        }
        if ( !isdefined( level.players ) )
            continue;
        for ( i = 0; i < level.players.size; i++ )
        {
            p = level.players[ i ];
            if ( !rgg_onfinalgun( p ) )
                continue;
            has = 0;
            free = -1;
            for ( k = 0; k < 8; k++ )
            {
                if ( isdefined( owners[ k ] ) && owners[ k ] == p )
                    has = 1;
                else if ( !isdefined( owners[ k ] ) && free < 0 )
                    free = k;
            }
            if ( has || free < 0 )
                continue;
            owners[ free ] = p;
            rgg_objadd( 8 + free, p.origin, "compass_waypoint_kill" );
            objective_onentity( 8 + free, p );
            p iprintlnbold( "^1MARKED: ^7you're on the final gun, everyone can see you!" );
        }
    }
}

rgg_onfinalgun( p )
{
    if ( !rgg_modallowed( "marked" ) )
        return 0;
    if ( !isalive( p ) || ( isdefined( p.rgg_zombie ) && p.rgg_zombie ) )
        return 0;
    return isdefined( p.gunprogress ) && isdefined( level.rgg_eviltier ) && p.gunprogress == level.rgg_eviltier;
}

// How hard a gun hits the head compared to the chest, in percent (from the weapon
// files). 100 = headshots do nothing extra on that gun.
// The Gyrojet's tiny rockets speed up as they fly: weak up close, strongest far away.
//   under 30 feet     10 damage
//   30 to 150 feet    climbs from 10 to 65
//   150 to 165 feet   65 damage (Long Barrel: up to 200 feet)
//   after that        falls to 20 over the next 165 feet
// 12 units = 1 foot. Headshots do 1.5x and walls still slow the shot down.
rgg_gyrojetdamage( idamage, dist, head, sweapon )
{
    feet = dist / 12;
    reach = 165;
    if ( issubstr( sweapon, "extbarrel" ) )
        reach = 200;

    if ( feet <= 30 )
        hurt = 10;
    else if ( feet < 150 )
        hurt = 10 + 55 * ( feet - 30 ) / 120;
    else if ( feet <= reach )
        hurt = 65;
    else if ( feet < reach + 165 )
        hurt = 65 - 45 * ( feet - reach ) / 165;
    else
        hurt = 20;

    // The gun file does 55 to 60. Less than that means it went through something.
    normal = 55;
    if ( head )
    {
        normal = 82;
        hurt = hurt * 1.5;
    }
    if ( idamage < normal )
        hurt = hurt * idamage / normal;

    hurt = int( hurt + 0.5 );
    if ( hurt < 1 )
        hurt = 1;
    return hurt;
}

// Range Fixer: no damage drop-off. Every gun with its close and far away damage.
// A hit anywhere in between is raised back to the close one (headshots too).
rgg_nofalloff( idamage, sweapon, head )
{
    parts = strtok( sweapon, "+" );
    base = strtok( parts[ 0 ], "_" );
    if ( base[ 0 ] == "pythonfan" || issubstr( parts[ 0 ], "duelist_lh" ) )
        base[ 0 ] = "python";
    h = 1;
    if ( head )
        h = rgg_headbonus( base[ 0 ] + "_mp" ) / 100;
    guns = strtok( "an94 40 24|870mcs 50 10|barrett 125 95|beretta93r 45 19|carcano 55 50|evoskorpion 33 18|fiveseven 55 19|fnp45 55 19|hamr 40 24|hk416 33 22|insas 40 18|judge 30 5|kard 45 19|ksg 200 45|lsat 40 24|m1911 45 25|mk48 45 30|mp7 33 18|olympia 50 15|pdw57 35 18|python 80 40|qbb95 35 20|qcw05 33 18|sa58 55 40|saiga12 30 6|saritch 50 40|sawnoff 48 10|sawnoffbayo 48 10|scar 40 24|sig556 40 24|srm1216 25 6|tar21 40 24|type95 33 22|vector 33 18|win73 70 50|win97 42 12|win97slam 32 10|xm8 35 24", "|" );
    for ( i = 0; i < guns.size; i++ )
    {
        gun = strtok( guns[ i ], " " );
        if ( gun[ 0 ] != base[ 0 ] )
            continue;
        close = int( gun[ 1 ] );
        far = int( gun[ 2 ] );
        if ( idamage / h >= far - 1 && idamage / h < close )
            return int( close * h + 0.5 );
        break;
    }
    return idamage;
}

rgg_headbonus( base )
{
    if ( base == "pythonfan_mp" || base == "duelist_lh_mp" )
        base = "python_mp";
    if ( rgg_inarray( strtok( "fiveseven_mp fnp45_mp beretta93r_mp kard_mp", " " ), base ) )
        return 140;
    if ( rgg_inarray( strtok( "m1911_mp python_mp gyrojet_mp ksg_mp svu_mp barrett_mp win73_mp", " " ), base ) )
        return 150;
    if ( rgg_inarray( strtok( "mp7_mp pdw57_mp vector_mp insas_mp qcw05_mp peacekeeper_mp hk416_mp", " " ), base ) )
        return 110;
    if ( rgg_inarray( strtok( "tar21_mp sig556_mp sa58_mp scar_mp saritch_mp an94_mp mk48_mp hamr_mp lsat_mp", " " ), base ) )
        return 120;
    if ( rgg_inarray( strtok( "dsr50_mp as50_mp ballista_mp", " " ), base ) )
        return 133;
    if ( base == "carcano_mp" )
        return 192;
    return 100;
}

// Some mods only make sense on some guns.
rgg_modfits( mod, tier )
{
    if ( !rgg_modallowed( mod ) )
        return 0;
    if ( mod != "semiauto" && mod != "uncomfortable" && mod != "unpenetrating" )
        return 1;
    weapon = self rgg_tiergun( tier );
    if ( isdefined( self.rgg_builds ) && isdefined( self.rgg_builds[ tier ] ) )
        weapon = self.rgg_builds[ tier ];
    parts = strtok( weapon, "+" );
    base = parts[ 0 ];
    if ( mod == "unpenetrating" )   // only guns that hit harder on headshots
        return rgg_headbonus( base ) > 100;
    if ( mod == "uncomfortable" )   // snipers only
        return rgg_inarray( strtok( "dsr50_mp ballista_mp as50_mp svu_mp barrett_mp carcano_mp", " " ), base );
    // Un-Select Fire: full auto guns only (burst guns count with Select Fire)
    if ( rgg_inarray( parts, "sf" ) )
        return 1;
    autos = "mp7_mp pdw57_mp vector_mp insas_mp qcw05_mp evoskorpion_mp peacekeeper_mp tar21_mp sig556_mp hk416_mp scar_mp an94_mp mk48_mp qbb95_mp lsat_mp hamr_mp kard_mp";
    return rgg_inarray( strtok( autos, " " ), base );
}

// Uncomfortable: the view shakes while you aim a sniper.
rgg_uncomfortablewatch()
{
    self endon( "disconnect" );
    for ( ;; )
    {
        wait 0.15;
        if ( isalive( self ) && self rgg_hasgunmod( "uncomfortable" ) && self playerads() > 0.8 )
            earthquake( 0.16, 0.25, self geteye(), 12 );   // tiny radius: only this player
    }
}

// Blood Bullets: each shot costs you 1 health (it never kills you).
rgg_bloodwatch()
{
    self endon( "disconnect" );
    for ( ;; )
    {
        self waittill( "weapon_fired" );
        bloods = self rgg_modcount( "blood" );
        if ( isalive( self ) && bloods )
        {
            self.health -= bloods;
            if ( self.health < 1 )
                self.health = 1;        // it can't kill you
        }
    }
}

// Turtle perk: keeps a riot shield in your second slot.
rgg_turtlewatch()
{
    self endon( "disconnect" );
    for ( ;; )
    {
        wait 0.5;
        if ( !isalive( self ) || ( isdefined( self.rgg_zombie ) && self.rgg_zombie ) )
            continue;
        has = isdefined( self.rgg_perks ) && rgg_inarray( self.rgg_perks, "Turtle|turtle" );
        if ( isdefined( self.rgg_bonusperk ) && self.rgg_bonusperk == "Turtle|turtle" )
            has = 1;
        if ( has && !self hasweapon( "riotshield_mp" ) )
            self giveweapon( "riotshield_mp" );
    }
}

// Mods that only some guns can have.
rgg_specialmods( tier )
{
    if ( !rgg_modallowed( "burst" ) )
        return [];
    base = strtok( self rgg_tiergun( tier ), "+" )[ 0 ];
    if ( base == "knife_ballistic_mp" || base == "raygun_mp" )
        return strtok( "burst spread", " " );
    if ( base == "smaw_mp" || base == "usrpg_mp" )
        return strtok( "double", " " );
    if ( base == "m32_wager_mp" )
        return strtok( "fastmag", " " );
    return [];
}

// Burstfire, Spreadshot and Double Trouble: extra projectiles for each shot.
rgg_extrashots( mods )
{
    self endon( "disconnect" );
    self endon( "death" );
    weapon = self getcurrentweapon();
    if ( weapon == "none" )
        return;
    angles = self getplayerangles();
    if ( issubstr( mods, " spread " ) )
    {
        self rgg_shoot( weapon, angles + ( 0, 7, 0 ) );
        self rgg_shoot( weapon, angles - ( 0, 7, 0 ) );
    }
    if ( issubstr( mods, " burst " ) )
    {
        for ( i = 0; i < 2; i++ )
        {
            wait 0.12;
            self rgg_shoot( weapon, self getplayerangles() );
        }
    }
    if ( issubstr( mods, " double " ) )
    {
        wait 0.25;
        self rgg_shoot( weapon, self getplayerangles() );
    }
}

rgg_shoot( weapon, angles )
{
    eye = self geteye();
    fwd = anglestoforward( angles );
    magicbullet( weapon, eye + fwd * 40, eye + fwd * 8000, self );
}

// Too many rockets at once can crash weaker PCs: 12 a second for the whole match.
rgg_rocketok()
{
    now = gettime();
    if ( !isdefined( level.rgg_rocketwindow ) || now - level.rgg_rocketwindow >= 1000 )
    {
        level.rgg_rocketwindow = now;
        level.rgg_rocketcount = 0;
    }
    if ( level.rgg_rocketcount >= 12 )
        return 0;
    level.rgg_rocketcount++;
    return 1;
}

// Legendary mods: Homing Rounds, Rocket Shots and Tri Barrel.
rgg_legendshot( mods )
{
    weapon = self getcurrentweapon();
    if ( weapon == "none" )
        return;
    eye = self geteye();
    angles = self getplayerangles();
    aim = eye + anglestoforward( angles ) * 8000;

    homing = 0;
    if ( issubstr( mods, " homing " ) )
    {
        target = self rgg_homingtarget();
        if ( isdefined( target ) )
        {
            aim = target;
            homing = 1;
        }
    }

    if ( issubstr( mods, " rockets " ) )
    {
        // at most 4 volleys a second, or automatic guns would flood the game
        if ( isdefined( self.rgg_nextrocket ) && gettime() < self.rgg_nextrocket )
            return;
        self.rgg_nextrocket = gettime() + 250;
        self.rgg_rockettime = gettime();    // so rocket kills move you up a gun
        fwd = vectornormalize( aim - eye );
        if ( rgg_rocketok() )
            magicbullet( "usrpg_mp", eye + fwd * 60, aim, self );
        if ( issubstr( mods, " tribarrel " ) )
        {
            pairs = rgg_countin( strtok( mods, " " ), "tribarrel" );
            for ( i = 1; i <= pairs; i++ )
            {
                if ( rgg_rocketok() )
                    self rgg_shoot( "usrpg_mp", angles + ( 0, 7 * i, 0 ) );
                if ( rgg_rocketok() )
                    self rgg_shoot( "usrpg_mp", angles - ( 0, 7 * i, 0 ) );
            }
        }
        return;
    }

    if ( homing )
        magicbullet( weapon, eye + vectornormalize( aim - eye ) * 40, aim, self );
    if ( issubstr( mods, " tribarrel " ) )
    {
        // every extra copy adds another pair, 7 degrees farther out
        pairs = rgg_countin( strtok( mods, " " ), "tribarrel" );
        for ( i = 1; i <= pairs; i++ )
        {
            self rgg_shoot( weapon, angles + ( randomfloatrange( -1, 1 ), 7 * i, 0 ) );
            self rgg_shoot( weapon, angles + ( randomfloatrange( -1, 1 ), -7 * i, 0 ) );
        }
    }
}

// Chest of the visible enemy closest to the crosshair (within about 20 degrees).
rgg_homingtarget()
{
    eye = self geteye();
    fwd = anglestoforward( self getplayerangles() );
    best = 0.94;
    found = undefined;
    for ( i = 0; i < level.players.size; i++ )
    {
        p = level.players[ i ];
        if ( p == self || !isalive( p ) )
            continue;
        spot = p.origin + ( 0, 0, 40 );
        dot = vectordot( fwd, vectornormalize( spot - eye ) );
        if ( dot > best && bullettracepassed( eye, spot, 0, self ) )
        {
            best = dot;
            found = spot;
        }
    }
    return found;
}

// The custom mod on the gun the player is holding right now ("" = none).
rgg_currentgunmod()
{
    if ( !isdefined( self.gunprogress ) || !isdefined( self.rgg_builds ) )
        return "";
    tier = self.gunprogress;
    if ( !isdefined( self.rgg_builds[ tier ] ) )
        return "";
    // no mods on this gun (the usual case): skip the slower name check below
    mods = self.pers[ "rgg_buildmods" ];
    if ( !isdefined( mods ) || !isdefined( mods[ tier ] ) || mods[ tier ] == "" )
        return "";
    // same gun as this level's build? (compare the base gun, so a different
    // attachment order or name format can't hide the mods)
    held = strtok( self getcurrentweapon(), "+" );
    want = strtok( self.rgg_builds[ tier ], "+" );
    if ( held.size == 0 || want.size == 0 || held[ 0 ] != want[ 0 ] )
        return "";
    return mods[ tier ];
}

// true if the gun the player is holding has this custom mod
rgg_hasgunmod( name )
{
    mods = self rgg_currentgunmod();
    if ( mods == "" )
        return 0;
    mods = " " + mods + " ";
    // MOAB Mauler still does everything Rocket Shots and Booming do
    if ( ( name == "rockets" || name == "booming" ) && issubstr( mods, " mauler " ) )
        return 1;
    return issubstr( mods, " " + name + " " );
}

// MOAB Mauler: all of your explosions reach 25% farther.
rgg_maulerwatch()
{
    self endon( "disconnect" );
    self thread rgg_maulergrenades();
    for ( ;; )
    {
        self waittill( "projectile_impact", weapon, position, radius );
        if ( isdefined( position ) && self rgg_hasgunmod( "mauler" ) )
            self thread rgg_bigblast( position, radius, weapon, "MOD_PROJECTILE_SPLASH" );
    }
}

rgg_maulergrenades()
{
    self endon( "disconnect" );
    for ( ;; )
    {
        self waittill( "grenade_fire", grenade, weapon );
        if ( isdefined( grenade ) && isdefined( weapon ) && rgg_inarray( strtok( "frag_grenade_mp sticky_grenade_mp satchel_charge_mp dynamite_mp claymore_mp bouncingbetty_mp explosive_bolt_mp crossbow_mp m32_wager_mp", " " ), weapon ) )
            self thread rgg_maulergrenade( grenade, weapon );
    }
}

rgg_maulergrenade( grenade, weapon )
{
    self endon( "disconnect" );
    grenade endon( "death" );
    grenade waittill( "explode", position );
    if ( isdefined( position ) && self rgg_hasgunmod( "mauler" ) )
        self rgg_bigblast( position, undefined, weapon, "MOD_GRENADE_SPLASH" );
}

// The game already hurts everyone inside the normal blast. This adds the outer ring.
rgg_bigblast( position, radius, weapon, how )
{
    if ( !isdefined( radius ) || radius < 50 )
        radius = 256;
    if ( !isdefined( self.rgg_nextblast ) || gettime() >= self.rgg_nextblast )
    {
        self.rgg_nextblast = gettime() + 200;
        playfx( level.rgg_fx_soundwave, position + ( 0, 0, 10 ) );
    }
    players = level.players;
    for ( i = 0; i < players.size; i++ )
    {
        p = players[ i ];
        if ( !isdefined( p ) || p == self || !isalive( p ) || p.sessionstate != "playing" )
            continue;
        if ( level.teambased && p.team == self.team )
            continue;
        body = p.origin + ( 0, 0, 30 );
        dist = distance( position, body );
        if ( dist <= radius || dist > radius * 1.25 )
            continue;
        if ( !bullettracepassed( position + ( 0, 0, 5 ), body, 0, p ) )
            continue;
        // 40 damage at the edge of the normal blast, down to 25 at the new edge
        hurt = int( 40 - 60 * ( dist - radius ) / radius );
        p dodamage( hurt, position, self, self, "none", how, 0, weapon );
    }
}

rgg_gunmodname( mod )
{
    if ( mod == "knockback" )
        return "^5Knockback II";
    if ( mod == "cleanse" )
        return "^5Cleanse";
    if ( mod == "mystery" )
        return "^5Mystery";
    // legendary: Pack-a-Punch only
    if ( mod == "homing" )
        return "^3Homing Rounds";
    if ( mod == "rockets" )
        return "^3Rocket Shots";
    if ( mod == "reaping" )
        return "^3Soul Reaping";
    if ( mod == "tribarrel" )
        return "^3Tri Barrel";
    if ( mod == "burst" )
        return "^2Burstfire";
    if ( mod == "spread" )
        return "^2Spreadshot";
    if ( mod == "fastmag" )
        return "^2Fast Mag";
    if ( mod == "double" )
        return "^2Double Trouble";
    if ( mod == "explosive" )
        return "^2Explosive Rounds";
    if ( mod == "uranium" )
        return "^2Uranium Tipped";
    if ( mod == "vampire" )
        return "^2Vampire";
    if ( mod == "choke" )
        return "^2Barrel Choke";
    if ( mod == "stabilizer" )
        return "^2Stabilizer";
    if ( mod == "grippy" )
        return "^2Grippy";
    // evil mods are shown in red
    if ( mod == "slippery" )
        return "^1Slippery";
    if ( mod == "marked" )
        return "^1Marked";
    if ( mod == "semiauto" )
        return "^1Un-Select Fire";
    if ( mod == "uncomfortable" )
        return "^1Uncomfortable";
    if ( mod == "blood" )
        return "^5Blood Bullets";
    if ( mod == "halfmag" )
        return "^1Un-extended Mag";
    if ( mod == "loud" )
        return "^1Loudener";
    if ( mod == "heavy" )
        return "^1Heavy";
    if ( mod == "rubber" )
        return "^1Full Rubber Jacket";
    if ( mod == "unpenetrating" )
        return "^1Un Penetrating Rounds";
    if ( mod == "rusted" )
        return "^1Rusted Barrel";
    if ( mod == "unwieldy" )
        return "^6Unwieldy";
    if ( mod == "clean" )
        return "^2Clean Barrel";
    // combined mods
    if ( mod == "dracula" )
        return "^6Dracula's Blessing";
    if ( mod == "booming" )
        return "^6Booming";
    if ( mod == "optimized" )
        return "^6Optimized";
    if ( mod == "reaper" )
        return "^6Reaper's Blessing";
    if ( mod == "mauler" )
        return "^6MOAB Mauler";
    if ( mod == "damascus" )
        return "^6Damascus Barrel";
    if ( mod == "fixer" )
        return "^6Range Fixer";
    return mod;
}

// Watches every shot this player fires (Explosive Rounds + Rocket Rifle).
rgg_firewatch()
{
    self endon( "disconnect" );
    for ( ;; )
    {
        self waittill( "weapon_fired" );

        // the Gyrojet never kicks: no event or modifier may add recoil to it
        held = self getcurrentweapon();
        nokick = isdefined( held ) && getsubstr( held, 0, 10 ) == "gyrojet_mp";

        // Damn Its Got Some Kick!: shove the view up and sideways on every shot
        if ( !nokick && isdefined( level.rgg_event_kick ) && level.rgg_event_kick )
        {
            ang = self getplayerangles();
            self setplayerangles( ang + ( 0 - ( 2.5 + randomfloat( 3.0 ) ), randomfloatrange( -1.8, 1.8 ), 0 ) );
        }

        mods = self rgg_currentgunmod();
        rockets = ( isdefined( level.rgg_event_rockets ) && level.rgg_event_rockets );
        if ( mods == "" && !rockets )
            continue;
        mods = " " + mods + " ";
        if ( issubstr( mods, " mauler " ) )
            mods += "booming rockets ";

        if ( issubstr( mods, " burst " ) || issubstr( mods, " spread " ) || issubstr( mods, " double " ) )
            self thread rgg_extrashots( mods );

        // Grippy: give back 25% of the kick a moment after each shot
        if ( issubstr( mods, " grippy " ) )
        {
            grip = 0.25 * self rgg_modcount( "grippy" );
            if ( grip > 0.9 )
                grip = 0.9;
            self thread rgg_grippykick( self getplayerangles(), grip );
        }
        else if ( issubstr( mods, " optimized " ) )
            self thread rgg_grippykick( self getplayerangles(), 0.4 );

        // Loudener: an extra loud sniper crack everyone nearby hears, and extra kick
        if ( issubstr( mods, " loud " ) )
        {
            self playsound( "wpn_ballista_fire_npc" );
            if ( !nokick )
            {
                ang = self getplayerangles();
                self setplayerangles( ang + ( 0 - ( 1.2 + randomfloat( 1.5 ) ) * self rgg_modcount( "loud" ), randomfloatrange( -1.0, 1.0 ), 0 ) );
            }
        }

        // Booming: the Loudener's crack with no extra kick, and a sound wave you can see
        if ( issubstr( mods, " booming " ) )
        {
            self playsound( "wpn_ballista_fire_npc" );
            if ( !isdefined( self.rgg_nextwave ) || gettime() >= self.rgg_nextwave )
            {
                self.rgg_nextwave = gettime() + 400;    // fast guns: not on every bullet
                playfx( level.rgg_fx_soundwave, self.origin + ( 0, 0, 20 ) );
            }
        }

        if ( issubstr( mods, " homing " ) || issubstr( mods, " rockets " ) || issubstr( mods, " tribarrel " ) )
            self thread rgg_legendshot( mods );

        explosive = issubstr( mods, " explosive " );
        if ( !explosive && !rockets )
            continue;

        eye = self geteye();
        fwd = anglestoforward( self getplayerangles() );
        trace = bullettrace( eye, eye + fwd * 8000, 1, self );
        hit = trace[ "position" ];

        if ( explosive && distance( hit, self.origin ) > 120 )
        {
            // Small blast where the bullet landed. Kills count as gun kills.
            size = 110;
            if ( issubstr( mods, " mauler " ) )
                size = 137;     // 25% bigger
            copies = self rgg_modcount( "explosive" );
            if ( copies < 1 )
                copies = 1;
            size = int( size * ( 1 + ( copies - 1 ) * 0.25 ) );
            radiusdamage( hit, size, 55 + 25 * ( copies - 1 ), 15 * copies, self, "MOD_GRENADE_SPLASH", self getcurrentweapon() );
            playfx( level.rgg_fx_bulletboom, hit );
            earthquake( 0.3, 0.4, hit, 300 );
        }

        if ( rockets && rgg_rocketok() )
        {
            self.rgg_rockettime = gettime();
            magicbullet( "usrpg_mp", eye + fwd * 60, hit, self );
        }
    }
}

// =====================================================================
//  LIGHTNING ROUNDS
// =====================================================================
rgg_lightningzap( attacker )
{
    level.rgg_zapping = 1;
    center = self.origin;
    // one electric effect per player, and not again for a while: automatic
    // guns were stacking up enough effects to crash the game
    self rgg_zapfx();
    for ( i = 0; i < level.players.size; i++ )
    {
        p = level.players[ i ];
        if ( p == self || p == attacker || !isalive( p ) )
            continue;
        if ( distance( p.origin, center ) > 250 )
            continue;
        p rgg_zapfx();      // before the damage, while he's still there
        p dodamage( 35, center, attacker );
    }
    level.rgg_zapping = undefined;
}

rgg_zapfx()
{
    if ( isdefined( self.rgg_zapfxnext ) && gettime() < self.rgg_zapfxnext )
        return;
    self.rgg_zapfxnext = gettime() + 1500;
    playfxontag( level.rgg_fx_zapbody, self, "j_spinelower" );
    self shellshock( "flashbang", 0.5 );
}

// =====================================================================
//  FIRST-SPAWN FIX
// =====================================================================

// Gun Game can set its own loadout function after our init() runs.
// Keep re-claiming it for the first 15 seconds of the match.
rgg_holdloadouthook()
{
    level endon( "game_ended" );
    for ( i = 0; i < 300; i++ )
    {
        level.givecustomloadout = ::rgg_givecustomloadout;
        wait 0.05;
    }
}

// After every spawn, make sure the player is holding their own build.
rgg_spawnwatch()
{
    self endon( "disconnect" );
    for ( ;; )
    {
        self waittill( "spawned_player" );
        wait 0.1;
        // every life starts with all buttons working, whatever happened in the last one
        self allowattack( 1 );
        self allowads( true );
        self enableweapons();
        self enableweaponcycling();
        self enableoffhandweapons();
        if ( isalive( self ) && self rgg_iszombie() )
            self thread rgg_zombiesetup();
        if ( isalive( self ) )
            self rgg_ensurebuild();
        if ( isalive( self ) )
            self rgg_givetank();
        if ( isalive( self ) )
            self rgg_givesouls();
        if ( isalive( self ) && !self rgg_iszombie() && isdefined( level.rgg_event_lethals ) && level.rgg_event_lethals )
            self rgg_giverandomlethal();
    }
}

rgg_ensurebuild()
{
    if ( isdefined( self.rgg_zombie ) && self.rgg_zombie )
        return;
    if ( !isdefined( self.gunprogress ) || !isdefined( level.gunprogression[ self.gunprogress ] ) )
        return;

    tier = self.gunprogress;
    self rgg_checkpers();
    builds = self.pers[ "rgg_builds" ];
    want = undefined;
    if ( isdefined( builds ) && isdefined( builds[ tier ] ) )
        want = builds[ tier ];

    wanttext = "none";
    if ( isdefined( want ) )
        wanttext = want;
    self rgg_log( "spawn check: want=" + wanttext + " holding=" + self getcurrentweapon() );
    if ( isdefined( want ) && self hasweapon( want ) )
        return;   // all good

    // Wrong gun (Gun Game's default) - swap it for the player's build.
    weapons = self getweaponslist();
    for ( i = 0; i < weapons.size; i++ )
    {
        if ( weapons[ i ] != "knife_mp" && isweaponprimary( weapons[ i ] ) )
            self takeweapon( weapons[ i ] );
    }

    newweapon = self rgg_giveprogressionweapon( tier, self rgg_tiergun( tier ) );
    self giveweapon( "knife_mp" );
    self switchtoweapon( newweapon );
    self rgg_applyperks();
}

// Writes a line to games_mp.log (for troubleshooting). Turn off with: seta cgg_debug 0
rgg_log( msg )
{
    if ( !isdefined( level.rgg_debug ) || !level.rgg_debug )
        return;
    who = "level";
    if ( isdefined( self.name ) )
        who = self.name;
    logprint( "CGG: " + who + ": " + msg + "\n" );
}

// Gun Game's own promotion code gives the plain gun directly (it skips the
// loadout hook). Watch for the gun level going up and swap in the build.
rgg_tierwatch()
{
    self endon( "disconnect" );
    self.rgg_lasttier = -1;
    for ( ;; )
    {
        wait 0.1;
        if ( !isdefined( self.gunprogress ) || !isalive( self ) )
            continue;
        if ( self.gunprogress == self.rgg_lasttier )
            continue;

        first = ( self.rgg_lasttier == -1 );
        self.rgg_lasttier = self.gunprogress;
        if ( first )
            continue;   // spawning is handled by the loadout hook + spawn check

        self rgg_log( "gun level changed to " + self.gunprogress );
        // let Gun Game finish swapping guns (its cleanup removes everything but its plain gun)
        self rgg_waitweaponchange( 1.5 );
        wait 0.1;
        if ( isalive( self ) )
            self rgg_ensurebuild();
        if ( isalive( self ) )
            self thread rgg_keepweaponout();
    }
}

// After a gun swap, make sure the player (bots especially) actually has a gun in
// hand. Bots kept trying to pull out the plain gun Gun Game had just given them,
// which we'd swapped for their build, and ended up empty-handed.
rgg_keepweaponout()
{
    self endon( "disconnect" );
    self endon( "death" );
    for ( i = 0; i < 16; i++ )
    {
        cur = self getcurrentweapon();
        if ( !isdefined( cur ) || cur == "none" || !self hasweapon( cur ) )
        {
            want = undefined;
            builds = self.pers[ "rgg_builds" ];
            if ( isdefined( builds ) && isdefined( self.gunprogress ) && isdefined( builds[ self.gunprogress ] ) && self hasweapon( builds[ self.gunprogress ] ) )
                want = builds[ self.gunprogress ];
            if ( !isdefined( want ) )
            {
                list = self getweaponslistprimaries();
                if ( list.size > 0 )
                    want = list[ 0 ];
            }
            if ( isdefined( want ) )
                self switchtoweapon( want );
            else
                self rgg_ensurebuild();
        }
        wait 0.25;
    }
}

// Bots can lose their gun at any time, not only on level up. Check all match:
// if a bot has been empty-handed for 1.5 seconds, give its gun back.
rgg_botgunwatch()
{
    self endon( "disconnect" );
    bad = 0;
    for ( ;; )
    {
        wait 0.5;
        if ( !isalive( self ) || self rgg_iszombie() || !isdefined( self.gunprogress ) )
        {
            bad = 0;
            continue;
        }
        want = undefined;
        builds = self.pers[ "rgg_builds" ];
        if ( isdefined( builds ) && isdefined( builds[ self.gunprogress ] ) )
            want = builds[ self.gunprogress ];

        cur = self getcurrentweapon();
        if ( isdefined( want ) && self hasweapon( want ) && cur != "none" && self hasweapon( cur ) && ( cur != "knife_mp" || want == "knife_mp" ) )
        {
            bad = 0;
            continue;
        }
        bad++;
        if ( bad < 3 )
            continue;      // probably just swapping guns

        bad = 0;
        self enableweapons();
        self enableweaponcycling();
        self rgg_ensurebuild();
        builds = self.pers[ "rgg_builds" ];
        if ( isdefined( builds ) && isdefined( builds[ self.gunprogress ] ) )
            self switchtoweapon( builds[ self.gunprogress ] );
    }
}

rgg_waitweaponchange( timeout )
{
    self endon( "disconnect" );
    self endon( "death" );
    self endon( "rgg_wwc_timeout" );
    self thread rgg_wwctimeout( timeout );
    for ( ;; )
    {
        self waittill( "weapon_change", newweapon );
        if ( isdefined( newweapon ) && newweapon != "none" )
            break;
    }
    self notify( "rgg_wwc_done" );
}

rgg_wwctimeout( timeout )
{
    self endon( "rgg_wwc_done" );
    wait timeout;
    self notify( "rgg_wwc_timeout" );
}

// =====================================================================
//  UNLIMITED LETHALS
// =====================================================================
rgg_lethalpool()
{
    out = [];
    for ( i = 0; i < level.rgg_grenadepool.size; i++ )
    {
        parts = strtok( level.rgg_grenadepool[ i ], "|" );
        if ( parts[ 2 ] == "lethal" )
            out[ out.size ] = parts;
    }
    return out;
}

// ---------------------------------------------------------------- Leroy
// A boss bot for 60 seconds: touching him kills you; kill him for a bonus perk.
rgg_leroyevent()
{
    level endon( "game_ended" );
    level.rgg_leroyactive = 1;
    level thread rgg_eventbanner( "^5LEROY IS LOOSE", "^7Don't let him touch you! Kill him for a bonus perk!" );
    rgg_botsetup();
    level.rgg_leroypending = 1;
    maps\mp\bots\_bot::spawn_bot( "autoassign" );
    for ( t = 0; t < 200 && level.rgg_leroypending; t++ )
        wait 0.1;
    level.rgg_leroypending = 0;
    wait 120;
    for ( i = level.players.size - 1; i >= 0; i-- )
    {
        p = level.players[ i ];
        if ( isdefined( p ) && isdefined( p.rgg_leroy ) )
            kick( p getentitynumber() );
    }
    level.rgg_leroyactive = undefined;
    rgg_msgall( "^7Leroy has gone home." );
}

// Anyone he touches dies.
rgg_leroytouch()
{
    self endon( "disconnect" );
    self endon( "death" );
    self notify( "rgg_leroytouch" );
    self endon( "rgg_leroytouch" );
    wait 2;     // a moment to get away from where he appears
    for ( ;; )
    {
        wait 0.05;
        for ( i = 0; i < level.players.size; i++ )
        {
            p = level.players[ i ];
            if ( p == self || !isalive( p ) || distancesquared( p.origin, self.origin ) > 2500 )
                continue;
            p dodamage( p.health + 1000, self.origin, self, self, "none", "MOD_MELEE", 0, "knife_mp" );
        }
    }
}

// Sees a player: short pause, very fast straight charge, rest, then again.
// Sees nobody: wanders slowly (the normal bot movement).
rgg_leroycharge()
{
    self endon( "disconnect" );
    self endon( "death" );
    self notify( "rgg_leroycharge" );
    self endon( "rgg_leroycharge" );
    wait 2;
    for ( ;; )
    {
        target = self rgg_leroytarget();
        if ( !isdefined( target ) )
        {
            self setmovespeedscale( 0.45 );
            wait 0.25;
            continue;
        }

        // wind up: stands still and turns to face them (time to get out of the way)
        self setmovespeedscale( 0.01 );
        for ( i = 0; i < 12 && isalive( target ); i++ )
        {
            self rgg_leroyface( target.origin - self.origin );
            wait 0.05;
        }
        if ( !isalive( target ) )
            continue;

        // charge in a straight line, a little past where they were
        dir = vectornormalize( ( target.origin[ 0 ] - self.origin[ 0 ], target.origin[ 1 ] - self.origin[ 1 ], 0 ) );
        stuck = 0;
        last = self.origin;
        for ( i = 0; i < 26 && stuck < 4; i++ )
        {
            self rgg_leroyface( dir );
            vel = self getvelocity();
            self setvelocity( ( dir[ 0 ] * 750, dir[ 1 ] * 750, vel[ 2 ] ) );
            wait 0.05;
            if ( distancesquared( self.origin, last ) < 36 )
                stuck++;      // ran into a wall
            else
                stuck = 0;
            last = self.origin;
        }
        self setvelocity( ( 0, 0, 0 ) );

        // catch his breath
        self setmovespeedscale( 0.01 );
        wait 2;
    }
}

rgg_leroyface( dir )
{
    angles = vectortoangles( dir );
    self setplayerangles( ( 0, angles[ 1 ], 0 ) );
}

// Closest player he can actually see.
rgg_leroytarget()
{
    eye = self geteye();
    best = 1500 * 1500;
    found = undefined;
    for ( i = 0; i < level.players.size; i++ )
    {
        p = level.players[ i ];
        if ( p == self || !isalive( p ) || p rgg_iszombie() )
            continue;
        d = distancesquared( p.origin, self.origin );
        if ( d < best && bullettracepassed( eye, p geteye(), 0, self ) )
        {
            best = d;
            found = p;
        }
    }
    return found;
}

rgg_leroyreward()
{
    options = [];
    for ( i = 0; i < level.rgg_perkpool.size; i++ )
    {
        perk = level.rgg_perkpool[ i ];
        if ( isdefined( self.rgg_perks ) && rgg_inarray( self.rgg_perks, perk ) )
            continue;
        if ( isdefined( self.rgg_bonusperk ) && self.rgg_bonusperk == perk )
            continue;
        options[ options.size ] = perk;
    }
    rgg_msgall( "^2" + self.name + " took down Leroy!" );
    if ( options.size > 0 )
    {
        self.rgg_bonusperk = options[ randomint( options.size ) ];
        self rgg_setperkbundle( self.rgg_bonusperk );
        if ( self.rgg_bonusperk == "^5Tank|tank" )
            self rgg_givetank();
        self thread rgg_clearbonusondeath();
        self iprintlnbold( "^2Leroy reward: " + rgg_perkname( self.rgg_bonusperk ) + " (until you die)" );
    }
    self thread rgg_leroybuffs();
}

// Plus 3 different care package buffs (never the traps or Skip a Gun).
rgg_leroybuffs()
{
    self endon( "disconnect" );
    self endon( "death" );
    // fast reload, invisible, immortal, stamina, good modifier, scorestreak, grenades
    buffs = rgg_shuffle( strtok( "4 5 6 8 10 11 12", " " ) );
    for ( i = 0; i < 3; i++ )
    {
        wait 1.5;      // so the messages don't cover each other
        roll = int( buffs[ i ] );
        if ( roll == 10 )
        {
            if ( self rgg_givegoodmod() )
                continue;
            roll = 12;    // gun already has every good modifier
        }
        self thread rgg_cratebonus( roll );
    }
}

rgg_iszombie()
{
    return isdefined( self.rgg_zombie ) && self.rgg_zombie;
}

// While Unlimited Lethals runs, anyone alive without a lethal gets one (covers respawns).
rgg_lethalkeeper()
{
    level endon( "game_ended" );
    while ( isdefined( level.rgg_event_lethals ) && level.rgg_event_lethals )
    {
        wait 0.5;
        if ( !level.rgg_event_lethals )
            break;
        pool = rgg_lethalpool();
        for ( i = 0; i < level.players.size; i++ )
        {
            p = level.players[ i ];
            if ( !isalive( p ) || p rgg_iszombie() )
                continue;
            has = 0;
            for ( j = 0; j < pool.size; j++ )
                if ( p hasweapon( pool[ j ][ 1 ] ) && p getweaponammostock( pool[ j ][ 1 ] ) + p getweaponammoclip( pool[ j ][ 1 ] ) > 0 )
                    has = 1;
            if ( !has )
                p rgg_giverandomlethal();
            else
                p enableoffhandweapons();
        }
    }
}

rgg_giverandomlethal()
{
    pool = rgg_lethalpool();
    // no Dynamite or C4 in this event: the blasts are too big to hand out nonstop
    picks = [];
    for ( i = 0; i < pool.size; i++ )
        if ( pool[ i ][ 1 ] != "dynamite_mp" && pool[ i ][ 1 ] != "satchel_charge_mp" )
            picks[ picks.size ] = pool[ i ];
    if ( picks.size == 0 )
        return;
    pick = picks[ randomint( picks.size ) ];
    // remove the old lethal first
    for ( i = 0; i < pool.size; i++ )
    {
        if ( self hasweapon( pool[ i ][ 1 ] ) )
            self takeweapon( pool[ i ][ 1 ] );
    }
    self enableoffhandweapons();           // Gun Game can leave grenades switched off mid-life
    self giveweapon( pick[ 1 ] );
    self setoffhandprimaryclass( pick[ 1 ] );
    // grenades count from the reserve, not the clip: fill both so it's usable right away
    self givestartammo( pick[ 1 ] );
    self setweaponammoclip( pick[ 1 ], 1 );
    if ( self getweaponammostock( pick[ 1 ] ) < 1 )
        self setweaponammostock( pick[ 1 ], 1 );
    self iprintln( "^1Lethal: ^7" + pick[ 0 ] );
}

rgg_lethalwatch()
{
    self endon( "disconnect" );
    for ( ;; )
    {
        self waittill( "grenade_fire", grenade, weapname );
        if ( !isdefined( level.rgg_event_lethals ) || !level.rgg_event_lethals )
            continue;
        wait 0.1;
        if ( isalive( self ) )
            self rgg_giverandomlethal();
    }
}

// =====================================================================
//  EXTRA CARE PACKAGE REWARDS
// =====================================================================
rgg_cratebonus( roll )
{
    self endon( "disconnect" );

    if ( roll == 11 )
    {
        self rgg_cratestreak();
        return;
    }
    if ( roll == 12 )
    {
        self rgg_grenadebundle();
        return;
    }
    if ( roll == 4 )
    {
        self iprintlnbold( "^2Care package: FAST RELOAD (30 seconds)!" );
        self setperk( "specialty_fastreload" );
        self rgg_waitalive( 30 );
        if ( isalive( self ) )
            self unsetperk( "specialty_fastreload" );
    }
    else if ( roll == 5 )
    {
        self iprintlnbold( "^2Care package: INVISIBLE (20 seconds)!" );
        self hide();
        self rgg_waitalive( 20 );
        self show();
        if ( isalive( self ) )
            self iprintln( "^7You are visible again." );
    }
    else if ( roll == 6 )
    {
        self iprintlnbold( "^2Care package: IMMORTAL (10 seconds)!" );
        self enableinvulnerability();
        self rgg_waitalive( 10 );
        self disableinvulnerability();
        if ( isalive( self ) )
            self iprintln( "^7You can be hurt again." );
    }
    else if ( roll == 7 )
    {
        self iprintlnbold( "^1Care package: IT WAS A TRAP! BOOM!" );
        self thread rgg_explode();
    }
    else if ( roll == 8 )
    {
        self iprintlnbold( "^2Care package: UNLIMITED STAMINA (30 seconds)!" );
        self setperk( "specialty_unlimitedsprint" );
        self.rgg_cratestamina = 1;
        self rgg_waitalive( 30 );
        self.rgg_cratestamina = 0;
        if ( isalive( self ) && !( isdefined( level.rgg_event_stamina ) && level.rgg_event_stamina ) && !self rgg_haslung() )
            self unsetperk( "specialty_unlimitedsprint" );
    }
    else
    {
        self iprintlnbold( "^1Care package: IT WAS A TRAP! MORTARS INCOMING!" );
        level thread rgg_mortarstrike( self.origin );
    }
}

// waits up to "time" seconds, but returns early if the player dies
// (returns normally either way, so the effect always gets cleaned up)
rgg_waitalive( time )
{
    steps = int( time * 10 );
    for ( i = 0; i < steps; i++ )
    {
        wait 0.1;
        if ( !isalive( self ) )
            return;
    }
}

// ---------------------------------------------------------------------
//  Carcano M91/38 (custom gun, built into mod.ff)
// ---------------------------------------------------------------------
// true for the Carcano with any attachments ("carcano_mp", "carcano_mp+fmj+silencer", ...)
rgg_iscarcano( weapon )
{
    return isdefined( weapon ) && weapon.size >= 10 && getsubstr( weapon, 0, 10 ) == "carcano_mp";
}

// BO2 adds only 1 round per reload when one-at-a-time reloading is on, even for
// the full-clip reload from empty. When the clip goes from 0 to 1, fill it up.
rgg_carcanoclipfix()
{
    self endon( "disconnect" );
    last = -1;
    lastweapon = "";
    for ( ;; )
    {
        wait 0.05;
        weapon = self getcurrentweapon();
        if ( !isalive( self ) || !rgg_iscarcano( weapon ) )
        {
            last = -1;
            self rgg_sleepuntilswap();
            continue;
        }
        if ( weapon != lastweapon )
            last = -1;
        lastweapon = weapon;
        clip = self getweaponammoclip( weapon );
        if ( last == 0 && clip == 1 )
        {
            stock = self getweaponammostock( weapon );
            add = 5;
            if ( add > stock )
                add = stock;
            self setweaponammoclip( weapon, 1 + add );
            self setweaponammostock( weapon, stock - add );
        }
        last = clip;
    }
}

// The empty en-bloc clip flies out on the last shot: play its "ping" when it lands.
rgg_carcanoping()
{
    self endon( "disconnect" );
    for ( ;; )
    {
        self waittill( "weapon_fired", weapon );
        if ( rgg_iscarcano( weapon ) && self getweaponammoclip( weapon ) == 0 )
            self thread rgg_carcanopingsound();
    }
}

rgg_carcanopingsound()
{
    self endon( "disconnect" );
    wait 0.55;
    self playsound( "fly_carcano_clip_ping" );
}

// The engine crashes when it is asked about some Carcano attachment combos
// (isweaponprimary on an untested combo), so the Carcano uses a fixed list of
// safe builds instead: exactly 3 attachments, at most one scope, in the
// alphabetical order the game itself uses.
rgg_carcanobuilds( tier )
{
    atts = strtok( "acog fastads fmj silencer steadyaim vzoom", " " );
    fresh = [];
    dupes = [];
    for ( a = 0; a < atts.size; a++ )
        for ( b = a + 1; b < atts.size; b++ )
            for ( c = b + 1; c < atts.size; c++ )
            {
                if ( atts[ a ] == "acog" && ( atts[ b ] == "vzoom" || atts[ c ] == "vzoom" ) )
                    continue;
                name = "carcano_mp+" + atts[ a ] + "+" + atts[ b ] + "+" + atts[ c ];
                if ( rgg_istaken( tier, rgg_signature( name ) ) && level.rgg_unique )
                    dupes[ dupes.size ] = name;
                else
                    fresh[ fresh.size ] = name;
            }
    fresh = rgg_shuffle( fresh );
    dupes = rgg_shuffle( dupes );
    for ( i = 0; i < dupes.size; i++ )
        fresh[ fresh.size ] = dupes[ i ];
    return fresh;
}

// Evil mods that need constant checking:
//   Un-extended Mag - the clip only holds half as much (extra rounds go back to reserve)
//   Heavy           - you move slower while holding the gun
//   Unwieldy        - Heavy + Slippery in one, and the gun slips once after a reload
rgg_evilmodwatch()
{
    self endon( "disconnect" );
    slowed = 0;
    steady = 0;
    lastweapon = "";
    reloading = 0;
    startclip = 0;
    for ( ;; )
    {
        wait 0.1;
        if ( !isalive( self ) )
        {
            slowed = 0;
            self.rgg_heavy = 0;
            steady = 0;
            lastweapon = "";
            reloading = 0;
            continue;
        }
        mods = self rgg_currentgunmod();
        if ( mods == "" && !slowed && !steady )
        {
            lastweapon = self getcurrentweapon();
            reloading = 0;
            continue;      // nothing to do (most of the time)
        }
        mods = " " + mods + " ";
        unwieldy = issubstr( mods, " unwieldy " );
        heavy = unwieldy || issubstr( mods, " heavy " );

        // Stabilizer: steadier aim (Deadshot perk) while holding the gun
        stab = issubstr( mods, " stabilizer " ) || issubstr( mods, " fixer " );
        if ( stab && !steady )
        {
            self setperk( "specialty_deadshot" );
            steady = 1;
        }
        else if ( !stab && steady )
        {
            self unsetperk( "specialty_deadshot" );
            steady = 0;
        }

        // Slippery: when you switch to the gun it slips - you have to raise it again
        weapon = self getcurrentweapon();
        if ( weapon != lastweapon && weapon != "none" )
        {
            lastweapon = weapon;
            reloading = 0;
            if ( unwieldy || issubstr( mods, " slippery " ) )
            {
                self disableweapons();
                wait 0.2 * max( 1, rgg_countin( strtok( mods, " " ), "slippery" ) );
                self enableweapons();
            }
        }

        // Unwieldy: a finished reload takes longer - the gun slips and has to be raised again
        if ( unwieldy )
        {
            if ( self isreloading() )
            {
                if ( !reloading )
                    startclip = self getweaponammoclip( weapon );
                reloading = 1;
            }
            else if ( reloading )
            {
                reloading = 0;
                if ( self getweaponammoclip( weapon ) > startclip )
                {
                    self disableweapons();
                    wait 0.2;
                    self enableweapons();
                }
            }
        }

        // Heavy: slower (the actual speed is set by rgg_speedwatch)
        self.rgg_heavy = rgg_countin( strtok( mods, " " ), "heavy" ) + unwieldy;
        slowed = heavy;

        // Un-extended Mag: trim only between reloads. Trimming during a
        // one-round-at-a-time reload (Carcano, Python, Olympia) kept the clip from
        // ever filling, so the reload looped forever.
        if ( issubstr( mods, " halfmag " ) && !self isreloading() )
        {
            cap = weaponclipsize( weapon );
            halves = rgg_countin( strtok( mods, " " ), "halfmag" );
            for ( i = 0; i < halves; i++ )
                cap = int( cap / 2 );
            if ( cap < 1 )
                cap = 1;
            clip = self getweaponammoclip( weapon );
            if ( clip > cap )
            {
                self setweaponammoclip( weapon, cap );
                self setweaponammostock( weapon, self getweaponammostock( weapon ) + clip - cap );
            }
        }
    }
}

// Adds a random positive gun mod the current gun doesn't already have.
// Returns 1 if one was given.
rgg_givegoodmod()
{
    if ( !isdefined( self.gunprogress ) || ( isdefined( level.rgg_eviltier ) && self.gunprogress == level.rgg_eviltier ) )
        return 0;
    tier = self.gunprogress;
    mods = self.pers[ "rgg_buildmods" ];
    if ( !isdefined( mods ) )
        mods = [];
    have = "";
    if ( isdefined( mods[ tier ] ) )
        have = mods[ tier ];
    havelist = rgg_modlist( have );

    good = strtok( "explosive vampire choke stabilizer grippy uranium clean", " " );
    options = [];
    for ( i = 0; i < good.size; i++ )
        if ( rgg_canadd( havelist, good[ i ] ) && rgg_modallowed( good[ i ] ) )
            options[ options.size ] = good[ i ];
    special = rgg_specialmods( tier );
    for ( i = 0; i < special.size; i++ )
        if ( rgg_canadd( havelist, special[ i ] ) )
            options[ options.size ] = special[ i ];
    if ( options.size == 0 )
        return 0;

    pick = options[ randomint( options.size ) ];
    if ( have != "" )
        have += " ";
    mods[ tier ] = self rgg_combinemods( have + pick, tier );
    self.pers[ "rgg_buildmods" ] = mods;
    self iprintlnbold( "^2Care package: GOOD MODIFIER - " + rgg_modlabel( pick, rgg_inarray( havelist, "mystery" ) ) + "!" );
    self rgg_shownew( strtok( pick, " " ), strtok( mods[ tier ], " " ), rgg_inarray( havelist, "mystery" ) );
    return 1;
}

// Grippy: after the gun kicks, pull the view back down by 25% of the kick (Optimized: 40%).
rgg_grippykick( before, amount )
{
    self endon( "disconnect" );
    wait 0.1;
    after = self getplayerangles();
    dp = angleclamp180( after[ 0 ] - before[ 0 ] );
    if ( dp >= 0 || dp < -6 )
        return;   // only an upward kick: never touch turning, so aiming stays free
    self setplayerangles( after - ( dp * amount, 0, 0 ) );
}

// Spawn points closest to the middle of the map (the nearest 40%, at least 3),
// so care packages and mortar strikes land in the middle instead of the edges.
rgg_centralspawns()
{
    if ( isdefined( level.rgg_centralcache ) )
        return level.rgg_centralcache;
    level.rgg_centralcache = rgg_centralspawns_build();
    return level.rgg_centralcache;
}

rgg_centralspawns_build()
{
    spawns = [];
    kinds = strtok( "mp_dm_spawn mp_tdm_spawn mp_tdm_spawn_allies_start mp_tdm_spawn_axis_start mp_ctf_spawn_allies mp_ctf_spawn_axis mp_sd_spawn_attacker mp_sd_spawn_defender mp_dom_spawn", " " );
    for ( k = 0; k < kinds.size; k++ )
    {
        ents = getentarray( kinds[ k ], "classname" );
        for ( e = 0; e < ents.size; e++ )
        {
            dupe = 0;      // the same spot is often used by several modes
            for ( d = 0; d < spawns.size && !dupe; d++ )
                if ( distancesquared( spawns[ d ].origin, ents[ e ].origin ) < 4096 )
                    dupe = 1;
            if ( !dupe )
                spawns[ spawns.size ] = ents[ e ];
        }
    }
    if ( spawns.size == 0 )
        return spawns;

    center = ( 0, 0, 0 );
    for ( i = 0; i < spawns.size; i++ )
        center += spawns[ i ].origin;
    center = center / spawns.size;

    // sort by distance to the middle (simple insertion sort)
    sorted = [];
    for ( i = 0; i < spawns.size; i++ )
    {
        d = distance2d( spawns[ i ].origin, center );
        j = sorted.size;
        sorted[ j ] = spawns[ i ];
        while ( j > 0 && distance2d( sorted[ j - 1 ].origin, center ) > d )
        {
            sorted[ j ] = sorted[ j - 1 ];
            j--;
        }
        sorted[ j ] = spawns[ i ];
    }

    keep = int( sorted.size * 0.75 );
    if ( keep < 6 )
        keep = 6;
    if ( keep > sorted.size )
        keep = sorted.size;
    out = [];
    for ( i = 0; i < keep; i++ )
        out[ i ] = sorted[ i ];
    return out;
}

// Custom guns crash the game when it is asked about some attachment combos, so
// they use a fixed list of safe builds: exactly 3 attachments in alphabetical
// order, with at most one from the "onlyone" group (scopes, or the two mags).
rgg_safebuilds( tier, base, attlist, onlyone )
{
    atts = strtok( attlist, " " );
    one = strtok( onlyone, " " );
    fresh = [];
    dupes = [];
    for ( a = 0; a < atts.size; a++ )
        for ( b = a + 1; b < atts.size; b++ )
            for ( c = b + 1; c < atts.size; c++ )
            {
                n = rgg_inarray( one, atts[ a ] ) + rgg_inarray( one, atts[ b ] ) + rgg_inarray( one, atts[ c ] );
                if ( n > 1 )
                    continue;
                name = base + "+" + atts[ a ] + "+" + atts[ b ] + "+" + atts[ c ];
                if ( rgg_istaken( tier, rgg_signature( name ) ) && level.rgg_unique )
                    dupes[ dupes.size ] = name;
                else
                    fresh[ fresh.size ] = name;
            }
    fresh = rgg_shuffle( fresh );
    dupes = rgg_shuffle( dupes );
    for ( i = 0; i < dupes.size; i++ )
        fresh[ fresh.size ] = dupes[ i ];
    return fresh;
}

// Olympia + Fast Mag: both shells go in on every reload. If the game only
// added one shell, put the second one in from the reserve.
olympiafastmagfix()
{
    self endon( "disconnect" );
    last = -1;
    lastweapon = "";
    for ( ;; )
    {
        wait 0.05;
        weapon = self getcurrentweapon();
        if ( !isalive( self ) || !isdefined( weapon ) || ( getsubstr( weapon, 0, 10 ) != "olympia_mp" && getsubstr( weapon, 0, 7 ) != "sawnoff" ) || ( !issubstr( weapon, "dualclip" ) && !( issubstr( weapon, "+longbreath" ) && getsubstr( weapon, 0, 7 ) == "olympia" ) ) )
        {
            last = -1;
            self rgg_sleepuntilswap();
            continue;
        }
        if ( weapon != lastweapon )
            last = -1;
        lastweapon = weapon;
        clip = self getweaponammoclip( weapon );
        if ( last >= 0 && clip == last + 1 && clip < 2 )
        {
            stock = self getweaponammostock( weapon );
            if ( stock > 0 )
            {
                self setweaponammoclip( weapon, clip + 1 );
                self setweaponammostock( weapon, stock - 1 );
                clip++;
            }
        }
        last = clip;
    }
}

// ---------------------------------------------------------------- Pack-a-Punch
// At the start of the match the Pack-a-Punch machine drops onto a spawn point
// near the middle of the map (spawn points are always somewhere players can
// walk to). Using it gives the gun you're holding a custom modifier it doesn't
// have: 75% a good one, 25% an evil one. After it's used it flies away, and
// 30 seconds later it drops somewhere else.
rgg_paploop()
{
    level endon( "game_ended" );
    wait 1;
    while ( isdefined( level.inprematchperiod ) && level.inprematchperiod )
        wait 0.5;

    for ( ;; )
    {
        pap = rgg_droppap();
        if ( !isdefined( pap ) )
        {
            wait 5;
            continue;
        }
        level.rgg_papent = pap;
        pap waittill( "rgg_papused" );
        level.rgg_papent = undefined;
        rgg_papleave( pap );
        wait 30;
    }
}

rgg_droppap()
{
    spawns = rgg_centralspawns();
    if ( spawns.size == 0 )
        return undefined;

    // don't land on the spot it just left, or right on top of a player
    spot = undefined;
    order = rgg_shuffle( spawns );
    for ( i = 0; i < order.size && !isdefined( spot ); i++ )
    {
        if ( isdefined( level.rgg_paplast ) && distance( order[ i ].origin, level.rgg_paplast ) < 200 )
            continue;
        clear = 1;
        for ( j = 0; j < level.players.size; j++ )
            if ( isalive( level.players[ j ] ) && distance( level.players[ j ].origin, order[ i ].origin ) < 60 )
                clear = 0;
        if ( clear )
            spot = order[ i ];
    }
    if ( !isdefined( spot ) )
        spot = order[ 0 ];
    ground = spot.origin;
    level.rgg_paplast = ground;

    trace = bullettrace( ground + ( 0, 0, 16 ), ground + ( 0, 0, 1500 ), 0, undefined );
    top = trace[ "position" ] - ( 0, 0, 80 );
    if ( top[ 2 ] < ground[ 2 ] + 40 )
        top = ground + ( 0, 0, 40 );

    pap = spawn( "script_model", top );
    pap setmodel( level.rgg_papmodel );
    pap.angles = ( 0, spot.angles[ 1 ] + 180, 0 );    // face the way players spawn looking

    rgg_msgall( "^5Pack-a-Punch has landed!" );
    falltime = 2.5;
    if ( top[ 2 ] - ground[ 2 ] < 300 )
        falltime = 0.75;
    pap moveto( ground, falltime, falltime * 0.5, 0 );
    wait falltime;
    pap thread rgg_papuse();
    rgg_objadd( 29, ground, level.rgg_papicon );   // on everyone's map
    // on-screen marker everyone sees through walls, floating above the machine
    level.rgg_papwp = newhudelem();
    level.rgg_papwp.x = ground[ 0 ]; level.rgg_papwp.y = ground[ 1 ]; level.rgg_papwp.z = ground[ 2 ] + 80;
    level.rgg_papwp.alpha = 0.85; level.rgg_papwp.archived = 0;
    level.rgg_papwp setshader( level.rgg_papwaypoint, 8, 8 );
    level.rgg_papwp setwaypoint( true );
    return pap;
}

rgg_papleave( pap )
{
    objective_delete( 29 );
    if ( isdefined( level.rgg_papwp ) )
        level.rgg_papwp destroy();
    level.rgg_papwp = undefined;
    pap moveto( pap.origin + ( 0, 0, 1500 ), 2, 1, 0 );
    wait 2;
    pap delete();
    rgg_msgall( "^5Pack-a-Punch has left. It will be back in 30 seconds." );
}

// Stand next to it and press Use.
rgg_papuse()
{
    self endon( "rgg_papused" );
    level endon( "game_ended" );
    for ( ;; )
    {
        wait 0.1;
        for ( i = 0; i < level.players.size; i++ )
        {
            p = level.players[ i ];
            if ( !isalive( p ) || distancesquared( p.origin, self.origin ) > 8100 )
                continue;
            if ( !isdefined( p.rgg_papprompt ) || gettime() - p.rgg_papprompt > 3000 )
            {
                p.rgg_papprompt = gettime();
                p iprintln( "Press ^3[{+activate}]^7 to Pack-a-Punch your gun" );
            }
            if ( !p rgg_wantsuse( self ) || ( isdefined( p.rgg_papnext ) && gettime() < p.rgg_papnext ) )
                continue;
            p.rgg_papnext = gettime() + 1000;
            p.rgg_botpapnext = gettime() + 60000;     // bots: leave it to others for a minute
            if ( p rgg_papgivemod() )
            {
                self notify( "rgg_papused" );
                return;
            }
        }
    }
}

// Legendary Jackpot: everyone's current gun gets one random legendary mod.
rgg_legendjackpot()
{
    level.rgg_jackpotdone = 1;
    level thread rgg_eventbanner( "^3LEGENDARY JACKPOT", "^7Everyone's current gun gets a legendary mod!" );
    for ( i = 0; i < level.players.size; i++ )
        level.players[ i ] rgg_givelegendary();
}

// Plays when you get a legendary mod. Only you hear it.
rgg_legendsound()
{
    if ( level.rgg_fontart )       // the sound is in mod.all.sabl (not in the Classic version)
        self playlocalsound( "cgg_legendary" );
}

rgg_givelegendary()
{
    if ( !isdefined( self.gunprogress ) || self rgg_iszombie() )
        return;
    tier = self.gunprogress;
    mods = self.pers[ "rgg_buildmods" ];
    if ( !isdefined( mods ) )
        mods = [];
    have = "";
    if ( isdefined( mods[ tier ] ) )
        have = mods[ tier ];
    havelist = rgg_modlist( have );
    legend = [];
    list = strtok( "homing rockets tribarrel reaping", " " );
    for ( i = 0; i < list.size; i++ )
        if ( rgg_canadd( havelist, list[ i ] ) && rgg_modallowed( list[ i ] ) )
            legend[ legend.size ] = list[ i ];
    if ( legend.size == 0 )
        return;
    pick = legend[ randomint( legend.size ) ];
    if ( have != "" )
        have += " ";
    mods[ tier ] = self rgg_combinemods( have + pick, tier );
    self.pers[ "rgg_buildmods" ] = mods;
    self iprintlnbold( "^3Legendary: " + rgg_modlabel( pick, 0 ) );
    self rgg_legendsound();
    self rgg_firstlook();      // counts as seen
    if ( rgg_inarray( strtok( mods[ tier ], " " ), pick ) )
        self rgg_showmods( strtok( pick, " " ), 0 );
}

// Adds a random modifier the gun doesn't have: 75% good, 25% evil.
// If the gun already has every modifier, nothing happens (returns 0).
rgg_papgivemod()
{
    if ( !isdefined( self.gunprogress ) )
        return 0;
    // up to 2 mods per use (only 1 if that's all the gun has room for)
    got = [];
    for ( n = 0; n < 2; n++ )
    {
        pick = self rgg_paprollone();
        if ( pick == "" )
            break;
        got[ got.size ] = pick;
    }
    if ( got.size == 0 )
    {
        self iprintlnbold( "^5Pack-a-Punch: ^7no modifiers left to add!" );
        return 0;
    }
    now = strtok( self.pers[ "rgg_buildmods" ][ self.gunprogress ], " " );
    hidden = rgg_inarray( now, "mystery" );
    text = "";
    for ( i = 0; i < got.size; i++ )
    {
        if ( i > 0 )
            text += " ^7+ ";
        if ( rgg_inarray( strtok( "halfmag loud heavy rubber slippery uncomfortable rusted unpenetrating", " " ), got[ i ] ) )
            text += "^1" + rgg_modlabel( got[ i ], hidden );
        else
            text += "^2" + rgg_modlabel( got[ i ], hidden );
    }
    self iprintlnbold( "^5Pack-a-Punch: " + text );
    self rgg_shownew( got, now, hidden );
    for ( i = 0; i < got.size; i++ )
    {
        if ( rgg_islegendary( got[ i ] ) )
        {
            self rgg_legendsound();
            break;
        }
    }
    return 1;
}

// Adds one random mod the gun doesn't have (75% good, 25% evil). Returns it, or "" if none left.
rgg_paprollone()
{
    tier = self.gunprogress;
    mods = self.pers[ "rgg_buildmods" ];
    if ( !isdefined( mods ) )
        mods = [];
    have = "";
    if ( isdefined( mods[ tier ] ) )
        have = mods[ tier ];
    havelist = rgg_modlist( have );

    good = [];
    list = strtok( "explosive vampire choke stabilizer grippy uranium clean knockback cleanse mystery blood", " " );
    for ( i = 0; i < list.size; i++ )
        if ( rgg_canadd( havelist, list[ i ] ) && rgg_modallowed( list[ i ] ) )
            good[ good.size ] = list[ i ];
    evil = [];
    list = strtok( "halfmag loud heavy rubber slippery uncomfortable rusted unpenetrating", " " );
    for ( i = 0; i < list.size; i++ )
        if ( rgg_canadd( havelist, list[ i ] ) && self rgg_modfits( list[ i ], tier ) )
            evil[ evil.size ] = list[ i ];
    special = rgg_specialmods( tier );
    for ( i = 0; i < special.size; i++ )
        if ( rgg_canadd( havelist, special[ i ] ) )
            good[ good.size ] = special[ i ];
    if ( ( good.size == 0 && evil.size == 0 ) || ( isdefined( level.rgg_eviltier ) && tier == level.rgg_eviltier ) )
        return "";

    useevil = randomint( 100 ) < 25;
    if ( useevil && evil.size == 0 )
        useevil = 0;
    if ( !useevil && good.size == 0 )
        useevil = 1;
    if ( useevil )
        pick = evil[ randomint( evil.size ) ];
    else
        pick = good[ randomint( good.size ) ];

    // Legendary mods: rarest of all and only from here (cgg_legendchance, default 1%).
    legend = [];
    list = strtok( "homing rockets tribarrel reaping", " " );
    for ( i = 0; i < list.size; i++ )
        if ( rgg_canadd( havelist, list[ i ] ) && rgg_modallowed( list[ i ] ) )
            legend[ legend.size ] = list[ i ];
    if ( legend.size > 0 && randomint( 100 ) < rgg_setting( "cgg_legendchance", 1 ) )
        pick = legend[ randomint( legend.size ) ];

    if ( have != "" )
        have += " ";
    mods[ tier ] = have + pick;
    if ( pick == "cleanse" )
        mods[ tier ] = self rgg_cleanse( mods[ tier ] );
    mods[ tier ] = self rgg_combinemods( mods[ tier ], tier );
    self.pers[ "rgg_buildmods" ] = mods;
    return pick;
}

// Wait until the player switches weapons, dies or respawns (or 2 s at most), so
// the ammo-fix loops cost nothing while nobody is holding a Carcano / Olympia.
rgg_sleepuntilswap()
{
    self endon( "disconnect" );
    self endon( "rgg_swapwoke" );
    self thread rgg_swapwake( "weapon_change" );
    self thread rgg_swapwake( "spawned_player" );
    self thread rgg_swapwake( "death" );
    wait 2;
    self notify( "rgg_swapwoke" );
}

rgg_swapwake( msg )
{
    self endon( "disconnect" );
    self endon( "rgg_swapwoke" );
    self waittill( msg );
    self notify( "rgg_swapwoke" );
}

// Olympia + Double Trigger: one trigger pull fires both barrels. The game fires
// the top barrel as normal; this fires the bottom barrel's 8 pellets from just
// under it (one shot above the other) and uses up the second shell.
olympiadoublebarrel()
{
    self endon( "disconnect" );
    for ( ;; )
    {
        self waittill( "weapon_fired", weapon );
        if ( isdefined( weapon ) && getsubstr( weapon, 0, 7 ) == "sawnoff" && issubstr( weapon, "+longbreath" ) )
        {
            if ( self getweaponammoclip( weapon ) > 0 )
                self sawnoffbothbarrels( weapon );
            continue;
        }
        if ( !isdefined( weapon ) || getsubstr( weapon, 0, 10 ) != "olympia_mp" || !issubstr( weapon, "+longbreath" ) )
            continue;
        if ( self getweaponammoclip( weapon ) <= 0 )
            continue;      // only one shell was loaded
        self setweaponammoclip( weapon, 0 );

        angles = self getplayerangles();
        fwd = anglestoforward( angles );
        right = anglestoright( angles );
        up = anglestoup( angles );
        start = self geteye() - up * 2.5 + fwd * 20;      // the lower barrel
        spread = 5.5;
        inner = 0.25;
        if ( self playerads() > 0.5 )
        {
            spread = 4;
            inner = 0;
        }
        for ( i = 0; i < 8; i++ )
        {
            // random point in the spread cone, like the game's own pellets
            a = randomfloat( 360 );
            r = tan( spread ) * sqrt( randomfloatrange( inner, 1 ) );
            dir = fwd + right * ( cos( a ) * r ) + up * ( sin( a ) * r );
            magicbullet( weapon, start, start + vectornormalize( dir ) * 4000, self );
        }
        self playsound( "wpn_870mcs_fire_npc" );

        self setplayerangles( angles + ( 0 - ( 3 + randomfloat( 2 ) ), randomfloatrange( -1.5, 1.5 ), 0 ) );
        earthquake( 0.25, 0.3, self.origin, 100 );
    }
}

pythonfanfirewatch()
{
    // Fan Fire only works from the hip. The attachment itself leaves the speed alone; the
    // faster shooting comes from a perk that is taken away the moment you start aiming.
    // (allowattack() can't do this: the game only lets scripts use it on bots.)
    self endon( "disconnect" );
    given = 0;
    for ( ;; )
    {
        wait 0.05;
        if ( !isalive( self ) )
        {
            given = 0;      // perks are wiped on death
            continue;
        }
        w = self getcurrentweapon();
        fan = isdefined( w ) && getsubstr( w, 0, 12 ) == "pythonfan_mp" && self playerads() < 0.05 && !self adsbuttonpressed();
        if ( fan && !given && !self hasperk( "specialty_rof" ) )
        {
            self setperk( "specialty_rof" );
            given = 1;
        }
        else if ( !fan && given )
        {
            self unsetperk( "specialty_rof" );
            given = 0;
        }
    }
}

// Care packages show on everyone's minimap until they're opened or time out.
// Map marker slots used: 16-19 and 28 (Gun Game and our other markers use the rest).
rgg_cratemarker( crate, spot )
{
    if ( !isdefined( level.rgg_crateobjfree ) )
    {
        level.rgg_crateobjfree = [];
        slots = strtok( "16 17 18 19 28", " " );
        for ( i = 0; i < slots.size; i++ )
            level.rgg_crateobjfree[ i ] = int( slots[ i ] );
    }
    if ( level.rgg_crateobjfree.size == 0 )
        return;     // five crates already marked
    id = level.rgg_crateobjfree[ level.rgg_crateobjfree.size - 1 ];
    level.rgg_crateobjfree[ level.rgg_crateobjfree.size - 1 ] = undefined;
    rgg_objadd( id, spot, level.rgg_crateicon );
    // floating on-screen marker too, visible through walls
    wp = newhudelem();
    wp.x = spot[ 0 ]; wp.y = spot[ 1 ]; wp.z = spot[ 2 ] + 50;
    wp.alpha = 0.85; wp.archived = 0;
    wp setshader( "waypoint_circle_arrow_green", 8, 8 );
    wp setwaypoint( true );
    crate waittill_any( "rgg_opened", "rgg_gone", "death" );
    objective_delete( id );
    wp destroy();
    level.rgg_crateobjfree[ level.rgg_crateobjfree.size ] = id;
}

// Hold TAB (the scoreboard button) to see your perks and the mods on your gun.
rgg_tabinfo()
{
    self endon( "disconnect" );
    if ( self istestclient() )
        return;
    self notifyonplayercommand( "rgg_tab_down", "+scores" );
    self notifyonplayercommand( "rgg_tab_up", "-scores" );
    for ( ;; )
    {
        self waittill( "rgg_tab_down" );
        self rgg_tabshow();
        self waittill_any( "rgg_tab_up", "death" );
        self rgg_tabhide();
    }
}

rgg_tabshow()
{
    // Printed as messages: on-screen HUD text uses limited slots and overflowed the server.
    perks = [];
    if ( isdefined( self.rgg_perks ) )
        for ( i = 0; i < self.rgg_perks.size; i++ )
            perks[ perks.size ] = rgg_perkname( self.rgg_perks[ i ] );
    if ( isdefined( self.rgg_bonusperk ) )
        perks[ perks.size ] = rgg_perkname( self.rgg_bonusperk );

    parts = strtok( self getcurrentweapon(), "+" );
    atts = [];
    if ( parts.size > 0 && parts[ 0 ] == "win97slam_mp" )
        atts[ 0 ] = "^2Slam-Fire^7";
    if ( parts.size > 0 && parts[ 0 ] == "sawnoff_dw_mp" )
        atts[ 0 ] = "Dual Wield";
    if ( parts.size > 0 && parts[ 0 ] == "sawnoffbayo_mp" )
        atts[ 0 ] = "^2Bayonet^7";
    for ( i = 1; i < parts.size; i++ )
    {
        if ( parts[ 0 ] == "win73_mp" && parts[ i ] == "vzoom" )
            atts[ atts.size ] = "Western Scope";
        else
            atts[ atts.size ] = rgg_prettyname( parts[ i ] );
    }

    tiermods = "";
    if ( isdefined( self.gunprogress ) && isdefined( self.pers[ "rgg_buildmods" ] ) && isdefined( self.pers[ "rgg_buildmods" ][ self.gunprogress ] ) )
        tiermods = self.pers[ "rgg_buildmods" ][ self.gunprogress ];
    mods = strtok( tiermods, " " );

    names = rgg_modnames( mods );
    self iprintln( "^5Perks: ^7" + rgg_tablist( perks ) );
    self iprintln( "^5Attachments: ^7" + rgg_tablist( atts ) );
    self iprintln( "^5Gun mods: ^7" + rgg_tablist( names ) );
}

rgg_tablist( items )
{
    if ( items.size == 0 )
        return "none";
    text = items[ 0 ];
    for ( i = 1; i < items.size; i++ )
        text += "^7, " + items[ i ];
    return text;
}

rgg_tabhide()
{
    if ( isdefined( self.rgg_tabelems ) )
        for ( i = 0; i < self.rgg_tabelems.size; i++ )
            if ( isdefined( self.rgg_tabelems[ i ] ) )
                self.rgg_tabelems[ i ] destroyelem();
    self.rgg_tabelems = [];
}

// Minimap marker everyone can see. BO2 sets the icon in a separate call
// (objective_add's 4th value is not the icon), so add, then set icon + state.
rgg_objadd( id, origin, shader )
{
    objective_delete( id );
    objective_add( id, "active", origin );
    objective_icon( id, shader );
    objective_state( id, "active" );
}

// ---------------------------------------------------------------- Zombie Horde
// Fills the free player slots (up to 20) with zombie bots for 60 seconds.
// They only have their hands (knife), run fast, and getting killed by one is a
// humiliation (it's a melee kill). Killing one doesn't move you up a gun.
rgg_zombiehorde()
{
    level endon( "game_ended" );
    free = rgg_zombieroom();
    if ( free <= 0 )
        return;
    // fewer zombies = tougher zombies: 20 zombies have 45 health, 10 have 90, 4 have 225 (max 300)
    level.rgg_zombiehp = int( 45 * 20 / free );
    if ( level.rgg_zombiehp > 300 )
        level.rgg_zombiehp = 300;
    level.rgg_hordedone = 1;
    level thread rgg_eventbanner( "^1ZOMBIE HORDE", "^7The zombies are here to stay! Their hits humiliate!" );
    rgg_botsetup();
    level.rgg_hordepending = free;
    for ( i = 0; i < free; i++ )
    {
        if ( !maps\mp\bots\_bot::spawn_bot( "autoassign" ) )
            break;
        wait 0.3;
    }
    for ( t = 0; t < 200 && level.rgg_hordepending > 0; t++ )   // bots can join late (up to 20 s)
        wait 0.1;
    level.rgg_hordepending = 0;
}

rgg_zombiesetup()
{
    self endon( "disconnect" );
    wait 0.1;
    self takeallweapons();
    self giveweapon( self rgg_zombiehand() );
    if ( !isdefined( self.rgg_leroy ) )
        self giveweapon( "knife_mp" );    // Leroy kills by touch: no knife at all
    self switchtoweapon( self rgg_zombiehand() );
    self setmovespeedscale( 1.25 );
    self setperk( "specialty_unlimitedsprint" );
    hp = 45;
    if ( isdefined( level.rgg_zombiehp ) )
        hp = level.rgg_zombiehp;
    if ( isdefined( self.rgg_leroy ) )
    {
        hp = rgg_setting( "cgg_leroyhealth", 1500 );
        self setmovespeedscale( 0.45 );   // slow wander until he sees someone
        self thread rgg_leroytouch();
        level thread rgg_leroyyell();
        self thread rgg_leroycharge();
        level thread rgg_nameplate( self, "LEROY" );
    }
    self.maxhealth = hp; self.health = hp;     // stronger when fewer of them fit
    self rgg_zombielook();
    self thread rgg_zombieknifeonly();
    self thread rgg_zombieonelife();
    if ( self istestclient() )
        self thread rgg_zombiehunt();
}

// Zombie head on the normal soldier body: the Zombies bodies bend badly with
// multiplayer animations.
// Zombies and Leroy "hold" an invisible weapon: claws for zombies, bare fists for Leroy.
rgg_zombiehand()
{
    return "zombie_claws_mp";
}

rgg_zombielook()
{
    if ( isdefined( self.rgg_leroy ) )
    {
        if ( level.rgg_leroymodel )
        {
            self detachall();
            self setmodel( "rgg_earl" );   // "Earl 07" by RCoryCollins, giant size (mod.ff)
        }
        return;
    }
    head = "c_zom_zombie_head_a";
    if ( randomint( 2 ) )
        head = "c_zom_zombie_head_k";
    self detachall();       // takes the soldier's head off
    body = "zombie_body01_rig";
    if ( randomint( 2 ) )
        body = "zombie_body02_rig";
    self setmodel( body );   // Zombies body, re-rigged to the soldier skeleton (mod.ff)
    self attach( head );
    self attach( "zombie_claws_le", "j_wrist_le" );
    self attach( "zombie_claws_ri", "j_wrist_ri" );
}

// One life: a dead zombie leaves the match instead of respawning.
rgg_zombieonelife()
{
    self endon( "disconnect" );
    self notify( "rgg_onelife" );
    self endon( "rgg_onelife" );
    self waittill( "death" );
    wait 0.1;   // let the kill be counted first
    kick( self getentitynumber() );
}

// Zombies may only ever have their knife: take away anything else (guns and grenades).
// Bot AI treats everyone as an enemy. Make a zombie bot ignore other zombies and
// go after the nearest human-side player.
rgg_zombiehunt()
{
    self endon( "disconnect" );
    self endon( "death" );
    self notify( "rgg_zombiehunt" );
    self endon( "rgg_zombiehunt" );
    for ( ;; )
    {
        best = undefined;
        bestd = 999999999;
        for ( i = 0; i < level.players.size; i++ )
        {
            p = level.players[ i ];
            if ( p == self )
                continue;
            if ( p rgg_iszombie() )
            {
                if ( isdefined( self.bot ) && isdefined( self.bot.ignore_entity ) )
                    self.bot.ignore_entity[ p getentitynumber() ] = gettime() + 3000;
                if ( isdefined( self.bot ) && isdefined( self.bot.threat ) && isdefined( self.bot.threat.entity ) && self.bot.threat.entity == p )
                    self.bot.threat.entity = undefined;
                continue;
            }
            if ( !isalive( p ) || p.sessionstate != "playing" )
                continue;
            d = distancesquared( self.origin, p.origin );
            if ( d < bestd )
            {
                best = p;
                bestd = d;
            }
        }
        // Leroy has his own charging code
        if ( isdefined( best ) && !isdefined( self.rgg_leroy ) )
            self addgoal( best.origin, 24, 3, "rgg_hunt" );
        wait 1;
    }
}

rgg_zombieknifeonly()
{
    self endon( "disconnect" );
    self endon( "death" );
    self notify( "rgg_knifeonly" );
    self endon( "rgg_knifeonly" );
    for ( ;; )
    {
        list = self getweaponslist();
        for ( i = 0; i < list.size; i++ )
            if ( list[ i ] != self rgg_zombiehand() && ( list[ i ] != "knife_mp" || isdefined( self.rgg_leroy ) ) )
                self takeweapon( list[ i ] );
        if ( !self hasweapon( self rgg_zombiehand() ) )
        {
            self giveweapon( self rgg_zombiehand() );
            if ( !isdefined( self.rgg_leroy ) )
                self giveweapon( "knife_mp" );
        }
        if ( self getcurrentweapon() != self rgg_zombiehand() )
            self switchtoweapon( self rgg_zombiehand() );
        wait 0.2;
    }
}

// ---------------------------------------------------------------- event timer HUD
// Shows "EVENT NAME  0:25" just above the score (bottom left) for everyone;
// several events at once stack upwards.
rgg_eventtimer( name, secs )
{
    if ( !isdefined( level.rgg_timerslots ) )
        level.rgg_timerslots = [];
    slot = 0;
    while ( isdefined( level.rgg_timerslots[ slot ] ) && level.rgg_timerslots[ slot ] )
        slot++;
    level.rgg_timerslots[ slot ] = 1;
    y = -130 - slot * 18;   // the Juggernaut sign sits underneath

    label = newhudelem();
    label.horzalign = "left"; label.vertalign = "bottom";
    label.alignx = "left"; label.aligny = "bottom";
    label.x = 12; label.y = y;
    label.font = "objective"; label.fontscale = 1.3;
    label.color = ( 1, 0.6, 0.2 ); label.alpha = 1; label.archived = 0; label.hidewheninmenu = 1;
    label settext( name );

    t = newhudelem();
    t.horzalign = "left"; t.vertalign = "bottom";
    t.alignx = "left"; t.aligny = "bottom";
    t.x = 170; t.y = y;
    t.font = "objective"; t.fontscale = 1.3;
    t.color = ( 1, 1, 1 ); t.alpha = 1; t.archived = 0; t.hidewheninmenu = 1;
    t settimer( secs );

    level waittill_any_timeout( secs, "game_ended" );
    label destroy();
    t destroy();
    level.rgg_timerslots[ slot ] = 0;
}

// ---------------------------------------------------------------- Hellhounds
// Spawns 10 real AI dogs (the dog scorestreak's AI) that belong to nobody and
// hunt everyone. They stay until killed. A hound kill is half a humiliation.
rgg_hellhounds()
{
    level endon( "game_ended" );
    spawner = getent( "dog_spawner", "targetname" );
    if ( !isdefined( spawner ) )
    {
        rgg_msgall( "^1HELLHOUNDS: ^7this map has no dog spawns!" );
        return;
    }
    // 2 hounds for every player, 8 at most (zombie bots don't count)
    count = 0;
    for ( i = 0; i < level.players.size; i++ )
        if ( !level.players[ i ] rgg_iszombie() )
            count += 2;
    if ( count > 8 )
        count = 8;      // easier on weaker PCs
    level thread rgg_eventbanner( "^1HELLHOUNDS", "^7Hellhounds are hunting everyone! Their kills are half a humiliation!" );
    for ( i = 0; i < level.players.size; i++ )
        level.players[ i ] rgg_voiceline( "cgg_fetch_souls" );
    spots = level.dog_spawns;
    if ( !isdefined( spots ) || spots.size == 0 )
        spots = rgg_centralspawns();
    for ( i = 0; i < count; i++ )
    {
        spot = spots[ randomint( spots.size ) ];
        dog = spawner spawnactor();
        if ( !isdefined( dog ) )
            break;      // the game's AI limit was reached
        dog forceteleport( spot.origin, spot.angles );
        dog maps\mp\killstreaks\_dogs::init_dog();
        dog.aiteam = "team3";       // not on anyone's team: hostile to all players
        dog.rgg_hound = 1;
        if ( !isdefined( level.rgg_houndsalive ) )
            level.rgg_houndsalive = 0;
        level.rgg_houndsalive++;
        dog setmodel( "zombie_wolf" );
        dog thread rgg_houndhunt();
        dog thread rgg_houndcleanup();
        dog thread rgg_houndraygun();
        playfx( level.rgg_fx_zapblast, spot.origin );
        wait 0.4;
    }
}

// Ice Rink: for 30 seconds the floor is slippery. It lowers the game's own
// friction setting, so the sliding is done by the normal movement physics.
rgg_icerink()
{
    level thread rgg_eventbanner( "^1ICE RINK", "^7The floor is frozen for 30 seconds! Watch your step!" );
    rgg_setfriction( 0.8 );     // normal is 5.5, lower = more slippery
    level thread rgg_icethaw();
}

// Puts the floor back after 30 seconds, or straight away if the match ends.
rgg_icethaw()
{
    for ( i = 0; i < 300 && !( isdefined( level.gameended ) && level.gameended ); i++ )
        wait 0.1;
    rgg_setfriction( 5.5 );
    if ( !isdefined( level.gameended ) || !level.gameended )
        rgg_msgall( "^7Ice Rink is over. The floor has thawed." );
}

rgg_setfriction( value )
{
    setdvar( "friction", value );
    for ( i = 0; i < level.players.size; i++ )
        level.players[ i ] setclientdvar( "friction", value );
}

// Custom voice lines (Leroy's yell, "fetch me their souls", 10 kills).
// Host setting: seta cgg_allow_voicelines 0 turns them all off.
rgg_voiceline( alias )
{
    if ( rgg_setting( "cgg_allow_voicelines", 1 ) )
        self playlocalsound( alias );
}

rgg_israygun( weapon )
{
    if ( !isdefined( weapon ) )
        return 0;
    parts = strtok( weapon, "+" );
    return parts.size > 0 && parts[ 0 ] == "raygun_mp";
}

// Ray Gun: one shot on hellhounds.
rgg_houndraygun()
{
    self endon( "death" );
    for ( ;; )
    {
        self waittill( "damage", amount, attacker, direction, point, mod );
        if ( !isdefined( attacker ) || !isplayer( attacker ) || !rgg_israygun( attacker getcurrentweapon() ) )
            continue;
        if ( isdefined( mod ) && ( mod == "MOD_MELEE" || mod == "MOD_GRENADE" || mod == "MOD_GRENADE_SPLASH" ) )
            continue;
        self dodamage( self.health + 1000, self.origin, attacker );
    }
}

// "LEEROY JENKINS!" when he spawns: everyone hears it once.
rgg_leroyyell()
{
    if ( isdefined( level.rgg_leroyyelltime ) && gettime() - level.rgg_leroyyelltime < 10000 )
        return;
    level.rgg_leroyyelltime = gettime();
    for ( i = 0; i < level.players.size; i++ )
        level.players[ i ] rgg_voiceline( "leeroy_jenkins" );
}

// Lets the death animation play, then removes the hound's body.
rgg_houndcleanup()
{
    level endon( "game_ended" );
    self waittill( "death" );
    level.rgg_houndsalive--;
    spot = self.origin;
    wait 1.5;
    if ( isdefined( self ) )
        spot = self.origin;
    corpses = getcorpsearray();
    for ( i = 0; i < corpses.size; i++ )
        if ( distancesquared( corpses[ i ].origin, spot ) < 14400 )
            corpses[ i ] delete();
}

// Keeps each hound running at the nearest living player.
rgg_houndhunt()
{
    self endon( "death" );
    level endon( "game_ended" );
    for ( ;; )
    {
        best = undefined; bestd = 999999999;
        for ( i = 0; i < level.players.size; i++ )
        {
            p = level.players[ i ];
            if ( !isalive( p ) || p.sessionstate != "playing" )
                continue;
            d = distancesquared( self.origin, p.origin );
            if ( d < bestd ) { best = p; bestd = d; }
        }
        if ( isdefined( best ) )
        {
            self.favoriteenemy = best;
            if ( !isdefined( self.enemy ) )
                self setgoalpos( best.origin );
        }
        wait 1;
    }
}

// How many zombies fit on the server right now (max 20).
rgg_zombieroom()
{
    maxc = getdvarint( "sv_maxclients" );
    if ( maxc <= 0 )
        maxc = 18;
    free = maxc - level.players.size;
    if ( free > 20 )
        free = 20;
    return free;
}

// ---------------------------------------------------------------- Lung Extensions + move speed
rgg_haslung()
{
    entry = "^5Lung Extensions|specialty_unlimitedsprint";
    if ( isdefined( self.rgg_perks ) && rgg_inarray( self.rgg_perks, entry ) )
        return 1;
    return isdefined( self.rgg_bonusperk ) && self.rgg_bonusperk == entry;
}

// Owns the player's move speed: Heavy slows you to 75%. With Lung Extensions,
// getting unlimited stamina again (Staminup event or the crate) would do nothing,
// so you run 20% faster instead.
rgg_speedwatch()
{
    self endon( "disconnect" );
    last = 1.0;
    for ( ;; )
    {
        wait 0.25;
        if ( isdefined( self.rgg_zombie ) && self.rgg_zombie )
            continue;
        want = 1.0;
        boosted = 0;
        if ( isdefined( self.rgg_heavy ) && self.rgg_heavy )
        {
            for ( i = 0; i < self.rgg_heavy; i++ )
                want = want * 0.75;
        }
        if ( isalive( self ) && self rgg_haslung() &&
            ( ( isdefined( level.rgg_event_stamina ) && level.rgg_event_stamina ) || ( isdefined( self.rgg_cratestamina ) && self.rgg_cratestamina ) || ( isdefined( self.rgg_dracstamina ) && self.rgg_dracstamina ) ) )
        {
            want = want * 1.2;
            boosted = 1;
        }
        if ( isalive( self ) && self rgg_hascustomperk( "^5Speedster|speedster" ) )
            want = want * 1.5;
        if ( want != last )
        {
            self setmovespeedscale( want );
            last = want;
            if ( boosted )
                self iprintln( "^5Lung Extensions: ^7extra stamina turned into extra speed!" );
        }
    }
}

// Elasticity: launches the body hard in the direction it was shot (plus a hop).
// Called by the game for every death while the event is on.
rgg_ragdollhook()
{
    if ( isdefined( level.rgg_raghooked ) )
        return;
    level.rgg_raghooked = 1;
    level.rgg_prevragdoll = level.ragdoll_override;
    level.ragdoll_override = ::rgg_elasticragdoll;
}

rgg_elasticragdoll( idamage, smeansofdeath, sweapon, shitloc, vdir, vattackerorigin, deathanimduration, einflictor, ragdoll_jib, body )
{
    // let the map's own ragdoll handling run first (Vertigo / Detour)
    if ( isdefined( level.rgg_prevragdoll ) && self [[ level.rgg_prevragdoll ]]( idamage, smeansofdeath, sweapon, shitloc, vdir, vattackerorigin, deathanimduration, einflictor, ragdoll_jib, body ) )
        return 1;
    if ( !isdefined( body ) )
        return 0;
    elastic = isdefined( level.rgg_elastic ) && level.rgg_elastic > 0;
    knock = isdefined( self.rgg_knocktime ) && gettime() - self.rgg_knocktime < 300;
    if ( !elastic && !knock )
        return 0;
    dir = ( randomfloatrange( -1, 1 ), randomfloatrange( -1, 1 ), 0 );
    if ( isdefined( vdir ) && lengthsquared( vdir ) > 0 )
        dir = vdir;
    dir = vectornormalize( ( dir[ 0 ], dir[ 1 ], 0 ) );
    power = randomintrange( 450, 650 );     // a grenade launch is ~50-100
    body startragdoll();
    body launchragdoll( ( dir[ 0 ] * power, dir[ 1 ] * power, randomintrange( 150, 250 ) ) );
    return 0;       // the game still does the rest (death icon etc.)
}

// ---------------------------------------------------------------- Uranium Tipped
// One poison per hit, each its own 10 second timer, so several hits stack.
// Kills from the poison count as kills with the shooter's gun.
rgg_uraniumdot( attacker, weapon )
{
    self endon( "disconnect" );
    self endon( "death" );
    for ( i = 0; i < 10; i++ )
    {
        wait 1;
        if ( !isalive( self ) || !isdefined( attacker ) )
            return;
        self.rgg_dottick = 1;
        self dodamage( 1, self.origin, attacker, attacker, "none", "MOD_UNKNOWN", 0, weapon );
        self.rgg_dottick = 0;
    }
}

// ---------------------------------------------------------------- Clankers!!!
// Up to 4 bots join for 1 minute - only as many as the server has room for.
rgg_clankers()
{
    level endon( "game_ended" );
    count = rgg_zombieroom();
    if ( count > 4 )
        count = 4;
    if ( count <= 0 )
        return;
    level thread rgg_eventbanner( "^5CLANKERS!!!", "^7Bots have joined the match for 1 minute!" );
    rgg_botsetup();
    level.rgg_clankpending = count;
    for ( i = 0; i < count; i++ )
    {
        if ( !maps\mp\bots\_bot::spawn_bot( "autoassign" ) )
            break;
        wait 0.3;
    }
    for ( t = 0; t < 200 && level.rgg_clankpending > 0; t++ )   // bots can join late (up to 20 s)
        wait 0.1;
    level.rgg_clankpending = 0;
    wait 60;
    for ( i = level.players.size - 1; i >= 0; i-- )
    {
        p = level.players[ i ];
        if ( isdefined( p ) && isdefined( p.rgg_clanker ) && p.rgg_clanker )
            kick( p getentitynumber() );
    }
    rgg_msgall( "^7The clankers have left." );
}

// ---------------------------------------------------------------- care package: scorestreak
// The scorestreak is saved for the player to use when they want: crouch and hold
// Use. Gun Game wipes real scorestreak slots on every gun change, so the mod keeps
// its own list in pers, which survives gun changes and deaths. Bots use it at once.
rgg_cratestreak()
{
    self endon( "disconnect" );
    pick = randomint( 4 );
    if ( self istestclient() )
    {
        if ( !self rgg_usestreak( pick ) )
            self rgg_grenadebundle();
        return;
    }
    if ( !isdefined( self.pers[ "rgg_held" ] ) )
        self.pers[ "rgg_held" ] = "";
    self.pers[ "rgg_held" ] = self.pers[ "rgg_held" ] + pick + " ";
    self iprintlnbold( "^2Care package: SCORESTREAK - " + rgg_streakname( pick ) + "! ^7Crouch and hold Use to call it in." );
}

rgg_streakname( pick )
{
    names = strtok( "UAV|COUNTER-UAV|ORBITAL VSAT|EMP SYSTEMS", "|" );
    return names[ pick ];
}

// Calls in a saved scorestreak (oldest first) after crouch + Use for half a second.
rgg_streakuse()
{
    self endon( "disconnect" );
    level endon( "game_ended" );
    held = 0;
    for ( ;; )
    {
        wait 0.1;
        if ( !isalive( self ) || !self usebuttonpressed() || self getstance() != "crouch" )
        {
            held = 0;
            continue;
        }
        held++;
        if ( held != 5 || !isdefined( self.pers[ "rgg_held" ] ) )
            continue;       // once per press
        list = strtok( self.pers[ "rgg_held" ], " " );
        if ( list.size == 0 )
            continue;
        pick = int( list[ 0 ] );
        if ( !self rgg_usestreak( pick ) )
        {
            self iprintlnbold( "^3" + rgg_streakname( pick ) + " can't be used right now. ^7It's still saved." );
            continue;
        }
        rest = "";
        for ( i = 1; i < list.size; i++ )
            rest = rest + list[ i ] + " ";
        self.pers[ "rgg_held" ] = rest;
        self iprintlnbold( "^2" + rgg_streakname( pick ) + " called in!" );
    }
}

// Returns true if the scorestreak went off.
rgg_usestreak( pick )
{
    ok = 0;
    if ( pick == 0 )
        ok = self maps\mp\killstreaks\_radar::usekillstreakradar( "radar_mp" );
    else if ( pick == 1 )
        ok = self maps\mp\killstreaks\_radar::usekillstreakcounteruav( "counteruav_mp" );
    else if ( pick == 2 )
        ok = self maps\mp\killstreaks\_radar::usekillstreaksatellite( "radardirection_mp" );
    else
        ok = self maps\mp\killstreaks\_emp::emp_use( 0 );
    return isdefined( ok ) && ok;
}

// ---------------------------------------------------------------- care package: 4 grenades
// One random lethal, thrown up to 4 times (refilled after each throw).
rgg_grenadebundle()
{
    self endon( "disconnect" );
    self endon( "death" );
    self notify( "rgg_bundle" );
    self endon( "rgg_bundle" );
    pool = rgg_lethalpool();
    if ( pool.size == 0 )
        return;
    pick = pool[ randomint( pool.size ) ];
    for ( i = 0; i < pool.size; i++ )
        if ( self hasweapon( pool[ i ][ 1 ] ) )
            self takeweapon( pool[ i ][ 1 ] );
    self enableoffhandweapons();
    self giveweapon( pick[ 1 ] );
    self setoffhandprimaryclass( pick[ 1 ] );
    self givestartammo( pick[ 1 ] );
    self setweaponammoclip( pick[ 1 ], 1 );
    if ( self getweaponammostock( pick[ 1 ] ) < 1 )
        self setweaponammostock( pick[ 1 ], 1 );
    self iprintlnbold( "^2Care package: " + pick[ 0 ] + " x4!" );
    left = 3;
    while ( left > 0 )
    {
        self waittill( "grenade_fire", grenade, weapname );
        if ( weapname != pick[ 1 ] )
            continue;
        left--;
        wait 0.5;
        if ( !self hasweapon( pick[ 1 ] ) )
            return;     // moved up a gun / swapped lethal
        self setweaponammoclip( pick[ 1 ], 1 );
        if ( self getweaponammostock( pick[ 1 ] ) < 1 )
            self setweaponammostock( pick[ 1 ], 1 );
    }
}

// Picks a care package reward using the cgg_crate_* weights (read live, so
// changing one in the console applies to the next crate).
rgg_cratepick()
{
    total = 0;
    w = [];
    for ( i = 0; i < level.rgg_cratekeys.size; i++ )
    {
        w[ i ] = getdvarint( "cgg_crate_" + level.rgg_cratekeys[ i ] );
        if ( w[ i ] < 0 )
            w[ i ] = 0;
        total += w[ i ];
    }
    if ( total <= 0 )
        return randomint( level.rgg_cratekeys.size );
    r = randomint( total );
    for ( i = 0; i < w.size; i++ )
    {
        if ( r < w[ i ] )
            return i;
        r -= w[ i ];
    }
    return 0;
}

// Sawn-Off + Double Trigger: one pull fires both barrels. The attachment squeezes the
// first barrel's pellets together, and the second barrel sweeps left and right: a wide, flat line.
sawnoffbothbarrels( weapon )
{
    self setweaponammoclip( weapon, 0 );
    angles = self getplayerangles();
    fwd = anglestoforward( angles );
    right = anglestoright( angles );
    up = anglestoup( angles );
    wide = 9;
    if ( self playerads() > 0.5 )
        wide = 6.5;
    for ( i = 0; i < 8; i++ )
    {
        // 4 pellets to each side, evenly spread, almost no up and down
        side = 1;
        if ( i % 2 )
            side = -1;
        deg = side * wide * ( 0.25 + 0.75 * ( int( i / 2 ) + randomfloat( 1 ) ) / 4 );
        dir = fwd + right * tan( deg ) + up * tan( randomfloatrange( -0.5, 0.5 ) );
        start = self geteye() - up * 2.5 + fwd * 20 + right * side * 0.7;
        magicbullet( weapon, start, start + vectornormalize( dir ) * 4000, self );
    }
    self playsound( "wpn_870mcs_fire_npc" );
    self setplayerangles( angles + ( 0 - ( 3.5 + randomfloat( 2 ) ), randomfloatrange( -1.5, 1.5 ), 0 ) );
    earthquake( 0.3, 0.35, self.origin, 100 );
}

// The Bayonet recovers faster after a stab.
sawnoffbayonet()
{
    self endon( "disconnect" );
    given = 0;
    for ( ;; )
    {
        wait 0.2;
        w = self getcurrentweapon();
        has = isalive( self ) && isdefined( w ) && issubstr( w, "sawnoffbayo_mp" );
        if ( has && !self hasperk( "specialty_fastmeleerecovery" ) )
        {
            self setperk( "specialty_fastmeleerecovery" );
            given = 1;
        }
        else if ( !has && given )
        {
            self unsetperk( "specialty_fastmeleerecovery" );
            given = 0;
        }
    }
}

// Slam-Fire picked in the class creator, in any mode: the game needs the full auto
// copy of the Winchester 1897 for it, so the gun is traded for that copy.
// ---------------------------------------------------------------- Dynamite (lethal, every mode)
// Thrown and stuck like a C4, but it runs on a 7 second clock. The weapon file does the
// fuse and the blast; this adds the ticking, the beeps and the blinking light.
dynamitewatch()
{
    self endon( "disconnect" );
    for ( ;; )
    {
        self waittill( "grenade_fire", grenade, weapon );
        if ( isdefined( grenade ) && isdefined( weapon ) && weapon == "dynamite_mp" )
            grenade thread dynamitefuse( self );
    }
}

dynamitefuse( owner )
{
    self endon( "death" );
    if ( isdefined( self.rgg_start ) )
        return;             // already burning
    start = gettime();
    if ( isdefined( owner ) && isdefined( owner.rgg_dynused ) )
        start -= owner.rgg_dynused;     // thrown back: the fuse keeps its time
    self.rgg_start = start;
    self.rgg_landed = gettime() + 500;
    if ( !isdefined( level.rgg_dynamites ) )
        level.rgg_dynamites = [];
    list = [];
    for ( i = 0; i < level.rgg_dynamites.size; i++ )
        if ( isdefined( level.rgg_dynamites[ i ] ) )
            list[ list.size ] = level.rgg_dynamites[ i ];
    list[ list.size ] = self;
    level.rgg_dynamites = list;
    lit = 0;
    for ( ;; )
    {
        wait 0.05;
        gone = ( gettime() - start ) / 1000;
        if ( gone >= 7.3 )
            break;      // the game's own fuse should have gone off by now
        if ( !lit )
        {
            lit = 1;
            playfxontag( level._effect[ "rgg_dynamite" ], self, "tag_fx" );
        }
        if ( gone < 4 )
        {
            self playsound( "wpn_dynamite_tick" );
            wait 0.45;
        }
        else if ( gone < 6 )
        {
            self playsound( "wpn_dynamite_tick" );
            wait 0.2;
        }
        else
        {
            self playsound( "wpn_dynamite_beep" );
            wait 0.1;
        }
    }
    if ( isdefined( owner ) )
        self detonate( owner );
    else
        self detonate();
}

// Burning dynamite can be thrown back like a grenade: stand close and press the lethal button.
// It keeps the time that is left on the fuse, and the blast counts for whoever threw it last.
dynamitereturn()
{
    self endon( "disconnect" );
    near = 0;
    held = 0;
    for ( ;; )
    {
        wait 0.05;
        d = undefined;
        if ( isalive( self ) && isdefined( level.rgg_dynamites ) && level.rgg_dynamites.size )
            d = self dynamitenear();
        if ( !isdefined( d ) )
        {
            if ( near )
            {
                near = 0;
                if ( isdefined( self.rgg_dyntip ) )
                    self.rgg_dyntip destroyelem();
                self enableoffhandweapons();
            }
            held = self fragbuttonpressed();
            continue;
        }
        if ( self istestclient() )
        {
            // bots try it some of the time
            if ( !isdefined( d.rgg_bottry ) )
            {
                d.rgg_bottry = 1;
                if ( randomint( 100 ) < 40 )
                {
                    wait 0.4;
                    if ( isalive( self ) && isdefined( d ) )
                        self dynamitethrow( d );
                }
            }
            continue;
        }
        if ( !near )
        {
            // your own lethal stays in your pocket while you reach for this one
            if ( self fragbuttonpressed() && held )
                continue;
            near = 1;
            held = 0;
            self disableoffhandweapons();
            self.rgg_dyntip = self createfontstring( "default", 1.7 );
            self.rgg_dyntip setpoint( "CENTER", "CENTER", 0, 60 );
            self.rgg_dyntip.hidewheninmenu = 1;
            self.rgg_dyntip settext( "Press ^3[{+frag}]^7 to throw it back" );
        }
        if ( self fragbuttonpressed() )
        {
            self dynamitethrow( d );
            while ( isalive( self ) && self fragbuttonpressed() )
                wait 0.05;
        }
    }
}

// The closest burning dynamite this player can grab.
dynamitenear()
{
    best = undefined;
    for ( i = 0; i < level.rgg_dynamites.size; i++ )
    {
        d = level.rgg_dynamites[ i ];
        if ( !isdefined( d ) || !isdefined( d.rgg_start ) || gettime() < d.rgg_landed || gettime() > d.rgg_start + 6800 )
            continue;
        far = distance( d.origin, self.origin + ( 0, 0, 30 ) );
        if ( far < 95 && ( !isdefined( best ) || far < distance( best.origin, self.origin + ( 0, 0, 30 ) ) ) )
            best = d;
    }
    return best;
}

dynamitethrow( d )
{
    used = gettime() - d.rgg_start;
    left = ( 7000 - used ) / 1000;
    if ( left < 0.1 )
        return;
    aim = anglestoforward( self getplayerangles() );
    self.rgg_dynused = used;
    g = self magicgrenadetype( "dynamite_mp", self geteye() + aim * 14, aim * 850 + ( 0, 0, 130 ), left );
    if ( isdefined( g ) )
    {
        g.threwback = 1;
        g.originalowner = self;
        g thread dynamitefuse( self );
        d delete();
        self playlocalsound( "fly_generic_pickup_plr" );
    }
    wait 0.05;
    self.rgg_dynused = undefined;
}

// BO2 checks your classes before this mod is loaded, so it can empty a slot that holds
// something it doesn't know. Remember which classes had Dynamite and give it back.
dynamiteclassfix()
{
    self endon( "disconnect" );
    if ( self istestclient() )
        return;
    for ( ;; )
    {
        self waittill( "spawned_player" );
        wait 0.3;
        if ( !isalive( self ) || !isdefined( self.class ) || !issubstr( tolower( self.class ), "custom" ) )
            continue;
        key = "rgg_dyn_" + self getguid() + "_" + tolower( self.class );
        if ( self hasweapon( "dynamite_mp" ) )
        {
            setdvar( key, "1" );
            continue;
        }
        if ( getdvar( key ) != "1" )
            continue;
        empty = !isdefined( self.grenadetypeprimarycount ) || self.grenadetypeprimarycount < 1;
        if ( !empty )
        {
            setdvar( key, "0" );    // a different lethal was picked on purpose
            continue;
        }
        if ( isdefined( self.grenadetypeprimary ) && self hasweapon( self.grenadetypeprimary ) )
            self takeweapon( self.grenadetypeprimary );
        self giveweapon( "dynamite_mp" );
        self setoffhandprimaryclass( "dynamite_mp" );
        self setweaponammoclip( "dynamite_mp", 1 );
        self.grenadetypeprimary = "dynamite_mp";
        self.grenadetypeprimarycount = 1;
    }
}

slamfireconnect()
{
    for ( ;; )
    {
        level waittill( "connected", player );
        player thread slamfirewatch();
        player thread pythonspin();
        player thread dynamitewatch();
        player thread dynamitereturn();
        // Gun Game and Chaos TDM Draft start these themselves
        mode = getdvar( "g_gametype" );
        if ( mode == "gun" || mode == "hack" )
            continue;
        player thread olympiadoublebarrel();     // Double Trigger
        player thread olympiafastmagfix();
        player thread pythonfanfirewatch();
        player thread sawnoffbayonet();
        if ( mode != "res" )        // Cops and Robbers TDM hands out its own classes
            player thread dynamiteclassfix();
    }
}

// ---- The Python is a real revolver: one shot for every click.
// With Fan Fire it keeps firing from the hip while the trigger is held. That is its own copy of the
// gun, pythonfan_mp, and it is a "minigun" to the game: it only fires while its barrel spins at full
// speed. The spin is set from here, and that decides when it may fire: always from the hip, but
// only once for every click while aiming.
pythonspin()
{
    self endon( "disconnect" );
    self thread pythonspinshots();
    for ( ;; )
    {
        wait 0.05;
        if ( !isalive( self ) || getsubstr( self getcurrentweapon(), 0, 12 ) != "pythonfan_mp" )
        {
            self.rgg_fanshot = 0;
            continue;
        }
        held = self attackbuttonpressed();
        if ( !held )
            self.rgg_fanshot = 0;
        aiming = self playerads() > 0.05 || self adsbuttonpressed();
        if ( held && aiming && self.rgg_fanshot )
            self setcurrentweaponspinlerp( 0 );
        else
            self setcurrentweaponspinlerp( 1 );
    }
}

pythonspinshots()
{
    self endon( "disconnect" );
    self.rgg_fanshot = 0;
    for ( ;; )
    {
        self waittill( "weapon_fired" );
        self.rgg_fanshot = 1;
        // right away, so the next shot can't slip through
        if ( isalive( self ) && getsubstr( self getcurrentweapon(), 0, 12 ) == "pythonfan_mp" && self attackbuttonpressed() && ( self playerads() > 0.05 || self adsbuttonpressed() ) )
            self setcurrentweaponspinlerp( 0 );
    }
}

slamfirewatch()
{
    self endon( "disconnect" );
    for ( ;; )
    {
        wait 0.05;
        if ( !isalive( self ) )
            continue;
        list = self getweaponslistprimaries();
        for ( i = 0; i < list.size; i++ )
        {
            old = list[ i ];
            new = "";
            if ( getsubstr( old, 0, 8 ) == "win97_mp" && issubstr( old, "+extramags" ) )
                new = "win97slam_mp";
            else if ( getsubstr( old, 0, 10 ) == "sawnoff_mp" && issubstr( old, "+fastreload" ) )
                new = "sawnoffbayo_mp";
            else if ( getsubstr( old, 0, 9 ) == "python_mp" && issubstr( old, "+mk" ) )
                new = "pythonfan_mp";
            if ( new == "" )
                continue;
            parts = strtok( old, "+" );
            for ( k = 1; k < parts.size; k++ )
                if ( parts[ k ] != "extramags" && parts[ k ] != "fastreload" )
                    new += "+" + parts[ k ];
            held = self getcurrentweapon() == old || self getcurrentweapon() == "none";
            clip = self getweaponammoclip( old );
            stock = self getweaponammostock( old );
            self takeweapon( old );
            self giveweapon( new );
            self setweaponammoclip( new, clip );
            self setweaponammostock( new, stock );
            if ( held )
            {
                self setspawnweapon( new );
                self switchtoweapon( new );
            }
        }
    }
}
