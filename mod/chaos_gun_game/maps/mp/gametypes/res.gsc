// Cops and Robbers TDM - test build 0.2
// Normal Team Deathmatch, but everybody plays a Cops n Robbers class instead of their own.
// (The short code is "res" because BO2 already ships settings for that unused name.)
// Settings, typed in the console before a match:
//   seta cnr_bots 12      fill the match up to this many players with bots (0 = no bots)
//   seta cnr_botdiff 1    0 easy, 1 normal, 2 hard, 3 veteran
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
    registerscorelimit( 0, 50000 );
    registerroundlimit( 0, 10 );
    registerroundwinlimit( 0, 10 );
    registernumlives( 0, 100 );
    maps\mp\gametypes\_globallogic::registerfriendlyfiredelay( level.gametype, 15, 0, 1440 );
    level.teamscoreperkill = getgametypesetting( "teamScorePerKill" );
    level.teambased = 1;
    level.overrideteamscore = 1;
    level.onstartgametype = ::res_startgametype;
    level.onspawnplayer = ::res_spawnplayer;
    level.onspawnplayerunified = ::res_spawnplayerunified;
    level.onplayerkilled = ::res_killed;
    level.givecustomloadout = ::res_loadout;
    level thread res_nostreaks();
    game[ "dialog" ][ "gametype" ] = "tdm_start";
    game[ "dialog" ][ "gametype_hardcore" ] = "hctdm_start";
    game[ "dialog" ][ "offense_obj" ] = "generic_boost";
    game[ "dialog" ][ "defense_obj" ] = "generic_boost";
    setscoreboardcolumns( "score", "kills", "deaths", "kdratio", "assists" );
}

res_startgametype()
{
    setclientnamemode( "auto_change" );
    if ( !isdefined( game[ "switchedsides" ] ) )
        game[ "switchedsides" ] = 0;

    precacheshader( "white" );
    res_classes();

    foreach ( team in level.teams )
    {
        setobjectivetext( team, &"OBJECTIVES_TDM" );
        setobjectivehinttext( team, &"OBJECTIVES_TDM_HINT" );
        setobjectivescoretext( team, &"OBJECTIVES_TDM_SCORE" );
    }

    allowed[ 0 ] = "tdm";
    level.displayroundendtext = 0;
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
    level.spawn_start = [];
    foreach ( team in level.teams )
        level.spawn_start[ team ] = maps\mp\gametypes\_spawnlogic::getspawnpointarray( maps\mp\gametypes\_spawning::gettdmstartspawnname( team ) );
    level.mapcenter = maps\mp\gametypes\_spawnlogic::findboxcenter( level.spawnmins, level.spawnmaxs );
    setmapcenter( level.mapcenter );
    spawnpoint = maps\mp\gametypes\_spawnlogic::getrandomintermissionpoint();
    setdemointermissionpoint( spawnpoint.origin, spawnpoint.angles );

    println( "CNR: mode started, first to " + level.scorelimit );
    level thread res_onconnect();
    level thread res_bots();
}

res_killed( einflictor, attacker, idamage, smeansofdeath, sweapon, vdir, shitloc, psoffsettime, deathanimduration )
{
    if ( !isplayer( attacker ) || attacker.team == self.team )
        return;
    attacker maps\mp\gametypes\_globallogic_score::giveteamscoreforobjective( attacker.team, level.teamscoreperkill );
}

// ---------------------------------------------------------------- spawning, the same as Team Deathmatch

res_spawnplayerunified()
{
    self.usingobj = undefined;
    if ( level.usestartspawns && !level.ingraceperiod && !level.playerqueuedrespawn )
        level.usestartspawns = 0;
    maps\mp\gametypes\_spawning::onspawnplayer_unified();
}

res_spawnplayer( predictedspawn )
{
    self.usingobj = undefined;
    side = self.pers[ "team" ];
    points = [];
    if ( level.ingraceperiod )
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

// ---------------------------------------------------------------- the classes

// res_class( key, name, side, only one player?, guns, equipment, how many, perks, lines for the menu )
// The first gun is the one you spawn holding.
res_classes()
{
    level.res_info = [];
    level.res_order = [];

    res_class( "demolitionist", "Demolitionist", "robbers", 1, "sawnoffbayo_mp", "dynamite_mp", 1, "flak hardwired engineer tacmask",
        "Sawn-Off with Bayonet", "Dynamite" );
    res_class( "bandit", "Bandit", "robbers", 0, "python_mp sawnoff_mp", "frag_grenade_mp", 2, "",
        "Python, Sawn-Off", "2 Frags" );
    res_class( "desperado", "Desperado", "robbers", 1, "python_dw_mp sawnoffbayo_mp+dualclip", "", 0, "deadsilence awareness",
        "Dual Pythons, Sawn-Off with\nFast Mag and Bayonet", "None" );
    res_class( "rustler", "Rustler", "robbers", 0, "win73_mp", "frag_grenade_mp", 1, "lightweight conditioning",
        "Winchester 1873", "1 Frag" );
    res_class( "vulture", "Vulture", "robbers", 0, "olympia_mp+dualclip+extbarrel", "", 0, "scavenger deadsilence",
        "Olympia with Fast Mag\nand Long Barrel", "None" );

    res_class( "deputy", "Deputy", "cops", 0, "python_mp+dualclip sawnoff_mp", "", 0, "fasthands",
        "Python with Fast Mag,\nSawn-Off", "None" );
    res_class( "sheriff", "Sheriff", "cops", 1, "win73_mp python_mp+mk", "", 0, "awareness dexterity",
        "Winchester 1873,\nPython with Fan Fire", "None" );
    res_class( "jailer", "Jailer", "cops", 0, "win97_mp", "concussion_grenade_mp", 1, "toughness",
        "Winchester 1897", "Concussion" );
    res_class( "rancher", "Rancher", "cops", 0, "win73_mp+extbarrel+fastads", "", 0, "conditioning",
        "Winchester 1873 with Long\nBarrel and Quickdraw", "None" );
    res_class( "miner", "Miner", "cops", 1, "sawnoff_mp+dualclip", "dynamite_mp", 1, "toughness flak tacmask",
        "Sawn-Off with Fast Mag", "Dynamite" );

    res_class( "native", "Native", "both", 0, "win73_mp+vzoom", "hatchet_mp", 2, "speedster deadsilence",
        "Winchester 1873 with\nWestern scope", "2 Combat Axes" );
    res_class( "hunter", "Bounty Hunter", "both", 0, "win73_mp+fastads+vzoom python_mp", "", 0, "toughness",
        "Winchester 1873 with Western\nscope and Quickdraw, Python", "None" );
    res_class( "mercenary", "Mercenary", "both", 0, "olympia_mp python_mp", "", 0, "lightweight conditioning",
        "Olympia, Python", "None" );

    level.res_perks = [];
    res_perk( "flak", "Flak Jacket", "specialty_flakjacket" );
    res_perk( "hardwired", "Hard Wired", "specialty_immunecounteruav specialty_immuneemp" );
    res_perk( "engineer", "Engineer", "specialty_showenemyequipment specialty_delayexplosive" );
    res_perk( "tacmask", "Tactical Mask", "specialty_stunprotection specialty_flashprotection specialty_proximityprotection" );
    res_perk( "deadsilence", "Dead Silence", "specialty_quieter" );
    res_perk( "awareness", "Awareness", "specialty_loudenemies" );
    res_perk( "lightweight", "Lightweight", "specialty_movefaster specialty_fallheight" );
    res_perk( "conditioning", "Extreme Conditioning", "specialty_longersprint" );
    res_perk( "scavenger", "Scavenger", "specialty_scavenger" );
    res_perk( "fasthands", "Fast Hands", "specialty_fastweaponswitch specialty_pin_back specialty_fasttoss specialty_fastequipmentuse" );
    res_perk( "dexterity", "Dexterity", "specialty_fastmantle specialty_fastladderclimb specialty_sprintrecovery specialty_fastmeleerecovery" );
    res_perk( "toughness", "Toughness", "specialty_bulletflinch" );
    res_perk( "speedster", "Speedster", "" );       // the script does this one: 50 percent faster

    guns = strtok( "sawnoff_mp sawnoffbayo_mp python_mp python_dw_mp python_lh_mp win73_mp win97_mp olympia_mp dynamite_mp", " " );
    for ( i = 0; i < guns.size; i++ )
        precacheitem( guns[ i ] );
}

res_class( key, name, side, solo, guns, item, count, perks, guntext, itemtext )
{
    c = spawnstruct();
    c.name = name;
    c.side = side;
    c.solo = solo;
    c.guns = strtok( guns, " " );
    c.item = item;
    c.count = count;
    c.perks = strtok( perks, " " );
    c.guntext = guntext;
    c.itemtext = itemtext;
    level.res_info[ key ] = c;
    level.res_order[ level.res_order.size ] = key;
}

res_perk( key, name, specs )
{
    p = spawnstruct();
    p.name = name;
    p.specs = strtok( specs, " " );
    level.res_perks[ key ] = p;
}

// Attackers are the Robbers, defenders are the Cops.
res_side( team )
{
    if ( team == game[ "attackers" ] )
        return "robbers";
    return "cops";
}

res_inarray( list, value )
{
    for ( i = 0; i < list.size; i++ )
        if ( list[ i ] == value )
            return 1;
    return 0;
}

// How many players on this player's team are this class, themselves included.
res_count( key )
{
    n = 0;
    for ( i = 0; i < level.players.size; i++ )
    {
        p = level.players[ i ];
        if ( isdefined( p.pers[ "team" ] ) && p.pers[ "team" ] == self.pers[ "team" ] && p res_myclass() == key )
            n++;
    }
    return n;
}

// Every class this team can pick.
res_list( team )
{
    side = res_side( team );
    out = [];
    for ( i = 0; i < level.res_order.size; i++ )
    {
        c = level.res_info[ level.res_order[ i ] ];
        if ( c.side == side || c.side == "both" )
            out[ out.size ] = level.res_order[ i ];
    }
    return out;
}

// The class this player has, or "" when it doesn't fit their team any more.
res_myclass()
{
    if ( !isdefined( self.pers[ "res_class" ] ) || !isdefined( self.pers[ "team" ] ) )
        return "";
    c = level.res_info[ self.pers[ "res_class" ] ];
    if ( c.side != "both" && c.side != res_side( self.pers[ "team" ] ) )
        return "";
    return self.pers[ "res_class" ];
}

// Who has this one-player class on this player's team? undefined = it's free.
res_owner( key )
{
    if ( !level.res_info[ key ].solo )
        return undefined;
    for ( i = 0; i < level.players.size; i++ )
    {
        p = level.players[ i ];
        if ( p == self || !isdefined( p.pers[ "team" ] ) || p.pers[ "team" ] != self.pers[ "team" ] )
            continue;
        if ( p res_myclass() == key )
            return p;
    }
    return undefined;
}

// Taken by a real player. Bots give their class up.
res_taken( key )
{
    owner = self res_owner( key );
    return isdefined( owner ) && !owner istestclient();
}

res_choose( key )
{
    owner = self res_owner( key );
    self.pers[ "res_class" ] = key;
    println( "CNR: " + self.name + " is the " + key );
    if ( isdefined( owner ) )
    {
        // A bot had it: that bot plays something else from now on.
        owner.pers[ "res_class" ] = owner res_botclass( 0 );
        println( "CNR: " + owner.name + " gives it up, now " + owner.pers[ "res_class" ] );
        if ( isalive( owner ) )
            owner res_loadout();
    }
    if ( level.res_info[ key ].solo )
    {
        for ( i = 0; i < level.players.size; i++ )
        {
            p = level.players[ i ];
            if ( isdefined( p.pers[ "team" ] ) && p.pers[ "team" ] == self.pers[ "team" ] )
                p iprintln( self.name + " is the ^3" + level.res_info[ key ].name );
        }
    }
}

// Bots first fill the one-player classes nobody has, then take a random one.
res_botclass( fill )
{
    list = self res_list( self.pers[ "team" ] );
    normal = [];
    for ( i = 0; i < list.size; i++ )
    {
        if ( !level.res_info[ list[ i ] ].solo )
            normal[ normal.size ] = list[ i ];
        else if ( fill && !isdefined( self res_owner( list[ i ] ) ) )
            return list[ i ];
    }
    return normal[ randomint( normal.size ) ];
}

res_loadout( takeall, alreadyspawned )
{
    if ( self istestclient() )
    {
        mine = self res_myclass();
        if ( mine == "" || !level.res_info[ mine ].solo )
        {
            pick = self res_botclass( 1 );
            if ( mine == "" || level.res_info[ pick ].solo )
                self res_choose( pick );
        }
    }

    // A class picked during the last life starts now.
    if ( isdefined( self.pers[ "res_next" ] ) )
    {
        next = self.pers[ "res_next" ];
        self.pers[ "res_next" ] = undefined;
        if ( res_inarray( self res_list( self.pers[ "team" ] ), next ) )
        {
            if ( self res_taken( next ) )
                self iprintlnbold( "A teammate took the " + level.res_info[ next ].name + " first" );
            else
                self res_choose( next );
        }
    }

    key = self res_myclass();
    if ( key == "" )
        key = "mercenary";      // only until the menu is answered
    c = level.res_info[ key ];

    self maps\mp\gametypes\_wager::setupblankrandomplayer( 1, 1, c.guns[ 0 ] );
    self giveweapon( "knife_mp" );
    for ( i = 0; i < c.guns.size; i++ )
    {
        self giveweapon( c.guns[ i ] );
        self givemaxammo( c.guns[ i ] );
        if ( c.guns[ i ] == "python_dw_mp" )
        {
            self givemaxammo( "python_lh_mp" );
            self setweaponammoclip( "python_lh_mp", 6 );
        }
    }

    self.res_speed = 1;
    for ( i = 0; i < c.perks.size; i++ )
    {
        if ( c.perks[ i ] == "speedster" )
            self.res_speed = 1.5;
        specs = level.res_perks[ c.perks[ i ] ].specs;
        for ( k = 0; k < specs.size; k++ )
            self setperk( specs[ k ] );
    }

    if ( c.item != "" )
    {
        self giveweapon( c.item );
        if ( c.item == "concussion_grenade_mp" )
            self setoffhandsecondaryclass( c.item );
        else
            self setoffhandprimaryclass( c.item );
        self givestartammo( c.item );
        self setweaponammoclip( c.item, c.count );
        if ( c.count > 1 && self getweaponammoclip( c.item ) < c.count )
            self setweaponammostock( c.item, c.count - self getweaponammoclip( c.item ) );
    }

    self setmovespeedscale( self.res_speed );
    println( "CNR: " + self.name + " spawns as " + key + " with " + c.guns[ 0 ] + " (" + self hasweapon( c.guns[ 0 ] ) + ")" );
    self switchtoweapon( c.guns[ 0 ] );
    self setspawnweapon( c.guns[ 0 ] );
    return c.guns[ 0 ];
}

// ---------------------------------------------------------------- players

res_onconnect()
{
    level endon( "game_ended" );
    for ( i = 0; i < level.players.size; i++ )
        level.players[ i ] thread res_player();
    for ( ;; )
    {
        level waittill( "connected", player );
        player thread res_player();
    }
}

res_player()
{
    if ( isdefined( self.res_started ) )
        return;
    self.res_started = 1;
    self.res_hud = [];
    self endon( "disconnect" );
    level endon( "game_ended" );

    self thread res_speedloop();
    if ( self istestclient() )
        return;

    self res_inputs();
    told = 0;
    for ( ;; )
    {
        self waittill( "spawned_player" );
        self.res_spawned = gettime();
        if ( self res_myclass() == "" || isdefined( self.res_wantmenu ) )
            self thread res_menu( 1 );
        else if ( told < 3 )
        {
            told++;
            self iprintln( "Press ^3[{+actionslot 2}]^7 or use the pause menu to change class" );
        }
    }
}

// Keeps Speedster going: changing guns puts the normal speed back.
res_speedloop()
{
    self endon( "disconnect" );
    level endon( "game_ended" );
    for ( ;; )
    {
        wait 0.25;
        if ( isalive( self ) && isdefined( self.res_speed ) && self.res_speed != 1 )
            self setmovespeedscale( self.res_speed );
    }
}

res_inputs()
{
    self.res_cmdmove = 0;
    self.res_cmdselect = 0;
    self notifyonplayercommand( "res_up", "+forward" );
    self notifyonplayercommand( "res_up", "+actionslot 1" );
    self notifyonplayercommand( "res_down", "+back" );
    self notifyonplayercommand( "res_down", "+actionslot 2" );
    self notifyonplayercommand( "res_change", "+actionslot 2" );
    self notifyonplayercommand( "res_select", "+gostand" );
    self thread res_inputmove( "res_up", -1 );
    self thread res_inputmove( "res_down", 1 );
    self thread res_inputselect();
    self thread res_inputchange();
}

res_inputmove( note, dir )
{
    self endon( "disconnect" );
    for ( ;; )
    {
        self waittill( note );
        self.res_cmdmove = dir;
    }
}

res_inputselect()
{
    self endon( "disconnect" );
    for ( ;; )
    {
        self waittill( "res_select" );
        self.res_cmdselect = 1;
    }
}

// D-pad down, or CHOOSE CLASS in the pause menu.
res_inputchange()
{
    self endon( "disconnect" );
    level endon( "game_ended" );
    self thread res_pausemenu();
    for ( ;; )
    {
        self waittill( "res_change" );
        self res_change();
    }
}

res_pausemenu()
{
    self endon( "disconnect" );
    level endon( "game_ended" );
    for ( ;; )
    {
        self waittill( "menuresponse", menu, response );
        if ( response != "res_class" )
            continue;
        self closemenu();
        self closeingamemenu();
        wait 0.1;
        self res_change();
    }
}

// Before the match or right after spawning, the new class starts at once.
// Later in a life you still pick right away, but it starts when you respawn.
res_change()
{
    if ( isdefined( self.res_open ) || !isdefined( self.res_spawned ) )
        return;
    if ( !isalive( self ) )
    {
        self.res_wantmenu = 1;
        self iprintlnbold( "The class list opens when you respawn" );
        return;
    }
    self thread res_menu( level.inprematchperiod || gettime() < self.res_spawned + 5000 );
}

// ---------------------------------------------------------------- the class menu
//   Keyboard:   W / S to move, Space to select
//   Controller: D-pad up / down (or left stick) to move, A / X (jump) to select

// now = 1: you can't be hurt and the class starts at once. now = 0: you can be hurt while
// choosing, and the class starts at your next respawn.
res_menu( now )
{
    if ( isdefined( self.res_open ) || !isalive( self ) )
        return;
    self endon( "disconnect" );
    self.res_open = 1;
    self.res_wantmenu = undefined;
    self res_clearhud();

    team = self.pers[ "team" ];
    list = self res_list( team );
    current = 0;
    mine = self res_myclass();
    if ( isdefined( self.pers[ "res_next" ] ) )
        mine = self.pers[ "res_next" ];
    for ( i = 0; i < list.size; i++ )
        if ( list[ i ] == mine )
            current = i;
    while ( self res_taken( list[ current ] ) )
        current = ( current + 1 ) % list.size;

    self res_box( 0, 0, 900, 500, ( 0, 0, 0 ), 0.75, 1 );
    self res_box( 0, 8, 520, 236, ( 0.08, 0.09, 0.11 ), 1, 2 );
    if ( res_side( team ) == "cops" )
        self res_label( "COPS: PICK YOUR CLASS", 0, -140, 2, ( 0.4, 0.7, 1 ), 6, "center" );
    else
        self res_label( "ROBBERS: PICK YOUR CLASS", 0, -140, 2, ( 1, 0.6, 0.1 ), 6, "center" );
    clock = self res_label( "", 0, 142, 1.5, ( 1, 1, 1 ), 6, "center" );
    bar = self res_box( -165, 0, 180, 24, ( 0.75, 0.38, 0.05 ), 1, 3 );
    rows = [];
    counts = [];
    shown = [];
    for ( i = 0; i < list.size; i++ )
    {
        counts[ i ] = self res_label( "", -84, -94 + i * 28, 1.6, ( 1, 1, 1 ), 6, "right" );
        shown[ i ] = -1;
        rows[ i ] = self res_label( level.res_info[ list[ i ] ].name, -248, -94 + i * 28, 1.6, ( 1, 1, 1 ), 6, "left" );
    }
    details = self res_label( "", -55, -98, 1.4, ( 1, 1, 1 ), 6, "left" );
    details.aligny = "top";
    note = self res_label( "", -55, 108, 1.4, ( 1, 0.4, 0.3 ), 6, "left" );
    keys = self res_label( "^3W ^7/ ^3S^7 or ^3D-PAD^7  Move      ^3JUMP^7  Select", 0, 166, 1.4, ( 1, 1, 1 ), 6, "center" );

    // Held still and can't be hurt while choosing.
    angles = self getplayerangles();
    anchor = spawn( "script_origin", self.origin );
    self linkto( anchor );
    self disableweapons();
    self freezecontrols( 0 );
    if ( now )
        self enableinvulnerability();

    limit = 15000;
    if ( level.inprematchperiod )
        limit = 30000;
    opened = gettime();
    shownrow = -1;
    shownleft = -1;
    shownnote = -1;
    held = 1;
    jumpheld = 1;
    nextmove = 0;
    self.res_cmdmove = 0;
    self.res_cmdselect = 0;
    result = "";

    while ( !level.gameended && isalive( self ) )
    {
        left = int( ( opened + limit - gettime() ) / 1000 ) + 1;
        if ( left != shownleft )
        {
            clock setvalue( left );
            shownleft = left;
        }

        // Two ways of reading the buttons, because the game doesn't report both in every state.
        move = 0;
        poll = self res_movebutton();
        if ( poll == 0 )
            held = 0;
        else if ( !held )
        {
            held = 1;
            move = poll;
        }
        if ( self.res_cmdmove != 0 )
            move = self.res_cmdmove;
        self.res_cmdmove = 0;
        if ( move != 0 && gettime() >= nextmove )
        {
            nextmove = gettime() + 150;
            current += move;
            if ( current < 0 )
                current = list.size - 1;
            if ( current >= list.size )
                current = 0;
            self playlocalsound( "uin_start_count_down" );
        }

        if ( current != shownrow )
        {
            shownrow = current;
            bar.y = -94 + current * 28;
            details settext( res_details( list[ current ] ) );
        }

        // Classes another player already has are greyed out.
        for ( i = 0; i < rows.size; i++ )
        {
            want = 1;
            if ( self res_taken( list[ i ] ) )
                want = 0.3;
            if ( rows[ i ].alpha != want )
            {
                rows[ i ].alpha = want;
                counts[ i ].alpha = want;
            }
            // the number of players on that class
            have = self res_count( list[ i ] );
            if ( have != shown[ i ] )
            {
                shown[ i ] = have;
                counts[ i ] setvalue( have );
            }
        }
        kind = 0;
        if ( level.res_info[ list[ current ] ].solo )
            kind = 1;
        if ( self res_taken( list[ current ] ) )
            kind = 2;
        if ( kind != shownnote )
        {
            shownnote = kind;
            if ( kind == 0 )
                note settext( "" );
            else if ( kind == 1 )
                note settext( "^3Only 1 player can be this" );
            else
                note settext( "^1A teammate already has this" );
        }

        picked = self.res_cmdselect;
        self.res_cmdselect = 0;
        if ( !self jumpbuttonpressed() )
            jumpheld = 0;
        else if ( !jumpheld )
        {
            jumpheld = 1;
            picked = 1;
        }
        late = gettime() >= opened + limit;
        if ( late && !now )
            break;      // nothing confirmed: keep the class you have
        if ( ( picked && gettime() >= opened + 300 ) || late )
        {
            if ( kind != 2 )
            {
                result = list[ current ];
                break;
            }
            if ( late )
            {
                result = self res_botclass( 0 );
                break;
            }
        }
        wait 0.05;
    }

    self res_clearhud();
    self setplayerangles( angles );
    self unlink();
    anchor delete();
    if ( now )
        self disableinvulnerability();
    if ( level.gameended )
        return;
    if ( !now )
    {
        if ( isalive( self ) )
            self enableweapons();
        if ( result != "" && result != self res_myclass() )
        {
            self.pers[ "res_next" ] = result;
            self iprintlnbold( "You will be the ^3" + level.res_info[ result ].name + "^7 when you respawn" );
        }
        else if ( result != "" )
            self.pers[ "res_next" ] = undefined;
        wait 0.3;
        self.res_open = undefined;
        return;
    }
    self.pers[ "res_next" ] = undefined;
    if ( result == "" && self res_myclass() == "" )
        result = self res_botclass( 0 );
    if ( result != "" )
        self res_choose( result );
    if ( isalive( self ) )
    {
        if ( level.inprematchperiod )
            self freezecontrols( 1 );
        else
            self enableweapons();
        self res_loadout();
    }
    wait 0.3;       // the press that picked a class must not open the menu again
    self.res_open = undefined;
}

res_details( key )
{
    c = level.res_info[ key ];
    perks = "None";
    for ( i = 0; i < c.perks.size; i++ )
    {
        if ( i == 0 )
            perks = level.res_perks[ c.perks[ i ] ].name;
        else
            perks += "\n" + level.res_perks[ c.perks[ i ] ].name;
    }
    return "^3GUNS\n^7" + c.guntext + "\n^3EQUIPMENT\n^7" + c.itemtext + "\n^3PERKS\n^7" + perks;
}

// -1 = up, 1 = down, 0 = nothing pressed.
res_movebutton()
{
    if ( self actionslotonebuttonpressed() )
        return -1;
    if ( self actionslottwobuttonpressed() )
        return 1;
    move = self getnormalizedmovement();    // W / S and the left stick
    if ( isdefined( move ) )
    {
        if ( move[ 0 ] > 0.5 )
            return -1;
        if ( move[ 0 ] < -0.5 )
            return 1;
    }
    return 0;
}

res_clearhud()
{
    for ( i = 0; i < self.res_hud.size; i++ )
        if ( isdefined( self.res_hud[ i ] ) )
            self.res_hud[ i ] destroy();
    self.res_hud = [];
}

res_elem( x, y, sort )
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
    self.res_hud[ self.res_hud.size ] = e;
    return e;
}

res_box( x, y, w, h, color, alpha, sort )
{
    e = self res_elem( x, y, sort );
    e.color = color;
    e.alpha = alpha;
    e setshader( "white", w, h );
    return e;
}

res_label( text, x, y, scale, color, sort, align )
{
    e = self res_elem( x, y, sort );
    e.alignx = align;
    e.fontscale = scale;
    e.color = color;
    e.alpha = 1;
    if ( text != "" )
        e settext( text );
    return e;
}

// ---------------------------------------------------------------- bots

res_bots()
{
    level endon( "game_ended" );
    if ( getdvar( "cnr_bots" ) == "" )
        setdvar( "cnr_bots", "12" );
    if ( getdvar( "cnr_botdiff" ) == "" )
        setdvar( "cnr_botdiff", "1" );
    want = getdvarint( "cnr_bots" );
    if ( want <= 0 )
        return;
    if ( want > 18 )
        want = 18;
    diff = getdvarint( "cnr_botdiff" );
    if ( diff < 0 || diff > 3 )
        diff = 1;
    setdvar( "bot_difficulty", diff );
    level.bot_difficulty = undefined;
    maps\mp\bots\_bot::bot_set_difficulty();

    while ( !level.players.size )
        wait 0.5;
    wait 2;

    fails = 0;
    joined = 0;
    while ( level.players.size < want )
    {
        if ( maps\mp\bots\_bot::spawn_bot( "autoassign" ) )
        {
            fails = 0;
            joined++;
            wait 0.3;
            continue;
        }
        fails++;
        println( "CNR: a bot could not join, try " + fails );
        // The first map after starting BO2 refuses bots. Loading it once more fixes that.
        if ( fails >= 4 )
        {
            if ( !isdefined( game[ "res_reloaded" ] ) && !joined && level.inprematchperiod )
            {
                game[ "res_reloaded" ] = 1;
                println( "CNR: reloading so bots can join" );
                map_restart( 1 );
                return;
            }
            break;
        }
        wait 1;
    }
    println( "CNR: " + level.players.size + " players in total" );
}

// Cops and Robbers rules: no scorestreaks, whatever the game settings say.
res_nostreaks()
{
    for ( i = 0; i < 40; i++ )
    {
        level.killstreaksenabled = 0;
        level.loadoutkillstreaksenabled = 0;
        wait 0.05;      // the game switches them on again while the match starts
    }
    for ( ;; )
    {
        level.killstreaksenabled = 0;
        wait 2;
    }
}
