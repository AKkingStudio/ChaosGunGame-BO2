// Chaos TDM Draft - test build 0.31
// Two teams, one life per round, last team alive wins the round.
// (The mode's short code is "hack" because BO2's settings menu already knows that unused name.)
#include common_scripts\utility;
#include maps\mp\_utility;
#include maps\mp\gametypes\_hud_util;

main()
{
    if ( getdvar( "mapname" ) == "mp_background" )
        return;

    maps\mp\gametypes\_globallogic::init();
    maps\mp\gametypes\_callbacksetup::setupcallbacks();
    maps\mp\gametypes\_globallogic::setupcallbacks();
    registerroundswitch( 0, 9 );
    registertimelimit( 0, 1440 );
    registerscorelimit( 0, 500 );
    registerroundlimit( 0, 0 );
    registerroundwinlimit( 0, 0 );
    registernumlives( 0, 100 );
    maps\mp\gametypes\_globallogic::registerfriendlyfiredelay( level.gametype, 15, 0, 1440 );
    level.teambased = 1;
    level.overrideteamscore = 1;
    level.endgameonscorelimit = 0;
    level.onprecachegametype = ::clt_precache;
    level.onstartgametype = ::clt_startgametype;
    level.onspawnplayer = ::clt_spawnplayer;
    level.onspawnplayerunified = ::clt_spawnplayerunified;
    level.ondeadevent = ::clt_deadevent;
    level.ontimelimit = ::clt_timelimit;
    level.onroundswitch = ::clt_roundswitch;
    level.givecustomloadout = ::clt_loadout;
    level.onplayerkilled = ::clt_killed;
    game[ "dialog" ][ "gametype" ] = "tdm_start";
    game[ "dialog" ][ "gametype_hardcore" ] = "hctdm_start";
    game[ "dialog" ][ "offense_obj" ] = "generic_boost";
    game[ "dialog" ][ "defense_obj" ] = "generic_boost";
    setscoreboardcolumns( "score", "kills", "deaths", "kdratio", "assists" );


    // Rounds wait until everybody has chosen (30 seconds at most).
    replacefunc( maps\mp\gametypes\_globallogic::prematchperiod, ::clt_prematch );
}

clt_precache()
{
}

clt_startgametype()
{
    setclientnamemode( "manual_change" );

    if ( !isdefined( game[ "switchedsides" ] ) )
        game[ "switchedsides" ] = 0;

    // Precached every round: each round reloads the scripts.
    precacheshader( "white" );
    precacheshader( "compass_waypoint_kill" );
    precacheitem( "usrpg_mp" );
    clt_tables();
    level.clt_fx_boom = loadfx( "explosions/fx_grenadeexp_default" );
    level.perksenabled = 0;     // no perks from the normal classes

    // The mode's intro (team popup, announcer, description) only plays in round 1.
    if ( game[ "roundsplayed" ] > 0 )
        level.disableprematchmessages = 1;

    setdvar( "friction", 5.5 );     // in case the last round ended on the ice
    if ( !isdefined( game[ "clt_token" ] ) )
        game[ "clt_token" ] = gettime() + "_" + randomint( 1000000 );

    foreach ( team in level.teams )
    {
        setobjectivetext( team, &"MPUI_CLTS_DESC" );
        setobjectivescoretext( team, &"MPUI_CLTS_DESC" );
        setobjectivehinttext( team, &"MPUI_CLTS_DESC" );
    }

    allowed[ 0 ] = "tdm";
    maps\mp\gametypes\_gameobjects::main( allowed );
    maps\mp\gametypes\_spawning::create_map_placed_influencers();
    level.spawnmins = ( 0, 0, 0 );
    level.spawnmaxs = ( 0, 0, 0 );

    foreach ( team in level.teams )
    {
        maps\mp\gametypes\_spawnlogic::addspawnpoints( team, "mp_tdm_spawn" );
        maps\mp\gametypes\_spawnlogic::placespawnpoints( maps\mp\gametypes\_spawning::gettdmstartspawnname( team ) );
    }

    maps\mp\gametypes\_spawning::updateallspawnpoints();
    level.mapcenter = maps\mp\gametypes\_spawnlogic::findboxcenter( level.spawnmins, level.spawnmaxs );
    setmapcenter( level.mapcenter );
    spawnpoint = maps\mp\gametypes\_spawnlogic::getrandomintermissionpoint();
    setdemointermissionpoint( spawnpoint.origin, spawnpoint.angles );
    level.displayroundendtext = 1;

    println( "CTD: mode started, round " + ( game[ "roundsplayed" ] + 1 ) + ", first to " + level.scorelimit );

    level.clt_origdamage = level.callbackplayerdamage;
    level.callbackplayerdamage = ::clt_playerdamage;

    level.clt_roundid = game[ "clt_token" ] + "_" + game[ "roundsplayed" ];
    level thread clt_onconnect();
    level thread clt_testbots();
}

// ---------------------------------------------------------------- spawning

clt_spawnplayerunified()
{
    // Always use the team's own starting area.
    self clt_spawnplayer( 0 );
}

clt_spawnplayer( predictedspawn )
{
    self.usingobj = undefined;
    side = self.pers[ "team" ];
    if ( game[ "switchedsides" ] )
        side = getotherteam( side );

    points = maps\mp\gametypes\_spawnlogic::getspawnpointarray( maps\mp\gametypes\_spawning::gettdmstartspawnname( side ) );
    if ( points.size )
        point = maps\mp\gametypes\_spawnlogic::getspawnpoint_random( points );
    else
    {
        points = maps\mp\gametypes\_spawnlogic::getteamspawnpoints( side );
        point = maps\mp\gametypes\_spawnlogic::getspawnpoint_nearteam( points );
    }

    if ( isdefined( predictedspawn ) && predictedspawn )
        self predictspawnpoint( point.origin, point.angles );
    else
        self spawn( point.origin, point.angles, "tdm" );
}

clt_loadout( takeall, alreadyspawned )
{
    self clt_checkpers();

    pistol = level.clt_pistols[ 0 ];
    if ( isdefined( self.pers[ "clt_pistolgun" ] ) )
        pistol = self.pers[ "clt_pistolgun" ];
    // Duelist: a Sawn-Off in the right hand and a Python in the left instead of your pistol.
    if ( self clt_hasperk( "duelist" ) )
        pistol = "duelist_mp";
    // Fan Fire is its own copy of the Python, see chaos_gun_game.gsc
    if ( getsubstr( pistol, 0, 9 ) == "python_mp" && issubstr( pistol, "+mk" ) )
        pistol = "pythonfan_mp" + getsubstr( pistol, 9 );
    main = pistol;
    if ( isdefined( self.pers[ "clt_primarygun" ] ) )
        main = self.pers[ "clt_primarygun" ];

    self maps\mp\gametypes\_wager::setupblankrandomplayer( 1, 1, main );
    self giveweapon( "knife_mp" );
    self giveweapon( pistol );
    self givemaxammo( pistol );
    if ( pistol == "duelist_mp" )
    {
        self givemaxammo( "duelist_lh_mp" );
        self setweaponammoclip( "duelist_lh_mp", 6 );
    }
    if ( main != pistol )
    {
        self giveweapon( main );
        self givemaxammo( main );
    }

    if ( isdefined( self.pers[ "clt_perks" ] ) )
    {
        for ( i = 0; i < self.pers[ "clt_perks" ].size; i++ )
        {
            specs = strtok( level.clt_info[ "perk_" + self.pers[ "clt_perks" ][ i ] ][ "specs" ], " " );
            for ( k = 0; k < specs.size; k++ )
                self setperk( specs[ k ] );
        }
    }

    if ( isdefined( self.pers[ "clt_lethal" ] ) )
    {
        item = self.pers[ "clt_lethal" ];
        self giveweapon( item );
        self setoffhandprimaryclass( item );
        self clt_grenadeammo( item );
    }
    if ( isdefined( self.pers[ "clt_tactical" ] ) )
    {
        item = self.pers[ "clt_tactical" ];
        self giveweapon( item );
        self setoffhandsecondaryclass( item );
        self clt_grenadeammo( item );
    }

    // Tank doubles your health. Soul Reaping adds on top of that, all match.
    hp = level.playermaxhealth;
    if ( self clt_hasperk( "tank" ) )
        hp = hp * 2;
    if ( isdefined( self.pers[ "clt_souls" ] ) )
        hp += self.pers[ "clt_souls" ];
    if ( hp != self.maxhealth )
    {
        self.maxhealth = hp;
        self.health = hp;
        self notify( "end_healthregen" );
        self thread maps\mp\gametypes\_healthoverlay::playerhealthregen();
    }

    self.clt_gave = [];
    self.clt_speed = 1;
    self setmovespeedscale( 1 );
    println( "CTD: " + self.name + " gets " + pistol + " (" + self hasweapon( pistol ) + ") and " + main + " (" + self hasweapon( main ) + ")" );

    self switchtoweapon( main );
    if ( !isdefined( alreadyspawned ) || !alreadyspawned )
        self setspawnweapon( main );
    return main;
}

clt_hasperk( name )
{
    return isdefined( self.pers[ "clt_perks" ] ) && clt_inarray( self.pers[ "clt_perks" ], name );
}

clt_grenadeammo( item )
{
    count = level.clt_info[ item ][ "count" ];
    self givestartammo( item );
    self setweaponammoclip( item, count );
    if ( self getweaponammostock( item ) < 1 )
        self setweaponammostock( item, count );
}

clt_onconnect()
{
    level endon( "game_ended" );

    for ( i = 0; i < level.players.size; i++ )
        level.players[ i ] thread clt_onspawned();

    for ( ;; )
    {
        level waittill( "connected", player );
        player thread clt_onspawned();
    }
}

clt_onspawned()
{
    // once per player per round
    if ( isdefined( self.clt_watching ) && self.clt_watching == level.clt_roundid )
        return;
    self.clt_watching = level.clt_roundid;
    self.clt_drafting = undefined;
    self.clt_watched = undefined;
    self.clt_pics = [];
    self.clt_anchor = undefined;
    self.clt_hud = [];

    self setclientdvar( "friction", 5.5 );
    if ( !self istestclient() )
        self clt_inputsetup();
    self thread clt_modwatch();
    self thread clt_holdwatch();
    self thread clt_firewatch();
    self thread clt_carcanoclip();
    self thread clt_olympiareload();
    self thread clt_customshots();
    self thread clt_bayonet();
    self thread clt_fanfire();

    self endon( "disconnect" );
    level endon( "game_ended" );

    for ( ;; )
    {
        self waittill( "spawned_player" );
        self thread clt_dodraft( game[ "roundsplayed" ] + 1, 1 );
    }
}

// Picks belong to one match. A restarted match starts from nothing.
clt_checkpers()
{
    if ( isdefined( self.pers[ "clt_token" ] ) && self.pers[ "clt_token" ] == game[ "clt_token" ] )
        return;
    self.pers[ "clt_token" ] = game[ "clt_token" ];
    self.pers[ "clt_done" ] = 0;        // rounds this player has finished choosing for
    self.pers[ "clt_step" ] = 0;        // choices made for the next one
    self.pers[ "clt_offer" ] = undefined;
    self.pers[ "clt_turn" ] = 0;        // blessings taken since there is a primary
    self.pers[ "clt_pistol" ] = undefined;
    self.pers[ "clt_pistolgun" ] = undefined;
    self.pers[ "clt_pistolatts" ] = "";
    self.pers[ "clt_pistolmods" ] = "";
    self.pers[ "clt_primary" ] = undefined;
    self.pers[ "clt_primarygun" ] = undefined;
    self.pers[ "clt_primaryatts" ] = "";
    self.pers[ "clt_primarymods" ] = "";
    self.pers[ "clt_perks" ] = undefined;
    self.pers[ "clt_lethal" ] = undefined;
    self.pers[ "clt_tactical" ] = undefined;
    self.pers[ "clt_souls" ] = undefined;
    self.pers[ "clt_souldamage" ] = undefined;
}

// ---------------------------------------------------------------- the draft

// Fills the tables with everything that can be drafted.
clt_tables()
{
    level.clt_info = [];
    level.clt_gunlist = [];
    level.clt_pistols = [];
    level.clt_perklist = [];
    level.clt_lethals = [];
    level.clt_tacticals = [];

    // clt_add( key, icon, name, description, bot score )
    clt_add( "fiveseven_mp", "menu_mp_weapons_five_seven", "Five-seven", "", 5 );
    level.clt_pistols[ level.clt_pistols.size ] = "fiveseven_mp";
    clt_add( "fnp45_mp", "menu_mp_weapons_fnp45", "Tac-45", "", 5 );
    level.clt_pistols[ level.clt_pistols.size ] = "fnp45_mp";
    clt_add( "judge_mp", "menu_mp_weapons_judge", "Executioner", "", 5 );
    level.clt_pistols[ level.clt_pistols.size ] = "judge_mp";

    // Custom guns from Chaos Gun Game (they live in mod.ff)
    clt_add( "raygun_mp", "menu_mp_weapons_raygun", "Ray Gun", "", 5 );
    level.clt_pistols[ level.clt_pistols.size ] = "raygun_mp";
    precacheitem( "raygun_mp" );
    clt_add( "m1911_mp", "menu_mp_weapons_m1911", "M1911", "", 5 );
    level.clt_pistols[ level.clt_pistols.size ] = "m1911_mp";
    precacheitem( "m1911_mp" );
    clt_add( "python_mp", "menu_mp_weapons_python", "Python", "", 5 );
    level.clt_pistols[ level.clt_pistols.size ] = "python_mp";
    precacheitem( "python_mp" );
    precacheitem( "pythonfan_mp" );        // the one with Fan Fire
    clt_add( "gyrojet_mp", "menu_mp_weapons_gyrojet", "Gyrojet", "", 5 );
    level.clt_pistols[ level.clt_pistols.size ] = "gyrojet_mp";
    precacheitem( "gyrojet_mp" );
    clt_add( "mp7_mp", "menu_mp_weapons_mp7", "MP7", "Submachine gun", 5 );
    level.clt_gunlist[ level.clt_gunlist.size ] = "mp7_mp";
    clt_add( "pdw57_mp", "menu_mp_weapons_ar57", "PDW-57", "Submachine gun", 5 );
    level.clt_gunlist[ level.clt_gunlist.size ] = "pdw57_mp";
    clt_add( "vector_mp", "menu_mp_weapons_kriss", "Vector K10", "Submachine gun", 5 );
    level.clt_gunlist[ level.clt_gunlist.size ] = "vector_mp";
    clt_add( "insas_mp", "menu_mp_weapons_insas", "MSMC", "Submachine gun", 5 );
    level.clt_gunlist[ level.clt_gunlist.size ] = "insas_mp";
    clt_add( "qcw05_mp", "menu_mp_weapons_qcw", "Chicom CQB", "Submachine gun", 5 );
    level.clt_gunlist[ level.clt_gunlist.size ] = "qcw05_mp";
    clt_add( "evoskorpion_mp", "menu_mp_weapons_evoskorpion", "Skorpion EVO", "Submachine gun", 5 );
    level.clt_gunlist[ level.clt_gunlist.size ] = "evoskorpion_mp";
    clt_add( "peacekeeper_mp", "menu_mp_weapons_pm", "Peacekeeper", "Submachine gun", 5 );
    level.clt_gunlist[ level.clt_gunlist.size ] = "peacekeeper_mp";
    clt_add( "tar21_mp", "menu_mp_weapons_tar21", "MTAR", "Assault rifle", 5 );
    level.clt_gunlist[ level.clt_gunlist.size ] = "tar21_mp";
    clt_add( "type95_mp", "menu_mp_weapons_type95", "Type 25", "Assault rifle", 5 );
    level.clt_gunlist[ level.clt_gunlist.size ] = "type95_mp";
    clt_add( "sig556_mp", "menu_mp_weapons_sig556", "SWAT-556", "Assault rifle", 5 );
    level.clt_gunlist[ level.clt_gunlist.size ] = "sig556_mp";
    clt_add( "sa58_mp", "menu_mp_weapons_sa58", "FAL OSW", "Assault rifle", 5 );
    level.clt_gunlist[ level.clt_gunlist.size ] = "sa58_mp";
    clt_add( "hk416_mp", "menu_mp_weapons_hk416", "M27", "Assault rifle", 5 );
    level.clt_gunlist[ level.clt_gunlist.size ] = "hk416_mp";
    clt_add( "scar_mp", "menu_mp_weapons_scar", "SCAR-H", "Assault rifle", 5 );
    level.clt_gunlist[ level.clt_gunlist.size ] = "scar_mp";
    clt_add( "saritch_mp", "menu_mp_weapons_saritch", "SMR", "Assault rifle", 5 );
    level.clt_gunlist[ level.clt_gunlist.size ] = "saritch_mp";
    clt_add( "xm8_mp", "menu_mp_weapons_xm8", "M8A1", "Assault rifle", 5 );
    level.clt_gunlist[ level.clt_gunlist.size ] = "xm8_mp";
    clt_add( "an94_mp", "menu_mp_weapons_an94", "AN-94", "Assault rifle", 5 );
    level.clt_gunlist[ level.clt_gunlist.size ] = "an94_mp";
    clt_add( "870mcs_mp", "menu_mp_weapons_870mcs", "R870 MCS", "Shotgun", 5 );
    level.clt_gunlist[ level.clt_gunlist.size ] = "870mcs_mp";
    clt_add( "saiga12_mp", "menu_mp_weapons_saiga12", "S12", "Shotgun", 5 );
    level.clt_gunlist[ level.clt_gunlist.size ] = "saiga12_mp";
    clt_add( "ksg_mp", "menu_mp_weapons_ksg", "KSG", "Shotgun", 5 );
    level.clt_gunlist[ level.clt_gunlist.size ] = "ksg_mp";
    clt_add( "srm1216_mp", "menu_mp_weapons_srm", "M1216", "Shotgun", 5 );
    level.clt_gunlist[ level.clt_gunlist.size ] = "srm1216_mp";
    clt_add( "mk48_mp", "menu_mp_weapons_mk48", "MK 48", "Light machine gun", 5 );
    level.clt_gunlist[ level.clt_gunlist.size ] = "mk48_mp";
    clt_add( "qbb95_mp", "menu_mp_weapons_qbb95", "QBB LSW", "Light machine gun", 5 );
    level.clt_gunlist[ level.clt_gunlist.size ] = "qbb95_mp";
    clt_add( "lsat_mp", "menu_mp_weapons_lsat", "LSAT", "Light machine gun", 5 );
    level.clt_gunlist[ level.clt_gunlist.size ] = "lsat_mp";
    clt_add( "hamr_mp", "menu_mp_weapons_hamr", "HAMR", "Light machine gun", 5 );
    level.clt_gunlist[ level.clt_gunlist.size ] = "hamr_mp";
    clt_add( "svu_mp", "menu_mp_weapons_svu", "SVU-AS", "Sniper rifle", 5 );
    level.clt_gunlist[ level.clt_gunlist.size ] = "svu_mp";
    clt_add( "dsr50_mp", "menu_mp_weapons_dsr1", "DSR 50", "Sniper rifle", 5 );
    level.clt_gunlist[ level.clt_gunlist.size ] = "dsr50_mp";
    clt_add( "ballista_mp", "menu_mp_weapons_ballista", "Ballista", "Sniper rifle", 5 );
    level.clt_gunlist[ level.clt_gunlist.size ] = "ballista_mp";
    clt_add( "as50_mp", "menu_mp_weapons_as50", "XPR-50", "Sniper rifle", 5 );
    level.clt_gunlist[ level.clt_gunlist.size ] = "as50_mp";
    clt_add( "carcano_mp", "menu_mp_weapons_carcano", "Carcano M91/38", "Sniper rifle", 5 );
    level.clt_gunlist[ level.clt_gunlist.size ] = "carcano_mp";
    precacheitem( "carcano_mp" );
    clt_add( "barrett_mp", "menu_mp_weapons_barrett", "Barrett M82A1", "Sniper rifle", 5 );
    level.clt_gunlist[ level.clt_gunlist.size ] = "barrett_mp";
    precacheitem( "barrett_mp" );
    clt_add( "olympia_mp", "menu_mp_weapons_olympia", "Olympia", "Shotgun", 5 );
    level.clt_gunlist[ level.clt_gunlist.size ] = "olympia_mp";
    precacheitem( "olympia_mp" );
    clt_add( "win73_mp", "menu_mp_weapons_win73", "Winchester 1873", "Sniper rifle", 5 );
    level.clt_gunlist[ level.clt_gunlist.size ] = "win73_mp";
    precacheitem( "win73_mp" );
    clt_add( "win97_mp", "menu_mp_weapons_win97", "Winchester 1897", "Shotgun", 5 );
    level.clt_gunlist[ level.clt_gunlist.size ] = "win97_mp";
    precacheitem( "win97_mp" );
    clt_add( "sawnoff_mp", "menu_mp_weapons_sawnoff", "Sawn-Off", "Shotgun", 5 );
    level.clt_gunlist[ level.clt_gunlist.size ] = "sawnoff_mp";
    precacheitem( "sawnoff_mp" );
    clt_add( "att_reflex", "cac_mods_red_dot", "Reflex", "Clean red dot sight", 6 );
    clt_add( "att_holo", "cac_mods_holographic", "EOTech", "Holographic sight", 6 );
    clt_add( "att_acog", "cac_mods_acog", "ACOG", "Zoomed-in sight", 3 );
    clt_add( "att_mms", "cac_mods_mms", "MMS", "Spots enemies through walls", 5 );
    clt_add( "att_rangefinder", "cac_mods_rangefinder", "Target Finder", "Boxes around enemies", 5 );
    clt_add( "att_vzoom", "cac_mods_var_zoom", "Variable Zoom", "Change your zoom level", 3 );
    clt_add( "att_ir", "cac_mods_dual_band", "Dual Band", "Heat vision scope", 3 );
    clt_add( "att_is", "cac_mods_ironsight", "Iron Sights", "No scope, just sights", 5 );
    clt_add( "att_extclip", "cac_mods_extended_mag", "Extended Clip", "More bullets per reload", 8 );
    clt_add( "att_dualclip", "cac_mods_dual_clip", "Fast Mag", "Reload faster", 8 );
    clt_add( "att_fmj", "cac_mods_fmj", "FMJ", "Shoot through more walls", 3 );
    clt_add( "att_extbarrel", "cac_mods_barrel_extend", "Long Barrel", "Strong from further away", 6 );
    clt_add( "att_silencer", "cac_mods_suppressor", "Suppressor", "Quiet, hidden from the map", 5 );
    clt_add( "att_fastads", "cac_mods_pistol_grip", "Quickdraw", "Aim faster", 9 );
    clt_add( "att_grip", "cac_mods_foregrip", "Foregrip", "Less recoil", 7 );
    clt_add( "att_stalker", "cac_mods_extended_stock", "Stock", "Move faster while aiming", 7 );
    clt_add( "att_steadyaim", "cac_mods_laser", "Laser Sight", "Better aim from the hip", 5 );
    clt_add( "att_rf", "cac_mods_rapid_fire", "Rapid Fire", "Shoots faster", 8 );
    clt_add( "att_sf", "cac_mods_trigger_group", "Select Fire", "Switch how the gun fires", 4 );
    clt_add( "att_swayreduc", "cac_mods_bors", "Ballistics CPU", "Steadier scope", 5 );
    clt_add( "att_tacknife", "cac_mods_tact_knife", "Tactical Knife", "Knife faster", 3 );
    clt_add( "att_longbreath", "cac_mods_trigger_group", "Double Trigger", "Fires both barrels at once", 7 );
    clt_add( "att_fastreload", "cac_mods_tact_knife", "^2Bayonet", "A blade on the barrel", 7 );
    clt_add( "att_mk", "cac_mods_trigger_group", "Fan Fire", "Shoot super fast from the hip", 5 );
    clt_add( "att_stackfire", "cac_mods_tribolt", "Tri-Bolt", "Three bolts at once", 5 );
    clt_add( "mod_vampire", "", "^2Vampire", "Hits heal you", 10 );
    level.clt_info[ "mod_vampire" ][ "tip" ] = "Hits heal you for the damage you did (at least 15), up to 150 percent health.";
    clt_add( "mod_choke", "", "^2Barrel Choke", "More damage far away", 6 );
    level.clt_info[ "mod_choke" ][ "tip" ] = "Past about 50 feet your shots do more and more extra damage, up to 35 percent.";
    clt_add( "mod_clean", "", "^2Clean Barrel", "10 percent more damage", 7 );
    level.clt_info[ "mod_clean" ][ "tip" ] = "Every bullet does 10 percent more damage, near or far.";
    clt_add( "mod_stabilizer", "", "^2Stabilizer", "Steadier aim", 4 );
    level.clt_info[ "mod_stabilizer" ][ "tip" ] = "Your gun wobbles less while you aim.";
    clt_add( "mod_grippy", "", "^2Grippy", "25 percent less recoil", 5 );
    level.clt_info[ "mod_grippy" ][ "tip" ] = "Your gun jumps up 25 percent less when you shoot.";
    clt_add( "mod_uranium", "", "^2Uranium Tipped", "Hits poison enemies", 7 );
    level.clt_info[ "mod_uranium" ][ "tip" ] = "Every hit poisons the enemy: 1 damage a second for 10 seconds. More hits add more poison.";
    clt_add( "mod_explosive", "", "^2Explosive Rounds", "Bullets explode", 9 );
    level.clt_info[ "mod_explosive" ][ "tip" ] = "Bullets make a small explosion where they land, so near misses still hurt.";
    clt_add( "mod_fastmag", "", "^2Fast Mag", "Reload faster", 6 );
    level.clt_info[ "mod_fastmag" ][ "tip" ] = "You reload this gun faster.";
    clt_add( "mod_halfmag", "", "^1Un-extended Mag", "Half the bullets", -6 );
    level.clt_info[ "mod_halfmag" ][ "tip" ] = "The gun only holds half as many bullets, so you reload more often.";
    clt_add( "mod_loud", "", "^1Loudener", "Loud shots, more kick", -4 );
    level.clt_info[ "mod_loud" ][ "tip" ] = "Every shot makes a loud crack that players nearby can hear, and your gun jumps more.";
    clt_add( "mod_heavy", "", "^1Heavy", "Walk 25 percent slower", -5 );
    level.clt_info[ "mod_heavy" ][ "tip" ] = "You walk and run 25 percent slower while holding this gun.";
    clt_add( "mod_slippery", "", "^1Slippery", "Slower to pull out", -2 );
    level.clt_info[ "mod_slippery" ][ "tip" ] = "The gun slips when you switch to it, so it takes a moment longer to shoot.";
    clt_add( "mod_rubber", "", "^1Full Rubber Jacket", "25 percent less damage", -9 );
    level.clt_info[ "mod_rubber" ][ "tip" ] = "Your bullets do 25 percent less damage.";
    clt_add( "mod_rusted", "", "^1Rusted Barrel", "Weaker far away", -4 );
    level.clt_info[ "mod_rusted" ][ "tip" ] = "Your bullets do 10 percent less damage to anyone more than about 50 feet away.";
    clt_add( "mod_unpenetrating", "", "^1Un Penetrating Rounds", "No headshot bonus", -4 );
    level.clt_info[ "mod_unpenetrating" ][ "tip" ] = "Headshots only do as much damage as a chest shot.";
    clt_add( "mod_knockback", "", "^5Knockback II", "Bodies go flying", 1 );
    level.clt_info[ "mod_knockback" ][ "tip" ] = "When you kill someone, their body goes flying. Just for fun.";
    clt_add( "mod_blood", "", "^5Blood Bullets", "35 percent more damage,\neach shot costs 1 health", 6 );
    level.clt_info[ "mod_blood" ][ "tip" ] = "Your bullets do 35 percent more damage, but each shot costs you 1 health. It can't kill you.";
    clt_add( "mod_cleanse", "", "^5Cleanse", "Removes up to 2 bad mods", 7 );
    level.clt_info[ "mod_cleanse" ][ "tip" ] = "Takes up to 2 bad mods off this gun.";
    clt_add( "mod_homing", "", "^3Homing Rounds", "Extra bullets find enemies", 12 );
    level.clt_info[ "mod_homing" ][ "tip" ] = "Aim close to an enemy you can see and an extra bullet flies right at them.";
    clt_add( "mod_rockets", "", "^3Rocket Shots", "Shoots rockets", 12 );
    level.clt_info[ "mod_rockets" ][ "tip" ] = "Your gun shoots rockets instead of bullets.";
    clt_add( "mod_tribarrel", "", "^3Tri Barrel", "3 bullets every shot", 12 );
    level.clt_info[ "mod_tribarrel" ][ "tip" ] = "Every shot fires two extra bullets, one to each side.";
    clt_add( "mod_reaping", "", "^3Soul Reaping", "+50 max health every kill", 12 );
    level.clt_info[ "mod_reaping" ][ "tip" ] = "Every kill with this gun gives you 50 more max health until the match ends.";
    clt_add( "mod_holding", "", "^3Mag Of Holding", "25 percent bigger magazine", 11 );
    level.clt_info[ "mod_holding" ][ "tip" ] = "Your magazine holds 25 percent more bullets. The extra ones are used first and show next to your ammo.";
    clt_add( "mod_reaper", "", "^6Reaper's Blessing", "+75 max health and\n+1 damage every kill", 16 );
    clt_add( "mod_damascus", "", "^6Damascus Barrel", "20 percent more damage,\nup to 50 percent more far away", 15 );
    level.clt_info[ "mod_damascus" ][ "tip" ] = "Every bullet does 20 percent more damage, and up to 50 percent more on top of that far away.";
    clt_add( "mod_fixer", "", "^6Range Fixer", "No damage drop-off", 14 );
    level.clt_info[ "mod_fixer" ][ "tip" ] = "Your bullets never get weaker with distance, and your aim is steadier.";
    level.clt_info[ "mod_reaper" ][ "tip" ] = "Hits heal you. Every kill gives you 75 more max health and 1 more damage until the match ends.";
    clt_add( "perk_lightweight", "perk_lightweight", "Lightweight", "Move faster", 9 );
    level.clt_info[ "perk_lightweight" ][ "specs" ] = "specialty_movefaster specialty_fallheight";
    level.clt_perklist[ level.clt_perklist.size ] = "lightweight";
    clt_add( "perk_flak", "perk_flak_jacket", "Flak Jacket", "Explosions hurt less", 7 );
    level.clt_info[ "perk_flak" ][ "specs" ] = "specialty_flakjacket";
    level.clt_perklist[ level.clt_perklist.size ] = "flak";
    clt_add( "perk_ghost", "perk_ghost", "Ghost", "Hidden from spy planes", 3 );
    level.clt_info[ "perk_ghost" ][ "specs" ] = "specialty_gpsjammer";
    level.clt_perklist[ level.clt_perklist.size ] = "ghost";
    clt_add( "perk_scavenger", "perk_scavenger", "Scavenger", "Pick up ammo from bodies", 3 );
    level.clt_info[ "perk_scavenger" ][ "specs" ] = "specialty_scavenger";
    level.clt_perklist[ level.clt_perklist.size ] = "scavenger";
    clt_add( "perk_fasthands", "perk_fast_hands", "Fast Hands", "Swap guns faster", 6 );
    level.clt_info[ "perk_fasthands" ][ "specs" ] = "specialty_fastweaponswitch specialty_fasttoss specialty_pin_back";
    level.clt_perklist[ level.clt_perklist.size ] = "fasthands";
    clt_add( "perk_toughness", "perk_warrior", "Toughness", "Aim shakes less when hit", 8 );
    level.clt_info[ "perk_toughness" ][ "specs" ] = "specialty_bulletflinch";
    level.clt_perklist[ level.clt_perklist.size ] = "toughness";
    clt_add( "perk_dexterity", "perk_dexterity", "Dexterity", "Ready faster after running", 6 );
    level.clt_info[ "perk_dexterity" ][ "specs" ] = "specialty_fastmantle specialty_fastladderclimb specialty_sprintrecovery";
    level.clt_perklist[ level.clt_perklist.size ] = "dexterity";
    clt_add( "perk_deadsilence", "perk_ninja", "Dead Silence", "Quiet footsteps", 5 );
    level.clt_info[ "perk_deadsilence" ][ "specs" ] = "specialty_quieter";
    level.clt_perklist[ level.clt_perklist.size ] = "deadsilence";
    clt_add( "perk_conditioning", "perk_marathon", "Extreme Conditioning", "Run for longer", 6 );
    level.clt_info[ "perk_conditioning" ][ "specs" ] = "specialty_longersprint";
    level.clt_perklist[ level.clt_perklist.size ] = "conditioning";
    clt_add( "perk_tacmask", "perk_tactical_mask", "Tactical Mask", "Resist stuns and flashes", 4 );
    level.clt_info[ "perk_tacmask" ][ "specs" ] = "specialty_stunprotection specialty_flashprotection";
    level.clt_perklist[ level.clt_perklist.size ] = "tacmask";
    clt_add( "perk_awareness", "perk_awareness", "Awareness", "Hear enemies better", 4 );
    level.clt_info[ "perk_awareness" ][ "specs" ] = "specialty_loudenemies";
    level.clt_perklist[ level.clt_perklist.size ] = "awareness";
    clt_add( "perk_engineer", "perk_hacker", "Engineer", "See enemy equipment", 3 );
    level.clt_info[ "perk_engineer" ][ "specs" ] = "specialty_showenemyequipment specialty_detectexplosive";
    level.clt_perklist[ level.clt_perklist.size ] = "engineer";
    // Custom perks: the specs are empty because the script does the work.
    clt_add( "perk_tank", "perk_times_two", "^5Tank", "Spawn with double health", 10 );
    level.clt_info[ "perk_tank" ][ "specs" ] = "";
    level.clt_perklist[ level.clt_perklist.size ] = "tank";
    clt_add( "perk_speedster", "perk_hardline", "^5Speedster", "Run 50 percent faster", 9 );
    level.clt_info[ "perk_speedster" ][ "specs" ] = "";
    level.clt_perklist[ level.clt_perklist.size ] = "speedster";
    clt_add( "perk_duelist", "perk_duelist", "^5Duelist", "Python + Sawn-Off for your pistol", 9 );
    level.clt_info[ "perk_duelist" ][ "specs" ] = "";
    level.clt_perklist[ level.clt_perklist.size ] = "duelist";
    precacheitem( "duelist_mp" );
    precacheitem( "duelist_lh_mp" );
    clt_add( "frag_grenade_mp", "hud_grenadeicon", "Frag", "Bounces, then explodes", 5 );
    level.clt_info[ "frag_grenade_mp" ][ "count" ] = 2;
    level.clt_lethals[ level.clt_lethals.size ] = "frag_grenade_mp";
    clt_add( "sticky_grenade_mp", "hud_icon_sticky_grenade", "Semtex", "Sticks, then explodes", 5 );
    level.clt_info[ "sticky_grenade_mp" ][ "count" ] = 2;
    level.clt_lethals[ level.clt_lethals.size ] = "sticky_grenade_mp";
    clt_add( "hatchet_mp", "hud_hatchet", "Combat Axe", "One hit kill", 5 );
    level.clt_info[ "hatchet_mp" ][ "count" ] = 1;
    level.clt_lethals[ level.clt_lethals.size ] = "hatchet_mp";
    clt_add( "claymore_mp", "hud_icon_claymore", "Claymore", "Laser trap", 5 );
    level.clt_info[ "claymore_mp" ][ "count" ] = 1;
    level.clt_lethals[ level.clt_lethals.size ] = "claymore_mp";
    clt_add( "dynamite_mp", "hud_icon_dynamite", "Dynamite", "Sticks, big blast after 7s", 5 );
    precacheitem( "dynamite_mp" );
    level.clt_info[ "dynamite_mp" ][ "count" ] = 1;
    level.clt_lethals[ level.clt_lethals.size ] = "dynamite_mp";
    clt_add( "bouncingbetty_mp", "hud_bounce_betty", "Bouncing Betty", "Jumps up and explodes", 5 );
    level.clt_info[ "bouncingbetty_mp" ][ "count" ] = 1;
    level.clt_lethals[ level.clt_lethals.size ] = "bouncingbetty_mp";
    clt_add( "concussion_grenade_mp", "hud_us_stungrenade", "Concussion", "Slows enemies down", 5 );
    level.clt_info[ "concussion_grenade_mp" ][ "count" ] = 2;
    level.clt_tacticals[ level.clt_tacticals.size ] = "concussion_grenade_mp";
    clt_add( "flash_grenade_mp", "hud_us_flashgrenade", "Flashbang", "Blinds enemies", 5 );
    level.clt_info[ "flash_grenade_mp" ][ "count" ] = 2;
    level.clt_tacticals[ level.clt_tacticals.size ] = "flash_grenade_mp";
    clt_add( "emp_grenade_mp", "hud_empgrenade", "EMP Grenade", "Breaks electronics", 5 );
    level.clt_info[ "emp_grenade_mp" ][ "count" ] = 1;
    level.clt_tacticals[ level.clt_tacticals.size ] = "emp_grenade_mp";
    clt_add( "willy_pete_mp", "hud_us_smokegrenade_256", "Smoke", "Blocks the view", 5 );
    level.clt_info[ "willy_pete_mp" ][ "count" ] = 1;
    level.clt_tacticals[ level.clt_tacticals.size ] = "willy_pete_mp";
    clt_add( "proximity_grenade_mp", "hud_proximitymine", "Shock Charge", "Zaps enemies who get close", 5 );
    level.clt_info[ "proximity_grenade_mp" ][ "count" ] = 2;
    level.clt_tacticals[ level.clt_tacticals.size ] = "proximity_grenade_mp";

    // Names drawn in the custom fonts (pictures in mod.ff): good = Meistersinger,
    // bad = Ghost Of The Wild West, legendary = Chentenario. Neutral mods use normal text.
    // The number is how much of the 512 wide picture the name fills.
    clt_addpic( "vampire", "cgg_good_vampire", 172 );
    clt_addpic( "choke", "cgg_good_choke", 277 );
    clt_addpic( "clean", "cgg_good_clean", 263 );
    clt_addpic( "stabilizer", "cgg_good_stabilizer", 195 );
    clt_addpic( "grippy", "cgg_good_grippy", 134 );
    clt_addpic( "uranium", "cgg_good_uranium", 308 );
    clt_addpic( "explosive", "cgg_good_explosive", 352 );
    clt_addpic( "fastmag", "cgg_good_fastmag", 200 );
    clt_addpic( "halfmag", "cgg_evil_halfmag", 473 );
    clt_addpic( "loud", "cgg_evil_loud", 226 );
    clt_addpic( "heavy", "cgg_evil_heavy", 164 );
    clt_addpic( "slippery", "cgg_evil_slippery", 201 );
    clt_addpic( "rubber", "cgg_evil_rubber", 500 );
    clt_addpic( "rusted", "cgg_evil_rusted", 368 );
    clt_addpic( "unpenetrating", "cgg_evil_unpenetrating", 501 );
    clt_addpic( "homing", "cgg_legend_homing", 496 );
    clt_addpic( "rockets", "cgg_legend_rockets", 436 );
    clt_addpic( "tribarrel", "cgg_legend_tribarrel", 356 );
    clt_addpic( "reaping", "cgg_legend_reaping", 424 );
    clt_addpic( "holding", "cgg_legend_holding", 510 );
    clt_addpic( "reaper", "cgg_combo_reaper", 292 );
    clt_addpic( "damascus", "cgg_combo_damascus", 289 );
    clt_addpic( "fixer", "cgg_combo_fixer", 212 );

    level.clt_optics = strtok( "reflex holo acog mms rangefinder vzoom ir is", " " );
    level.clt_attorder = strtok( "acog dualclip extbarrel extclip fastads fastreload fmj grip holo ir is longbreath mk mms rangefinder reflex rf sf silencer stackfire stalker steadyaim swayreduc tacknife vzoom", " " );
    level.clt_goodmods = strtok( "vampire choke clean stabilizer grippy uranium explosive fastmag", " " );
    level.clt_weakmods = strtok( "stabilizer grippy choke fastmag", " " );  // the weakest good ones
    level.clt_bestmods = strtok( "vampire uranium explosive", " " );       // the strongest good ones
    level.clt_badmods = strtok( "halfmag loud heavy slippery rubber rusted unpenetrating", " " );
    level.clt_neutralmods = strtok( "knockback blood cleanse", " " );
    level.clt_legendmods = strtok( "homing rockets tribarrel reaping holding", " " );
    // two mods that turn into a third one, in the order they are checked
    level.clt_recipes = strtok( "reaping vampire reaper|choke clean damascus|choke stabilizer fixer", "|" );
    // the short text in the combo window (about 22 letters a line)
    level.clt_info[ "mod_reaper" ][ "window" ] = "Hits heal you. Every\nkill gives +75 max\nhealth and +1 damage.";
    level.clt_info[ "mod_damascus" ][ "window" ] = "20 percent more\ndamage, and up to 50\npercent more far away.";
    level.clt_info[ "mod_fixer" ][ "window" ] = "No damage drop-off\nand steadier aim.";
}

clt_addpic( mod, pic, wide )
{
    level.clt_info[ "mod_" + mod ][ "pic" ] = pic;
    level.clt_info[ "mod_" + mod ][ "wide" ] = wide;
    precacheshader( pic );
}

clt_add( key, icon, name, desc, score )
{
    level.clt_info[ key ] = [];
    level.clt_info[ key ][ "icon" ] = icon;
    level.clt_info[ key ][ "name" ] = name;
    level.clt_info[ key ][ "desc" ] = desc;
    level.clt_info[ key ][ "score" ] = score;
    if ( icon != "" )
        precacheshader( icon );
}

// What gets chosen at the start of each round.
// The passives (mods and blessings) come last: the dead choose the rest during
// the round, and passives only appear once the round has a winner.
clt_steps( round )
{
    if ( round == 1 )
        return strtok( "pistol", " " );
    if ( round == 2 )
        return strtok( "pistolatt perk pistolmod", " " );
    if ( round == 3 )
        return strtok( "pistolatt primary pistolmod", " " );
    if ( round == 4 || round == 6 )
        return strtok( "primaryatt perk primarymod", " " );
    if ( round == 5 )
        return strtok( "primaryatt primarymod", " " );
    if ( round == 10 )
        return strtok( "lethal", " " );
    if ( round == 11 )
        return strtok( "tactical", " " );
    return strtok( "blessing", " " );       // 7, 8, 9 and everything after 11
}

clt_steptitle( step )
{
    if ( step == "pistol" )
        return "CHOOSE YOUR PISTOL";
    if ( step == "pistolatt" )
        return "PISTOL ATTACHMENT";
    if ( step == "pistolmod" )
        return "BLESSING FOR YOUR PISTOL";
    if ( step == "primary" )
        return "CHOOSE YOUR PRIMARY";
    if ( step == "primaryatt" )
        return "PRIMARY ATTACHMENT";
    if ( step == "primarymod" )
        return "BLESSING FOR YOUR PRIMARY";
    if ( step == "perk" )
        return "CHOOSE A PERK";
    if ( step == "lethal" )
        return "CHOOSE A LETHAL";
    if ( step == "tactical" )
        return "CHOOSE A TACTICAL";
    return "CHOOSE A BLESSING";
}

// Makes every choice up to and including this round.
// live = 1: the player is on the field, so the new gear is handed over right away.
clt_dodraft( round, live )
{
    self endon( "disconnect" );
    self clt_checkpers();
    if ( isdefined( self.clt_drafting ) )
        return;
    self.clt_drafting = 1;

    bot = self is_bot();
    if ( bot )
        wait randomfloatrange( 0.5, 2.5 );      // don't all choose on the same frame

    changed = 0;
    while ( self.pers[ "clt_done" ] < round && !level.gameended )
    {
        now = self.pers[ "clt_done" ] + 1;
        steps = clt_steps( now );
        // Bots choose by themselves, and so do the rounds a late joiner missed.
        auto = bot || now < round;

        if ( self.pers[ "clt_step" ] >= steps.size )
        {
            self.pers[ "clt_done" ] = now;
            self.pers[ "clt_step" ] = 0;
            continue;
        }

        step = steps[ self.pers[ "clt_step" ] ];
        // Dead players get their passives when the next round starts.
        if ( !live && clt_ispassive( step ) )
            break;
        // Passives are only for the team that lost the round before.
        if ( clt_ispassive( step ) && !clt_lostround( self.pers[ "team" ], now - 1 ) )
        {
            self.pers[ "clt_offer" ] = undefined;
            self.pers[ "clt_step" ]++;
            continue;
        }
        // With two guns the blessings take turns: primary, pistol, primary...
        // Everyone has their own turn, because only the team that lost gets one.
        turns = clt_ispassive( step ) && isdefined( self.pers[ "clt_primary" ] );
        if ( turns )
        {
            step = "primarymod";
            if ( self.pers[ "clt_turn" ] % 2 )
                step = "pistolmod";
        }
        // The offer is kept, so nobody can get new cards by being interrupted.
        if ( !isdefined( self.pers[ "clt_offer" ] ) )
            self.pers[ "clt_offer" ] = self clt_makeoffer( step );
        offer = self.pers[ "clt_offer" ];

        if ( offer.size )
        {
            // Only the living are rushed. The dead have the rest of the round.
            if ( auto || ( live && isdefined( level.clt_holdover ) ) )
                pick = self clt_smartpick( step, offer );
            else
                pick = self clt_pickscreen( step, offer, live );
            if ( pick < 0 )
                break;      // the round ended first: carry on next round
            self clt_take( step, offer[ pick ] );
            // Several cards in one round: a fresh 30 seconds for each of them.
            if ( live && !auto && !isdefined( level.clt_holdover ) && isdefined( level.clt_deadline ) && self.pers[ "clt_step" ] + 1 < steps.size )
                level.clt_deadline = gettime() + 30000;
            changed = 1;
        }
        else
            println( "CTD: nothing to offer for " + step );
        if ( turns )
            self.pers[ "clt_turn" ]++;
        self.pers[ "clt_offer" ] = undefined;
        self.pers[ "clt_step" ]++;
    }

    if ( live && changed && isalive( self ) && !level.gameended )
        self clt_loadout( 1, 1 );
    if ( !live )
    {
        // keep the camera still until the select button is let go
        guard = 0;
        while ( self jumpbuttonpressed() && guard < 20 && !level.gameended )
        {
            guard++;
            wait 0.05;
        }
        self clt_unlockspectate();
    }
    self.clt_drafting = undefined;
}

clt_ispassive( step )
{
    return step == "pistolmod" || step == "primarymod" || step == "blessing";
}

// Dead players choose for the next round while they wait.
clt_deathdraft()
{
    self endon( "disconnect" );
    wait 3;
    if ( isalive( self ) || level.gameended )
        return;
    // Who gets a blessing isn't known until this round is over.
    steps = clt_steps( game[ "roundsplayed" ] + 2 );
    if ( steps[ 0 ] == "blessing" )
        return;
    self clt_dodraft( game[ "roundsplayed" ] + 2, 0 );
}

clt_makeoffer( step )
{
    if ( step == "pistol" )
        return clt_three( level.clt_pistols, 1 );
    if ( step == "primary" )
        return clt_three( level.clt_gunlist, 1 );
    if ( step == "lethal" )
        return clt_three( level.clt_lethals, 1 );
    if ( step == "tactical" )
        return clt_three( level.clt_tacticals, 1 );
    if ( step == "perk" )
    {
        pool = [];
        for ( i = 0; i < level.clt_perklist.size; i++ )
        {
            if ( !isdefined( self.pers[ "clt_perks" ] ) || !clt_inarray( self.pers[ "clt_perks" ], level.clt_perklist[ i ] ) )
                pool[ pool.size ] = level.clt_perklist[ i ];
        }
        return clt_three( pool, 1 );
    }
    if ( step == "pistolatt" )
        return clt_three( self clt_attpool( "pistol" ), 1 );
    if ( step == "primaryatt" )
        return clt_three( self clt_attpool( "primary" ), 1 );
    slot = "primary";
    if ( step == "pistolmod" )
        slot = "pistol";
    offer = self clt_modoffer( slot );
    // Four lost rounds in a row: the last blessing is a legendary one.
    if ( offer.size && clt_losingstreak( self.pers[ "team" ], self.pers[ "clt_done" ] ) >= 4 )
    {
        legend = clt_shuffle( self clt_modpool( slot, level.clt_legendmods ) );
        if ( legend.size )
            offer[ offer.size - 1 ] = legend[ 0 ];
    }
    return offer;
}

// Did this team lose that round? In a draw both teams did.
clt_lostround( team, round )
{
    if ( !isdefined( game[ "clt_winner" + round ] ) )
        return 0;
    return game[ "clt_winner" + round ] != team;
}

// Rounds lost in a row, counting back from this one. A draw doesn't count
// as a loss and doesn't end the streak.
clt_losingstreak( team, round )
{
    n = 0;
    while ( round > 0 && clt_lostround( team, round ) )
    {
        if ( game[ "clt_winner" + round ] != "tie" )
            n++;
        round--;
    }
    return n;
}

clt_three( list, mix )
{
    if ( mix )
        list = clt_shuffle( list );
    out = [];
    for ( i = 0; i < list.size && i < 3; i++ )
        out[ i ] = list[ i ];
    return out;
}

// Attachments that still fit on this gun.
clt_attpool( slot )
{
    out = [];
    if ( !isdefined( self.pers[ "clt_" + slot ] ) )
        return out;
    base = self.pers[ "clt_" + slot ];
    have = strtok( self.pers[ "clt_" + slot + "atts" ], " " );
    all = clt_gunatts( base );
    for ( i = 0; i < all.size; i++ )
    {
        att = all[ i ];
        if ( clt_inarray( have, att ) || !isdefined( level.clt_info[ "att_" + att ] ) )
            continue;
        if ( clt_attclash( have, att ) )
            continue;
        test = have;
        test[ test.size ] = att;
        if ( clt_buildname( base, test ) == "" )
            continue;
        out[ out.size ] = att;
    }
    return out;
}

clt_attclash( have, att )
{
    for ( i = 0; i < have.size; i++ )
    {
        h = have[ i ];
        if ( clt_inarray( level.clt_optics, h ) && clt_inarray( level.clt_optics, att ) )
            return 1;
        if ( clt_pair( h, att, "dualclip", "extclip" ) || clt_pair( h, att, "silencer", "extbarrel" ) )
            return 1;
        if ( clt_pair( h, att, "sf", "rf" ) )
            return 1;
        if ( clt_pair( h, att, "mms", "fmj" ) )
            return 1;
    }
    return 0;
}

clt_pair( a, b, x, y )
{
    return ( a == x && b == y ) || ( a == y && b == x );
}

// Attachments that work on the custom guns ("" = not a custom gun).
clt_customatts( base )
{
    if ( base == "carcano_mp" )
        return "acog extbarrel fastads fmj silencer steadyaim vzoom";
    if ( base == "raygun_mp" )
        return "dualclip extbarrel extclip rf silencer steadyaim tacknife";
    if ( base == "m1911_mp" || base == "gyrojet_mp" )
        return "dualclip extbarrel extclip fmj silencer steadyaim";
    if ( base == "barrett_mp" )
        return "extbarrel fastads fmj silencer steadyaim swayreduc";
    if ( base == "olympia_mp" )
        return "dualclip extbarrel fastads longbreath silencer steadyaim";
    if ( base == "sawnoff_mp" )
        return "dualclip extbarrel fastads fastreload longbreath silencer steadyaim";
    if ( base == "win73_mp" )
        return "extbarrel fastads fmj silencer steadyaim vzoom";
    if ( base == "win97_mp" )
        return "extbarrel fastads fmj silencer steadyaim";
    if ( base == "python_mp" )
        return "dualclip extbarrel fmj mk silencer steadyaim";
    return "";
}

// Every attachment a gun can use, read from the game's own weapon table.
clt_gunatts( base )
{
    out = [];
    if ( clt_customatts( base ) != "" )
        return strtok( clt_customatts( base ), " " );
    ref = getsubstr( base, 0, base.size - 3 );
    if ( !isdefined( level.tbl_weaponids ) )
        return out;
    keys = getarraykeys( level.tbl_weaponids );
    for ( i = 0; i < keys.size; i++ )
    {
        entry = level.tbl_weaponids[ keys[ i ] ];
        if ( !isdefined( entry[ "reference" ] ) || entry[ "reference" ] != ref || !isdefined( entry[ "attachment" ] ) )
            continue;
        raw = strtok( entry[ "attachment" ], " " );
        for ( k = 0; k < raw.size; k++ )
        {
            if ( raw[ k ] == "" )
                continue;
            bits = strtok( raw[ k ], "_" );     // "extclip_sniper" -> "extclip"
            if ( !clt_inarray( out, bits[ 0 ] ) )
                out[ out.size ] = bits[ 0 ];
        }
        break;
    }
    return out;
}

// Full weapon name with these attachments, or "" if the game doesn't accept it.
clt_buildname( base, atts )
{
    if ( !atts.size )
        return base;
    if ( clt_customatts( base ) != "" )
        return base + clt_join( clt_sortby( atts, level.clt_attorder ) );
    name = base + clt_join( clt_sortby( atts, clt_gunatts( base ) ) );
    if ( name.size <= 48 && isweaponprimary( name ) )
        return name;
    name = base + clt_join( clt_sortby( atts, level.clt_attorder ) );
    if ( name.size <= 48 && isweaponprimary( name ) )
        return name;
    return "";
}

// Card 1: one good (often a weaker one). Card 2: one good (often a very good one) and one bad.
// Card 3: Skip for the top of the team, a neutral one for the middle,
//         a random one (maybe legendary) for the bottom.
clt_modoffer( slot )
{
    offer = [];
    if ( !isdefined( self.pers[ "clt_" + slot ] ) )
        return offer;
    good = clt_rarelast( clt_shuffle( self clt_modpool( slot, level.clt_goodmods ) ) );
    bad = clt_shuffle( self clt_modpool( slot, level.clt_badmods ) );
    neutral = clt_shuffle( self clt_modpool( slot, level.clt_neutralmods ) );
    nextneutral = 0;

    // A gun with 5 or more mods is full enough: card 1 becomes Skip.
    have = strtok( self.pers[ "clt_" + slot + "mods" ], " " );
    full = have.size >= 5;
    if ( full )
        offer[ offer.size ] = "skip";
    // Otherwise card 1 has a 30% chance to be two neutral mods instead of one good one.
    else if ( neutral.size >= 2 && randomint( 100 ) < 30 )
    {
        offer[ offer.size ] = neutral[ 0 ] + " " + neutral[ 1 ];
        nextneutral = 2;
    }
    else if ( good.size )
    {
        // 65% of the time one of the weaker good ones, because it comes without a bad one
        pick = good[ 0 ];
        weak = clt_shuffle( self clt_modpool( slot, level.clt_weakmods ) );
        if ( weak.size && randomint( 100 ) < 65 )
            pick = weak[ 0 ];
        offer[ offer.size ] = pick;
    }

    // Card 2: the good one is more often (65%) one of the strongest there are, to make up for the bad one.
    first = "";
    if ( offer.size )
        first = offer[ 0 ];
    best = clt_shuffle( self clt_modpool( slot, level.clt_bestmods ) );
    pick = "";
    if ( randomint( 100 ) < 65 )
        pick = clt_notthis( best, first );
    if ( pick == "" )
        pick = clt_notthis( good, first );
    if ( pick != "" && bad.size )
        offer[ offer.size ] = pick + " " + bad[ 0 ];

    place = self clt_place();
    third = "skip";
    if ( place == "bottom" )
        third = "random";
    else if ( place == "middle" && nextneutral < neutral.size )
        third = neutral[ nextneutral ];

    // Never two Skip cards: the second one turns into a random neutral mod
    // (or a random mod, if the gun already has every neutral one).
    if ( full && third == "skip" )
    {
        third = "random";
        if ( neutral.size )
            third = neutral[ 0 ];
    }
    offer[ offer.size ] = third;
    return offer;
}

// The first one in the list that isn't on the other card already.
clt_notthis( list, other )
{
    for ( i = 0; i < list.size; i++ )
        if ( list[ i ] != other )
            return list[ i ];
    return "";
}

// Uranium Tipped and Explosive Rounds show up less often: 60% of the time they
// go to the back of the line, where they only get used if nothing else is left.
clt_rarelast( list )
{
    front = [];
    back = [];
    for ( i = 0; i < list.size; i++ )
    {
        if ( ( list[ i ] == "uranium" || list[ i ] == "explosive" ) && randomint( 100 ) < 60 )
            back[ back.size ] = list[ i ];
        else
            front[ front.size ] = list[ i ];
    }
    for ( i = 0; i < back.size; i++ )
        front[ front.size ] = back[ i ];
    return front;
}

// Mods from this list that the gun doesn't have yet and can use.
clt_modpool( slot, list )
{
    have = strtok( self.pers[ "clt_" + slot + "mods" ], " " );
    base = self.pers[ "clt_" + slot ];
    out = [];
    for ( i = 0; i < list.size; i++ )
    {
        m = list[ i ];
        if ( clt_inarray( have, m ) )
            continue;
        if ( ( m == "vampire" || m == "reaping" ) && clt_inarray( have, "reaper" ) )
            continue;       // Reaper's Blessing is made of both
        if ( ( m == "choke" || m == "clean" ) && clt_inarray( have, "damascus" ) )
            continue;
        if ( ( m == "choke" || m == "stabilizer" ) && clt_inarray( have, "fixer" ) )
            continue;
        if ( m == "unpenetrating" && clt_headbonus( base ) <= 100 )
            continue;
        if ( m == "grippy" && base == "gyrojet_mp" )
            continue;       // it never kicks anyway
        if ( m == "cleanse" && !clt_countbad( have ) )
            continue;
        out[ out.size ] = m;
    }
    return out;
}

clt_countbad( have )
{
    n = 0;
    for ( i = 0; i < have.size; i++ )
        if ( clt_inarray( level.clt_badmods, have[ i ] ) )
            n++;
    return n;
}

// Where the player stands in their own team: "top", "middle" or "bottom".
clt_place()
{
    better = 0;
    worse = 0;
    for ( i = 0; i < level.players.size; i++ )
    {
        p = level.players[ i ];
        if ( p == self || !isdefined( p.pers[ "team" ] ) || p.pers[ "team" ] != self.pers[ "team" ] )
            continue;
        if ( p clt_points() > self clt_points() )
            better++;
        else if ( p clt_points() < self clt_points() )
            worse++;
    }
    if ( !better && worse )
        return "top";
    if ( better && !worse )
        return "bottom";
    return "middle";
}

clt_points()
{
    if ( !isdefined( self.pers[ "score" ] ) )
        return 0;
    return self.pers[ "score" ];
}

// ---------------------------------------------------------------- choosing by itself

// Guns are random. Everything else: whatever scores best.
clt_smartpick( step, offer )
{
    if ( step == "pistol" || step == "primary" )
        return randomint( offer.size );

    best = 0;
    bestscore = -1000;
    for ( i = 0; i < offer.size; i++ )
    {
        score = self clt_scorecard( step, offer[ i ] ) + randomfloat( 0.5 );
        if ( score > bestscore )
        {
            bestscore = score;
            best = i;
        }
    }
    return best;
}

clt_scorecard( step, card )
{
    if ( step == "pistolatt" || step == "primaryatt" )
    {
        score = level.clt_info[ "att_" + card ][ "score" ];
        kind = "";
        if ( step == "primaryatt" )
            kind = level.clt_info[ self.pers[ "clt_primary" ] ][ "desc" ];
        if ( kind == "Sniper rifle" && ( card == "dualclip" || card == "swayreduc" ) )
            score += 3;
        if ( kind == "Sniper rifle" && ( card == "steadyaim" || card == "acog" ) )
            score -= 2;
        if ( kind == "Shotgun" && ( card == "extbarrel" || card == "steadyaim" ) )
            score += 4;
        if ( kind == "Shotgun" && ( card == "mms" || card == "reflex" ) )
            score -= 4;
        if ( kind == "Light machine gun" && card == "extclip" )
            score -= 4;
        return score;
    }
    if ( step == "perk" )
        return level.clt_info[ "perk_" + card ][ "score" ];
    if ( step == "lethal" || step == "tactical" )
        return level.clt_info[ card ][ "score" ];

    if ( card == "skip" )
        return 0;
    if ( card == "random" )
        return 5;

    slot = "primary";
    if ( step == "pistolmod" )
        slot = "pistol";
    kind = level.clt_info[ self.pers[ "clt_" + slot ] ][ "desc" ];
    list = strtok( card, " " );
    score = 0;
    for ( i = 0; i < list.size; i++ )
    {
        m = list[ i ];
        score += level.clt_info[ "mod_" + m ][ "score" ];
        if ( m == "choke" && ( kind == "Sniper rifle" || kind == "Assault rifle" ) )
            score += 2;
        if ( m == "halfmag" && kind == "Light machine gun" )
            score += 4;         // still plenty of bullets left
        if ( m == "halfmag" && ( kind == "Sniper rifle" || kind == "Shotgun" ) )
            score -= 2;
        if ( m == "rusted" && kind == "Shotgun" )
            score += 3;
        if ( m == "uranium" && kind == "Submachine gun" )
            score += 2;
    }
    return score;
}

// Adds the chosen card to the player's gear.
clt_take( step, card )
{
    if ( step == "pistol" || step == "primary" )
    {
        self.pers[ "clt_" + step ] = card;
        self.pers[ "clt_" + step + "gun" ] = card;
    }
    else if ( step == "pistolatt" || step == "primaryatt" )
    {
        slot = getsubstr( step, 0, step.size - 3 );
        atts = strtok( self.pers[ "clt_" + slot + "atts" ], " " );
        atts[ atts.size ] = card;
        name = clt_buildname( self.pers[ "clt_" + slot ], atts );
        if ( name != "" )
        {
            self.pers[ "clt_" + slot + "gun" ] = name;
            self.pers[ "clt_" + slot + "atts" ] += " " + card;
        }
    }
    else if ( step == "perk" )
    {
        perks = [];
        if ( isdefined( self.pers[ "clt_perks" ] ) )
            perks = self.pers[ "clt_perks" ];
        perks[ perks.size ] = card;
        self.pers[ "clt_perks" ] = perks;
    }
    else if ( step == "lethal" || step == "tactical" )
        self.pers[ "clt_" + step ] = card;
    else if ( step == "pistolmod" )
        self clt_takemod( "pistol", card );
    else
        self clt_takemod( "primary", card );

    println( "CTD: " + self.name + " round " + ( self.pers[ "clt_done" ] + 1 ) + " " + step + " = " + card );
}

clt_takemod( slot, card )
{
    if ( card == "skip" )
        return;
    if ( card == "random" )
    {
        // 15% legendary, 55% good, 15% neutral, 15% bad
        roll = randomint( 100 );
        list = level.clt_badmods;
        if ( roll < 15 )
            list = level.clt_legendmods;
        else if ( roll < 70 )
            list = level.clt_goodmods;
        else if ( roll < 85 )
            list = level.clt_neutralmods;
        pool = self clt_modpool( slot, list );
        if ( !pool.size )
            pool = self clt_modpool( slot, level.clt_goodmods );
        if ( !pool.size )
            return;
        pool = clt_rarelast( clt_shuffle( pool ) );
        card = pool[ 0 ];
        self iprintlnbold( "You got: " + level.clt_info[ "mod_" + card ][ "name" ] + "^7!" );
    }
    key = "clt_" + slot + "mods";
    got = strtok( card, " " );
    for ( g = 0; g < got.size; g++ )
    {
        if ( got[ g ] != "cleanse" )
        {
            self.pers[ key ] += " " + got[ g ];
            continue;
        }
        list = strtok( self.pers[ key ], " " );
        left = 2;
        out = "";
        for ( i = 0; i < list.size; i++ )
        {
            if ( left && clt_inarray( level.clt_badmods, list[ i ] ) )
                left--;
            else
                out += " " + list[ i ];
        }
        self.pers[ key ] = out;
    }

    // Two mods that combine turn into one.
    recipes = level.clt_recipes;
    for ( r = 0; r < recipes.size; r++ )
    {
        part = strtok( recipes[ r ], " " );
        list = strtok( self.pers[ key ], " " );
        if ( !clt_inarray( list, part[ 0 ] ) || !clt_inarray( list, part[ 1 ] ) )
            continue;
        out = " " + part[ 2 ];
        for ( i = 0; i < list.size; i++ )
            if ( list[ i ] != part[ 0 ] && list[ i ] != part[ 1 ] )
                out += " " + list[ i ];
        self.pers[ key ] = out;
        self iprintlnbold( level.clt_info[ "mod_" + part[ 0 ] ][ "name" ] + " ^7+ " + level.clt_info[ "mod_" + part[ 1 ] ][ "name" ] + " ^7= " + level.clt_info[ "mod_" + part[ 2 ] ][ "name" ] + "^7!" );
    }
}

// ---------------------------------------------------------------- waiting for everybody

// Takes the place of the game's own countdown.
clt_prematch()
{
    level endon( "game_ended" );
    setmatchflag( "hud_hardcore", level.hardcoremode );
    level.graceperiod = 5;
    clt_lockteams();
    if ( !isdefined( level.clt_textmark ) )
        clt_textstart();

    while ( getnumconnectedplayers() < 1 )
        wait 0.05;
    visionsetnaked( getdvar( "mapname" ), 0 );

    round = game[ "roundsplayed" ] + 1;
    level.clt_deadline = gettime() + 30000;
    earliest = gettime() + 2000;
    if ( round == 1 )
        earliest = gettime() + 8000;        // let everybody load in

    text = createserverfontstring( "objective", 1.5 );
    text setpoint( "CENTER", "TOP", 0, 30 );
    text.hidewheninmenu = 1;
    steps = clt_steps( round );
    if ( steps[ 0 ] != "blessing" )
        text clt_settext( "Waiting for everyone to choose..." );
    else if ( isdefined( game[ "clt_winner" + ( round - 1 ) ] ) && game[ "clt_winner" + ( round - 1 ) ] == "tie" )
        text clt_settext( "It was a draw: both teams choose a blessing" );
    else
        text clt_settext( "The losing team is choosing a blessing..." );

    while ( gettime() < level.clt_deadline )
    {
        if ( gettime() >= earliest && !isdefined( level.clt_botswait ) && clt_everyoneready( round ) )
            break;
        wait 0.1;
    }

    // Out of time: whoever is still choosing gets the highlighted card.
    level.clt_holdover = 1;
    guard = 0;
    while ( !clt_everyoneready( round ) && guard < 20 )
    {
        guard++;
        wait 0.05;
    }

    text clt_settext( "ROUND " + round );
    count = createserverfontstring( "big", 2.2 );
    count setpoint( "CENTER", "CENTER", 0, -60 );
    count.color = ( 1, 1, 0 );
    count.hidewheninmenu = 1;
    for ( i = 3; i > 0; i-- )
    {
        count setvalue( i );
        for ( k = 0; k < level.players.size; k++ )
            level.players[ k ] playlocalsound( "uin_start_count_down" );
        wait 1;
    }
    count destroy();
    text destroy();

    level.inprematchperiod = 0;
    println( "CTD: round " + round + " starts" );
    for ( i = 0; i < level.players.size; i++ )
    {
        level.players[ i ] clt_fillguns();
        level.players[ i ] freeze_player_controls( 0 );
        level.players[ i ] enableweapons();
        level.players[ i ] thread clt_ammocheck();
    }
}

// Nobody starts a round with an empty gun: every gun gets a full magazine and full reserves.
clt_fillguns()
{
    if ( !isalive( self ) )
        return;
    guns = self getweaponslistprimaries();
    for ( i = 0; i < guns.size; i++ )
    {
        if ( guns[ i ] == "knife_mp" || guns[ i ] == "none" )
            continue;
        clip = self getweaponammoclip( guns[ i ] );
        stock = self getweaponammostock( guns[ i ] );
        full = weaponclipsize( guns[ i ] );
        if ( clip < full )
            self setweaponammoclip( guns[ i ], full );
        if ( !stock )
            self givemaxammo( guns[ i ] );
        if ( !clip || !stock )
            println( "CTD: " + self.name + " had " + clip + "/" + stock + " in " + guns[ i ] + ", now " + self getweaponammoclip( guns[ i ] ) + "/" + self getweaponammostock( guns[ i ] ) );
    }
}

// The same once more right after the start, for a gun that still turned out empty.
clt_ammocheck()
{
    self endon( "disconnect" );
    self endon( "death" );
    level endon( "game_ended" );
    self endon( "weapon_fired" );
    wait 0.5;
    gun = self getcurrentweapon();
    if ( gun != "none" && gun != "knife_mp" && !self getweaponammoclip( gun ) && !self getweaponammostock( gun ) )
    {
        println( "CTD: " + self.name + " started with nothing in " + gun );
        self clt_fillguns();
    }
}

// Nobody changes team during a match. Bots ask for a team a second time right
// after joining, and moving one that has already spawned costs it its only life.
clt_lockteams()
{
    level.allow_teamchange = "0";
    setdvar( "ui_allow_teamchange", "0" );
}

// Anyone who dies before the round has started gets their life back.
clt_holdrespawn()
{
    self endon( "disconnect" );
    level endon( "game_ended" );
    tries = 0;
    while ( level.inprematchperiod && tries < 5 )
    {
        tries++;
        wait 1;
        if ( isalive( self ) )
            return;
        if ( !level.inprematchperiod || !isdefined( self.pers[ "team" ] ) || !isdefined( level.teams[ self.pers[ "team" ] ] ) )
            continue;
        println( "CTD: " + self.name + " died before the round, respawning" );
        self.pers[ "lives" ] = level.numlives;
        self.waitingtospawn = 0;
        self thread [[ level.spawnclient ]]();
    }
}

clt_everyoneready( round )
{
    for ( i = 0; i < level.players.size; i++ )
    {
        p = level.players[ i ];
        if ( !isdefined( p.pers[ "team" ] ) || ( p.pers[ "team" ] != "allies" && p.pers[ "team" ] != "axis" ) )
            continue;
        if ( !isdefined( p.pers[ "clt_token" ] ) || p.pers[ "clt_token" ] != game[ "clt_token" ] )
            return 0;
        // still waiting for them to come back to life
        if ( !isalive( p ) && level.inprematchperiod && gettime() < level.clt_deadline - 15000 )
            return 0;
        if ( p.pers[ "clt_done" ] < round || isdefined( p.clt_drafting ) )
            return 0;
    }
    return 1;
}

// ---------------------------------------------------------------- pick screen
//   Keyboard:   A / D to move, Space to select
//   Controller: D-pad left / right (or left stick) to move, A / X (jump) to select
// Returns the card number, or -1 if the round ended first.

clt_pickscreen( step, offer, live )
{
    self clt_clearhud();
    self.clt_hud = [];
    ismod = clt_ispassive( step );

    dark = 0.5;
    if ( live )
        dark = 0.75;
    self clt_box( 0, 0, 900, 500, ( 0, 0, 0 ), dark, 1 );
    self clt_label( clt_steptitle( step ), 0, -130, 2, ( 1, 0.6, 0.1 ), 6 );
    clock = self clt_label( "", 0, -103, 1.4, ( 1, 1, 1 ), 6 );
    if ( !live )
        clock clt_settext( "For next round. Take your time!" );

    gap = 188;
    edge = self clt_box( 0, 10, 180, 166, ( 1, 0.85, 0.1 ), 1, 2 );
    for ( i = 0; i < offer.size; i++ )
    {
        x = int( ( i - ( offer.size - 1 ) / 2 ) * gap );
        self clt_box( x, 10, 174, 160, ( 0.1, 0.11, 0.13 ), 1, 3 );
        if ( ismod )
            self clt_modcard( offer[ i ], x );
        else
            self clt_iconcard( step, offer[ i ], x );
    }

    // Modifiers get a tooltip under the cards: what the outlined card really does.
    tips = [];
    keysy = 125;
    if ( ismod )
    {
        // BO2 only draws about 30 pieces of HUD at once, so this uses as few as it can:
        // one box, one text with up to three lines, and three names.
        self clt_box( 0, 132, 560, 58, ( 0.05, 0.05, 0.07 ), 1, 3 );
        tips[ 3 ] = self clt_label( "", -138, 132, 1.2, ( 1, 1, 1 ), 6 );
        tips[ 3 ].alignx = "left";
        tips[ 3 ].aligny = "top";
        for ( i = 0; i < 3; i++ )
        {
            tips[ i ] = self clt_elem( -272, 132, 6 );
            tips[ i ].alignx = "left";
            tips[ i ].color = ( 1, 1, 1 );
            tips[ i ].alpha = 0;
        }
        keysy = 186;
    }

    // How to use it.
    e = self clt_label( "Keyboard:   ^3A ^7/ ^3D^7  Move      ^3SPACE^7  Select\nController:   ^3D-PAD^7  Move      ^3A ^7/ ^3X^7  Select", 0, keysy - 18, 1.3, ( 1, 1, 1 ), 6 );
    e.aligny = "top";

    startangles = undefined;
    if ( live )
    {
        // Hold the player in place while the buttons are used for the cards.
        startangles = self getplayerangles();
        if ( !isdefined( self.clt_anchor ) )
            self.clt_anchor = spawn( "script_origin", self.origin );
        self linkto( self.clt_anchor );
        self disableweapons();
        self freezecontrols( 0 );
        self enableinvulnerability();
    }

    current = int( offer.size / 2 );
    clt_highlight( edge, current, offer.size, gap );
    combo = undefined;
    if ( ismod )
    {
        clt_showtip( tips, offer[ current ] );
        combo = self clt_combowindow( step, offer );
        clt_showcombo( combo, current );
    }
    // Buttons already held down when the screen opens don't count.
    moveheld = 1;
    selectheld = 1;
    result = -1;
    shown = -1;
    nextmove = 0;
    opened = gettime();
    how = "round ended";
    self.clt_cmdmove = 0;
    self.clt_cmdselect = 0;

    while ( !level.gameended )
    {
        if ( live && isdefined( level.clt_deadline ) )
        {
            left = int( ( level.clt_deadline - gettime() ) / 1000 ) + 1;
            if ( left < 1 )
                left = 1;
            if ( left != shown )
            {
                clock setvalue( left );
                shown = left;
            }
        }
        if ( live && ( isdefined( level.clt_holdover ) || !isalive( self ) ) )
        {
            how = "ran out of time";
            result = current;
            break;
        }

        if ( !live )
            self clt_lockspectate();

        // Two ways of reading the buttons, because the game doesn't report held
        // buttons in every state (dead, held in place). A press seen by both
        // only counts once.
        move = 0;
        poll = self clt_movebutton();
        if ( poll == 0 )
            moveheld = 0;
        else if ( !moveheld )
        {
            moveheld = 1;
            move = poll;
        }
        if ( self.clt_cmdmove != 0 )
            move = self.clt_cmdmove;
        self.clt_cmdmove = 0;

        if ( move != 0 && gettime() >= nextmove )
        {
            nextmove = gettime() + 150;
            println( "CTD: " + self.name + " moves " + move + " live " + live + " held-buttons " + poll );
            current += move;
            if ( current < 0 )
                current = offer.size - 1;
            if ( current >= offer.size )
                current = 0;
            clt_highlight( edge, current, offer.size, gap );
            if ( ismod )
            {
                clt_showtip( tips, offer[ current ] );
                clt_showcombo( combo, current );
            }
            self playlocalsound( "uin_start_count_down" );
        }

        picked = self.clt_cmdselect;
        self.clt_cmdselect = 0;
        // Backup, only until the key itself has been heard once. A key that stays
        // held from the last screen can look like a new press here.
        if ( !self jumpbuttonpressed() )
            selectheld = 0;
        else if ( !selectheld && !isdefined( self.clt_keyheard ) )
            picked = 1;
        if ( picked && gettime() >= opened + 300 )
        {
            how = "pressed select";
            result = current;
            break;
        }
        wait 0.05;
    }

    println( "CTD: " + self.name + " " + step + ": " + how + " after " + ( gettime() - opened ) + " ms, live " + live );
    self clt_clearhud();
    if ( live )
    {
        self setplayerangles( startangles );
        self unlink();
        if ( isdefined( self.clt_anchor ) )
            self.clt_anchor delete();
        self disableinvulnerability();
        if ( level.inprematchperiod )
            self freezecontrols( 1 );
        else if ( !level.gameended )
            self enableweapons();
    }
    return result;
}

clt_iconcard( step, card, x )
{
    key = card;
    if ( step == "pistolatt" || step == "primaryatt" )
        key = "att_" + card;
    if ( step == "perk" )
        key = "perk_" + card;
    info = level.clt_info[ key ];

    w = 64;
    if ( step == "pistol" || step == "primary" )
        w = 128;
    icon = self clt_box( x, -18, w, 64, ( 1, 1, 1 ), 1, 4 );
    icon setshader( info[ "icon" ], w, 64 );
    text = info[ "name" ];
    if ( info[ "desc" ] != "" )
        text += "\n^7" + info[ "desc" ];
    e = self clt_label( text, x, 30, 1.25, ( 1, 0.85, 0.4 ), 6 );
    e.aligny = "top";
}

// A mod's name in its own font, centered on x.
clt_modname( mod, x, y )
{
    info = level.clt_info[ "mod_" + mod ];
    if ( !isdefined( info[ "pic" ] ) )
    {
        self clt_label( info[ "name" ], x, y, 1.7, ( 1, 1, 1 ), 6 );
        return;
    }
    e = self clt_elem( x - int( info[ "wide" ] * 160 / 1024 ), y, 6 );
    e.alignx = "left";
    e.color = ( 1, 1, 1 );
    e.alpha = 1;
    e setshader( info[ "pic" ], 160, 20 );
}

// Fills the tooltip: one line for each modifier on the card.
clt_showtip( tips, card )
{
    lines = [];
    pics = [];
    plain = [];
    if ( card == "skip" )
        lines[ 0 ] = "Nothing changes. Your gun stays exactly as it is.";
    else if ( card == "random" )
    {
        lines[ 0 ] = "You get one random modifier:";
        lines[ 1 ] = "^7Out of 100:   ^3Legendary 15^7   ^2Good 55^7   ^5Neutral 15^7   ^1Bad 15";
    }
    else
    {
        list = strtok( card, " " );
        for ( i = 0; i < list.size; i++ )
        {
            info = level.clt_info[ "mod_" + list[ i ] ];
            lines[ i ] = info[ "tip" ];
            if ( isdefined( info[ "pic" ] ) )
                pics[ i ] = info[ "pic" ];
            else
                plain[ i ] = info[ "name" ];
        }
    }

    // tips 0-2 = names: a picture, or normal text for neutral mods (they have no font).
    // tips 3 = the explanations, one line each. A line is 14.4 high at this size.
    text = lines[ 0 ];
    for ( i = 1; i < lines.size; i++ )
        text += "\n" + lines[ i ];
    top = 132 - lines.size * 7.2;
    tips[ 3 ].y = int( top );
    tips[ 3 ] clt_settext( text );
    for ( i = 0; i < 3; i++ )
    {
        name = tips[ i ];
        name.alpha = 0;
        if ( i >= lines.size )
            continue;
        name.y = int( top + 7.2 + i * 14.4 );
        if ( isdefined( pics[ i ] ) )
        {
            name.clt_text = undefined;      // no longer text
            name setshader( pics[ i ], 128, 16 );
            name.alpha = 1;
        }
        else if ( isdefined( plain[ i ] ) )
        {
            name.fontscale = 1.3;
            name clt_settext( plain[ i ] );
            name.alpha = 1;
        }
    }
}

clt_modcard( card, x )
{
    if ( card == "skip" )
    {
        self clt_label( "SKIP", x, 10, 1.8, ( 1, 1, 1 ), 6 );
        return;
    }
    if ( card == "random" )
    {
        self clt_label( "RANDOM", x, 10, 1.8, ( 1, 0.85, 0.2 ), 6 );
        return;
    }
    // Just the names: the tooltip under the cards explains them.
    list = strtok( card, " " );
    for ( i = 0; i < list.size; i++ )
        self clt_modname( list[ i ], x, 10 + int( ( i - ( list.size - 1 ) / 2 ) * 44 ) );
}

// While a dead player is choosing, the camera stays on one living teammate, so
// the card buttons can't also switch who they're watching.
clt_lockspectate()
{
    if ( isalive( self ) || self.sessionstate != "spectator" || isdefined( self.killcam ) || level.gameended )
        return;     // the killcam has its own camera: leave it alone

    if ( isdefined( self.clt_watched ) && isalive( self.clt_watched ) )
    {
        self.spectatorclient = self.clt_watched getentitynumber();
        return;
    }
    self.clt_watched = undefined;
    list = clt_alive( self.pers[ "team" ] );
    if ( !list.size )
    {
        self.spectatorclient = -1;
        return;
    }
    self.clt_watched = list[ randomint( list.size ) ];
    self.spectatorclient = self.clt_watched getentitynumber();
}

clt_unlockspectate()
{
    if ( !isdefined( self.clt_watched ) )
        return;
    self.clt_watched = undefined;
    if ( !isalive( self ) && self.sessionstate == "spectator" && !isdefined( self.killcam ) )
        self.spectatorclient = -1;
}

// Listens for the key commands themselves. This also works while dead.
clt_inputsetup()
{
    self.clt_cmdmove = 0;
    self.clt_cmdselect = 0;
    self notifyonplayercommand( "clt_left", "+moveleft" );
    self notifyonplayercommand( "clt_left", "+actionslot 3" );
    self notifyonplayercommand( "clt_right", "+moveright" );
    self notifyonplayercommand( "clt_right", "+actionslot 4" );
    self notifyonplayercommand( "clt_select", "+gostand" );
    self thread clt_inputmove( "clt_left", -1 );
    self thread clt_inputmove( "clt_right", 1 );
    self thread clt_inputselect();
    self thread clt_tabinfo();
}

// Hold TAB (the scoreboard button) to see everything you've drafted.
clt_tabinfo()
{
    self endon( "disconnect" );
    self notifyonplayercommand( "clt_tab_down", "+scores" );
    self notifyonplayercommand( "clt_tab_up", "-scores" );
    for ( ;; )
    {
        self waittill( "clt_tab_down" );
        self clt_tabshow();
        self clt_sidenames();
        self waittill_any( "clt_tab_up", "death", "clt_tab_down" );
        self clt_hidepics();
    }
}

clt_tabshow()
{
    self clt_checkpers();
    self clt_tabgun( "primary", "^3Primary: ^7" );
    self clt_tabgun( "pistol", "^3Pistol: ^7" );

    names = [];
    if ( isdefined( self.pers[ "clt_perks" ] ) )
        for ( i = 0; i < self.pers[ "clt_perks" ].size; i++ )
            names[ i ] = level.clt_info[ "perk_" + self.pers[ "clt_perks" ][ i ] ][ "name" ];
    if ( names.size )
        self iprintln( "^5Perks: ^7" + clt_list( names ) );

    names = [];
    if ( isdefined( self.pers[ "clt_lethal" ] ) )
        names[ names.size ] = level.clt_info[ self.pers[ "clt_lethal" ] ][ "name" ];
    if ( isdefined( self.pers[ "clt_tactical" ] ) )
        names[ names.size ] = level.clt_info[ self.pers[ "clt_tactical" ] ][ "name" ];
    if ( names.size )
        self iprintln( "^5Equipment: ^7" + clt_list( names ) );
}

// One line for a gun: its name, its attachments, then its mods in their colors.
clt_tabgun( slot, title )
{
    if ( !isdefined( self.pers[ "clt_" + slot ] ) )
        return;
    names = [];
    atts = strtok( self.pers[ "clt_" + slot + "atts" ], " " );
    for ( i = 0; i < atts.size; i++ )
        names[ names.size ] = level.clt_info[ "att_" + atts[ i ] ][ "name" ];
    mods = strtok( self.pers[ "clt_" + slot + "mods" ], " " );
    for ( i = 0; i < mods.size; i++ )
        names[ names.size ] = level.clt_info[ "mod_" + mods[ i ] ][ "name" ];
    text = title + level.clt_info[ self.pers[ "clt_" + slot ] ][ "name" ];
    if ( names.size )
        text += " ^7+ " + clt_list( names );
    self iprintln( text );
}

clt_list( names )
{
    text = names[ 0 ];
    for ( i = 1; i < names.size; i++ )
        text += "^7, " + names[ i ];
    return text;
}

clt_inputmove( note, dir )
{
    self endon( "disconnect" );
    for ( ;; )
    {
        self waittill( note );
        self.clt_cmdmove = dir;
    }
}

clt_inputselect()
{
    self endon( "disconnect" );
    last = 0;
    for ( ;; )
    {
        self waittill( "clt_select" );
        self.clt_keyheard = 1;
        // One press picks one card: repeats from a held key are ignored.
        if ( gettime() - last > 200 )
            self.clt_cmdselect = 1;
        last = gettime();
    }
}

// -1 = left, 1 = right, 0 = nothing pressed.
clt_movebutton()
{
    if ( self actionslotthreebuttonpressed() )
        return -1;
    if ( self actionslotfourbuttonpressed() )
        return 1;
    move = self getnormalizedmovement();   // A / D and the left stick
    if ( isdefined( move ) )
    {
        if ( move[ 1 ] < -0.5 )
            return -1;
        if ( move[ 1 ] > 0.5 )
            return 1;
    }
    return 0;
}

clt_highlight( edge, current, count, gap )
{
    edge.x = int( ( current - ( count - 1 ) / 2 ) * gap );
}

// ---- COMBO WINDOW ----
// Which combination would this card finish on the gun? undefined = none.
clt_findcombo( have, card )
{
    if ( card == "skip" || card == "random" )
        return undefined;
    list = strtok( have + " " + card, " " );
    for ( i = 0; i < level.clt_recipes.size; i++ )
    {
        part = strtok( level.clt_recipes[ i ], " " );
        if ( clt_inarray( list, part[ 0 ] ) && clt_inarray( list, part[ 1 ] ) )
            return part;
    }
    return undefined;
}

// On the far right, only when one of the cards would finish a combination.
clt_combowindow( step, offer )
{
    slot = "primary";
    if ( step == "pistolmod" )
        slot = "pistol";
    have = self.pers[ "clt_" + slot + "mods" ];
    combo = spawnstruct();
    combo.found = [];
    combo.first = -1;
    for ( i = 0; i < offer.size; i++ )
    {
        part = clt_findcombo( have, offer[ i ] );
        if ( !isdefined( part ) )
            continue;
        combo.found[ i ] = part;
        if ( combo.first < 0 )
            combo.first = i;
    }
    if ( combo.first < 0 )
        return undefined;

    // three pieces: the box, all the text, and the picture of the result
    combo.box = self clt_box( 354, 10, 138, 166, ( 0.05, 0.05, 0.07 ), 1, 3 );
    combo.text = self clt_label( "", 292, -62, 1.2, ( 1, 1, 1 ), 6 );
    combo.text.alignx = "left";
    combo.text.aligny = "top";
    combo.pic = self clt_elem( 292, 6, 6 );
    combo.pic.alignx = "left";
    combo.pic.color = ( 1, 1, 1 );
    combo.pic.alpha = 1;
    return combo;
}

// The outlined card's combination, or else the first card that has one.
clt_showcombo( combo, current )
{
    if ( !isdefined( combo ) )
        return;
    card = current;
    if ( !isdefined( combo.found[ card ] ) )
        card = combo.first;
    part = combo.found[ card ];
    head = "^3COMBO: ^2this card!";
    combo.box.color = ( 0.2, 0.15, 0.02 );
    if ( card != current )
    {
        head = "^3COMBO: ^7card " + ( card + 1 );
        combo.box.color = ( 0.05, 0.05, 0.07 );
    }
    info = level.clt_info[ "mod_" + part[ 2 ] ];
    // the two empty lines are where the picture goes
    combo.text clt_settext( head + "\n" + level.clt_info[ "mod_" + part[ 0 ] ][ "name" ] + "\n^7+ " + level.clt_info[ "mod_" + part[ 1 ] ][ "name" ] + "\n^7=\n \n \n" + info[ "window" ] );
    combo.pic setshader( info[ "pic" ], 128, 16 );
}

// ---------------------------------------------------------------- small helpers

clt_inarray( list, value )
{
    for ( i = 0; i < list.size; i++ )
        if ( list[ i ] == value )
            return 1;
    return 0;
}

clt_shuffle( list )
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

clt_sortby( picks, order )
{
    out = [];
    for ( i = 0; i < order.size; i++ )
        if ( clt_inarray( picks, order[ i ] ) )
            out[ out.size ] = order[ i ];
    return out;
}

clt_join( list )
{
    text = "";
    for ( i = 0; i < list.size; i++ )
        text += "+" + list[ i ];
    return text;
}

clt_clearhud()
{
    if ( !isdefined( self.clt_hud ) )
        return;
    for ( i = 0; i < self.clt_hud.size; i++ )
    {
        if ( isdefined( self.clt_hud[ i ] ) )
            self.clt_hud[ i ] destroy();
    }
    self.clt_hud = [];
}

clt_elem( x, y, sort )
{
    e = newclienthudelem( self );
    e.horzalign = "center";
    e.vertalign = "middle";
    e.alignx = "center";
    e.aligny = "middle";
    e.x = x;
    e.y = y;
    e.sort = 2000 + sort;
    e.foreground = 1;
    e.archived = 0;
    e.hidewheninmenu = 1;
    self.clt_hud[ self.clt_hud.size ] = e;
    return e;
}

clt_box( x, y, w, h, color, alpha, sort )
{
    e = self clt_elem( x, y, sort );
    e.color = color;
    e.alpha = alpha;
    e setshader( "white", w, h );
    return e;
}

clt_label( text, x, y, scale, color, sort )
{
    e = self clt_elem( x, y, sort );
    e.fontscale = scale;
    e.color = color;
    e.alpha = 1;
    if ( text != "" )
        e clt_settext( text );
    return e;
}

// ---------------------------------------------------------------- text budget
// BO2 remembers every different text it has shown and stops the match when that
// list is full ("G_FindConfigstringIndex: overflow"). So all of this mode's text
// goes through clt_settext, which empties our part of the list before it's full.

// Marks where our texts begin. Called once per round, after the game has loaded its own.
clt_textstart()
{
    level.clt_textelems = [];
    level.clt_strings = [];
    level.clt_textmax = 45;
    level.clt_textmark = createserverfontstring( "default", 1 );
    level.clt_textmark settext( "CTDMARK" );
    level.clt_textmark.alpha = 0;
    // forgets everything that was shown in earlier rounds
    level.clt_textmark clearalltextafterhudelem();
}

clt_settext( text )
{
    if ( !isdefined( level.clt_textmark ) )
        clt_textstart();

    self.clt_text = text;
    if ( !isdefined( self.clt_listed ) )
    {
        self.clt_listed = 1;
        level.clt_textelems[ level.clt_textelems.size ] = self;
    }
    if ( !clt_inarray( level.clt_strings, text ) )
    {
        if ( level.clt_strings.size >= level.clt_textmax )
            clt_textclear();
        if ( !clt_inarray( level.clt_strings, text ) )
            level.clt_strings[ level.clt_strings.size ] = text;
    }
    self settext( text );
}

// Empties the list, then puts back the texts that are still on somebody's screen.
clt_textclear()
{
    level.clt_textmark clearalltextafterhudelem();
    level.clt_strings = [];
    live = [];
    for ( i = 0; i < level.clt_textelems.size; i++ )
    {
        e = level.clt_textelems[ i ];
        if ( !isdefined( e ) || !isdefined( e.clt_text ) )
            continue;
        live[ live.size ] = e;
        e settext( e.clt_text );
        if ( !clt_inarray( level.clt_strings, e.clt_text ) )
            level.clt_strings[ level.clt_strings.size ] = e.clt_text;
    }
    level.clt_textelems = live;
    level.clt_textmax = 45;
    if ( level.clt_strings.size + 15 > level.clt_textmax )
        level.clt_textmax = level.clt_strings.size + 15;
    println( "CTD: text list emptied, " + level.clt_strings.size + " still shown" );
}

// ---------------------------------------------------------------- rounds

clt_endround( winner, reason )
{
    if ( isdefined( level.clt_roundover ) )
        return;
    level.clt_roundover = 1;

    if ( winner != "tie" )
        maps\mp\gametypes\_globallogic_score::giveteamscoreforobjective_delaypostprocessing( winner, 1 );
    game[ "clt_winner" + ( game[ "roundsplayed" ] + 1 ) ] = winner;
    println( "CTD: round over, winner " + winner );
    thread maps\mp\gametypes\_globallogic::endgame( winner, reason );
}

clt_deadevent( team )
{
    if ( team == "all" )
    {
        clt_endround( "tie", game[ "strings" ][ "round_draw" ] );
        return;
    }
    if ( !isdefined( level.teams[ team ] ) )
        return;
    clt_endround( getotherteam( team ), game[ "strings" ][ team + "_eliminated" ] );
}

// ---------------------------------------------------------------- time ran out
// No draw: the clock stops and roulette wheels keep rolling until one team is out.

clt_timelimit()
{
    if ( isdefined( level.clt_overtime ) )
        return;
    level.clt_overtime = 1;
    level.timelimitoverride = 1;   // the game stops checking the clock
    setgameendtime( 0 );
    println( "CTD: time ran out, rolling wheels" );
    level thread clt_wheels();
}

clt_wheels()
{
    level endon( "game_ended" );

    iprintlnbold( "^3TIME'S UP! ^7Roulette wheels until one team is left!" );
    wait 2;

    rest = 8;
    for ( ;; )
    {
        event = clt_rollevent();
        if ( event == "" )
        {
            // Everything is on already. BOOM can come back once it fits again.
            wait 2;
            continue;
        }
        clt_spinwheel( event );
        println( "CTD: wheel landed on " + event );
        level thread clt_runevent( event );

        // Spins come a little faster each time.
        wait rest;
        if ( rest > 4 )
            rest--;
    }
}

// Events stay on until the round is over, so they pile up.
clt_events()
{
    return strtok( "Leave A Gift|Staminup|Headshot223|Watch The Skies|Rocket Rifle|One Shot|Lightning Rounds|Unlimited Lethals|Damn Its Got Some Kick!|Elasticity|Ice Rink|Marked|BOOM|Sticks and Stones", "|" );
}

clt_eventdesc( event )
{
    if ( event == "Leave A Gift" )
        return "When you die, you drop a live grenade!";
    if ( event == "Staminup" )
        return "Run forever without getting tired!";
    if ( event == "Headshot223" )
        return "Only headshots hurt! Knives and explosions still work.";
    if ( event == "Watch The Skies" )
        return "Bombs keep falling on both teams!";
    if ( event == "Rocket Rifle" )
        return "Every shot also fires a rocket!";
    if ( event == "One Shot" )
        return "Every bullet kills in one hit!";
    if ( event == "Lightning Rounds" )
        return "Hitting someone zaps their teammates nearby!";
    if ( event == "Unlimited Lethals" )
        return "Throw a lethal and you get a new one!";
    if ( event == "Damn Its Got Some Kick!" )
        return "Guns kick 10 times harder!";
    if ( event == "Elasticity" )
        return "Bodies go flying!";
    if ( event == "Ice Rink" )
        return "The floor turns to ice!";
    if ( event == "Marked" )
        return "Everyone is on the map!";
    if ( event == "Sticks and Stones" )
        return "No spare ammo! Everyone gets 2 tomahawks.";
    return "";
}

clt_eventon( event )
{
    return isdefined( level.clt_on ) && isdefined( level.clt_on[ event ] );
}

clt_rollevent()
{
    all = clt_events();
    red = clt_alive( "allies" );
    blue = clt_alive( "axis" );
    pool = [];
    for ( i = 0; i < all.size; i++ )
    {
        event = all[ i ];
        if ( clt_eventon( event ) )
            continue;
        // BOOM never decides the round by itself.
        if ( event == "BOOM" && ( red.size < 2 || blue.size < 2 ) )
            continue;
        // these two both use the lethal slot
        if ( event == "Sticks and Stones" && clt_eventon( "Unlimited Lethals" ) )
            continue;
        if ( event == "Unlimited Lethals" && clt_eventon( "Sticks and Stones" ) )
            continue;
        pool[ pool.size ] = event;
    }
    if ( !pool.size )
        return "";
    return pool[ randomint( pool.size ) ];
}

clt_alive( team )
{
    list = [];
    for ( i = 0; i < level.players.size; i++ )
    {
        p = level.players[ i ];
        if ( isalive( p ) && isdefined( p.team ) && p.team == team )
            list[ list.size ] = p;
    }
    return list;
}

clt_spinwheel( result )
{
    if ( !isdefined( level.clt_wheeltext ) )
    {
        level.clt_wheeltext = createserverfontstring( "objective", 2 );
        level.clt_wheeltext setpoint( "CENTER", "TOP", 0, 60 );
        level.clt_wheeltext.sort = 1500;
        level.clt_wheeltext.hidewheninmenu = 1;
    }
    level notify( "clt_hidewheel" );
    level.clt_wheeltext.alpha = 1;
    level.clt_wheeltext.color = ( 1, 1, 1 );

    all = clt_events();
    n = randomint( all.size );
    for ( i = 0; i < 12; i++ )
    {
        level.clt_wheeltext clt_settext( all[ n ] );
        n = ( n + 1 ) % all.size;
        for ( k = 0; k < level.players.size; k++ )
            level.players[ k ] playlocalsound( "uin_start_count_down" );
        wait ( 0.1 + i * 0.03 );
    }
    level.clt_wheeltext clt_settext( result );
    level.clt_wheeltext.color = ( 1, 0.85, 0.1 );
    level thread clt_hidewheel();
}

clt_hidewheel()
{
    level endon( "game_ended" );
    level endon( "clt_hidewheel" );
    wait 3;
    level.clt_wheeltext.alpha = 0;
}

clt_runevent( event )
{
    level endon( "game_ended" );

    if ( event == "BOOM" )
    {
        clt_boomevent();
        return;
    }

    if ( !isdefined( level.clt_on ) )
        level.clt_on = [];
    level.clt_on[ event ] = 1;
    iprintlnbold( clt_eventdesc( event ) );

    if ( event == "Rocket Rifle" )
    {
        for ( i = 0; i < level.players.size; i++ )
            level.players[ i ] thread clt_rocketshots();
    }
    else if ( event == "Watch The Skies" )
    {
        for ( ;; )
        {
            clt_bomb( "allies" );
            clt_bomb( "axis" );
            wait 6;
        }
    }
    else if ( event == "Staminup" )
    {
        for ( i = 0; i < level.players.size; i++ )
            level.players[ i ] setperk( "specialty_unlimitedsprint" );
    }
    else if ( event == "Unlimited Lethals" )
    {
        for ( i = 0; i < level.players.size; i++ )
            level.players[ i ] thread clt_newlethals();
    }
    else if ( event == "Elasticity" )
        clt_ragdollhook();
    else if ( event == "Ice Rink" )
        clt_setfriction( 0.8 );         // normal is 5.5
    else if ( event == "Marked" )
        clt_markall();
    else if ( event == "Sticks and Stones" )
    {
        for ( i = 0; i < level.players.size; i++ )
        {
            if ( isalive( level.players[ i ] ) )
                level.players[ i ] clt_givelethal( "hatchet_mp", 2 );
        }
        for ( ;; )
        {
            for ( i = 0; i < level.players.size; i++ )
            {
                if ( isalive( level.players[ i ] ) )
                    level.players[ i ] clt_emptyreserves();
            }
            wait 0.25;
        }
    }
}

clt_boomevent()
{
    list = clt_alive( "allies" );
    if ( randomint( 2 ) )
        list = clt_alive( "axis" );
    if ( !list.size )
        return;
    victim = list[ randomint( list.size ) ];
    iprintlnbold( "^1BOOM: ^7" + victim.name + " explodes!" );
    wait 1;
    if ( !isdefined( victim ) || !isalive( victim ) )
        return;
    victim magicgrenadetype( "frag_grenade_mp", victim.origin + ( 0, 0, 20 ), ( 0, 0, 0 ), 0.05 );
    wait 0.15;
    if ( isdefined( victim ) && isalive( victim ) )
        victim dodamage( victim.health + 1000, victim.origin );
}

clt_setfriction( value )
{
    setdvar( "friction", value );
    for ( i = 0; i < level.players.size; i++ )
        level.players[ i ] setclientdvar( "friction", value );
}

// Puts one lethal in the player's hands and takes away any other.
clt_givelethal( item, count )
{
    for ( i = 0; i < level.clt_lethals.size; i++ )
    {
        if ( self hasweapon( level.clt_lethals[ i ] ) )
            self takeweapon( level.clt_lethals[ i ] );
    }
    self enableoffhandweapons();
    self giveweapon( item );
    self setoffhandprimaryclass( item );
    self givestartammo( item );
    self setweaponammoclip( item, count );
    if ( self getweaponammostock( item ) < 1 )
        self setweaponammostock( item, count );
}

clt_newlethals()
{
    self notify( "clt_newlethals" );
    self endon( "clt_newlethals" );
    self endon( "disconnect" );
    self endon( "death" );
    level endon( "game_ended" );

    if ( !isalive( self ) )
        return;
    for ( ;; )
    {
        // no Dynamite or C4 in this event: the blasts are too big to hand out nonstop
        pick = level.clt_lethals[ randomint( level.clt_lethals.size ) ];
        while ( pick == "dynamite_mp" || pick == "satchel_charge_mp" )
            pick = level.clt_lethals[ randomint( level.clt_lethals.size ) ];
        self clt_givelethal( pick, 1 );
        for ( ;; )
        {
            self waittill( "grenade_fire", grenade, weapname );
            if ( isdefined( weapname ) && clt_inarray( level.clt_lethals, weapname ) )
                break;
        }
        wait 0.5;
    }
}

clt_emptyreserves()
{
    guns = self getweaponslistprimaries();
    for ( i = 0; i < guns.size; i++ )
        self setweaponammostock( guns[ i ], 0 );
}

// Lightning Rounds: zaps the teammates standing near whoever got hit.
clt_zap( attacker )
{
    if ( isdefined( level.clt_nextzap ) && gettime() < level.clt_nextzap )
        return;
    level.clt_nextzap = gettime() + 100;
    center = self.origin;
    list = clt_alive( self.team );
    for ( i = 0; i < list.size; i++ )
    {
        p = list[ i ];
        if ( p == self || distance( p.origin, center ) > 250 )
            continue;
        p shellshock( "flashbang", 0.5 );
        p dodamage( 35, center, attacker );
    }
}

clt_rocketshots()
{
    self notify( "clt_rocketshots" );
    self endon( "clt_rocketshots" );
    self endon( "disconnect" );
    self endon( "death" );
    level endon( "game_ended" );

    for ( ;; )
    {
        self waittill( "weapon_fired" );
        // at most 4 a second for each player, or fast guns would flood the game
        if ( isdefined( self.clt_nextrocket ) && gettime() < self.clt_nextrocket )
            continue;
        self.clt_nextrocket = gettime() + 250;
        eye = self geteye();
        fwd = anglestoforward( self getplayerangles() );
        magicbullet( "usrpg_mp", eye + fwd * 60, eye + fwd * 6000, self );
    }
}

// Drops a rocket near a random living player, after a short warning on the map.
clt_bomb( team )
{
    list = clt_alive( team );
    if ( !list.size )
        return;
    p = list[ randomint( list.size ) ];
    spot = p.origin + ( randomintrange( -250, 250 ), randomintrange( -250, 250 ), 0 );
    level thread clt_dropbomb( spot );
}

clt_dropbomb( spot )
{
    level endon( "game_ended" );
    wait 1.5;
    up = bullettrace( spot + ( 0, 0, 40 ), spot + ( 0, 0, 2000 ), 0, undefined );
    magicbullet( "usrpg_mp", up[ "position" ] - ( 0, 0, 10 ), spot );
}

// Shows every living player on everybody's map.
clt_markall()
{
    level endon( "game_ended" );
    id = 31;
    for ( i = 0; i < level.players.size && id > 15; i++ )
    {
        p = level.players[ i ];
        if ( !isalive( p ) )
            continue;
        p thread clt_markone( id );
        id--;
    }
}

clt_markone( id )
{
    objective_delete( id );
    objective_add( id, "active", self.origin );
    objective_icon( id, "compass_waypoint_kill" );
    objective_state( id, "active" );
    objective_onentity( id, self );
    self waittill_any( "death", "disconnect" );
    objective_delete( id );
}

// ---------------------------------------------------------------- modifiers at work

// The mods on the gun the player is holding, with a space on both sides.
clt_heldmods()
{
    if ( !isdefined( self.pers[ "clt_token" ] ) )
        return " ";
    held = strtok( self getcurrentweapon(), "+" );
    if ( !held.size )
        return " ";
    if ( held[ 0 ] == "sawnoffbayo_mp" )
        held[ 0 ] = "sawnoff_mp";      // the Bayonet is its own copy of the gun
    if ( held[ 0 ] == "pythonfan_mp" )
        held[ 0 ] = "python_mp";       // and so is Fan Fire
    if ( isdefined( self.pers[ "clt_primary" ] ) && held[ 0 ] == self.pers[ "clt_primary" ] )
        return " " + self.pers[ "clt_primarymods" ] + " ";
    if ( isdefined( self.pers[ "clt_pistol" ] ) && ( held[ 0 ] == self.pers[ "clt_pistol" ] || held[ 0 ] == "duelist_mp" ) )
        return " " + self.pers[ "clt_pistolmods" ] + " ";
    return " ";
}

clt_has( mods, name )
{
    return issubstr( mods, " " + name + " " );
}

clt_isbullet( smeansofdeath )
{
    return isdefined( smeansofdeath ) && ( issubstr( smeansofdeath, "BULLET" ) || smeansofdeath == "MOD_HEAD_SHOT" );
}

// The Ray Gun fires energy bolts, not bullets, but its mods should still work.
clt_israyshot( sweapon, smeansofdeath )
{
    return isdefined( sweapon ) && isdefined( smeansofdeath ) && issubstr( sweapon, "raygun" ) && issubstr( smeansofdeath, "PROJECTILE" );
}

clt_isgyrojet( weapon )
{
    return isdefined( weapon ) && issubstr( weapon, "gyrojet_mp" );
}

// The Gyrojet's tiny rockets speed up as they fly: weak up close, strongest far away.
//   under 30 feet     10 damage
//   30 to 150 feet    climbs from 10 to 65
//   150 to 165 feet   65 damage (Long Barrel: up to 200 feet)
//   after that        falls to 20 over the next 165 feet
// 12 units = 1 foot. Headshots do 1.5x and walls still slow the shot down.
clt_gyrojetdamage( idamage, dist, head, sweapon )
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
clt_nofalloff( idamage, sweapon, head )
{
    parts = strtok( sweapon, "+" );
    base = strtok( parts[ 0 ], "_" );
    // the Duelist's left hand holds a Python
    if ( base[ 0 ] == "pythonfan" || issubstr( parts[ 0 ], "duelist_lh" ) )
        base[ 0 ] = "python";
    h = 1;
    if ( head )
        h = clt_headbonus( base[ 0 ] + "_mp" ) / 100;
    guns = strtok( "an94 40 24|870mcs 50 10|barrett 125 95|beretta93r 45 19|carcano 55 50|duelist 48 10|evoskorpion 33 18|fiveseven 55 19|fnp45 55 19|hamr 40 24|hk416 33 22|insas 40 18|judge 30 5|kard 45 19|ksg 200 45|lsat 40 24|m1911 45 25|mk48 45 30|mp7 33 18|olympia 50 15|pdw57 35 18|python 80 40|qbb95 35 20|qcw05 33 18|sa58 55 40|saiga12 30 6|saritch 50 40|sawnoff 48 10|sawnoffbayo 48 10|scar 40 24|sig556 40 24|srm1216 25 6|tar21 40 24|type95 33 22|vector 33 18|win73 70 50|win97 42 12|xm8 35 24", "|" );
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

clt_headbonus( base )
{
    if ( base == "pythonfan_mp" || base == "duelist_lh_mp" )
        base = "python_mp";
    if ( clt_inarray( strtok( "fiveseven_mp fnp45_mp", " " ), base ) )
        return 140;
    if ( clt_inarray( strtok( "ksg_mp svu_mp m1911_mp python_mp gyrojet_mp barrett_mp win73_mp", " " ), base ) )
        return 150;
    if ( clt_inarray( strtok( "mp7_mp pdw57_mp vector_mp insas_mp qcw05_mp peacekeeper_mp hk416_mp", " " ), base ) )
        return 110;
    if ( clt_inarray( strtok( "tar21_mp sig556_mp sa58_mp scar_mp saritch_mp an94_mp mk48_mp hamr_mp lsat_mp", " " ), base ) )
        return 120;
    if ( clt_inarray( strtok( "dsr50_mp as50_mp ballista_mp", " " ), base ) )
        return 133;
    if ( base == "carcano_mp" )
        return 192;
    return 100;
}

clt_playerdamage( einflictor, eattacker, idamage, idflags, smeansofdeath, sweapon, vpoint, vdir, shitloc, psoffsettime, boneindex )
{
    if ( isdefined( eattacker ) && isplayer( eattacker ) && eattacker != self && eattacker.team != self.team && ( clt_isbullet( smeansofdeath ) || clt_israyshot( sweapon, smeansofdeath ) ) )
    {
        // Headshot223 (roulette wheel)
        head = smeansofdeath == "MOD_HEAD_SHOT" || ( isdefined( shitloc ) && ( shitloc == "head" || shitloc == "helmet" ) );
        if ( clt_eventon( "Headshot223" ) && !head && clt_isbullet( smeansofdeath ) )
            return;

        mods = eattacker clt_heldmods();

        // Rocket Shots: only the rockets hurt.
        if ( clt_has( mods, "rockets" ) )
            return;

        if ( clt_has( mods, "knockback" ) )
        {
            self.clt_knocktime = gettime();
            clt_ragdollhook();
        }

        // Gyrojet: more damage the farther the rocket flies.
        if ( clt_isgyrojet( sweapon ) )
            {
            dist = distance( eattacker.origin, self.origin );
            if ( dist > 1980 && clt_has( mods, "fixer" ) )
                dist = 1980;    // 165 feet: it never gets past its best range
            idamage = clt_gyrojetdamage( idamage, dist, head, sweapon );
        }

        // Range Fixer: no damage drop-off.
        if ( isdefined( sweapon ) && clt_has( mods, "fixer" ) )
            idamage = clt_nofalloff( idamage, sweapon, head );

        if ( clt_has( mods, "unpenetrating" ) && isdefined( shitloc ) && ( shitloc == "head" || shitloc == "helmet" ) && isdefined( sweapon ) )
        {
            parts = strtok( sweapon, "+" );
            idamage = idamage * 100 / clt_headbonus( parts[ 0 ] );
        }

        dist = distance( eattacker.origin, self.origin );
        if ( dist > 600 )
        {
            most = 1.35;
            if ( clt_has( mods, "damascus" ) )
                most = 1.5;
            if ( most > 1.4 || clt_has( mods, "choke" ) || clt_has( mods, "fixer" ) )
            {
                boost = 1 + ( dist - 600 ) / 3000;
                if ( boost > most )
                    boost = most;
                idamage = idamage * boost;
            }
            if ( clt_has( mods, "rusted" ) )
                idamage = idamage * 0.9;
        }
        if ( clt_has( mods, "damascus" ) )
            idamage = idamage * 1.2;
        else if ( clt_has( mods, "clean" ) )
            idamage = idamage * 1.1;
        if ( clt_has( mods, "blood" ) )
            idamage = idamage * 1.35;
        if ( clt_has( mods, "rubber" ) )
            idamage = idamage * 0.75;

        idamage = int( idamage + 0.5 );
        if ( idamage < 1 )
            idamage = 1;

        // Reaper's Blessing: 1 more damage for every kill it got this match.
        if ( isdefined( eattacker.pers[ "clt_souldamage" ] ) )
            idamage += eattacker.pers[ "clt_souldamage" ];

        // One Shot (roulette wheel): any bullet kills.
        if ( clt_eventon( "One Shot" ) )
            idamage = self.maxhealth + 1000;

        if ( ( clt_has( mods, "vampire" ) || clt_has( mods, "reaper" ) ) && isalive( eattacker ) )
        {
            heal = idamage;
            if ( heal > self.health )
                heal = self.health;
            if ( heal < 15 )
                heal = 15;
            cap = int( eattacker.maxhealth * 1.5 );
            if ( eattacker.health < cap )
            {
                eattacker.health += heal;
                if ( eattacker.health > cap )
                    eattacker.health = cap;
            }
        }

        if ( clt_has( mods, "uranium" ) )
            self thread clt_poison( eattacker, sweapon );
        if ( clt_eventon( "Lightning Rounds" ) )
            self thread clt_zap( eattacker );
    }

    self [[ level.clt_origdamage ]]( einflictor, eattacker, idamage, idflags, smeansofdeath, sweapon, vpoint, vdir, shitloc, psoffsettime, boneindex );
}

// Uranium Tipped: 1 damage a second for 10 seconds, for every hit.
clt_poison( attacker, weapon )
{
    self endon( "disconnect" );
    self endon( "death" );
    level endon( "game_ended" );
    for ( i = 0; i < 10; i++ )
    {
        wait 1;
        if ( !isalive( self ) || !isdefined( attacker ) )
            return;
        self dodamage( 1, self.origin, attacker, attacker, "none", "MOD_UNKNOWN", 0, weapon );
    }
}

clt_ragdollhook()
{
    if ( isdefined( level.clt_raghooked ) )
        return;
    level.clt_raghooked = 1;
    level.clt_prevragdoll = level.ragdoll_override;
    level.ragdoll_override = ::clt_ragdoll;
}

clt_ragdoll( idamage, smeansofdeath, sweapon, shitloc, vdir, vattackerorigin, deathanimduration, einflictor, ragdoll_jib, body )
{
    // the map's own ragdoll handling goes first
    if ( isdefined( level.clt_prevragdoll ) && self [[ level.clt_prevragdoll ]]( idamage, smeansofdeath, sweapon, shitloc, vdir, vattackerorigin, deathanimduration, einflictor, ragdoll_jib, body ) )
        return 1;
    knock = isdefined( self.clt_knocktime ) && gettime() - self.clt_knocktime < 300;
    if ( !isdefined( body ) || ( !knock && !clt_eventon( "Elasticity" ) ) )
        return 0;
    dir = ( randomfloatrange( -1, 1 ), randomfloatrange( -1, 1 ), 0 );
    if ( isdefined( vdir ) && lengthsquared( vdir ) > 0 )
        dir = vdir;
    dir = vectornormalize( ( dir[ 0 ], dir[ 1 ], 0 ) );
    power = randomintrange( 450, 650 );
    body startragdoll();
    body launchragdoll( ( dir[ 0 ] * power, dir[ 1 ] * power, randomintrange( 150, 250 ) ) );
    return 0;
}

clt_killed( einflictor, attacker, idamage, smeansofdeath, sweapon, vdir, shitloc, psoffsettime, deathanimduration )
{
    if ( level.inprematchperiod )
    {
        self thread clt_holdrespawn();
        return;
    }
    self thread clt_deathdraft();

    if ( clt_eventon( "Leave A Gift" ) )
        self magicgrenadetype( "frag_grenade_mp", self.origin + ( 0, 0, 20 ), ( 0, 0, 0 ), 2 );

    // Soul Reaping: +50 max health for the rest of the match.
    if ( !isdefined( attacker ) || !isplayer( attacker ) || attacker == self || attacker.team == self.team || !isalive( attacker ) )
        return;
    if ( !isdefined( smeansofdeath ) || smeansofdeath == "MOD_MELEE" )
        return;
    reaper = clt_has( attacker clt_heldmods(), "reaper" );
    if ( !reaper && !clt_has( attacker clt_heldmods(), "reaping" ) )
        return;
    add = 50;
    if ( reaper )
    {
        add = 75;
        if ( !isdefined( attacker.pers[ "clt_souldamage" ] ) )
            attacker.pers[ "clt_souldamage" ] = 0;
        attacker.pers[ "clt_souldamage" ]++;
    }
    if ( !isdefined( attacker.pers[ "clt_souls" ] ) )
        attacker.pers[ "clt_souls" ] = 0;
    attacker.pers[ "clt_souls" ] += add;
    attacker.maxhealth += add;
    attacker.health += add;
    attacker notify( "end_healthregen" );
    attacker thread maps\mp\gametypes\_healthoverlay::playerhealthregen();
    if ( reaper )
        attacker iprintlnbold( "^6Reaper's Blessing: ^7+75 max health, +" + attacker.pers[ "clt_souldamage" ] + " damage" );
    else
        attacker iprintlnbold( "^3Soul Reaping: ^7+50 max health! (now " + attacker.maxhealth + ")" );
}

// Everything that happens on each shot.
clt_firewatch()
{
    self endon( "disconnect" );
    level endon( "game_ended" );
    for ( ;; )
    {
        self waittill( "weapon_fired" );
        nokick = clt_isgyrojet( self getcurrentweapon() );      // the Gyrojet never kicks
        if ( !nokick && clt_eventon( "Damn Its Got Some Kick!" ) )
        {
            ang = self getplayerangles();
            self setplayerangles( ang + ( 0 - ( 2.5 + randomfloat( 3.0 ) ), randomfloatrange( -1.8, 1.8 ), 0 ) );
        }
        mods = self clt_heldmods();
        if ( mods == " " || mods == "  " )
            continue;

        if ( clt_has( mods, "blood" ) && self.health > 1 )
            self.health -= 1;

        if ( clt_has( mods, "grippy" ) )
            self thread clt_grippykick( self getplayerangles() );

        if ( clt_has( mods, "loud" ) )
        {
            self playsound( "wpn_ballista_fire_npc" );
            ang = self getplayerangles();
            if ( !nokick )
                self setplayerangles( ang + ( 0 - ( 1.2 + randomfloat( 1.5 ) ), randomfloatrange( -1.0, 1.0 ), 0 ) );
        }

        if ( clt_has( mods, "homing" ) || clt_has( mods, "rockets" ) || clt_has( mods, "tribarrel" ) )
            self clt_legendshot( mods );

        if ( clt_has( mods, "explosive" ) )
        {
            eye = self geteye();
            trace = bullettrace( eye, eye + anglestoforward( self getplayerangles() ) * 8000, 1, self );
            hit = trace[ "position" ];
            if ( distance( hit, self.origin ) > 120 )
            {
                radiusdamage( hit, 110, 55, 15, self, "MOD_GRENADE_SPLASH", self getcurrentweapon() );
                playfx( level.clt_fx_boom, hit );
            }
        }
    }
}

// Grippy: gives back a quarter of the upward kick after each shot.
clt_grippykick( before )
{
    self endon( "disconnect" );
    self endon( "death" );
    wait 0.1;
    after = self getplayerangles();
    dp = angleclamp180( after[ 0 ] - before[ 0 ] );
    if ( dp >= 0 || dp < -6 )
        return;
    self setplayerangles( after - ( dp * 0.25, 0, 0 ) );
}

clt_legendshot( mods )
{
    weapon = self getcurrentweapon();
    if ( weapon == "none" )
        return;
    eye = self geteye();
    angles = self getplayerangles();
    aim = eye + anglestoforward( angles ) * 8000;
    found = 0;

    if ( clt_has( mods, "homing" ) )
    {
        target = self clt_homingtarget();
        if ( isdefined( target ) )
        {
            aim = target;
            found = 1;
        }
    }

    if ( clt_has( mods, "rockets" ) )
    {
        // at most 4 rockets a second for each player
        if ( isdefined( self.clt_nextrocket ) && gettime() < self.clt_nextrocket )
            return;
        self.clt_nextrocket = gettime() + 250;
        magicbullet( "usrpg_mp", eye + vectornormalize( aim - eye ) * 60, aim, self );
        return;
    }

    if ( found )
        magicbullet( weapon, eye + vectornormalize( aim - eye ) * 40, aim, self );
    if ( clt_has( mods, "tribarrel" ) )
    {
        self clt_shoot( weapon, angles + ( 0, 7, 0 ) );
        self clt_shoot( weapon, angles - ( 0, 7, 0 ) );
    }
}

clt_shoot( weapon, angles )
{
    eye = self geteye();
    fwd = anglestoforward( angles );
    magicbullet( weapon, eye + fwd * 40, eye + fwd * 8000, self );
}

// The visible enemy closest to the crosshair.
clt_homingtarget()
{
    eye = self geteye();
    fwd = anglestoforward( self getplayerangles() );
    best = 0.94;
    found = undefined;
    for ( i = 0; i < level.players.size; i++ )
    {
        p = level.players[ i ];
        if ( p == self || !isalive( p ) || p.team == self.team )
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

// ---- Mag Of Holding: 25 percent more bullets in a magazine.
// The game never lets a magazine go above its real size. So the extra bullets are kept here, and
// while there are any, a shot takes one of them instead of one from the magazine.
clt_holdsize( weapon, mods )
{
    size = weaponclipsize( weapon );
    if ( clt_has( mods, "halfmag" ) )
        size = int( max( 1, int( size / 2 ) ) );
    return size;
}

clt_holdshots()
{
    self endon( "disconnect" );
    level endon( "game_ended" );
    for ( ;; )
    {
        self waittill( "weapon_fired", weapon );
        if ( !isdefined( weapon ) )
            weapon = self getcurrentweapon();
        if ( !isdefined( self.clt_extra ) || !isdefined( self.clt_extra[ weapon ] ) || self.clt_extra[ weapon ] < 1 )
            continue;
        if ( !clt_has( self clt_heldmods(), "holding" ) )
            continue;
        self.clt_extra[ weapon ]--;
        self setweaponammoclip( weapon, self getweaponammoclip( weapon ) + 1 );
    }
}

clt_holdwatch()
{
    self endon( "disconnect" );
    level endon( "game_ended" );
    self thread clt_holdshots();
    self.clt_extra = [];
    before = [];
    old = 0;
    text = undefined;
    for ( ;; )
    {
        wait 0.1;
        show = 0;
        if ( !isalive( self ) )
        {
            self.clt_extra = [];        // a new life starts with full ones
            before = [];
        }
        else
        {
            mods = self clt_heldmods();
            held = self getcurrentweapon();
            if ( held != "none" && clt_has( mods, "holding" ) )
            {
                guns = [];
                guns[ 0 ] = held;
                if ( getsubstr( held, 0, 10 ) == "duelist_mp" )
                    guns[ 1 ] = "duelist_lh_mp";
                for ( i = 0; i < guns.size; i++ )
                {
                    gun = guns[ i ];
                    size = clt_holdsize( gun, mods );
                    most = int( max( 1, int( size * 0.25 + 0.5 ) ) );
                    clip = self getweaponammoclip( gun );
                    if ( !isdefined( self.clt_extra[ gun ] ) )
                        self.clt_extra[ gun ] = most;
                    else if ( isdefined( before[ gun ] ) && before[ gun ] < size && clip >= size && !level.inprematchperiod )
                    {
                        // just reloaded: the extra ones come out of the reserves too
                        add = most - self.clt_extra[ gun ];
                        stock = self getweaponammostock( gun );
                        if ( add > stock )
                            add = stock;
                        if ( add > 0 )
                        {
                            self.clt_extra[ gun ] += add;
                            self setweaponammostock( gun, stock - add );
                        }
                    }
                    before[ gun ] = clip;
                    show += self.clt_extra[ gun ];
                }
            }
        }
        if ( show == old || self istestclient() )
            continue;
        old = show;
        if ( !isdefined( text ) )
        {
            text = self createfontstring( "objective", 1.5 );
            text.horzalign = "user_right";
            text.vertalign = "user_bottom";
            text.alignx = "right";
            text.aligny = "bottom";
            text.x = -14;
            text.y = -92;
            text.color = ( 1, 0.8, 0.3 );
            text.hidewheninmenu = 1;
        }
        text.alpha = show > 0;
        text settext( "+" + show );
    }
}

// Mods that work while the gun is in your hands.
clt_modwatch()
{
    self endon( "disconnect" );
    level endon( "game_ended" );
    last = "";
    self.clt_gave = [];
    self.clt_speed = 1;
    for ( ;; )
    {
        wait 0.1;
        if ( !isalive( self ) || level.inprematchperiod )
        {
            last = "";
            continue;
        }
        mods = self clt_heldmods();
        weapon = self getcurrentweapon();

        self clt_modperk( clt_has( mods, "stabilizer" ) || clt_has( mods, "fixer" ), "specialty_deadshot" );
        self clt_modperk( clt_has( mods, "fastmag" ), "specialty_fastreload" );

        speed = 1;
        if ( self clt_hasperk( "speedster" ) )
            speed = 1.5;
        if ( clt_has( mods, "heavy" ) )
            speed = speed * 0.75;
        if ( speed != self.clt_speed )
        {
            self.clt_speed = speed;
            self setmovespeedscale( speed );
        }

        if ( weapon != last && weapon != "none" )
        {
            if ( last != "" && clt_has( mods, "slippery" ) )
            {
                self disableweapons();
                wait 0.2;
                self enableweapons();
            }
            last = weapon;
        }

        if ( clt_has( mods, "halfmag" ) && !self isreloading() )
        {
            cap = int( weaponclipsize( weapon ) / 2 );
            if ( cap < 1 )
                cap = 1;
            clip = self getweaponammoclip( weapon );
            if ( clip > cap )
            {
                self setweaponammoclip( weapon, cap );
                self setweaponammostock( weapon, self getweaponammostock( weapon ) + clip - cap );
            }
            // the Python in a Duelist's left hand has half a cylinder too
            if ( getsubstr( weapon, 0, 10 ) == "duelist_mp" && self getweaponammoclip( "duelist_lh_mp" ) > 3 )
                self setweaponammoclip( "duelist_lh_mp", 3 );
        }
    }
}

// While TAB is held: the mods on the gun in your hands, in their own fonts, on the
// left side of the screen. They never show by themselves.
clt_sidenames()
{
    if ( !isalive( self ) )
        return;
    pics = [];
    list = strtok( self clt_heldmods(), " " );
    for ( i = 0; i < list.size && pics.size < 8; i++ )
        if ( isdefined( level.clt_info[ "mod_" + list[ i ] ][ "pic" ] ) )
            pics[ pics.size ] = level.clt_info[ "mod_" + list[ i ] ][ "pic" ];
    if ( pics.size )
        self clt_showpics( pics );
}

clt_showpics( pics )
{
    self clt_hidepics();
    for ( i = 0; i < pics.size; i++ )
    {
        pic = newclienthudelem( self );
        pic.horzalign = "left";
        pic.vertalign = "middle";
        pic.alignx = "left";
        pic.aligny = "middle";
        pic.x = 12;
        pic.y = -60 + i * 16;
        pic.alpha = 1;
        pic.archived = 0;
        pic.hidewheninmenu = 0;     // the scoreboard is open while these show
        pic.foreground = 1;
        pic.sort = 3000;
        pic setshader( pics[ i ], 120, 15 );
        self.clt_pics[ i ] = pic;
    }
}

clt_hidepics()
{
    if ( isdefined( self.clt_pics ) )
        for ( i = 0; i < self.clt_pics.size; i++ )
            if ( isdefined( self.clt_pics[ i ] ) )
                self.clt_pics[ i ] destroy();
    self.clt_pics = [];
}

clt_modperk( want, perk )
{
    if ( want && !isdefined( self.clt_gave[ perk ] ) )
    {
        self setperk( perk );
        self.clt_gave[ perk ] = 1;
    }
    else if ( !want && isdefined( self.clt_gave[ perk ] ) )
    {
        self unsetperk( perk );
        self.clt_gave[ perk ] = undefined;
    }
}

clt_roundswitch()
{
    level.halftimetype = "halftime";
    game[ "switchedsides" ] = !game[ "switchedsides" ];
}

// ---------------------------------------------------------------- test helper

// Fills the match with bots so one person can test, before the first round.
// seta cdraft_bots 6 = fill up to 6 players in total, 0 = no bots.
// seta cdraft_botdiff 1 = bot difficulty: 0 easy, 1 normal, 2 hard, 3 veteran.
clt_testbots()
{
    level endon( "game_ended" );

    if ( getdvar( "cdraft_bots" ) == "" )
        setdvar( "cdraft_bots", "6" );
    want = getdvarint( "cdraft_bots" );
    if ( want <= 0 )
        return;
    // This mode has its own bot difficulty. Gun Game's (cgg_botdiff) would
    // otherwise still be set from the last match.
    if ( getdvar( "cdraft_botdiff" ) == "" )
        setdvar( "cdraft_botdiff", "1" );
    diff = getdvarint( "cdraft_botdiff" );
    if ( diff < 0 || diff > 3 )
        diff = 1;
    setdvar( "bot_difficulty", diff );
    level.bot_difficulty = undefined;       // forget the one that was already read
    maps\mp\bots\_bot::bot_set_difficulty();
    if ( isdefined( game[ "clt_botsdone" ] ) )
        return;

    level.clt_botswait = 1;     // the round doesn't start without them
    while ( !level.players.size )
        wait 0.5;
    wait 2;
    clt_lockteams();

    fails = 0;
    while ( level.players.size < want && level.inprematchperiod )
    {
        if ( maps\mp\bots\_bot::spawn_bot( "autoassign" ) )
        {
            fails = 0;
            wait 0.3;
            continue;
        }
        fails++;
        println( "CTD: a bot could not join, try " + fails );
        // The first map after starting BO2 refuses bots. Loading the round once
        // more fixes that. Choices already made are kept.
        if ( fails >= 4 )
        {
            if ( !isdefined( game[ "clt_reloaded" ] ) && clt_botcount() == 0 && game[ "roundsplayed" ] == 0 )
            {
                game[ "clt_reloaded" ] = 1;
                println( "CTD: reloading the round so bots can join" );
                map_restart( 1 );
                return;
            }
            break;
        }
        wait 1;
    }

    if ( clt_botcount() || level.players.size >= want )
        game[ "clt_botsdone" ] = 1;
    println( "CTD: " + clt_botcount() + " bots, " + level.players.size + " players in total" );
    wait 1.5;
    clt_teambots();
    level.clt_botswait = undefined;
}

clt_botcount()
{
    n = 0;
    for ( i = 0; i < level.players.size; i++ )
        if ( level.players[ i ] istestclient() )
            n++;
    return n;
}

// A bot that didn't get a team joins the smaller one.
clt_teambots()
{
    for ( i = 0; i < level.players.size; i++ )
    {
        p = level.players[ i ];
        if ( !p istestclient() )
            continue;
        if ( isdefined( p.pers[ "team" ] ) && ( p.pers[ "team" ] == "allies" || p.pers[ "team" ] == "axis" ) )
            continue;
        red = clt_teamsize( "allies" );
        blue = clt_teamsize( "axis" );
        team = "allies";
        if ( red > blue )
            team = "axis";
        println( "CTD: " + p.name + " had no team, joins " + team );
        p [[ level.teammenu ]]( team );
    }
}

clt_teamsize( team )
{
    n = 0;
    for ( i = 0; i < level.players.size; i++ )
        if ( isdefined( level.players[ i ].pers[ "team" ] ) && level.players[ i ].pers[ "team" ] == team )
            n++;
    return n;
}

// ---------------------------------------------------------------- custom guns
// The parts of the custom guns that need script, the same as in Chaos Gun Game.

// Carcano: one clip loads all 6 rounds.
clt_carcanoclip()
{
    self endon( "disconnect" );
    level endon( "game_ended" );
    last = -1;
    lastweapon = "";
    for ( ;; )
    {
        wait 0.05;
        weapon = self getcurrentweapon();
        if ( !isalive( self ) || !issubstr( weapon, "carcano_mp" ) )
        {
            last = -1;
            wait 0.25;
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

// Olympia with Fast Mag or Double Trigger: both shells go in together.
clt_olympiareload()
{
    self endon( "disconnect" );
    level endon( "game_ended" );
    last = -1;
    lastweapon = "";
    for ( ;; )
    {
        wait 0.05;
        weapon = self getcurrentweapon();
        if ( !isalive( self ) || ( !issubstr( weapon, "olympia_mp" ) && !issubstr( weapon, "sawnoff" ) ) || ( !issubstr( weapon, "dualclip" ) && !( issubstr( weapon, "longbreath" ) && issubstr( weapon, "olympia" ) ) ) )
        {
            last = -1;
            wait 0.25;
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

clt_customshots()
{
    self endon( "disconnect" );
    level endon( "game_ended" );
    for ( ;; )
    {
        self waittill( "weapon_fired", weapon );
        if ( !isdefined( weapon ) )
            continue;
        if ( issubstr( weapon, "carcano_mp" ) && self getweaponammoclip( weapon ) == 0 )
            self thread clt_carcanoping();
        if ( issubstr( weapon, "olympia_mp" ) && issubstr( weapon, "longbreath" ) && self getweaponammoclip( weapon ) > 0 )
            self clt_secondbarrel( weapon );
        if ( issubstr( weapon, "sawnoff" ) && issubstr( weapon, "+longbreath" ) && self getweaponammoclip( weapon ) > 0 )
            self clt_bothbarrels( weapon );
    }
}

clt_carcanoping()
{
    self endon( "disconnect" );
    wait 0.55;
    self playsound( "fly_carcano_clip_ping" );
}

// Double Trigger: the second barrel fires with the first.
clt_secondbarrel( weapon )
{
    self setweaponammoclip( weapon, 0 );
    angles = self getplayerangles();
    fwd = anglestoforward( angles );
    right = anglestoright( angles );
    up = anglestoup( angles );
    start = self geteye() - up * 2.5 + fwd * 20;
    spread = 5.5;
    inner = 0.25;
    if ( self playerads() > 0.5 )
    {
        spread = 4;
        inner = 0;
    }
    for ( i = 0; i < 8; i++ )
    {
        a = randomfloat( 360 );
        r = tan( spread ) * sqrt( randomfloatrange( inner, 1 ) );
        dir = fwd + right * ( cos( a ) * r ) + up * ( sin( a ) * r );
        magicbullet( weapon, start, start + vectornormalize( dir ) * 4000, self );
    }
    self playsound( "wpn_870mcs_fire_npc" );
    self setplayerangles( angles + ( 0 - ( 3 + randomfloat( 2 ) ), randomfloatrange( -1.5, 1.5 ), 0 ) );
    earthquake( 0.25, 0.3, self.origin, 100 );
}

clt_fanfire()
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

// Sawn-Off + Double Trigger: one pull fires both barrels. The attachment squeezes the
// first barrel's pellets together, and the second barrel sweeps left and right: a wide, flat line.
clt_bothbarrels( weapon )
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
clt_bayonet()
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
