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

     Only runs in Gun Game (g_gametype "gun"); every other mode is untouched.
     Install: copy the "chaos_gun_game" folder into
         %localappdata%\Plutonium\storage\t6\mods\
     then pick "Chaos Gun Game" in the in-game Mods menu.

     Every setting can be changed from the console (~), e.g.
         seta cgg_bots 4
     See the README for the full list.
    =====================================================================
*/

#include maps\mp\_utility;
#include common_scripts\utility;
#include maps\mp\gametypes\_hud_util;

init()
{
    // Only touch Gun Game.
    if ( getdvar( "g_gametype" ) != "gun" )
        return;

    // ============================ SETTINGS ============================
    // Every number below can be changed IN GAME from the console (~ key), e.g.
    //     seta cgg_bots 8
    // then start (or restart) a match. The number written here is only the
    // default used when you haven't set one in the console.
    level.rgg_min      = rgg_setting( "cgg_minatt", 3 );   // fewest attachments a gun gets
    level.rgg_max      = rgg_setting( "cgg_maxatt", 0 );   // most attachments a gun can get (0 = no limit, as many legal ones as the gun has)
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
        "fiveseven_mp fnp45_mp beretta93r_mp judge_mp kard_mp "                        // pistols
      + "mp7_mp pdw57_mp vector_mp insas_mp qcw05_mp evoskorpion_mp peacekeeper_mp "   // SMGs
      + "tar21_mp type95_mp sig556_mp sa58_mp hk416_mp scar_mp saritch_mp xm8_mp an94_mp " // assault rifles
      + "870mcs_mp saiga12_mp ksg_mp srm1216_mp "                                      // shotguns
      + "mk48_mp qbb95_mp lsat_mp hamr_mp "                                            // LMGs
      + "svu_mp dsr50_mp ballista_mp as50_mp "                                         // snipers
      + "smaw_mp usrpg_mp m32_wager_mp crossbow_mp",                                   // launchers + crossbow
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
    level.rgg_perkpool[ level.rgg_perkpool.size ] = "Scavenger|specialty_scavenger";
    level.rgg_perkpool[ level.rgg_perkpool.size ] = "Ghost|specialty_gpsjammer";
    level.rgg_perkpool[ level.rgg_perkpool.size ] = "Engineer|specialty_detectexplosive,specialty_showenemyequipment";

    // Care packages
    // Bots (BO2 normally doesn't allow bots in Gun Game)
    level.rgg_botcount      = rgg_setting( "cgg_bots", 0 );     // how many bots to add (0 = none)
    level.rgg_botdifficulty = rgg_setting( "cgg_botdiff", 1 );     // 0 = easy, 1 = normal, 2 = hard, 3 = veteran

    // Custom gun mods (rolled with each new build)
    level.rgg_modchance = rgg_setting( "cgg_modchance", 25 );   // % chance a build gets a custom mod (0 = never)

    // Callouts
    level.rgg_calloutstreak = rgg_setting( "cgg_calloutstreak", 5 );   // kills in a row that trigger a callout (0 = off)
    level.rgg_callouttime   = 10;    // seconds the player stays pinged on the map
    level.rgg_calloutobj    = 20;    // first of 8 objective slots used for callouts (20-27)

    // Random events
    level.rgg_events        = rgg_setting( "cgg_events", 1 );             // 1 = on, 0 = off
    level.rgg_eventinterval = rgg_setting( "cgg_eventinterval", 120 );    // seconds before the first event
    level.rgg_eventspeedup  = rgg_setting( "cgg_eventspeedup", 10 );     // each next event comes this % sooner
    level.rgg_eventmin      = rgg_setting( "cgg_eventmin", 30 );          // fastest gap between events (seconds)

    // Roulette wheel
    level.rgg_roulette         = rgg_setting( "cgg_roulette", 1 );            // 1 = on, 0 = off
    level.rgg_rouletteinterval = rgg_setting( "cgg_rouletteinterval", 180 );  // seconds between spins
    level.rgg_jugmult          = 30;    // Juggernaut health multiplier
    level.rgg_marktime         = 30;    // seconds Marked lasts
    level.rgg_markshader       = "waypoint_kill";

    level.rgg_cratestart    = rgg_setting( "cgg_cratestart", 1 );     // 1 = drop a crate as soon as the match starts, 0 = no
    level.rgg_crateinterval = rgg_setting( "cgg_crateinterval", 60 );   // seconds between drops
    level.rgg_cratelifetime = rgg_setting( "cgg_cratelife", 90 );    // seconds an unopened crate stays before vanishing
    level.rgg_cratemodel    = "t6_wpn_supply_drop_ally";

    // Grenades a care package can give. Format: Display name|weapon|lethal or tactical|how many
    level.rgg_grenadepool = [];
    level.rgg_grenadepool[ level.rgg_grenadepool.size ] = "Frag|frag_grenade_mp|lethal|2";
    level.rgg_grenadepool[ level.rgg_grenadepool.size ] = "Semtex|sticky_grenade_mp|lethal|2";
    level.rgg_grenadepool[ level.rgg_grenadepool.size ] = "Combat Axe|hatchet_mp|lethal|1";
    level.rgg_grenadepool[ level.rgg_grenadepool.size ] = "C4|satchel_charge_mp|lethal|1";
    level.rgg_grenadepool[ level.rgg_grenadepool.size ] = "Claymore|claymore_mp|lethal|1";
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
    if ( level.rgg_rouletteinterval < 15 )
        level.rgg_rouletteinterval = 15;
    if ( level.rgg_eventinterval < 15 )
        level.rgg_eventinterval = 15;

    rgg_randomizeprogression();

    // Replace Gun Game's "give the player their gun" function with ours.
    level.givecustomloadout = ::rgg_givecustomloadout;
    precachemodel( level.rgg_cratemodel );
    precacheshader( level.rgg_markshader );
    precacheshellshock( "flashbang" );

    level thread rgg_onplayerconnect();
    level thread rgg_holdloadouthook();
    level thread rgg_carepackageloop();
    level thread rgg_addbots();
    level thread rgg_rouletteloop();
    level thread rgg_eventloop();
}

rgg_onplayerconnect()
{
    for ( ;; )
    {
        level waittill( "connected", player );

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
        player thread rgg_tierwatch();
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
        if ( picks.size >= level.rgg_guncount - 1 )
            break;
        if ( shuffled[ i ] == level.rgg_finalgun )
            continue;
        if ( !isweaponprimary( shuffled[ i ] ) )
            continue;
        picks[ picks.size ] = shuffled[ i ];
    }
    picks[ picks.size ] = level.rgg_finalgun;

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
    defaultweapon = level.gunprogression[ tier ].names[ 0 ];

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

    for ( ;; )
    {
        self waittill( "weapon_change", newweapon );
        if ( newweapon != "none" )
            break;
    }

    weapons = self getweaponslist();
    for ( i = 0; i < weapons.size; i++ )
    {
        if ( weapons[ i ] != currentweapon && weapons[ i ] != "knife_mp" )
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

    // Try random builds until the game accepts one.
    candidates = rgg_buildcandidates( tier, defaultweapon );
    dparts = strtok( defaultweapon, "+" );
    pool = rgg_getpool( dparts[ 0 ] );
    self rgg_log( "build tier " + tier + " gun " + defaultweapon + " time " + gettime() + " tbl=" + isdefined( level.tbl_weaponids ) + " pool=" + pool.size + " candidates=" + candidates.size );
    for ( i = 0; i < candidates.size; i++ )
    {
        self giveweapon( candidates[ i ] );
        if ( self hasweapon( candidates[ i ] ) )
        {
            self rgg_registerbuild( tier, candidates[ i ] );
            self.rgg_builds[ tier ] = candidates[ i ];
            self rgg_rollgunmod( tier );
            self.pers[ "rgg_builds" ] = self.rgg_builds;

            self rgg_log( "gave " + candidates[ i ] );
            if ( level.rgg_announce )
                self thread rgg_announce( candidates[ i ] );

            return candidates[ i ];
        }
    }

    self rgg_log( "NO BUILD ACCEPTED, giving plain " + defaultweapon );
    // Nothing worked (launchers, ballistic knife, etc.) - give the normal gun.
    self giveweapon( defaultweapon );
    self.rgg_builds[ tier ] = defaultweapon;
    self.pers[ "rgg_builds" ] = self.rgg_builds;
    return defaultweapon;
}

// Makes a list of random weapon names to try, wildest options first.
// Pass 1 (chaos): ANY attachments from the whole game, any amount, several scopes allowed.
// Pass 2: only attachments this gun normally supports, still no scope limit.
// Pass 3: normal rules (one scope). Used only if the game refused everything wilder.
rgg_buildcandidates( tier, defaultweapon )
{
    parts = strtok( defaultweapon, "+" );
    base = parts[ 0 ];                  // e.g. "an94_mp"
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
    for ( i = 1; i < parts.size; i++ )
    {
        if ( i > 1 )
            text += ", ";
        text += rgg_prettyname( parts[ i ] );
    }

    mod = self rgg_currentgunmod();
    if ( mod != "" )
        text += " ^6+ " + rgg_gunmodname( mod );

    if ( text != "" )
        self iprintln( "^3Your build: ^7" + text );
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

rgg_setperkbundle( entry )
{
    parts = strtok( entry, "|" );
    specs = strtok( parts[ 1 ], "," );
    for ( i = 0; i < specs.size; i++ )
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
    spawns = getentarray( "mp_dm_spawn", "classname" );
    if ( spawns.size == 0 )
        spawns = getentarray( "mp_tdm_spawn", "classname" );
    if ( spawns.size == 0 )
        return;

    spot = spawns[ randomint( spawns.size ) ];
    ground = spot.origin;

    // Start up high, or just under the ceiling if the spot is indoors.
    trace = bullettrace( ground + ( 0, 0, 16 ), ground + ( 0, 0, 1500 ), 0, undefined );
    top = trace[ "position" ] - ( 0, 0, 30 );
    if ( top[ 2 ] < ground[ 2 ] + 40 )
        top = ground + ( 0, 0, 40 );

    crate = spawn( "script_model", top );
    crate setmodel( level.rgg_cratemodel );
    crate.angles = ( 0, randomint( 360 ), 0 );

    rgg_msgall( "^3Care package incoming!" );

    falltime = 2.5;
    if ( top[ 2 ] - ground[ 2 ] < 300 )
        falltime = 0.75;
    crate moveto( ground, falltime, falltime * 0.5, 0 );
    wait falltime;

    crate thread rgg_crateuse();
    crate thread rgg_cratetimeout();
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
            if ( !isalive( p ) || distance( p.origin, self.origin ) > 80 )
            {
                self.rgg_holds[ key ] = 0;
                continue;
            }

            if ( !isdefined( p.rgg_crateprompt ) || gettime() - p.rgg_crateprompt > 3000 )
            {
                p.rgg_crateprompt = gettime();
                p iprintln( "Hold ^3[{+activate}]^7 to open the care package" );
            }

            if ( !isdefined( self.rgg_holds[ key ] ) )
                self.rgg_holds[ key ] = 0;

            if ( p usebuttonpressed() )
            {
                self.rgg_holds[ key ] += 0.1;
                if ( self.rgg_holds[ key ] >= 1.5 )
                {
                    self notify( "rgg_opened" );
                    p thread rgg_givecratereward();
                    self delete();
                    return;
                }
            }
            else
                self.rgg_holds[ key ] = 0;
        }
    }
}

rgg_givecratereward()
{
    self endon( "disconnect" );

    lasttiers = level.gunprogression.size - 2;   // no skipping onto / past the final weapon
    roll = randomint( 4 );
    if ( roll == 0 && self.gunprogress >= lasttiers )
        roll = 1 + randomint( 3 );

    tier = self.gunprogress;

    if ( roll == 0 )
    {
        // Skip a gun: counts as a normal promotion (points included).
        self iprintlnbold( "^2Care package: SKIP A GUN!" );
        held = self.rgg_builds[ tier ];
        if ( !isdefined( held ) )
            held = level.gunprogression[ tier ].names[ 0 ];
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

    if ( level.rgg_botcount <= 0 )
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
    self.pers[ "rgg_perks" ] = undefined;
    self.rgg_builds = undefined;
    self.rgg_perks = undefined;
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
    newweapon = self rgg_giveprogressionweapon( tier, level.gunprogression[ tier ].names[ 0 ] );
    self switchtoweapon( newweapon );
}

// =====================================================================
//  KILL HOOK  (runs before Gun Game scores a death)
// =====================================================================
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

    // Kill streak callouts.
    if ( isdefined( attacker ) && isplayer( attacker ) && attacker != self )
    {
        if ( !isdefined( attacker.rgg_streak ) )
            attacker.rgg_streak = 0;
        attacker.rgg_streak++;
        if ( level.rgg_calloutstreak > 0 && attacker.rgg_streak == level.rgg_calloutstreak )
            attacker thread rgg_callout();
    }

    self [[ level.rgg_origonplayerkilled ]]( einflictor, attacker, idamage, smeansofdeath, sweapon, vdir, shitloc, psoffsettime, deathanimduration );
}

// Announces a player's kill streak and pings them on everyone's map.
rgg_callout()
{
    rgg_msgall( "^1CALLOUT: ^7" + self.name + " is on a " + level.rgg_calloutstreak + " kill streak!" );

    if ( !isdefined( level.rgg_calloutnext ) )
        level.rgg_calloutnext = 0;
    objid = level.rgg_calloutobj + level.rgg_calloutnext;
    level.rgg_calloutnext = ( level.rgg_calloutnext + 1 ) % 8;

    objective_add( objid, "active", self.origin, level.rgg_markshader );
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
rgg_rouletteloop()
{
    level endon( "game_ended" );

    if ( !level.rgg_roulette )
        return;

    wait 1;
    while ( isdefined( level.inprematchperiod ) && level.inprematchperiod )
        wait 0.5;

    level.rgg_wheel = [];
    level.rgg_wheel[ 0 ] = "^1JUGGERNAUT";
    level.rgg_wheel[ 1 ] = "^3MARKED";
    level.rgg_wheel[ 2 ] = "^5MULLIGAN";
    level.rgg_wheel[ 3 ] = "^1BOOM";
    level.rgg_wheel[ 4 ] = "^2STICKS AND STONES";

    for ( ;; )
    {
        wait level.rgg_rouletteinterval;
        rgg_spinwheel();
    }
}

rgg_spinwheel()
{
    level endon( "game_ended" );

    header = createserverfontstring( "objective", 1.6 );
    header setpoint( "CENTER", "TOP", 0, 70 );
    header settext( "^7ROULETTE WHEEL" );
    header.hidewheninmenu = 1;

    slot = createserverfontstring( "objective", 2.4 );
    slot setpoint( "CENTER", "TOP", 0, 100 );
    slot.hidewheninmenu = 1;

    // Spin: fast at first, then slowing down.
    result = randomint( level.rgg_wheel.size );
    steps = 18 + randomint( 5 );
    start = result - steps;
    while ( start < 0 )
        start += level.rgg_wheel.size;

    delay = 0.05;
    for ( i = 0; i <= steps; i++ )
    {
        slot settext( level.rgg_wheel[ ( start + i ) % level.rgg_wheel.size ] );
        wait delay;
        delay = delay * 1.15;
    }

    // Flash the result.
    for ( i = 0; i < 4; i++ )
    {
        slot.alpha = 0;
        wait 0.2;
        slot.alpha = 1;
        wait 0.2;
    }

    rgg_applywheel( result );

    wait 2;
    header destroyelem();
    slot destroyelem();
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

    self waittill( "death" );
    self.maxhealth = 100;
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
    objective_add( objid, "active", self.origin, level.rgg_markshader );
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

    count = 1 + randomint( alive.size );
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
    rgg_msgall( "^2STICKS AND STONES: ^7no reserve ammo, everyone gets a tomahawk! Tomahawk kills humiliate!" );
    for ( i = 0; i < level.players.size; i++ )
    {
        p = level.players[ i ];
        if ( !isalive( p ) )
            continue;

        weapons = p getweaponslist();
        for ( w = 0; w < weapons.size; w++ )
        {
            if ( isweaponprimary( weapons[ w ] ) )
                p setweaponammostock( weapons[ w ], 0 );
        }

        p setoffhandprimaryclass( "hatchet_mp" );
        p giveweapon( "hatchet_mp" );
        p setweaponammoclip( "hatchet_mp", 1 );
    }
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
    if ( isdefined( level.rgg_event_headshots ) && level.rgg_event_headshots
        && isdefined( eattacker ) && isplayer( eattacker ) && eattacker != self )
    {
        headshot = 0;
        if ( isdefined( smeansofdeath ) && smeansofdeath == "MOD_HEAD_SHOT" )
            headshot = 1;
        if ( isdefined( shitloc ) && ( shitloc == "head" || shitloc == "helmet" ) )
            headshot = 1;
        melee = ( isdefined( smeansofdeath ) && smeansofdeath == "MOD_MELEE" );

        if ( !headshot && !melee )
            return;   // no damage
    }

    isbullet = isdefined( smeansofdeath ) && ( smeansofdeath == "MOD_RIFLE_BULLET" || smeansofdeath == "MOD_PISTOL_BULLET" || smeansofdeath == "MOD_HEAD_SHOT" );
    byplayer = isdefined( eattacker ) && isplayer( eattacker ) && eattacker != self;

    if ( byplayer && isbullet )
    {
        // One Shot event: any bullet kills.
        if ( isdefined( level.rgg_event_oneshot ) && level.rgg_event_oneshot )
            idamage = self.health + 100000;

        // Vampire mod: heal the shooter by half the damage dealt.
        if ( eattacker rgg_currentgunmod() == "vampire" )
        {
            heal = int( idamage * 0.5 );
            if ( heal < 5 )
                heal = 5;
            eattacker.health += heal;
            if ( eattacker.health > eattacker.maxhealth )
                eattacker.health = eattacker.maxhealth;
        }

        // Lightning Rounds event: zap players near whoever got hit.
        if ( isdefined( level.rgg_event_lightning ) && level.rgg_event_lightning && !isdefined( level.rgg_zapping ) )
            self thread rgg_lightningzap( eattacker );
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

    // each event comes 10% sooner than the last, down to a minimum gap
    gap = level.rgg_eventinterval;
    for ( ;; )
    {
        wait gap;
        level thread rgg_runevent( randomint( 9 ) );
        gap = gap * ( 1.0 - level.rgg_eventspeedup / 100.0 );
        if ( gap < level.rgg_eventmin )
            gap = level.rgg_eventmin;
    }
}

rgg_eventbanner( name, desc )
{
    header = createserverfontstring( "objective", 1.6 );
    header setpoint( "CENTER", "TOP", 0, 140 );
    header settext( "^7RANDOM EVENT" );
    header.hidewheninmenu = 1;

    title = createserverfontstring( "objective", 2.2 );
    title setpoint( "CENTER", "TOP", 0, 168 );
    title settext( name );
    title.hidewheninmenu = 1;

    rgg_msgall( desc );
    wait 4;
    header destroyelem();
    title destroyelem();
}

rgg_runevent( which )
{
    level endon( "game_ended" );

    if ( which == 0 )
    {
        level thread rgg_eventbanner( "^1LEAVE A GIFT", "^7For 3 minutes, everyone who dies drops a live grenade!" );
        level.rgg_event_gift = 1;
        wait 180;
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
            level.players[ i ] unsetperk( "specialty_unlimitedsprint" );
        rgg_msgall( "^7Staminup is over." );
    }
    else if ( which == 2 )
    {
        level thread rgg_eventbanner( "^3HEADSHOT223", "^7Headshots only for 1 minute! (knives still work)" );
        level.rgg_event_headshots = 1;
        wait 60;
        level.rgg_event_headshots = 0;
        rgg_msgall( "^7Headshot223 is over." );
    }
    else if ( which == 3 )
    {
        level thread rgg_eventbanner( "^5SUPPLY DROPS", "^710 care packages are raining down over the next 2 minutes!" );
        for ( i = 0; i < 10; i++ )
        {
            level thread rgg_dropcrate();
            wait 12;
        }
    }
    else if ( which == 4 )
    {
        level thread rgg_eventbanner( "^1CLANKERS!!!", "^7A bot has joined the match!" );
        rgg_botsetup();
        maps\mp\bots\_bot::spawn_bot( "autoassign" );
    }
    else if ( which == 6 )
    {
        level thread rgg_eventbanner( "^1ROCKET RIFLE", "^7For 10 seconds, every shot also fires a rocket!" );
        level.rgg_event_rockets = 1;
        wait 10;
        level.rgg_event_rockets = 0;
        rgg_msgall( "^7Rocket Rifle is over." );
    }
    else if ( which == 7 )
    {
        level thread rgg_eventbanner( "^1ONE SHOT", "^7For 10 seconds, every bullet kills in one hit!" );
        level.rgg_event_oneshot = 1;
        wait 10;
        level.rgg_event_oneshot = 0;
        rgg_msgall( "^7One Shot is over." );
    }
    else if ( which == 8 )
    {
        level thread rgg_eventbanner( "^5LIGHTNING ROUNDS", "^7For 30 seconds, every hit zaps players nearby!" );
        level.rgg_event_lightning = 1;
        wait 30;
        level.rgg_event_lightning = 0;
        rgg_msgall( "^7Lightning Rounds is over." );
    }
    else
    {
        level thread rgg_eventbanner( "^1WATCH THE SKIES", "^7Mortar strikes every 15 seconds for 2 minutes!" );
        for ( i = 0; i < 8; i++ )
        {
            level thread rgg_mortarstrike();
            wait 15;
        }
    }
}

rgg_dropgift( origin )
{
    wait 0.1;
    self magicgrenadetype( "frag_grenade_mp", origin + ( 0, 0, 16 ), ( 0, 0, 0 ), 2.5 );
}

rgg_mortarstrike()
{
    level endon( "game_ended" );

    spawns = getentarray( "mp_dm_spawn", "classname" );
    if ( spawns.size == 0 )
        spawns = getentarray( "mp_tdm_spawn", "classname" );
    if ( spawns.size == 0 )
        return;

    // Prefer a spot with open sky above it.
    target = undefined;
    sky = undefined;
    for ( tries = 0; tries < 15; tries++ )
    {
        spot = spawns[ randomint( spawns.size ) ].origin;
        trace = bullettrace( spot + ( 0, 0, 16 ), spot + ( 0, 0, 2000 ), 0, undefined );
        target = spot;
        sky = trace[ "position" ] - ( 0, 0, 10 );
        if ( trace[ "fraction" ] >= 0.99 )
            break;
    }

    // Warning: show the target on the minimap for 3 seconds.
    objid = 30;
    objective_add( objid, "active", target, level.rgg_markshader );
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

    mod = "";
    if ( randomint( 100 ) < level.rgg_modchance )
    {
        if ( randomint( 2 ) == 0 )
            mod = "explosive";
        else
            mod = "vampire";
    }
    mods[ tier ] = mod;
    self.pers[ "rgg_buildmods" ] = mods;
}

// The custom mod on the gun the player is holding right now ("" = none).
rgg_currentgunmod()
{
    if ( !isdefined( self.gunprogress ) || !isdefined( self.rgg_builds ) )
        return "";
    tier = self.gunprogress;
    if ( !isdefined( self.rgg_builds[ tier ] ) || self getcurrentweapon() != self.rgg_builds[ tier ] )
        return "";
    mods = self.pers[ "rgg_buildmods" ];
    if ( !isdefined( mods ) || !isdefined( mods[ tier ] ) )
        return "";
    return mods[ tier ];
}

rgg_gunmodname( mod )
{
    if ( mod == "explosive" )
        return "Explosive Rounds";
    if ( mod == "vampire" )
        return "Vampire";
    return mod;
}

// Watches every shot this player fires (Explosive Rounds + Rocket Rifle).
rgg_firewatch()
{
    self endon( "disconnect" );
    for ( ;; )
    {
        self waittill( "weapon_fired" );

        explosive = ( self rgg_currentgunmod() == "explosive" );
        rockets = ( isdefined( level.rgg_event_rockets ) && level.rgg_event_rockets );
        if ( !explosive && !rockets )
            continue;

        eye = self geteye();
        fwd = anglestoforward( self getplayerangles() );
        trace = bullettrace( eye, eye + fwd * 8000, 1, self );
        hit = trace[ "position" ];

        if ( explosive && distance( hit, self.origin ) > 120 )
        {
            // Small blast where the bullet landed. Kills count as gun kills.
            radiusdamage( hit, 90, 40, 10, self, "MOD_GRENADE_SPLASH", self getcurrentweapon() );
            earthquake( 0.3, 0.4, hit, 300 );
        }

        if ( rockets )
            magicbullet( "usrpg_mp", eye + fwd * 60, hit, self );
    }
}

// =====================================================================
//  LIGHTNING ROUNDS
// =====================================================================
rgg_lightningzap( attacker )
{
    level.rgg_zapping = 1;
    center = self.origin;
    for ( i = 0; i < level.players.size; i++ )
    {
        p = level.players[ i ];
        if ( p == self || p == attacker || !isalive( p ) )
            continue;
        if ( distance( p.origin, center ) > 250 )
            continue;
        p dodamage( 35, center, attacker );
        p shellshock( "flashbang", 0.5 );
    }
    earthquake( 0.25, 0.5, center, 250 );
    level.rgg_zapping = undefined;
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
        if ( isalive( self ) )
            self rgg_ensurebuild();
    }
}

rgg_ensurebuild()
{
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

    newweapon = self rgg_giveprogressionweapon( tier, level.gunprogression[ tier ].names[ 0 ] );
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
