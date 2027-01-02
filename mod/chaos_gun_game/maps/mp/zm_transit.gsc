// Bandits In Transit - test build 4.4: the Campaigns mode. The mode itself is in the second half.
// Server side map script. The zombies version of this file isn't used.
#include common_scripts\utility;
#include maps\mp\_utility;
#include maps\mp\gametypes\_hud_util;

main()
{
    // camp_on 0 in the console gives the plain test map without the game mode
    if ( getdvar( "camp_on" ) == "" )
        setdvar( "camp_on", 1 );
    level.tz_camp = getdvarint( "camp_on" );
    println( "TZ: map script started, gametype " + getdvar( "g_gametype" ) );
    if ( getdvar( "g_gametype" ) != "tdef" )
    {
        level.tz_camp = 0;
        level.tz_wrong = 1;
        level thread tz_wrongmode();
    }
    tz_zombieboards();
    level.tz_areas = [];
    tz_area( "Bus Depot", "-6785 5591 -26 288.6;-6416 5600 -26.45 237.2;-6538 5200 -28 163.8;-6915 5155 -28 39.8;-7040 5233 -28 17.6;-6960 5206 -28 44;-7144 5264 -28 4.59999;-6577 5607 -28 244.2" );
    tz_area( "Tunnel", "-11620 -1199 220 2.50448e-006;-11624 -1116 224 2.50448e-006;-11627 -1050 224 2.50448e-006;-11626 -976 224 2.50448e-006;-11554.8 -1180.03 220 33.6;-11518.3 -1238.01 220 33.6;-11478.1 -1296.33 220 33.6;-11439.2 -1356.97 220 33.6" );
    tz_area( "Diner", "-4986 -7261.5 -30.96 90;-5107 -7329.5 -37.45 90;-5233 -7342.5 -36.12 90;-5291 -7241.5 -32.34 90;-5000 -7152.5 -30.02 90;-5090 -7184.5 -31.02 90;-5184 -7206.5 -33.04 90;-5278 -7144.5 -31.36 90" );
    tz_area( "Farm", "7152 -5663 -18.53 0;7927.8 -5948.8 70.59 65.8;8109.2 -5994.2 90.12 92.2;7796 -5457 64.44 270;8017 -5519 64.72 270;8159 -5424 76 257.6;8379 -5693 73.71 236;7211 -5800 -17.93 0" );
    tz_area( "Cornfield", "9955.94 -1562.94 -189.22 306.8;10005.8 -1513.39 -190 306.8;10125.8 -1449.43 -190.39 306.8;10180.3 -1404.68 -193.04 306.8;9994.5 -1612.76 -188.72 306.8;10044.3 -1563.22 -188.23 306.8;10164.4 -1499.26 -191.32 306.8;10226.8 -1462.5 -192.32 306.8" );
    tz_area( "Power Station", "10919.5 7471 -555.01 34.2;10819.5 7546 -556.58 13.4;10816.5 7667 -560.04 346.6;10800.5 7793.5 -558.32 318.2;10559.5 7731.18 -544.54 240.8;10674.5 7624.68 -549.83 11.6;10707.1 7472.66 -546.71 167.4;10635.4 7388.29 -535.4 144" );
    tz_area( "Town", "1380.5 -650.8 -32.1 62.4;1262.5 -474.7 -34 0.599995;1544 -188 -34 270;1430.5 -159 -34 306.8;1626 -316 -34 221;1675 -417 -31.89 196;1495.5 -673.8 -16.97 90.6;1295.3 -566.4 -34 33.4" );

    // TranZit has no multiplayer spawn points, so the normal spawn setup is switched off.
    replacefunc( maps\mp\gametypes\_spawnlogic::addspawnpoints, ::tz_addspawnpoints );
    replacefunc( maps\mp\gametypes\_spawnlogic::placespawnpoints, ::tz_nothing );
    replacefunc( maps\mp\gametypes\_spawning::updateallspawnpoints, ::tz_nothing );

    tz_driveranims();
    replacefunc( maps\mp\gametypes\_weapons::scavenger_think, ::tz_scavenger );
    replacefunc( maps\mp\bots\_bot_combat::threat_should_ignore, ::tz_botignore );
    maps\mp\_load::main();
    println( "TZ: _load finished" );

    precachemodel( "rgg_ammo_crate" );
    precachemodel( "rgg_vault_on" );
    precachemodel( "rgg_vault_over" );
    precachemodel( "collision_clip_32x32x32" );
    level.tz_crates = [];
    precacheshader( "hud_scavenger_pickup" );
    tz_wallprecache();
    tz_edgeload();
    tz_openload();
    precachemodel( "rgg_panel" );
    level thread tz_panels();
    level thread tz_floors();
    precachemodel( "collision_clip_256x256x10" );
    precachemodel( "collision_clip_512x512x10" );

    if ( level.tz_camp )
    {
        cp_precache();
        cp_init();
        cf_setup();
        sk_precache();
        sk_setup();
    }

    tz_look();
    level thread tz_doors();
    level thread tz_bus();
    level thread tz_walls();
    if ( level.tz_camp )
    {
        level thread cp_main();
        level thread cp_report();
    }
    else if ( !isdefined( level.tz_wrong ) )
    {
        level thread tz_selftest();
        level thread tz_cratespots();
    }
    level thread tz_lava();
    level thread tz_spawns();
    level thread tz_players();
}

tz_nothing( a )
{
}

tz_addspawnpoints( team, name )
{
    level.teamspawnpoints[ team ] = [];
    if ( !isdefined( level.spawnpoints ) )
        level.spawnpoints = [];
}

tz_area( name, text )
{
    a = spawnstruct();
    a.name = name;
    a.points = strtok( text, ";" );
    level.tz_areas[ level.tz_areas.size ] = a;
}

// Different fogs and colors to choose from. (The all-white picture was a missing texture file, zm.ipak.)
// Crouch + Use goes to the next one.
tz_look()
{
    //            name                                       fog bank  fog  vision                  brightness (0 = automatic)
    level.tz_looks = [];
    tz_addlook( "1: TranZit's own fog",                      "fb1", 1, "zm_transit_base_off", 0 );
    tz_addlook( "2: TranZit's fog with the power on",        "fb8", 1, "zm_transit_base_on",  0 );
    tz_addlook( "3: own fog, normal multiplayer colors",     "fb1", 1, "mp_raid",             0 );
    tz_addlook( "4: no fog",                                 "fb1", 0, "zm_transit_base_off", 0 );
    tz_addlook( "5: no fog, normal multiplayer colors",      "fb1", 0, "mp_raid",             0 );
    tz_addlook( "6: no fog, brightness 1",                   "fb1", 0, "zm_transit_base_off", 1 );
    tz_addlook( "7: no fog, brightness 4",                   "fb1", 0, "zm_transit_base_off", 4 );
    tz_addlook( "8: no fog, brightness 8",                   "fb1", 0, "zm_transit_base_off", 8 );
}

tz_addlook( name, bank, fog, vision, exposure )
{
    l = spawnstruct();
    l.name = name;
    l.bank = bank;
    l.fog = fog;
    l.vision = vision;
    l.exposure = exposure;
    level.tz_looks[ level.tz_looks.size ] = l;
}

tz_setlook( number )
{
    l = level.tz_looks[ number ];
    self.tz_lookno = number;
    visionsetnaked( l.vision, 0 );
    self setclientdvar( "r_fog", l.fog );
    self setclientdvar( "r_exposureTweak", l.exposure > 0 );
    if ( l.exposure > 0 )
        self setclientdvar( "r_exposureValue", l.exposure );
    clientnotify( l.bank );
    if ( !level.tz_camp )
        self iprintlnbold( "^3LOOK " + l.name );
    println( "TZ: look " + l.name );
}

tz_looker()
{
    self endon( "disconnect" );
    self waittill( "spawned_player" );
    wait 1;
    self tz_setlook( 0 );
    if ( level.tz_camp )
        return;
    for ( ;; )
    {
        wait 0.05;
        if ( !isalive( self ) || !self usebuttonpressed() || self getstance() != "crouch" || isdefined( self tz_nearcrate() ) || isdefined( self tz_nearwall() ) || self tz_neardoor() )
            continue;
        self tz_setlook( ( self.tz_lookno + 1 ) % level.tz_looks.size );
        wait 0.7;
    }
}

// Opens every door that costs money in zombies.
tz_doors()
{
    wait 0.1;
    opened = 0;
    doors = getentarray( "zombie_door", "targetname" );
    for ( i = 0; i < doors.size; i++ )
    {
        if ( isdefined( doors[ i ].target ) )
        {
            parts = getentarray( doors[ i ].target, "targetname" );
            for ( k = 0; k < parts.size; k++ )
            {
                parts[ k ] delete();
                opened++;
            }
        }
        doors[ i ] delete();
    }
    println( "TZ: doors " + doors.size + ", parts removed " + opened );
}

tz_spawns()
{
    // after the mode has put its own spawn functions in
    wait 0.05;
    level.onspawnplayer = ::tz_spawnplayer;
    level.onspawnplayerunified = ::tz_spawnunified;
    level.onplayerdamage = ::tz_playerdamage;
    if ( level.tz_camp )
        cp_hooks();
    println( "TZ: spawn functions ready" );
}

tz_spawnunified()
{
    self tz_spawnplayer( 0 );
}

tz_spawnplayer( predictedspawn )
{
    self.usingobj = undefined;
    if ( !isdefined( self.tz_area ) )
        self.tz_area = 0;
    spot = self tz_spot( self.tz_area );
    if ( isdefined( predictedspawn ) && predictedspawn )
        self predictspawnpoint( spot.origin, spot.angles );
    else
    {
        self spawn( spot.origin, spot.angles, "tdm" );
        println( "TZ: " + self.name + " spawned at " + spot.origin );
    }
}

tz_spot( number )
{
    points = level.tz_areas[ number ].points;
    p = strtok( points[ randomint( points.size ) ], " " );
    spot = spawnstruct();
    spot.origin = ( float( p[ 0 ] ), float( p[ 1 ] ), float( p[ 2 ] ) + 12 );
    spot.angles = ( 0, float( p[ 3 ] ), 0 );
    return spot;
}

tz_players()
{
    for ( ;; )
    {
        level waittill( "connected", player );
        println( "TZ: " + player.name + " connected" );
        player thread tz_limitedammo();
        if ( player istestclient() )
            continue;
        player thread tz_where();
        player thread tz_looker();
        player thread tz_cratemarks();
        player thread tz_refiller();
        player thread tz_builder();
        player thread tz_knifer();
        player thread tz_vaulter();
        player thread tz_edger();
        player thread tz_passer();
        if ( level.tz_camp )
        {
            player thread cp_player();
            continue;
        }
        player thread tz_travel();
        player thread tz_hint();
        player thread tz_placer();
        player thread tz_testguns();
    }
}

tz_hint()
{
    self endon( "disconnect" );
    for ( ;; )
    {
        self waittill( "spawned_player" );
        wait 5;
        self iprintlnbold( "Stand at a window or doorway and hold ^3[{+activate}]^7 = put up boards" );
        wait 4;
        self iprintlnbold( "Crouch and press ^3[{+activate}]^7 = next look.  Crouch and ^3[{+melee}]^7 = next area" );
        wait 4;
        self iprintlnbold( "Stand on the bus = it drives.  Crouch on it = it rolls back" );
        wait 4;
        self iprintlnbold( "Lie down and press ^3[{+activate}]^7 = put an ammo crate here" );
    }
}

// Crouch + knife = go to the next area.
tz_travel()
{
    self endon( "disconnect" );
    for ( ;; )
    {
        wait 0.05;
        if ( !isalive( self ) || !self meleebuttonpressed() || self getstance() != "crouch" || isdefined( self tz_nearwall() ) )
            continue;
        self.tz_area = ( self.tz_area + 1 ) % level.tz_areas.size;
        spot = self tz_spot( self.tz_area );
        self setorigin( spot.origin );
        self setplayerangles( spot.angles );
        self iprintlnbold( "^3" + level.tz_areas[ self.tz_area ].name );
        println( "TZ: " + self.name + " travels to " + level.tz_areas[ self.tz_area ].name );
        wait 1;
    }
}

// Writes where the player is to the log, for placing objectives later.
tz_where()
{
    self endon( "disconnect" );
    last = ( 0, 0, 0 );
    for ( ;; )
    {
        wait 2;
        if ( !isalive( self ) || distance( self.origin, last ) < 60 )
            continue;
        last = self.origin;
        println( "TZPOS " + int( last[ 0 ] ) + " " + int( last[ 1 ] ) + " " + int( last[ 2 ] ) + " yaw " + int( self getplayerangles()[ 1 ] ) );
    }
}

// ---------------------------------------------------------------- ammo crates

// A crate stands on the ground at this spot. An invisible box makes it solid.
tz_crate( origin, yaw )
{
    c = spawn( "script_model", origin );
    c.angles = ( 0, yaw, 0 );
    c setmodel( "rgg_ammo_crate" );
    spawncollision( "collision_clip_32x32x32", "collider", origin + ( 0, 0, 2.6 ), ( 0, yaw, 0 ) );
    level.tz_crates[ level.tz_crates.size ] = c;
    return c;
}

// Two crates in every area: one behind each team. For now the first is the allies' and the
// second the axis'; the objectives decide that later.
tz_cratespots()
{
    wait 0.4;
    text = "0 allies -6958 4390 -20;0 axis -6480 5040 -20;1 allies -11658 -1215 230;1 axis -10640 -480 215";
    text += ";2 allies -6307 -7647 40;2 axis -4870 -7690 -25;3 allies 7509 -5725 0;3 axis 8205 -4989 85";
    text += ";4 allies 10093 -929 -180;4 axis 13802 -645 -150;5 allies 10500 7615 -530;5 axis 12204 8078 -720";
    text += ";6 allies 567 -507 -20;6 axis 1845 633 -20";
    list = strtok( text, ";" );
    for ( i = 0; i < list.size; i++ )
    {
        p = strtok( list[ i ], " " );
        c = tz_wallcrate( ( float( p[ 2 ] ), float( p[ 3 ] ), float( p[ 4 ] ) ) );
        c.team = p[ 1 ];
        println( "TZCRATE: " + level.tz_areas[ int( p[ 0 ] ) ].name + " " + c.team + " at " + int( c.origin[ 0 ] ) + " " + int( c.origin[ 1 ] ) + " " + int( c.origin[ 2 ] ) + " yaw " + int( c.angles[ 1 ] ) );
        wait 0.05;
    }
}

// Puts a crate with its back against the closest wall, so it isn't in anyone's way.
tz_wallcrate( spot )
{
    best = 170;
    yaw = 0;
    found = spot;
    for ( i = 0; i < 24; i++ )
    {
        dir = anglestoforward( ( 0, i * 15, 0 ) );
        low = bullettrace( spot, spot + dir * 170, 0, undefined );
        high = bullettrace( spot + ( 0, 0, 30 ), spot + ( 0, 0, 30 ) + dir * 170, 0, undefined );
        far = distance( spot, low[ "position" ] );
        // a real wall: also there higher up, and standing straight
        if ( low[ "fraction" ] == 1 || high[ "fraction" ] == 1 || abs( low[ "normal" ][ 2 ] ) > 0.3 || far >= best )
            continue;
        if ( abs( distance( spot + ( 0, 0, 30 ), high[ "position" ] ) - far ) > 12 )
            continue;
        out = vectortoangles( ( low[ "normal" ][ 0 ], low[ "normal" ][ 1 ], 0 ) );
        try = low[ "position" ] + anglestoforward( out ) * 19;
        ground = bullettrace( try, try - ( 0, 0, 90 ), 0, undefined );
        if ( ground[ "fraction" ] == 1 || ground[ "normal" ][ 2 ] < 0.9 )
            continue;
        best = far;
        found = ground[ "position" ];
        yaw = out[ 1 ];
    }
    if ( best == 170 )
        found = bullettrace( spot, spot - ( 0, 0, 120 ), 0, undefined )[ "position" ];
    return tz_crate( found, yaw + 90 );
}

// Your own team's closest crate always has an icon. The enemy's only shows when you're near it.
tz_cratemarks()
{
    self endon( "disconnect" );
    own = self tz_crateicon( ( 0.55, 1, 0.55 ) );
    enemy = self tz_crateicon( ( 1, 0.45, 0.35 ) );
    for ( ;; )
    {
        wait 0.25;
        a = undefined;
        b = undefined;
        if ( isalive( self ) )
        {
            for ( i = 0; i < level.tz_crates.size; i++ )
            {
                c = level.tz_crates[ i ];
                far = distance( self.origin, c.origin );
                if ( !isdefined( c.team ) || c.team == self.team )
                {
                    if ( far < 5000 && ( !isdefined( a ) || far < distance( self.origin, a.origin ) ) )
                        a = c;
                }
                else if ( far < 500 )
                    b = c;
            }
        }
        own tz_moveicon( a );
        enemy tz_moveicon( b );
    }
}

tz_crateicon( color )
{
    h = newclienthudelem( self );
    h.archived = 1;
    h.alpha = 0;
    h.color = color;
    h setshader( "hud_scavenger_pickup", 8, 8 );
    h setwaypoint( 1 );
    return h;
}

tz_moveicon( c )
{
    if ( !isdefined( c ) )
    {
        self.alpha = 0;
        return;
    }
    self.x = c.origin[ 0 ];
    self.y = c.origin[ 1 ];
    self.z = c.origin[ 2 ] + 42;
    self.alpha = 0.8;
}

// The most spare bullets a gun can have: 2 magazines. With the one in the gun that makes 3.
tz_spare( gun )
{
    // the Sawn-Off only holds 2 shells, so it gets 6 reloads instead of 2
    if ( getsubstr( gun, 0, 7 ) == "sawnoff" )
        return int( min( 12, weaponmaxammo( gun ) ) );
    return int( min( weaponclipsize( gun ) * 2, weaponmaxammo( gun ) ) );
}

// Keeps to the 3 magazine limit wherever the ammo came from, like guns picked up off the ground.
tz_ammolimit()
{
    self endon( "disconnect" );
    for ( ;; )
    {
        wait 0.5;
        if ( !isalive( self ) )
            continue;
        guns = self tz_ownguns();
        for ( i = 0; i < guns.size; i++ )
            if ( self getweaponammostock( guns[ i ] ) > tz_spare( guns[ i ] ) )
                self setweaponammostock( guns[ i ], tz_spare( guns[ i ] ) );
    }
}

// Everyone starts a life with a full magazine and 2 spare ones per gun.
tz_limitedammo()
{
    self endon( "disconnect" );
    self thread tz_ammolimit();
    for ( ;; )
    {
        self waittill( "spawned_player" );
        wait 0.25;
        if ( !isalive( self ) )
            continue;
        guns = self tz_ownguns();
        for ( i = 0; i < guns.size; i++ )
        {
            self setweaponammoclip( guns[ i ], weaponclipsize( guns[ i ] ) );
            self setweaponammostock( guns[ i ], tz_spare( guns[ i ] ) );
        }
        if ( self istestclient() )
            self thread tz_botammo();
    }
}

// Bots don't know about the crates yet, so they get a new magazine when they run dry.
tz_botammo()
{
    self endon( "disconnect" );
    self endon( "death" );
    for ( ;; )
    {
        wait 5;
        gun = self getcurrentweapon();
        if ( isdefined( gun ) && isweaponprimary( gun ) && !self getweaponammostock( gun ) )
            self setweaponammostock( gun, weaponclipsize( gun ) );
    }
}

// Scavenger: one magazine per body for the guns you carry, and no rockets.
tz_scavenger()
{
    self endon( "death" );
    self waittill( "scavenger", player );
    guns = player tz_ownguns();
    for ( i = 0; i < guns.size; i++ )
    {
        if ( weaponclass( guns[ i ] ) == "rocketlauncher" )
            continue;
        have = player getweaponammostock( guns[ i ] ) + weaponclipsize( guns[ i ] );
        player setweaponammostock( guns[ i ], int( min( have, tz_spare( guns[ i ] ) ) ) );
    }
    player playlocalsound( "fly_equipment_pickup_plr" );
    if ( isdefined( player.scavenger_icon ) )
    {
        player.scavenger_icon.alpha = 1;
        player.scavenger_icon fadeovertime( 2.5 );
        player.scavenger_icon.alpha = 0;
    }
}

// The crate this player can reach, or undefined.
tz_nearcrate()
{
    for ( i = 0; i < level.tz_crates.size; i++ )
    {
        reach = 75;
        if ( isdefined( level.tz_crates[ i ].tz_reach ) )
            reach = level.tz_crates[ i ].tz_reach;
        if ( distance( self.origin, level.tz_crates[ i ].origin ) < reach )
            return level.tz_crates[ i ];
    }
    return undefined;
}

// Lie down + Use puts a crate in front of you and writes the spot to the log.
tz_placer()
{
    self endon( "disconnect" );
    for ( ;; )
    {
        wait 0.05;
        if ( !isalive( self ) || !self usebuttonpressed() || self getstance() != "prone" || isdefined( self tz_nearcrate() ) || isdefined( self tz_nearwall() ) )
            continue;
        if ( level.tz_crates.size >= 40 )
            continue;
        yaw = self getplayerangles()[ 1 ];
        spot = self.origin + anglestoforward( ( 0, yaw, 0 ) ) * 50;
        trace = bullettrace( spot + ( 0, 0, 40 ), spot - ( 0, 0, 200 ), 0, self );
        tz_crate( trace[ "position" ], yaw );
        o = trace[ "position" ];
        println( "TZMARK " + int( o[ 0 ] ) + " " + int( o[ 1 ] ) + " " + int( o[ 2 ] ) + " yaw " + int( yaw ) + " area " + level.tz_areas[ self.tz_area ].name );
        self iprintlnbold( "^3Ammo crate placed (" + level.tz_crates.size + ")" );
        wait 1;
    }
}

// The guns from the player's class, without scorestreaks like the Death Machine or War Machine.
tz_ownguns()
{
    all = self getweaponslistprimaries();
    own = [];
    for ( i = 0; i < all.size; i++ )
        if ( !maps\mp\killstreaks\_killstreaks::iskillstreakweapon( all[ i ] ) )
            own[ own.size ] = all[ i ];
    return own;
}

tz_refillgrenade( name, count )
{
    if ( !isdefined( name ) || !isdefined( count ) || count < 1 || name == "" || name == "weapon_null_mp" )
        return;
    if ( maps\mp\killstreaks\_killstreaks::iskillstreakweapon( name ) )
        return;
    if ( !self hasweapon( name ) )
        self giveweapon( name );
    self setweaponammoclip( name, count );
}

// Hold Use for 2 seconds next to a crate to fill everything up.
tz_refiller()
{
    self endon( "disconnect" );
    told = 0;
    for ( ;; )
    {
        wait 0.05;
        if ( !isalive( self ) || !isdefined( self tz_nearcrate() ) )
        {
            told = 0;
            continue;
        }
        if ( !told )
        {
            told = 1;
            self iprintlnbold( "Hold ^3[{+activate}]^7 to refill your ammo" );
        }
        if ( !self usebuttonpressed() )
            continue;
        bar = self createprimaryprogressbar();
        bar updatebar( 0, 0.5 );
        start = gettime();
        full = 0;
        while ( isalive( self ) && self usebuttonpressed() && isdefined( self tz_nearcrate() ) )
        {
            if ( gettime() >= start + 2000 )
            {
                full = 1;
                break;
            }
            wait 0.05;
        }
        bar destroyelem();
        if ( !full )
            continue;
        guns = self tz_ownguns();
        for ( i = 0; i < guns.size; i++ )
        {
            self setweaponammoclip( guns[ i ], weaponclipsize( guns[ i ] ) );
            self setweaponammostock( guns[ i ], tz_spare( guns[ i ] ) );
        }
        // Only the lethal and tactical from the class. Scorestreaks sit in the same list
        // of weapons, so they must be left alone.
        self tz_refillgrenade( self.grenadetypeprimary, self.grenadetypeprimarycount );
        self tz_refillgrenade( self.grenadetypesecondary, self.grenadetypesecondarycount );
        self playlocalsound( "fly_generic_pickup_plr" );
        self iprintlnbold( "^2Ammo full" );
        while ( self usebuttonpressed() )
            wait 0.05;
    }
}

// ---------------------------------------------------------------- the bus
// BO2's own bus can only drive forward. So this moves it along TranZit's bus route itself,
// which works in both directions. Distance along the route is measured in inches.

tz_bus()
{
    bus = getent( "the_bus", "targetname" );
    if ( !isdefined( bus ) )
    {
        println( "TZBUS: no bus" );
        return;
    }
    level.tz_thebus = bus;
    level.callbackvehicledamage = ::tz_busdamage;
    bus makevehicleunusable();
    bus.takedamage = 0;

    // Things from zombies that aren't wanted.
    tz_remove( "bus_door_trigger", "targetname" );
    tz_remove( "trigger_plow", "targetname" );
    tz_remove( "plow_clip", "targetname" );
    tz_remove( "cow_catcher_path_blocker", "targetname" );
    tz_remove( "bus_entry_point", "targetname" );
    tz_remove( "zbarrier_zb_BusWindow5", "classname" );
    tz_remove( "zbarrier_zb_BusWindow0", "classname" );
    // The loose solid pieces (floor, roof hatch, ladder) travel with the bus.
    bus setmovingplatformenabled( 1 );
    parts = strtok( "bus_path_blocker hatch_clip hatch_mantle ladder_mantle bus_driver_head bus_door_blocker", " " );
    for ( i = 0; i < parts.size; i++ )
    {
        list = getentarray( parts[ i ], "targetname" );
        for ( k = 0; k < list.size; k++ )
        {
            list[ k ] linkto( bus, "", bus worldtolocalcoords( list[ k ].origin ), list[ k ].angles - bus.angles );
            list[ k ] setmovingplatformenabled( 1 );
        }
        println( "TZBUS: " + parts[ i ] + " " + list.size );
    }

    tz_busroute( bus );
    mover = spawn( "script_origin", bus.origin );
    mover.angles = bus.angles;
    bus linkto( mover );
    bus.mover = mover;

    // BO2 only carries players on something that moves by itself, and the bus is tied to
    // the mover. So an invisible floor that does move by itself lies just on top of the bus floor.
    // It leaves the steps at the two doors free.
    floors = [];
    spots = strtok( "-35 93 221 325", " " );
    for ( i = 0; i < spots.size; i++ )
    {
        f = spawn( "script_model", bus.origin + ( float( spots[ i ] ), 20, 33.6 ), 1 );
        f.angles = bus.angles;
        f setmodel( "collision_clip_128x128x10" );
        f.tz_local = ( float( spots[ i ] ), 20, 33.6 );
        f setmovingplatformenabled( 1 );
        floors[ floors.size ] = f;
    }
    level.tz_busvel = ( 0, 0, 0 );
    level.tz_way = 1;       // 1 = invisible floor carries, 2 = the game drives the bus itself
    level.tz_assist = 0;    // 1 = riders get pushed along (only for rolling back, in way 2)
    driving = 0;            // is the game driving it right now?
    lastspot = bus.origin;
    level thread tz_riders( bus );
    level thread tz_driver( bus );
    wait 0.1;
    level.tz_busat = 0;
    yaw = bus.angles[ 1 ];
    speed = 0;
    state = "";
    println( "TZBUS: ready, route " + level.tz_routelen );
    level thread tz_buswalls( bus );
    bus tz_doorsetup();

    for ( ;; )
    {
        // Who is on it?
        riders = 0;
        back = 0;
        for ( i = 0; i < level.players.size; i++ )
        {
            p = level.players[ i ];
            if ( !isalive( p ) || !p tz_onbus( bus ) )
                continue;
            riders++;
            if ( p getstance() == "crouch" )
                back++;
        }
        want = 0;
        now = "stopped";
        if ( isdefined( level.tz_busjump ) )
        {
            // the game mode puts the bus somewhere else
            level.tz_busat = level.tz_busjump;
            level.tz_busjump = undefined;
            speed = 0;
            spot = tz_routepoint( level.tz_busat ) + ( 0, 0, 1.5 );
            a = vectortoangles( tz_routepoint( level.tz_busat + 275 ) - tz_routepoint( level.tz_busat ) );
            yaw = a[ 1 ];
            turn = ( angleclamp180( a[ 0 ] ), yaw, 0 );
            mover moveto( spot, 0.05 );
            mover rotateto( turn, 0.05 );
            for ( i = 0; i < floors.size; i++ )
            {
                l = floors[ i ].tz_local;
                floors[ i ] moveto( spot + anglestoforward( turn ) * l[ 0 ] - anglestoright( turn ) * l[ 1 ] + anglestoup( turn ) * l[ 2 ], 0.05 );
                floors[ i ] rotateto( turn, 0.05 );
            }
            level.tz_busvel = ( 0, 0, 0 );
            println( "TZBUS: put at " + int( level.tz_busat ) );
            wait 0.2;
            continue;
        }
        if ( isdefined( level.tz_buswant ) )
        {
            want = [[ level.tz_buswant ]]( bus );
            if ( want > 0 )
                now = "driving";
            else if ( want < 0 )
                now = "rolling back";
        }
        else if ( back )
        {
            want = -90;
            now = "rolling back";
        }
        else if ( riders )
        {
            want = 210;         // about 12 mph
            now = "driving";
        }
        if ( now != state )
        {
            state = now;
            level notify( "tz_bus_" + now );
            for ( i = 0; i < level.players.size; i++ )
                if ( distance( level.players[ i ].origin, bus.origin ) < 1500 )
                    level.players[ i ] iprintln( "Bus: ^3" + state );
            println( "TZBUS: " + state + " at " + int( level.tz_busat ) );
        }

        // Way 2: the game's own driving. Riders walk around normally on it, but it only goes forward.
        if ( driving )
        {
            if ( want > 0 )
                bus setspeed( want / 17.6, 8, 8 );
            else
                bus setspeed( 0, 15, 15 );
            while ( level.tz_busat < level.tz_routelen - 400 && distance2d( bus.origin, tz_routepoint( level.tz_busat + 20 ) ) < distance2d( bus.origin, tz_routepoint( level.tz_busat ) ) )
                level.tz_busat += 20;
            level.tz_busvel = ( bus.origin - lastspot ) * 10;
            lastspot = bus.origin;
            speed = length( level.tz_busvel );
            yaw = bus.angles[ 1 ];
            tz_buslog( bus, speed );
            if ( want < 0 && speed < 5 )
            {
                driving = 0;
                speed = 0;
                mover.origin = bus.origin;
                mover.angles = bus.angles;
                bus linkto( mover );
                level.tz_assist = 1;
                println( "TZBUS: script drives again at " + int( level.tz_busat ) );
            }
            wait 0.1;
            continue;
        }

        // Speed up and slow down gently.
        if ( speed < want )
            speed = min( want, speed + 10 );
        else if ( speed > want )
            speed = max( want, speed - 18 );
        level.tz_busat += speed * 0.1;
        low = 0;
        high = level.tz_routelen - 300;
        if ( isdefined( level.tz_busmin ) )
        {
            low = level.tz_busmin;
            high = level.tz_busmax;
        }
        if ( level.tz_busat < low )
        {
            level.tz_busat = low;
            speed = 0;
        }
        if ( level.tz_busat > high )
        {
            level.tz_busat = high;
            speed = 0;
        }

        if ( level.tz_way == 2 )
        {
            level.tz_assist = 1;
            if ( floors.size )
            {
                for ( i = 0; i < floors.size; i++ )
                    floors[ i ] delete();
                floors = [];
            }
            // Hand over to the game exactly at the next point of its own route.
            k = tz_nextnode( level.tz_busat - speed * 0.1 );
            if ( want > 0 && isdefined( k ) && level.tz_nodeat[ k ] <= level.tz_busat )
            {
                bus unlink();
                bus attachpath( level.tz_nodes[ k ] );
                bus startpath();
                bus setvehmaxspeed( 25 );
                bus setspeed( want / 17.6, 8, 8 );
                driving = 1;
                level.tz_assist = 0;
                lastspot = bus.origin;
                println( "TZBUS: the game drives from node " + k + " at " + int( level.tz_busat ) );
                wait 0.1;
                continue;
            }
        }

        // The back wheels follow the road, the front wheels show which way it points.
        rear = tz_routepoint( level.tz_busat );
        front = tz_routepoint( level.tz_busat + 275 );
        a = vectortoangles( front - rear );
        yaw += angleclamp180( a[ 1 ] - yaw );
        spot = rear + ( 0, 0, 1.5 );
        turn = ( angleclamp180( a[ 0 ] ), yaw, 0 );
        level.tz_busvel = ( spot - mover.origin ) * 10;
        mover moveto( spot, 0.1 );
        mover rotateto( turn, 0.1 );
        for ( i = 0; i < floors.size; i++ )
        {
            l = floors[ i ].tz_local;
            floors[ i ] moveto( spot + anglestoforward( turn ) * l[ 0 ] - anglestoright( turn ) * l[ 1 ] + anglestoup( turn ) * l[ 2 ], 0.1 );
            floors[ i ] rotateto( turn, 0.1 );
        }

        lastspot = spot;
        tz_buslog( bus, speed );
        wait 0.1;
    }
}

// Once a second: where the bus is, and where its riders stand on it.
tz_buslog( bus, speed )
{
    if ( isdefined( level.tz_nextlog ) && gettime() < level.tz_nextlog )
        return;
    level.tz_nextlog = gettime() + 1000;
    for ( i = 0; i < level.players.size; i++ )
    {
        p = level.players[ i ];
        if ( !isalive( p ) || !p tz_onbus( bus ) )
            continue;
        l = bus worldtolocalcoords( p.origin );
        println( "TZBUS: s " + int( level.tz_busat ) + " v " + int( speed ) + " bus " + int( bus.origin[ 0 ] ) + " " + int( bus.origin[ 1 ] ) + " " + int( bus.origin[ 2 ] ) + " rider " + int( l[ 0 ] ) + " " + int( l[ 1 ] ) + " " + int( l[ 2 ] ) + " way " + level.tz_way + " assist " + level.tz_assist );
    }
}

// The first point of the game's own route after this distance.
tz_nextnode( dist )
{
    for ( k = 1; k + 2 < level.tz_nodes.size; k++ )
        if ( level.tz_nodeat[ k ] > dist )
            return k;
    return undefined;
}

tz_busdamage( einflictor, eattacker, idamage, idflags, smeansofdeath, sweapon, vpoint, vdir, shitloc, psoffsettime, damagefromunderneath, modelindex, partname, vsurfacenormal )
{
}

tz_wrongmode()
{
    level waittill( "connected" );
    wait 5;
    for ( i = 15; i > 0; i-- )
    {
        iprintlnbold( "^3Bandits In Transit^7 only works in the ^3Campaigns^7 game mode.  Back to the lobby in " + i );
        wait 1;
    }
    exitlevel( 0 );
}

// Runs in the very first moment of a round. Later than that, players who stayed in the match keep
// seeing the boards, without anything being there.
tz_zombieboards()
{
    names = strtok( "zbarrier_zmcore_BasicWoodBarrier zbarrier_zmcore_MagicBox zbarrier_zmcore_BasicWoodBarrier_hide_pieces zbarrier_zb_BusWindow5 zbarrier_zb_BusWindow0", " " );
    n = 0;
    for ( i = 0; i < names.size; i++ )
    {
        n += getentarray( names[ i ], "classname" ).size;
        tz_remove( names[ i ], "classname" );
    }
    println( "TZ: zombie boards removed " + n );
}

tz_remove( name, key )
{
    list = getentarray( name, key );
    for ( i = 0; i < list.size; i++ )
        list[ i ] delete();
}

// Inside the bus or on its roof.
tz_onbus( bus )
{
    l = bus worldtolocalcoords( self.origin );
    return l[ 0 ] > -95 && l[ 0 ] < 385 && abs( l[ 1 ] ) < 70 && l[ 2 ] > 12 && l[ 2 ] < 230;
}

// Reads the bus route out of the map, then finds the ground under it every 100 inches.
tz_busroute( bus )
{
    nodes = [];
    level.tz_nodes = [];
    level.tz_nodeat = [];
    node = getvehiclenode( "BUS_START", "targetname" );
    while ( isdefined( node ) && nodes.size < 400 )
    {
        level.tz_nodes[ nodes.size ] = node;
        nodes[ nodes.size ] = node.origin;
        if ( !isdefined( node.target ) )
            break;
        node = getvehiclenode( node.target, "targetname" );
        if ( isdefined( node ) && isdefined( node.targetname ) && node.targetname == "BUS_START" )
            break;
    }
    println( "TZBUS: route nodes " + nodes.size );

    level.tz_route = [];
    carry = 0;
    gone = 0;
    level.tz_nodeat[ 0 ] = 0;
    for ( i = 0; i + 1 < nodes.size; i++ )
    {
        a = nodes[ i ];
        b = nodes[ i + 1 ];
        len = distance2d( a, b );
        gone += len;
        level.tz_nodeat[ i + 1 ] = gone;
        if ( len < 1 )
            continue;
        for ( d = carry; d < len; d += 100 )
        {
            spot = a + ( b - a ) * ( d / len );
            hit = bullettrace( spot + ( 0, 0, 70 ), spot - ( 0, 0, 250 ), 0, bus );
            if ( hit[ "fraction" ] < 1 )
                spot = ( spot[ 0 ], spot[ 1 ], hit[ "position" ][ 2 ] );
            level.tz_route[ level.tz_route.size ] = spot;
            if ( level.tz_route.size % 15 == 0 )
                wait 0.05;
        }
        carry = d - len;
    }

    // Fill cracks that are shorter than the bus (the lava at the depot), so no wheel drops into them.
    tz_closeup( 1 );
    tz_closeup( -1 );

    // Even out small bumps.
    for ( turn = 0; turn < 2; turn++ )
    {
        old = level.tz_route;
        for ( i = 1; i + 1 < old.size; i++ )
            level.tz_route[ i ] = ( old[ i - 1 ] + old[ i ] * 2 + old[ i + 1 ] ) / 4;
        wait 0.05;
    }
    level.tz_routelen = ( level.tz_route.size - 1 ) * 100;
}

tz_routepoint( dist )
{
    if ( dist < 0 )
        dist = 0;
    if ( dist > level.tz_routelen - 1 )
        dist = level.tz_routelen - 1;
    k = int( dist / 100 );
    f = ( dist - k * 100 ) / 100;
    return level.tz_route[ k ] + ( level.tz_route[ k + 1 ] - level.tz_route[ k ] ) * f;
}


// way 1: every height becomes the highest one within 300 inches. way -1: the lowest one.
tz_closeup( way )
{
    old = level.tz_route;
    for ( i = 0; i < old.size; i++ )
    {
        best = old[ i ][ 2 ];
        for ( k = i - 3; k <= i + 3; k++ )
            if ( k >= 0 && k < old.size && ( old[ k ][ 2 ] - best ) * way > 0 )
                best = old[ k ][ 2 ];
        level.tz_route[ i ] = ( old[ i ][ 0 ], old[ i ][ 1 ], best );
        if ( i % 100 == 99 )
            wait 0.05;
    }
}

// Checks that the invisible floor really carries riders. Someone who isn't carried stays at
// the same spot in the world while the bus drives away under them. If that happens twice in
// a row, the game's own driving takes over.
tz_riders( bus )
{
    bad = 0;
    for ( ;; )
    {
        wait 0.05;
        fast = length( level.tz_busvel );
        for ( i = 0; i < level.players.size; i++ )
        {
            p = level.players[ i ];
            if ( !isalive( p ) || !p tz_onbus( bus ) || !p isonground() || fast < 20 )
            {
                p.tz_ridefrom = undefined;
                continue;
            }
            l = bus worldtolocalcoords( p.origin );
            if ( level.tz_way == 1 )
            {
                // the door steps and the roof have no floor of their own
                if ( fast < 150 || l[ 1 ] < -38 || l[ 2 ] > 60 || l[ 0 ] < 0 )
                {
                    p.tz_ridefrom = undefined;
                    continue;
                }
                if ( !isdefined( p.tz_ridefrom ) )
                {
                    p.tz_ridefrom = p.origin;
                    p.tz_ridetime = gettime();
                    p.tz_ridebus = bus.origin;
                }
                else if ( gettime() >= p.tz_ridetime + 500 )
                {
                    me = distance2d( p.origin, p.tz_ridefrom );
                    it = distance2d( bus.origin, p.tz_ridebus );
                    p.tz_ridefrom = undefined;
                    if ( me > it * 0.3 )
                        bad = 0;
                    else
                        bad++;
                    if ( bad == 1 || bad == 2 )
                        println( "TZBUS: bus moved " + int( it ) + ", rider only " + int( me ) );
                    if ( bad >= 2 && !level.tz_camp )
                    {
                        level.tz_way = 2;
                        println( "TZBUS: the floor doesn't carry, changing to way 2" );
                        iprintln( "Bus: ^3changing to the game's own driving" );
                    }
                }
                continue;
            }
            if ( !level.tz_assist )
                continue;
            // Way 2, rolling back: keep the rider's own walking and add the speed of the bus.
            move = p getnormalizedmovement();
            if ( !isdefined( move ) )
                move = ( 0, 0, 0 );
            push = level.tz_busvel * 1.1;
            walk = 190;
            if ( p getstance() == "crouch" )
                walk = 95;
            yaw = ( 0, p getplayerangles()[ 1 ], 0 );
            push += ( anglestoforward( yaw ) * move[ 0 ] + anglestoright( yaw ) * move[ 1 ] ) * walk;
            p setvelocity( ( push[ 0 ], push[ 1 ], level.tz_busvel[ 2 ] ) );
        }
    }
}

// ---------------------------------------------------------------- the bus driver
// He uses TranZit's own voice lines and movements.

tz_driver( bus )
{
    d = getent( "bus_driver_head", "targetname" );
    if ( !isdefined( d ) )
    {
        println( "TZBUS: no driver" );
        return;
    }
    level.tz_driver = d;
    d.tz_say = undefined;
    println( "TZBUS: driver voice " + soundexists( "vox_bus_player_enter_0" ) + " " + soundexists( "vox_bus_ride_generic_0" ) );
    d thread tz_drivermoves();
    d thread tz_driverhit();
    d thread tz_driverboard( bus );
    d thread tz_driverplaces( bus );
    d thread tz_driverrides();
}

// Asks him to say something. He finishes his sentence first, and skips what comes meanwhile.
tz_say( line, count )
{
    if ( isdefined( self.tz_line ) )
        return;
    self.tz_line = line;
    self.tz_alias = "vox_bus_" + line + "_" + randomint( count );
}

// Players getting on and off.
tz_driverboard( bus )
{
    was = 0;
    told = -60000;
    for ( ;; )
    {
        wait 0.25;
        n = 0;
        for ( i = 0; i < level.players.size; i++ )
            if ( isalive( level.players[ i ] ) && level.players[ i ] tz_onbus( bus ) )
                n++;
        if ( n > was && gettime() > told + 12000 )
        {
            told = gettime();
            self tz_say( "player_enter", 1 );
        }
        else if ( n < was && gettime() > told + 12000 )
        {
            told = gettime();
            self tz_say( "player_exit", 1 );
        }
        was = n;
    }
}

// A remark now and then while it drives.
tz_driverrides()
{
    for ( ;; )
    {
        level waittill( "tz_bus_driving" );
        wait 9;
        while ( length( level.tz_busvel ) > 100 )
        {
            self tz_say( "ride_generic", 5 );
            wait randomfloatrange( 28, 45 );
        }
    }
}

// He announces each place when the bus gets close to it.
tz_driverplaces( bus )
{
    spots = strtok( "station -6785 5300;tunnel -11620 -1000;diner -5100 -7300;farm 7900 -5700;corn 10100 -1500;power 10700 7600;town 1450 -450;bridge -2800 -600", ";" );
    last = "station";
    for ( ;; )
    {
        wait 1;
        if ( length( level.tz_busvel ) < 50 )
            continue;
        for ( i = 0; i < spots.size; i++ )
        {
            p = strtok( spots[ i ], " " );
            if ( p[ 0 ] == last || distance2d( bus.origin, ( float( p[ 1 ] ), float( p[ 2 ] ), 0 ) ) > 2300 )
                continue;
            last = p[ 0 ];
            println( "TZBUS: driver announces " + last );
            self tz_say( "near_" + last + ( 1 + randomint( 5 ) ), 1 );
            break;
        }
    }
}

// Hit him and he complains, a little angrier each time.
tz_driverhit()
{
    self setcandamage( 1 );
    hits = 0;
    for ( ;; )
    {
        self.health = 100000;
        self waittill( "damage", amount, attacker );
        self.health = 100000;
        if ( isdefined( self.tz_line ) )
            continue;
        hits++;
        if ( hits < 4 )
            self tz_say( "player_" + hits + "attack", 3 );
        else
        {
            hits = 0;
            self tz_say( "player_pissed", 3 );
        }
        wait 1;
    }
}

// ---------------------------------------------------------------- board walls
// Every window that zombies used to climb through can be boarded up by any player.
// The boards are TranZit's own, and solid wood to the game: bullets lose power in them,
// grenades bounce off. An invisible wall keeps players out until the last board is down.

tz_wallprecache()
{
    for ( i = 1; i <= 6; i++ )
        precachemodel( "p6_anim_zm_barricade_board_0" + i );
    for ( i = 1; i <= 5; i++ )
        precachemodel( "p6_anim_zm_barricade_board_bus_0" + i );
    precachemodel( "collision_clip_wall_32x32x10" );
    precachemodel( "collision_clip_wall_128x128x10" );
    precachemodel( "collision_clip_128x128x10" );
    level._effect[ "tz_wood" ] = loadfx( "impacts/fx_large_woodhit" );
    level._effect[ "tz_wood2" ] = loadfx( "impacts/fx_xtreme_wood_hit_mp" );
}

tz_walls()
{
    wait 0.3;
    tz_remove( "zbarrier_zmcore_BasicWoodBarrier", "classname" );
    tz_remove( "zbarrier_zmcore_MagicBox", "classname" );       // the mystery box
    tz_remove( "zbarrier_zmcore_BasicWoodBarrier_hide_pieces", "classname" );
    level.tz_walls = [];
    text = "360.4 566.3 -9 0;898.2 -123.1 -10 90;-4400 -8035 -32 90;-5568.1 -8035.4 31 90;-6432 -8035 31 90;-5032 -8035 -30 90;1924 212 119 270;-7061 5521 -26 270;-7028 5093 -25 90;-6654.9 4065.3 -25 89.8;-6449 5689 -25 270;12523 8372.3 -721 180;11572.3 7402 -725 90;756.7 -1566.6 159 90;7799.3 -6479.2 147 30.2;7799.3 -6479.2 276 30.2;-6956 4005.5 -24 90;-6244.8 5078.6 -25 270;8558 -5354 295 180";
    text2 = "2521.8 -373.9 -32 184.4;1328.6 -2975.5 59 60;2357.7 -843.1 -25 90;752.4 -831.7 151 0;8856.1 -6528.2 143 148.6;7628.8 -5039.4 67 359.4;8566.5 -5461 75 197.8;7801 -4591 75 270;8190 -4533 79 270;1326.5 376.7 -273 180;1474.7 -280.5 -273 90;1954.7 -280.5 -273 90;2259.3 -26.5 -273 270;10629.7 8981 -321 270;700 647 -9 270;-6437.9 5237.2 -25 225.6;845 -812 -24 90;1073 808 -9 0;2529 374 -25 180";
    spots = strtok( text + ";" + text2, ";" );
    for ( i = 0; i < spots.size; i++ )
    {
        p = strtok( spots[ i ], " " );
        tz_wall( ( float( p[ 0 ] ), float( p[ 1 ] ), float( p[ 2 ] ) ), float( p[ 3 ] ) );
        wait 0.05;
    }
    println( "TZWALL: " + level.tz_walls.size + " places for walls" );
    sounds = strtok( "wpn_grenade_bounce_wood prj_bullet_impact_large_wood prj_impact_wood exp_debris_wood fly_land_npc_wood melee_knife_hit_wood zmb_break_boards zmb_repair_boards tz_wood_break tz_wood_nail", " " );
    for ( i = 0; i < sounds.size; i++ )
        println( "TZWALL: sound " + sounds[ i ] + " " + soundexists( sounds[ i ] ) );
    // Two at the depot start out finished, to shoot at.
    for ( i = 0; i < level.tz_walls.size && !level.tz_camp; i++ )
        if ( distance( level.tz_walls[ i ].origin, ( -7061, 5521, 0 ) ) < 130 || distance( level.tz_walls[ i ].origin, ( -6449, 5689, 0 ) ) < 130 )
            for ( k = 0; k < 6; k++ )
                level.tz_walls[ i ] thread tz_addboard( undefined );
}

// Tests the breaking rules by itself, at a wall far away from everyone, and writes the
// results to the log: how much damage bullets lose in a board, and what rockets and bolts do.
tz_selftest()
{
    level waittill( "connected", player );
    player waittill( "spawned_player" );
    wait 6;
    w = undefined;
    for ( i = 0; i < level.tz_walls.size; i++ )
        if ( !isdefined( level.tz_walls[ i ].bus ) && distance( level.tz_walls[ i ].origin, ( 11572, 7442, -716 ) ) < 100 )
            w = level.tz_walls[ i ];
    if ( !isdefined( w ) )
        return;
    b = w.boards[ 2 ];
    target = spawn( "script_model", b.origin - w.out * 45 );
    target.angles = b.angles;
    target setmodel( "p6_anim_zm_barricade_board_01" );
    target setcandamage( 1 );
    guns = strtok( "an94_mp an94_mp+fmj hk416_mp sa58_mp mp7_mp mp7_mp+fmj pdw57_mp insas_mp lsat_mp lsat_mp+fmj hamr_mp dsr50_mp dsr50_mp+fmj svu_mp fiveseven_mp fiveseven_mp+fmj kard_mp judge_mp 870mcs_mp saiga12_mp ksg_mp", " " );
    for ( way = 0; way < 2; way++ )
    {
        if ( way )
        {
            for ( k = 0; k < 6; k++ )
                w thread tz_addboard( undefined );
            wait 0.2;
        }
        for ( i = 0; i < guns.size; i++ )
        {
            target.health = 100000;
            for ( k = 0; k < 6; k++ )
                w.boards[ k ].shots = 0;
            magicbullet( guns[ i ], b.origin + w.out * 50, target.origin );
            wait 0.3;
            println( "TZTEST: " + guns[ i ] + " boards " + way + " damage " + ( 100000 - target.health ) );
        }
    }
    target delete();
    arms = strtok( "usrpg_mp crossbow_mp smaw_mp", " " );
    for ( i = 0; i < arms.size; i++ )
    {
        for ( k = w tz_wallcount(); k < 6; k++ )
            w thread tz_addboard( undefined );
        wait 0.3;
        magicbullet( arms[ i ], w.boards[ 2 ].origin + w.out * 300, w.boards[ 2 ].origin );
        wait 4;
        println( "TZTEST: " + arms[ i ] + " leaves " + w tz_wallcount() + "/6" );
    }
    // the same with explosives lying near the wall, at two distances
    arms = strtok( "frag_grenade_mp sticky_grenade_mp satchel_charge_mp", " " );
    for ( i = 0; i < arms.size; i++ )
        for ( far = 30; far <= 150; far += 120 )
        {
            for ( k = w tz_wallcount(); k < 6; k++ )
                w thread tz_addboard( undefined );
            wait 0.3;
            if ( !isdefined( player ) )
                return;
            g = player magicgrenadetype( arms[ i ], w.origin + w.out * far + ( 0, 0, 12 ), ( 0, 0, 0 ), 1 );
            wait 1.5;
            if ( isdefined( g ) )
                g detonate( player );
            wait 0.5;
            println( "TZTEST: " + arms[ i ] + " at " + far + " inches leaves " + w tz_wallcount() + "/6" );
        }
    println( "TZTEST: finished" );
}

// Finds the narrowest spot of the opening, so the boards end inside the frame on both sides.
tz_wall( origin, yaw )
{
    out = anglestoforward( ( 0, yaw, 0 ) );
    right = anglestoright( ( 0, yaw, 0 ) );
    best = 999;
    spot = origin + out * 30 + ( 0, 0, 45 );
    for ( x = -12; x <= 48; x += 4 )
    {
        p = origin + out * x + ( 0, 0, 45 );
        a = distance( p, bullettrace( p, p + right * 90, 0, undefined )[ "position" ] );
        b = distance( p, bullettrace( p, p - right * 90, 0, undefined )[ "position" ] );
        if ( a < 8 || b < 8 || a + b > 112 || a + b > best - 1 )
            continue;
        best = a + b;
        spot = p + right * ( ( a - b ) / 2 );
    }
    low = bullettrace( spot, spot - ( 0, 0, 90 ), 0, undefined )[ "position" ][ 2 ];
    high = bullettrace( spot, spot + ( 0, 0, 100 ), 0, undefined )[ "position" ][ 2 ];
    if ( high > low + 84 )
        high = low + 84;

    w = spawnstruct();
    w.origin = ( spot[ 0 ], spot[ 1 ], low );
    w.out = out;
    w.right = right;
    w.yaw = yaw;
    w.wide = min( best, 104 );
    w.tall = high - low;
    w.boards = [];
    w.lastboom = 0;
    for ( i = 0; i < 6; i++ )
    {
        b = spawnstruct();
        b.number = i + 1;
        b.origin = w.origin + ( 0, 0, 6 + i * ( w.tall - 12 ) / 5 );
        b.angles = ( randomfloatrange( -3.5, 3.5 ), yaw + 90, 0 );
        w.boards[ i ] = b;
    }
    level.tz_walls[ level.tz_walls.size ] = w;
    println( "TZWALL: spot " + w.origin + " yaw " + yaw + " opening " + int( best ) + " tall " + int( w.tall ) );
}

// The windows of the bus. They are small, so 3 boards fill one. Everything about them is
// kept in bus coordinates ( forward, left, up ), because the bus drives around.
tz_buswalls( bus )
{
    while ( !isdefined( level.tz_walls ) || level.tz_walls.size < 38 )
        wait 0.1;
    //                    forward left  sill  facing  wide  tall
    windows = "-45 73 82 90 28 36;4 73 82 90 46 36;60 73 82 90 46 36;116 73 82 90 46 36;172 73 82 90 46 36;228 73 82 90 46 36;334 73 82 90 36 36";
    windows += ";-45 -73 82 -90 28 36;4 -73 82 -90 46 36;116 -73 82 -90 46 36;172 -73 82 -90 46 36;228 -73 82 -90 46 36";
    windows += ";367.5 0 81 0 108 35;-88.5 -26 84 180 48 40;-88.5 28 84 180 50 40";
    list = strtok( windows, ";" );
    for ( i = 0; i < list.size; i++ )
    {
        p = strtok( list[ i ], " " );
        w = spawnstruct();
        w.bus = bus;
        w.local = ( float( p[ 0 ] ), float( p[ 1 ] ), float( p[ 2 ] ) );
        w.yaw = float( p[ 3 ] );
        w.localout = anglestoforward( ( 0, w.yaw, 0 ) );
        w.localright = anglestoright( ( 0, w.yaw, 0 ) );
        w.wide = float( p[ 4 ] );
        w.tall = float( p[ 5 ] );
        w.boards = [];
        w.lastboom = 0;
        for ( k = 0; k < 3; k++ )
        {
            b = spawnstruct();
            b.number = k + 1;
            b.local = w.local + ( 0, 0, 6 + k * ( w.tall - 12 ) / 2 );
            if ( w.wide > 60 )      // the windshield takes the long boards
            {
                b.model = "p6_anim_zm_barricade_board_0" + ( 2 + k % 2 );
                b.localangles = ( randomfloatrange( -1.5, 1.5 ), w.yaw + 90, 0 );
            }
            else                    // the short bus boards stand upright in their file
            {
                b.model = "p6_anim_zm_barricade_board_bus_0" + ( 1 + randomint( 5 ) );
                b.localangles = ( 90 + randomfloatrange( -3, 3 ), w.yaw + 90, 0 );
            }
            w.boards[ k ] = b;
        }
        w tz_wallnow();
        level.tz_walls[ level.tz_walls.size ] = w;
    }
    println( "TZWALL: " + list.size + " bus windows" );
}

// Where a bus window is in the world right now.
tz_wallnow()
{
    if ( !isdefined( self.bus ) )
        return;
    self.origin = self.bus localtoworldcoords( self.local );
    self.out = self.bus localtoworldcoords( self.local + self.localout ) - self.origin;
    self.right = self.bus localtoworldcoords( self.local + self.localright ) - self.origin;
    for ( i = 0; i < self.boards.size; i++ )
        self.boards[ i ].origin = self.bus localtoworldcoords( self.boards[ i ].local );
}

tz_wallcount()
{
    n = 0;
    for ( i = 0; i < self.boards.size; i++ )
        if ( isdefined( self.boards[ i ].ent ) )
            n++;
    return n;
}

// Where something is, seen from the wall: ( through it, along it, up ).
tz_walllocal( spot )
{
    if ( isdefined( self.bus ) )
    {
        d = self.bus worldtolocalcoords( spot ) - self.local;
        return ( vectordot( d, self.localout ), vectordot( d, self.localright ), d[ 2 ] );
    }
    d = spot - self.origin;
    return ( vectordot( d, self.out ), vectordot( d, self.right ), d[ 2 ] );
}

tz_nearwall()
{
    if ( !isdefined( level.tz_walls ) )
        return undefined;
    best = undefined;
    bestfar = 999;
    for ( i = 0; i < level.tz_walls.size; i++ )
    {
        w = level.tz_walls[ i ];
        deep = 75;
        low = -70;
        high = 70;
        if ( isdefined( w.bus ) )
        {
            if ( distance( self.origin, w.bus.origin ) > 500 )
                continue;
            deep = 52;      // from the seats or from right outside, not from the roof
            low = -95;
            high = 30;
        }
        else if ( distance( self.origin, w.origin ) > 130 )
            continue;
        l = w tz_walllocal( self.origin );
        if ( abs( l[ 0 ] ) > deep || abs( l[ 1 ] ) > w.wide / 2 + 20 || l[ 2 ] < low || l[ 2 ] > high )
            continue;
        far = abs( l[ 0 ] ) + abs( l[ 1 ] );
        if ( far < bestfar )
        {
            bestfar = far;
            best = w;
        }
    }
    if ( isdefined( best ) )
        best tz_wallnow();
    return best;
}

// Is anyone standing in the doorway itself?
tz_wallblocked()
{
    low = -70;
    if ( isdefined( self.bus ) )
        low = -30;          // standing next to a bus window is fine, climbing through it isn't
    for ( i = 0; i < level.players.size; i++ )
    {
        if ( !isalive( level.players[ i ] ) )
            continue;
        l = self tz_walllocal( level.players[ i ].origin );
        if ( abs( l[ 0 ] ) < 22 && abs( l[ 1 ] ) < self.wide / 2 + 10 && l[ 2 ] > low && l[ 2 ] < self.tall )
            return 1;
    }
    return 0;
}

// Puts up the next missing board. It flies out of the player's hands and lands with a small knock.
tz_addboard( player )
{
    order = strtok( "2 0 4 1 5 3", " " );
    if ( self.boards.size == 3 )
        order = strtok( "1 0 2", " " );
    self tz_wallnow();
    b = undefined;
    for ( i = 0; i < order.size; i++ )
        if ( !isdefined( self.boards[ int( order[ i ] ) ].ent ) )
        {
            b = self.boards[ int( order[ i ] ) ];
            break;
        }
    if ( !isdefined( b ) )
        return;
    b.team = undefined;
    if ( isdefined( player ) )
        b.team = player.team;
    if ( isdefined( self.bus ) )
    {
        self tz_addbusboard( b, player );
        return;
    }
    side = 1;
    start = b.origin;
    if ( isdefined( player ) )
    {
        if ( self tz_walllocal( player.origin )[ 0 ] < 0 )
            side = -1;
        start = player.origin + ( 0, 0, 30 ) + anglestoforward( ( 0, player getplayerangles()[ 1 ], 0 ) ) * 22;
    }
    e = spawn( "script_model", start );
    e setmodel( "p6_anim_zm_barricade_board_0" + b.number );
    e.angles = b.angles;
    b.ent = e;
    if ( !isdefined( self.clip ) )
    {
        self.clip = spawn( "script_model", self.origin + ( 0, 0, 60 ), 1 );
        self.clip.angles = ( 0, self.yaw + 90, 0 );
        self.clip setmodel( "collision_clip_wall_128x128x10" );
    }
    if ( isdefined( player ) )
    {
        e endon( "tz_gone" );
        e notsolid();
        e.angles = b.angles + ( 25 * side, 14, 20 );
        e moveto( b.origin + self.out * side * 5, 0.32, 0.1, 0.12 );
        e rotateto( b.angles, 0.32, 0.1, 0.12 );
        wait 0.32;
        e moveto( b.origin - self.out * side * 0.8, 0.06 );
        wait 0.06;
        e moveto( b.origin, 0.08, 0, 0.05 );
        playfx( level._effect[ "tz_wood" ], b.origin + self.right * self.wide * 0.4 + self.out * side * 2, self.out * side );
        playfx( level._effect[ "tz_wood" ], b.origin - self.right * self.wide * 0.4 + self.out * side * 2, self.out * side );
        e tz_woodsound();
        earthquake( 0.12, 0.25, b.origin, 130 );
        wait 0.1;
        e solid();
    }
    println( "TZWALL: board up, " + self tz_wallcount() + "/6" );
    self thread tz_boardhits( b, e );
}

// The same for a bus window: the board is tied to the bus the whole time, so it also
// flies to the right spot while the bus drives.
tz_addbusboard( b, player )
{
    bus = self.bus;
    from = bus worldtolocalcoords( player.origin + ( 0, 0, 30 ) + anglestoforward( ( 0, player getplayerangles()[ 1 ], 0 ) ) * 22 );
    side = 1;
    if ( self tz_walllocal( player.origin )[ 0 ] < 0 )
        side = -1;
    e = spawn( "script_model", bus localtoworldcoords( from ) );
    e setmodel( b.model );
    b.ent = e;
    e endon( "tz_gone" );
    e notsolid();
    turn = ( 22 * side, 12, 0 );
    steps = strtok( "0 0.05 0.18 0.38 0.6 0.8 0.94 1.02 1", " " );
    for ( i = 0; i < steps.size; i++ )
    {
        k = float( steps[ i ] );
        if ( i )
        {
            wait 0.05;
            e unlink();
        }
        e linkto( bus, "", from + ( b.local - from ) * k, b.localangles + turn * ( 1 - k ) );
    }
    if ( !isdefined( self.clip ) )
    {
        // keeps players from climbing through
        self.clip = spawn( "script_model", self.origin );
        kind = "collision_clip_wall_32x32x10";
        if ( self.wide > 60 )
            kind = "collision_clip_wall_128x128x10";
        self.clip setmodel( kind );
        self.clip linkto( bus, "", self.local + ( 0, 0, self.tall / 2 ), ( 0, self.yaw + 90, 0 ) );
    }
    self tz_wallnow();
    playfx( level._effect[ "tz_wood" ], b.origin + self.right * self.wide * 0.4 + self.out * side * 2, self.out * side );
    playfx( level._effect[ "tz_wood" ], b.origin - self.right * self.wide * 0.4 + self.out * side * 2, self.out * side );
    e tz_woodsound();
    earthquake( 0.12, 0.25, b.origin, 130 );
    e solid();
    println( "TZWALL: bus board up, " + self tz_wallcount() + "/3" );
    self thread tz_boardhits( b, e );
}

tz_woodsound()
{
    if ( soundexists( "tz_wood_nail" ) )
        self playsound( "tz_wood_nail" );
    else
        self playsound( "wpn_grenade_bounce_wood" );
}

// Listens for everything that hits this board.
tz_boardhits( b, e )
{
    e endon( "death" );
    e endon( "tz_gone" );
    e setcandamage( 1 );
    b.shots = 0;
    for ( ;; )
    {
        e.health = 100000;
        e waittill( "damage", damage, attacker, dir, point, mod, model, tag, part, weapon, flags );
        if ( !isdefined( mod ) )
            mod = "";
        if ( !isdefined( weapon ) )
            weapon = "";
        if ( isdefined( attacker ) && isplayer( attacker ) && attacker istestclient() && isdefined( b.team ) && b.team == attacker.team )
            continue;
        // 20 bullets shoot a board off, whoever fires them. Every shotgun pellet counts as one.
        if ( issubstr( mod, "BULLET" ) )
        {
            b.shots++;
            if ( b.shots == 1 || b.shots % 5 == 0 )
                println( "TZWALL: board " + b.number + " has " + b.shots + " bullet holes (" + weapon + " " + damage + ")" );
            if ( b.shots == 10 || b.shots == 15 )
            {
                playfx( level._effect[ "tz_wood" ], e.origin, self.out );
                e tz_woodsound();
            }
            // it comes loose on one side first
            if ( b.shots == 15 && !isdefined( self.bus ) )
                e rotateto( b.angles + ( 5, 0, 0 ), 0.12 );
            if ( b.shots < 20 )
                continue;
            from = b.origin;
            if ( isdefined( attacker ) )
                from = attacker.origin;
            self thread tz_dropboard( b, from, 1 );
            continue;
        }
        println( "TZWALL: board " + b.number + " hit by " + weapon + " " + mod + " " + damage );
        if ( mod == "MOD_MELEE" || mod == "MOD_BAYONET" )
        {
            // its own thread: taking a board down ends this one
            self thread tz_knifehit( attacker, b );
            continue;
        }
        if ( !issubstr( mod, "PROJECTILE" ) && !issubstr( mod, "EXPLOSIVE" ) && !issubstr( mod, "GRENADE" ) && mod != "MOD_IMPACT" )
            continue;
        count = 0;
        if ( issubstr( weapon, "smaw" ) || issubstr( weapon, "usrpg" ) || issubstr( weapon, "fhj18" ) )
            count = 3;
        else if ( ( issubstr( weapon, "explosive_bolt" ) || issubstr( weapon, "crossbow" ) ) && mod != "MOD_IMPACT" && !issubstr( mod, "RIFLE" ) )
            count = 2;
        else if ( issubstr( weapon, "dynamite" ) )
            count = 6;
        else if ( mod != "MOD_IMPACT" && damage >= 60 && !maps\mp\killstreaks\_killstreaks::iskillstreakweapon( weapon ) )
        {
            // Anything else that goes off close to the wall. Under 60 damage it was too far away.
            count = 1;      // frag, semtex, grenade launcher
            if ( issubstr( weapon, "satchel" ) || issubstr( weapon, "claymore" ) || issubstr( weapon, "bouncingbetty" ) )
                count = 2;
        }
        // One explosion hits several boards at once, but only counts once.
        if ( !count || gettime() - self.lastboom < 150 )
            continue;
        self.lastboom = gettime();
        if ( !isdefined( point ) )
            point = b.origin;
        from = point;
        if ( isdefined( attacker ) )
            from = attacker.origin;
        println( "TZWALL: " + weapon + " breaks " + count + " of " + self tz_wallcount() );
        self thread tz_breakboards( count, point, from );
    }
}

// Takes down the boards closest to the hit.
tz_breakboards( count, point, from )
{
    self tz_wallnow();
    for ( n = 0; n < count; n++ )
    {
        best = undefined;
        for ( i = 0; i < self.boards.size; i++ )
        {
            b = self.boards[ i ];
            if ( isdefined( b.ent ) && ( !isdefined( best ) || abs( b.origin[ 2 ] - point[ 2 ] ) < abs( best.origin[ 2 ] - point[ 2 ] ) ) )
                best = b;
        }
        if ( isdefined( best ) )
            self tz_dropboard( best, from, 1 );
    }
}

tz_dropboard( b, from, hard )
{
    e = b.ent;
    b.ent = undefined;
    if ( !isdefined( e ) )
        return;
    e notify( "tz_gone" );
    self tz_wallnow();
    along = ( 0, 0, 0 );
    if ( isdefined( self.bus ) )
    {
        e unlink();
        along = level.tz_busvel * 0.8;
    }
    side = 1;
    if ( self tz_walllocal( from )[ 0 ] > 0 )
        side = -1;          // flies away from whoever broke it
    e setcandamage( 0 );
    e notsolid();
    playfx( level._effect[ "tz_wood2" ], b.origin, self.out * side * -1 );
    if ( soundexists( "tz_wood_break" ) )
        playsoundatposition( "tz_wood_break", b.origin );
    else
        e tz_woodsound();
    e thread tz_boardfall( along + self.out * side * randomfloatrange( 70, 130 ) * hard + self.right * randomfloatrange( -40, 40 ) + ( 0, 0, randomfloatrange( 60, 140 ) ) );
    left = self tz_wallcount();
    println( "TZWALL: board down, " + left + "/" + self.boards.size );
    if ( !left && isdefined( self.clip ) )
        self.clip delete();
}

tz_boardfall( push )
{
    self movegravity( push, 1.1 );
    self rotatevelocity( ( randomfloatrange( -160, 160 ), randomfloatrange( -90, 90 ), randomfloatrange( -260, 260 ) ), 1.1 );
    wait 1.1;
    self delete();
}

// One knife swing = one board, however the game reports it.
tz_knifehit( attacker, b )
{
    if ( !isdefined( attacker ) )
        return;
    if ( isdefined( attacker.tz_knifed ) && gettime() - attacker.tz_knifed < 450 )
        return;
    attacker.tz_knifed = gettime();
    self tz_dropboard( b, attacker.origin, 1 );
}

// In case the game doesn't tell a board that a knife hit it: check where the player swings.
tz_knifer()
{
    self endon( "disconnect" );
    for ( ;; )
    {
        wait 0.05;
        if ( !isalive( self ) || !self meleebuttonpressed() )
            continue;
        w = self tz_nearwall();
        pressed = gettime();
        if ( isdefined( w ) && w tz_wallcount() )
        {
            wait 0.3;
            w tz_wallnow();
            if ( isalive( self ) && ( !isdefined( self.tz_knifed ) || self.tz_knifed < pressed ) )
            {
                eye = self geteye();
                aim = anglestoforward( self getplayerangles() );
                a = w tz_walllocal( eye );
                t = vectordot( aim, w.out );
                if ( abs( t ) > 0.15 )
                {
                    far = a[ 0 ] * -1 / t;
                    hit = eye + aim * far;
                    l = w tz_walllocal( hit );
                    if ( far > 0 && far < 85 && abs( l[ 1 ] ) < w.wide / 2 + 8 && l[ 2 ] > -15 && l[ 2 ] < w.tall + 20 )
                    {
                        println( "TZWALL: knife found by aim" );
                        self.tz_knifed = gettime();
                        w tz_breakboards( 1, hit, self.origin );
                    }
                }
            }
        }
        while ( isalive( self ) && self meleebuttonpressed() )
            wait 0.05;
    }
}

// Fast Hands and Dexterity put up boards twice as quick.
tz_quickhands()
{
    return self hasperk( "specialty_fastweaponswitch" ) || self hasperk( "specialty_sprintrecovery" );
}

// Stand at an opening and hold Use. A board goes up every 0.8 seconds.
tz_builder()
{
    self endon( "disconnect" );
    tip = self createfontstring( "default", 1.5 );
    tip setpoint( "CENTER", "CENTER", 0, 70 );
    tip.alpha = 0;
    tip.hidewheninmenu = 1;
    shown = "";
    for ( ;; )
    {
        wait 0.05;
        w = undefined;
        if ( isalive( self ) && !isdefined( self tz_nearcrate() ) )
            w = self tz_nearwall();
        text = "";
        door = isalive( self ) && self tz_neardoor();
        if ( door )
        {
            w = undefined;
            text = "Press ^3[{+activate}]^7 to open the bus doors";
            if ( level.tz_thebus.tz_open )
                text = "Press ^3[{+activate}]^7 to close the bus doors";
        }
        if ( isdefined( w ) )
        {
            n = w tz_wallcount();
            if ( n >= w.boards.size )
                text = "Finished - " + n + "/" + n + " boards";
            else if ( w tz_wallblocked() )
                text = "Step out of the doorway to board it up";
            else
                text = "Hold ^3[{+activate}]^7 to put up a board - " + n + "/" + w.boards.size;
            if ( !n && self isonground() && isdefined( self tz_windowspot() ) )
                text += "\n^3[{+gostand}]^7 to climb through";
        }
        if ( text != shown )
        {
            shown = text;
            if ( text != "" )
                tip settext( text );
            tip fadeovertime( 0.15 );
            tip.alpha = text != "";
        }
        if ( door && self usebuttonpressed() )
        {
            level.tz_thebus tz_usedoors( self );
            while ( isalive( self ) && self usebuttonpressed() )
                wait 0.05;
            continue;
        }
        if ( !isdefined( w ) || w tz_wallcount() >= w.boards.size || !self usebuttonpressed() || self getstance() == "prone" )
            continue;
        if ( w tz_wallblocked() )
            continue;
        bar = self createprimaryprogressbar();
        need = 800;
        if ( self tz_quickhands() )
            need = 400;
        bar updatebar( 0, 1000 / need );
        start = gettime();
        full = 0;
        while ( isalive( self ) && self usebuttonpressed() && !w tz_wallblocked() )
        {
            near = self tz_nearwall();
            if ( !isdefined( near ) || near != w )
                break;
            if ( gettime() >= start + need )
            {
                full = 1;
                break;
            }
            wait 0.05;
        }
        bar destroyelem();
        if ( full )
            w thread tz_addboard( self );
    }
}

// Every class also gets a rocket launcher and the Crossbow in this test.
tz_testguns()
{
    self endon( "disconnect" );
    for ( ;; )
    {
        self waittill( "spawned_player" );
        wait 1;
        if ( !isalive( self ) )
            continue;
        list = strtok( "usrpg_mp crossbow_mp", " " );
        for ( i = 0; i < list.size; i++ )
            if ( !self hasweapon( list[ i ] ) )
            {
                self giveweapon( list[ i ] );
                self setweaponammostock( list[ i ], tz_spare( list[ i ] ) );
            }
    }
}

// ---------------------------------------------------------------- the bus doors

tz_neardoor()
{
    bus = level.tz_thebus;
    if ( !isdefined( bus ) || !isdefined( bus.tz_open ) || distance( self.origin, bus.origin ) > 500 )
        return 0;
    l = bus worldtolocalcoords( self.origin );
    return ( abs( l[ 0 ] - 59 ) < 30 || abs( l[ 0 ] - 335 ) < 30 ) && l[ 1 ] > -125 && l[ 1 ] < -25 && l[ 2 ] > -25 && l[ 2 ] < 70;
}

// Both doors work together, like in zombies. Anyone can use them, from inside and outside.
tz_usedoors( player )
{
    if ( gettime() < self.tz_doorwait )
        return;
    if ( self.tz_open )
    {
        // don't close them on someone
        for ( i = 0; i < level.players.size; i++ )
        {
            if ( !isalive( level.players[ i ] ) )
                continue;
            l = self worldtolocalcoords( level.players[ i ].origin );
            if ( ( abs( l[ 0 ] - 59 ) < 42 || abs( l[ 0 ] - 335 ) < 42 ) && l[ 1 ] > -100 && l[ 1 ] < -50 && l[ 2 ] > -60 && l[ 2 ] < 110 )
            {
                player iprintlnbold( "Someone is standing in the doorway" );
                return;
            }
        }
    }
    self.tz_doorwait = gettime() + 1200;
    self tz_movedoors( !self.tz_open );
    if ( isdefined( level.tz_driver ) )
    {
        if ( self.tz_open )
            level.tz_driver tz_say( "doors_open", 5 );
        else
            level.tz_driver tz_say( "doors_close", 5 );
    }
    println( "TZBUS: doors open " + self.tz_open );
}

// ---------------------------------------------------------------- lava
// TranZit already marks where its lava is. It burns as hard as in zombies: 15 health every
// half second, less at the cooler edges. Nobody burns while riding the bus over it.

tz_lava()
{
    wait 1;
    list = [];
    trigs = getentarray( "lava_damage", "targetname" );
    for ( i = 0; i < trigs.size; i++ )
    {
        t = trigs[ i ];
        t.tz_heat = 1;
        if ( isdefined( t.script_float ) )
            t.tz_heat = t.script_float;
        if ( t.tz_heat < 0.1 )
            continue;
        if ( isdefined( t.target ) )
            t.tz_volume = getent( t.target, "targetname" );
        list[ list.size ] = t;
    }
    println( "TZLAVA: " + list.size + " of " + trigs.size + " lava spots" );
    for ( ;; )
    {
        wait 0.5;
        for ( i = 0; i < level.players.size; i++ )
        {
            p = level.players[ i ];
            if ( !isalive( p ) || p.sessionstate != "playing" )
                continue;
            if ( isdefined( level.tz_thebus ) && p tz_onbus( level.tz_thebus ) )
                continue;
            for ( k = 0; k < list.size; k++ )
            {
                t = list[ k ];
                if ( !p istouching( t ) || ( isdefined( t.tz_volume ) && !p istouching( t.tz_volume ) ) )
                    continue;
                p thread tz_burnglow();
                if ( !isdefined( p.tz_burntold ) || gettime() > p.tz_burntold + 4000 )
                    println( "TZLAVA: " + p.name + " burns at " + p.origin + " heat " + t.tz_heat );
                p.tz_burntold = gettime();
                hurt = 15 * t.tz_heat;
                if ( p istestclient() )
                    hurt = hurt / 4;    // bots don't see it
                p dodamage( int( max( 1, hurt ) ), p.origin, t, t, 0, "MOD_TRIGGER_HURT" );
                break;
            }
        }
    }
}

// An orange flash over the screen. (The game's own burning effect needs a picture that
// this map doesn't have, and shows a checkerboard instead.)
tz_burnglow()
{
    self notify( "tz_burnglow" );
    self endon( "tz_burnglow" );
    self endon( "disconnect" );
    if ( !isdefined( self.tz_glow ) )
    {
        h = newclienthudelem( self );
        h.x = 0;
        h.y = 0;
        h.horzalign = "fullscreen";
        h.vertalign = "fullscreen";
        h.sort = -10;
        h.color = ( 1, 0.35, 0.05 );
        h setshader( "white", 640, 480 );
        h.alpha = 0;
        self.tz_glow = h;
    }
    self.tz_glow fadeovertime( 0.1 );
    self.tz_glow.alpha = 0.3;
    wait 0.15;
    self.tz_glow fadeovertime( 0.6 );
    self.tz_glow.alpha = 0;
}

// ---------------------------------------------------------------- bullets through boards
// The game takes 15 to 30 percent off when a bullet goes through a board, depending on the
// gun (measured by the self-test). This makes it 30 percent for every gun, 10 with FMJ.

tz_playerdamage( einflictor, eattacker, idamage, idflags, smeansofdeath, sweapon, vpoint, vdir, shitloc, psoffsettime )
{
    if ( !isdefined( idflags ) || !( idflags & 8 ) || !isdefined( eattacker ) || !isplayer( eattacker ) || !isdefined( vpoint ) || !isdefined( sweapon ) )
        return idamage;
    if ( !tz_throughboard( eattacker geteye(), vpoint ) )
        return idamage;
    left = 0.8;
    if ( issubstr( sweapon, "sa58" ) || issubstr( sweapon, "dsr50" ) || issubstr( sweapon, "ballista" ) || issubstr( sweapon, "svu" ) || issubstr( sweapon, "as50" ) || weaponclass( sweapon ) == "mg" )
        left = 0.857;
    else if ( weaponclass( sweapon ) == "rifle" )
        left = 0.7;
    want = 0.7;
    if ( issubstr( sweapon, "fmj" ) )
        want = 0.9;
    now = int( max( 1, idamage * want / left + 0.5 ) );
    println( "TZWALL: " + sweapon + " through a board, " + idamage + " becomes " + now );
    return now;
}

// Did a shot from a to b go through a board?
tz_throughboard( a, b )
{
    if ( !isdefined( level.tz_walls ) )
        return 0;
    for ( i = 0; i < level.tz_walls.size; i++ )
    {
        w = level.tz_walls[ i ];
        if ( !w tz_wallcount() )
            continue;
        la = w tz_walllocal( a );
        lb = w tz_walllocal( b );
        if ( la[ 0 ] * lb[ 0 ] >= 0 )
            continue;
        k = la[ 0 ] / ( la[ 0 ] - lb[ 0 ] );
        cross = la + ( lb - la ) * k;
        if ( abs( cross[ 1 ] ) < w.wide / 2 + 6 && cross[ 2 ] > -4 && cross[ 2 ] < w.tall + 6 )
            return 1;
    }
    return 0;
}

// ---------------------------------------------------------------- vaulting
// Multiplayer maps are full of invisible blocks that tell the game "you can climb here".
// TranZit has none of them. So every player gets one of their own: it is put onto whatever
// climbable thing they are facing, and the game does the real vault when they jump.

tz_vaulter()
{
    self endon( "disconnect" );
    block = spawn( "script_model", ( 0, 0, -9000 ) );
    block setmodel( "rgg_vault_on" );
    block.kind = "rgg_vault_on";
    self thread tz_vaultend( block );
    self.tz_why = "just spawned";
    self thread tz_vaultjump();
    // the map has one real climbing piece to spare, from the diner's roof hatch
    real = undefined;
    if ( !isdefined( level.tz_realblock ) )
    {
        real = getent( "diner_hatch_mantle", "targetname" );
        if ( isdefined( real ) )
        {
            level.tz_realblock = self;
            println( "TZVAULT: " + self.name + " gets the real piece" );
        }
    }
    was = 0;
    for ( ;; )
    {
        wait 0.1;
        if ( !isalive( self ) )
            continue;
        climbing = self ismantling();
        if ( climbing && !was )
            println( "TZVAULT: the game vaults " + self.name + " at " + self.origin );
        was = climbing;
        if ( climbing || isdefined( self.tz_vaulting ) )
            continue;
        spot = undefined;
        if ( self isonground() && !( isdefined( level.tz_thebus ) && self tz_onbus( level.tz_thebus ) ) )
            spot = self tz_vaultspot();
        if ( !isdefined( spot ) )
        {
            // in the air the block stays where it was, the jump has just started
            if ( self isonground() )
                self.tz_spot = undefined;
            continue;
        }
        self.tz_spot = spot;
        self.tz_spottime = gettime();
        if ( block.kind != spot.kind )
        {
            block.kind = spot.kind;
            block setmodel( spot.kind );
        }
        if ( distance( block.origin, spot.origin ) > 2 || abs( angleclamp180( block.angles[ 1 ] - spot.angles[ 1 ] ) ) > 4 )
        {
            block.origin = spot.origin;
            block.angles = spot.angles;
            if ( isdefined( real ) )
            {
                real.origin = ( spot.edge[ 0 ], spot.edge[ 1 ], spot.top - 4 ) + spot.into * 18;
                real.angles = spot.angles;
            }
        }
    }
}

// Jump pressed in front of something climbable: if the game doesn't start its own vault,
// carry the player up and over smoothly.
tz_vaultjump()
{
    self endon( "disconnect" );
    for ( ;; )
    {
        wait 0.05;
        if ( isalive( self ) && !self jumpbuttonpressed() && self isonground() && !isdefined( self.tz_vaulting ) )
        {
            self.tz_from = self.origin;
            self.tz_window = self tz_windowspot();
            self.tz_windowtime = gettime();
        }
        if ( !isalive( self ) || !self jumpbuttonpressed() )
            continue;
        window = self.tz_window;
        if ( !isdefined( window ) || gettime() - self.tz_windowtime > 450 || isdefined( self.tz_vaulting ) )
            window = undefined;
        spot = undefined;
        if ( !isdefined( window ) && isdefined( self.tz_from ) && gettime() - self.tz_windowtime < 450 && !isdefined( self.tz_vaulting ) && !self tz_atbus() && self getstance() != "prone" )
            spot = self tz_hopspot( self.tz_from );
        if ( isdefined( window ) )
            self tz_windowvault( window );
        else if ( isdefined( spot ) )
            self tz_hop( self.tz_from, spot );
        else
        {
            if ( !isdefined( self.tz_vaulttold ) || self.tz_vaulttold != self.tz_why )
                println( "TZVAULT: jump without a spot, " + self.tz_why + " at " + self.origin );
            self.tz_vaulttold = self.tz_why;
        }
        while ( isalive( self ) && self jumpbuttonpressed() )
            wait 0.05;
    }
}


tz_vaultend( block )
{
    self waittill( "disconnect" );
    block delete();
}

// Looks for something in front of the player that is the right height, with room on top.
tz_vaultspot()
{
    self.tz_why = "nothing in front";
    me = self.origin;
    ahead = anglestoforward( ( 0, self getplayerangles()[ 1 ], 0 ) );
    hit = undefined;
    near = 62;
    for ( up = 20; up <= 50; up += 15 )
    {
        from = me + ( 0, 0, up );
        t = bullettrace( from, from + ahead * 62, 0, self );
        if ( t[ "fraction" ] == 1 || t[ "normal" ][ 2 ] > 0.6 || t[ "normal" ][ 2 ] < -0.5 )
            continue;
        far = distance( from, t[ "position" ] );
        if ( far < near )
        {
            near = far;
            hit = t;
        }
    }
    if ( !isdefined( hit ) )
        return undefined;
    n = hit[ "normal" ];
    yaw = vectortoangles( ( n[ 0 ] * -1, n[ 1 ] * -1, 0 ) )[ 1 ];
    into = anglestoforward( ( 0, yaw, 0 ) );
    self.tz_why = "looking along it";
    if ( vectordot( into, ahead ) < 0.5 )
        return undefined;

    // how high is it?
    edge = hit[ "position" ] + into * 6;
    edge = ( edge[ 0 ], edge[ 1 ], me[ 2 ] );
    t = bullettrace( edge + ( 0, 0, 84 ), edge + ( 0, 0, 14 ), 0, self );
    self.tz_why = "no top found";
    if ( t[ "fraction" ] == 1 || t[ "fraction" ] < 0.02 )
        return undefined;
    top = t[ "position" ][ 2 ];
    high = top - me[ 2 ];
    self.tz_why = "height " + int( high );
    if ( high < 19 || high > 72 )
        return undefined;

    self.tz_why = "no room above it, height " + int( high );
    from = ( me[ 0 ], me[ 1 ], top + 14 );
    t = bullettrace( from, ( edge[ 0 ], edge[ 1 ], top + 14 ) + into * 10, 0, self );
    if ( t[ "fraction" ] < 1 )
        return undefined;
    from = ( edge[ 0 ], edge[ 1 ], top + 6 ) + into * 6;
    if ( bullettrace( from, from + ( 0, 0, 44 ), 0, self )[ "fraction" ] < 1 )
        return undefined;

    // thin things get jumped over, deep ones get climbed onto
    spot = spawnstruct();
    spot.kind = "rgg_vault_on";
    spot.edge = edge;
    spot.top = top;
    spot.into = into;
    beyond = ( edge[ 0 ], edge[ 1 ], top + 10 ) + into * 32;
    if ( bullettrace( from + ( 0, 0, 6 ), beyond, 0, self )[ "fraction" ] == 1 )
    {
        ground = bullettrace( beyond, beyond - ( 0, 0, 110 ), 0, self );
        if ( ground[ "fraction" ] < 1 && ground[ "position" ][ 2 ] < top - 15 )
            spot.kind = "rgg_vault_over";
    }
    face = hit[ "position" ] + into * 4;
    spot.origin = ( face[ 0 ], face[ 1 ], top - 32 );
    spot.angles = ( 0, yaw - 90, 0 );
    return spot;
}

// ---------------------------------------------------------------- movements of the driver and the doors
// The game can only use one animation list for models here, so animtrees/tz_bus.atr has both.
#using_animtree("tz_bus");

tz_driveranims()
{
    scriptmodelsuseanimtree( #animtree );
}

tz_drivermoves()
{
    self useanimtree( #animtree );
    idle = [];
    idle[ 0 ] = %ai_zombie_bus_driver_idle_a;
    idle[ 1 ] = %ai_zombie_bus_driver_idle_b;
    idle[ 2 ] = %ai_zombie_bus_driver_idle_c;
    idle[ 3 ] = %ai_zombie_bus_driver_idle_d;
    idle[ 4 ] = %ai_zombie_bus_driver_idle;
    idle[ 5 ] = %ai_zombie_bus_driver_idle_twitch_a;
    idle[ 6 ] = %ai_zombie_bus_driver_idle_twitch_b;
    last = -1;
    for ( ;; )
    {
        if ( isdefined( self.tz_line ) )
        {
            line = self.tz_line;
            move = %ai_zombie_bus_driver_idle_dialog;
            if ( issubstr( line, "attack" ) || issubstr( line, "pissed" ) )
                move = %ai_zombie_bus_driver_idle_dialog_angry;
            else if ( line == "player_enter" )
                move = %ai_zombie_bus_driver_player_enter;
            else if ( line == "player_exit" )
                move = %ai_zombie_bus_driver_player_exit;
            else if ( line == "ride_generic" && randomint( 2 ) )
                move = %ai_zombie_bus_driver_turnback_short_dialog;
            else if ( line == "ride_generic" )
                move = %ai_zombie_bus_driver_forward_short_dialog;
            println( "TZBUS: driver says " + self.tz_alias + " " + soundexists( self.tz_alias ) );
            self setanim( move );
            self playsound( self.tz_alias );
            wait getanimlength( move );
            wait 1;
            self.tz_line = undefined;
            continue;
        }
        n = randomint( 5 );
        if ( randomint( 100 ) > 88 )
            n = 5 + randomint( 2 );
        if ( n == last )
            n = 4;
        last = n;
        self setanim( idle[ n ] );
        till = gettime() + getanimlength( idle[ n ] ) * 1000;
        // hits and passengers don't have to wait for the end of an idle movement
        while ( gettime() < till && !isdefined( self.tz_line ) )
            wait 0.05;
    }
}

tz_doorsetup()
{
    self.supportsanimscripted = 1;
    self useanimtree( #animtree );
    self.tz_doorwait = 0;
    names = strtok( "zmb_bus_door_open mpl_drone_door_open wpn_grenade_bounce_metal", " " );
    self.tz_doorsound = undefined;
    for ( i = 0; i < names.size; i++ )
        if ( !isdefined( self.tz_doorsound ) && soundexists( names[ i ] ) )
            self.tz_doorsound = names[ i ];
    println( "TZBUS: door sound " + isdefined( self.tz_doorsound ) );
    self tz_movedoors( 1 );
}

tz_movedoors( open )
{
    self.tz_open = open;
    blocks = getentarray( "bus_door_blocker", "targetname" );
    for ( i = 0; i < blocks.size; i++ )
    {
        if ( open )
            blocks[ i ] notsolid();
        else
            blocks[ i ] solid();
        if ( isdefined( self.tz_doorsound ) )
            blocks[ i ] playsound( self.tz_doorsound );
    }
    if ( open )
        self setanim( %v_zombie_bus_all_doors_open, 1, 1, 1 );
    else
        self setanim( %v_zombie_bus_all_doors_close, 1, 1, 1 );
    self thread tz_doorhold( open );
}

// Keeps the doors where they are after they have moved.
tz_doorhold( open )
{
    self notify( "tz_doormove" );
    self endon( "tz_doormove" );
    wait 1;
    if ( open )
        self setanim( %v_zombie_bus_all_doors_idle_open );
    else
        self setanim( %v_zombie_bus_all_doors_idle_closed );
}

// ============================================================================================
//                                   CAMPAIGNS: BANDITS IN TRANSIT
// Attackers push from the Bus Depot to the bank in Town, one step at a time. Then the teams
// swap sides, and whoever got farther wins the match.
//
// Settings, typed in the console before a match (seta name value):
//   camp_on 1            0 = the plain test map
//   camp_lives 10        attacker lives          camp_deflives 0     1 = defenders have lives all match
//   camp_banklives 15    defender lives at the bank
//   camp_wavea 10        seconds between attacker waves      camp_waved 15   the same for defenders
//   camp_loss 20         percent of the lives lost after 5 minutes without a point
//   camp_bomb 60         seconds until the bomb goes off     camp_laststand 1
//   camp_teamsize 4      players on each team at least. Bots keep both teams the same size
//   camp_botdiff 1       0 easy, 1 normal, 2 hard, 3 veteran       camp_bots 1
//   camp_busspeed 380    how fast the bus takes the attackers to the next area (inches a second)
//   camp_drain 360       seconds for a full charge at the power station to run out (charging takes 90)
//   camp_step 1          which step a match starts on, for testing (1 to 6)
//   camp_intro 1         0 = no film before the match
//   camp_skip 1          typed during a match: finishes the current step
// ============================================================================================

cp_set( name, def )
{
    if ( getdvar( name ) == "" )
        setdvar( name, def );
    return getdvarint( name );
}

cp_precache()
{
    precachemodel( "rgg_trinity" );
    precachemodel( "rgg_trinity_carry" );
    precachemodel( "p6_dogtags" );
    list = strtok( "waypoint_capture waypoint_defend waypoint_bomb waypoint_kill waypoint_dogtags waypoint_target waypoint_return waypoint_escort compass_waypoint_kill white black", " " );
    for ( i = 0; i < list.size; i++ )
        if ( list[ i ] != "waypoint_escort" )
            precacheshader( list[ i ] );
    level._effect[ "cp_boom" ] = loadfx( "maps/mp_maps/fx_mp_exp_bomb" );
}

cp_init()
{
    cp = spawnstruct();
    level.cp = cp;
    cp.lives = cp_set( "camp_lives", 10 );
    cp.deflives = cp_set( "camp_deflives", 0 );
    cp.banklives = cp_set( "camp_banklives", 15 );
    cp.wavea = max( 1, cp_set( "camp_wavea", 10 ) );
    cp.waved = max( 1, cp_set( "camp_waved", 15 ) );
    cp.loss = cp_set( "camp_loss", 20 );
    cp.draintime = max( 30, cp_set( "camp_drain", 360 ) );
    cp.bombtime = max( 10, cp_set( "camp_bomb", 60 ) );
    cp.laststandon = cp_set( "camp_laststand", 1 );
    cp.teamsize = max( 1, min( 9, cp_set( "camp_teamsize", 4 ) ) );
    cp.botson = cp_set( "camp_bots", 1 );
    cp.botdiff = cp_set( "camp_botdiff", 1 );
    cp.first = int( max( 0, min( 5, cp_set( "camp_step", 1 ) - 1 ) ) );
    setdvar( "camp_skip", 0 );
    cp.step = cp.first;
    cp.live = 0;
    cp.waves = gettime();
    cp.busspeed = max( 50, cp_set( "camp_busspeed", 380 ) );
    cp.travel = 0;
    cp.depart = 0;
    cp.finalpush = 0;
    cp.laststand = 0;
    cp.planted = 0;
    cp.deflimited = cp.deflives;
    cp.deflifemax = cp.banklives;
    cp.tags = [];
    cp.icons = [];
    cp.frac = 0;
    cp.target = ( -6690, 5330, -24 );

    cp.steps = [];
    //        name             attackers                                          defenders                                        bus stop  middle of the area
    cp_step( "Bus Depot",      "Capture the station",                             "Hold the station",                              0,     ( -6785, 5300, 0 ) );
    cp_step( "Diner",          "Steal the bomb and bring it to the bus",          "Keep the bomb in the garage",                   17738, ( -5100, -7300, 0 ) );
    cp_step( "Farm",           "Hold the barn and the house at the same time",    "Hold the barn or the house",                    32438, ( 7900, -5700, 0 ) );
    cp_step( "Power Station",  "Charge the bomb",                                 "Stop them from charging the bomb",              49658, ( 10700, 7600, 0 ) );
    cp_step( "Road to Town",   "Ride the bus to Town",                            "Get on the bus to stop it",                     49658, ( 10700, 7600, 0 ) );
    cp_step( "Town",           "Plant the bomb on the safe",                      "Guard the safe",                                67550, ( 1100, 100, 0 ) );

    // where each team comes in: x y z yaw
    // The fifth number is the window that leads out of there, see cp_exit. -1: only for players, bots have no path there.
    cp_spots( 0, "a", "-7138 3871 -24 64 1;-6634 4020 -24 83 2;-6406 4022 -24 95 2;-7085 4010 -24 64 1;-6550 4036 -24 88 2;-6478 4050 -24 91 2;-7137 3942 -24 63 1;-7074 3874 -24 67 1;-7075 3940 -24 65 1;-7135 4008 -24 62 1;-6484 4126 -24 92 0;-6528 4224 0 90 0;-6400 4224 0 97 0;-6272 4224 0 104 0;-6157 4262 0 111 0;-6146 4137 0 109 0;-6100 4328 -26 116 0;-6215 4274 -26 108 0;-6245 4130 0 104 0;-6570 4170 -24 87 0;-6470 4180 -24 93 0;-6340 4230 -24 101 0;-6200 4200 -24 108 0" );
    // for bots while every window out of the spawn is boarded up
    cp_spots( 7, "a", "-6484 4126 -24 91;-6325 4141 0 99;-6528 4224 0 88;-6400 4224 0 96;-6656 4224 0 81;-6245 4130 0 103;-6272 4224 0 103;-6533 4347 -24 88;-6690 4303 -24 78;-6392 4402 -24 98" );
    cp_spots( 0, "d", "-7560 5660 -24 -22 -1;-7010 5920 -24 -70 -1;-7450 6140 -24 -51 -1;-7930 5760 -24 -20 -1;-7150 5580 -24 -33 -1;-7730 6000 -24 -35 -1;-7310 5860 -24 -45 -1;-7530 5900 -24 -37 -1;-7370 5560 -24 -20 -1;-7770 5640 -24 -17 -1;-7770 5840 -24 -27 -1;-7270 5700 -24 -37 -1;-7430 5760 -24 -33 -1;-7385 6092 -24 -62 4;-7345 6062 -24 -64 4;-7308 6033 -24 -66 4;-7270 5994 -24 -68 4;-7232 5955 -24 -70 4;-7209 5912 -24 -71 4;-7186 5870 -24 -72 4;-7140 5778 -24 -75 4" );
    // for bots while the back window of the station is boarded up
    cp_spots( 7, "d", "-8064 4992 0 -15;-7936 4992 0 -18;-8064 5120 0 -37;-8192 4992 0 -18;-7936 5120 0 -30;-8192 5120 0 -30;-7808 4992 0 1;-8320 4992 0 -3;-7800 4912 -24 10;-7808 5120 0 -37" );
    cp_spots( 1, "a", "-6016 -7600 32 -8;-6040 -7496 32 -24;-6144 -7618 32 0;-5888 -7623 32 -5;-6040 -7424 32 -35;-5928 -7424 32 -78;-6004 -7828 32 17;-5933 -7843 32 21;-6272 -7656 32 3;-6152 -7829 32 -4" );
    cp_spots( 1, "d", "-4245 -7032 -32 -179;-4288 -7096 -32 174;-4190 -7091 -32 175;-4288 -6848 -32 -142;-4160 -6848 -32 -150;-4288 -7232 -32 161;-4168 -7236 -32 173;-4032 -6848 -32 -155;-4040 -7228 -32 171;-4288 -6720 -32 -132" );
    cp_spots( 2, "a", "6784 -5568 -35 -9;6741 -5667 -35 1;6656 -5568 -35 -9;6838 -5450 -35 -41;6646 -5469 -33 -23;6903 -5701 -34 3;6784 -5760 -35 11;6795 -5368 -36 -46;6656 -5760 -36 9;6903 -5781 -35 10" );
    cp_spots( 2, "d", "8628 -6065 112 119;8748 -6050 102 138;8739 -5981 80 143;8643 -5829 78 137;8739 -5829 78 143;8643 -5747 78 144;8725 -6399 140 125;8791 -5742 78 153" );
    cp_spots( 3, "a", "10368 7296 -512 26;10354 7426 -512 0;10333 7136 -512 71;10484 7162 -512 122;10450 7492 -512 31;10368 7040 -512 79;10449 7553 -512 22;10496 7040 -512 117;10235 7552 -512 -13;10308 7002 -512 97" );
    cp_spots( 3, "d", "11264 7808 -512 -165;11321 7710 -512 -176;11264 7936 -512 -135;11397 7839 -512 -150;11176 7693 -512 164;11342 7935 -512 -140;11264 8064 -512 -126;11392 8064 -502 -135" );
    cp_spots( 5, "a", "1815 -1221 0 127 0;518 -952 52 68 0;1305 -2133 -28 101 0;889 -1546 0 90 0;1470 -1603 0 110 0;1738 -2090 0 112 0;1917 -1639 -26 122 0;1987 -882 -26 141 0;1169 -1756 40 99 0;1094 -1342 0 98 0;1673 -1781 47 113 0;1719 -965 0 130 0;2020 -1414 -26 128 0;1423 -1934 -8 105 0;1280 -1472 0 104 0;1512 -2160 0 106 0;2003 -1090 -26 135 0;1670 -1544 0 117 0" );
    cp_spots( 5, "d", "1265 769 0 -136;1335 778 0 -140;1158 751 0 -131;1280 640 0 -140;1152 640 0 -131;1408 896 0 -127;1344 576 0 -148;1317 1017 -42 -94;1280 512 0 -150;1408 1024 0 -114" );
    // once the bomb is planted the attackers come in inside the bank
    cp_spots( 6, "a", "680 558 -10 -128;738 510 -10 173;818 510 -10 -148;679 380 -10 145;835 419 -10 -177;666 294 -10 132;578 294 -10 118;831 316 -10 149" );

    cp.garage = ( -4838, -7690, -24 );
    cp.barn = ( 8205, -4989, 84 );
    cp.house = ( 8057, -6560, 156 );
    cp.charger = ( 10760, 7850, -500 );
    cp.safe = ( 440, 566, -2 );

    //                   picture  middle of the map picture
    cp_picture( 0, "depot", ( -6785, 5000, -50 ) );
    cp_picture( 1, "diner", ( -6000, -7000, -50 ) );
    cp_picture( 2, "farm", ( 6900, -5700, 0 ) );
    cp_picture( 3, "power", ( 10300, 7000, -350 ) );
    cp_picture( 4, "all", ( 10300, 7000, -350 ) );
    cp_picture( 5, "town", ( 1100, 100, -50 ) );

    // the round itself: no clock and no score limit, two rounds with the sides swapped
    level.timelimitoverride = 1;
    level thread cp_rules();
}

cp_step( name, attack, defend, bus, middle )
{
    s = spawnstruct();
    s.name = name;
    s.attack = attack;
    s.defend = defend;
    s.bus = bus;
    s.middle = middle;
    level.cp.steps[ level.cp.steps.size ] = s;
}

cp_picture( step, name, middle )
{
    level.cp.steps[ step ].picture = name;
    level.cp.steps[ step ].center = middle;
}

// The minimap picture of this step, and the scorestreaks around it. On the road they follow the bus.
cp_map( step )
{
    st = level.cp.steps[ step ];
    o = st.center;
    size = 3600;
    name = st.picture;
    if ( name == "all" )
        o = level.tz_thebus.origin + ( 0, 0, 30 );
    if ( level.cp.travel )
        name = "all";       // the bus is between two areas
    if ( name == "all" )
        size = 13500;
    sk_area( name, o, size );
}

cp_mapfollow()
{
    level endon( "game_ended" );
    for ( ;; )
    {
        wait 4;
        if ( level.cp.steps[ level.cp.step ].picture == "all" )
            cp_map( level.cp.step );
    }
}

cp_spots( step, side, text )
{
    list = strtok( text, ";" );
    spots = [];
    for ( i = 0; i < list.size; i++ )
    {
        p = strtok( list[ i ], " " );
        s = spawnstruct();
        s.origin = ( float( p[ 0 ] ), float( p[ 1 ] ), float( p[ 2 ] ) );
        s.angles = ( 0, float( p[ 3 ] ), 0 );
        s.exit = 0;
        if ( p.size > 4 )
            s.exit = int( p[ 4 ] );
        spots[ i ] = s;
    }
    level.cp.spots[ step + side ] = spots;
}

// The mode's own settings would put the Team Deathmatch limits back, so they are kept off.
cp_rules()
{
    for ( ;; )
    {
        level.timelimit = 0;
        level.scorelimit = 0;
        level.roundlimit = 2;
        level.roundwinlimit = 0;
        level.roundswitch = 1;
        level.playerrespawndelay = 0;
        level.waverespawndelay = 0;
        level.playerforcerespawn = 1;
        level.bot_gametype = ::cp_botthink;
        wait 0.05;
    }
}

// Called right after Team Deathmatch has put its own functions in.
cp_hooks()
{
    level.onspawnplayer = ::cp_spawnplayer;
    level.onspawnplayerunified = ::cp_spawnunified;
    level.onrespawndelay = ::cp_respawndelay;
    level.mayspawn = ::cp_mayspawn;
    level.onplayerkilled = ::cp_killed;
    level.onplayerdamage = ::cp_damage;
    level.ontimelimit = ::tz_nothing;
    level.onscorelimit = ::tz_nothing;
    level.ondeadevent = ::tz_nothing;
    level.ononeleftevent = ::tz_nothing;
    level.onlastteamaliveevent = ::tz_nothing;
    level.onalivecountchange = ::tz_nothing;
    level.onroundendgame = ::cp_matchwinner;
    level.onroundswitch = ::cp_roundswitch;
    level.bot_gametype = ::cp_botthink;
    level.tz_buswant = ::cp_buswant;
    println( "CAMP: version 4.4, hooks in, attackers " + game[ "attackers" ] + ", round " + ( game[ "roundsplayed" ] + 1 ) );
}

cp_roundswitch()
{
    game[ "switchedsides" ] = !game[ "switchedsides" ];
}

cp_mine()
{
    if ( !isdefined( self.pers[ "team" ] ) )
        return "";
    if ( self.pers[ "team" ] == game[ "attackers" ] )
        return "a";
    if ( self.pers[ "team" ] == game[ "defenders" ] )
        return "d";
    return "";
}

// Everyone alive on one side.
cp_alive( side )
{
    list = [];
    for ( i = 0; i < level.players.size; i++ )
        if ( isalive( level.players[ i ] ) && level.players[ i ].sessionstate == "playing" && level.players[ i ] cp_mine() == side )
            list[ list.size ] = level.players[ i ];
    return list;
}

cp_countnear( side, origin, radius, height )
{
    list = cp_alive( side );
    n = 0;
    for ( i = 0; i < list.size; i++ )
        if ( distance2d( list[ i ].origin, origin ) < radius && abs( list[ i ].origin[ 2 ] - origin[ 2 ] ) < height )
            n++;
    return n;
}

cp_say( a, d )
{
    for ( i = 0; i < level.players.size; i++ )
    {
        p = level.players[ i ];
        if ( p istestclient() )
            continue;
        if ( p cp_mine() == "a" && a != "" )
            p iprintlnbold( a );
        else if ( p cp_mine() == "d" && d != "" )
            p iprintlnbold( d );
    }
}

// Good news for one side, bad news for the other.
cp_sound( winner )
{
    other = "d";
    if ( winner == "d" )
        other = "a";
    for ( i = 0; i < level.players.size; i++ )
    {
        if ( level.players[ i ] cp_mine() == winner )
            level.players[ i ] playlocalsound( "mp_war_objective_taken" );
        else if ( level.players[ i ] cp_mine() == other )
            level.players[ i ] playlocalsound( "mp_war_objective_lost" );
    }
}

// -------------------------------------------------------------------------------- the match

cp_main()
{
    level endon( "game_ended" );
    cp = level.cp;
    while ( !isdefined( level.tz_thebus ) || !isdefined( level.tz_busat ) )
        wait 0.1;
    cp_prepare();
    cp_hud();
    sk_change();
    cp_buscrate();
    cp_enter( cp.step );
    level thread cp_mapfollow();
    if ( cp.step >= 1 && cp.step <= 3 )
    {
        while ( !isdefined( level.tz_thebus.tz_open ) )
            wait 0.1;
        level.tz_thebus tz_movedoors( 1 );
    }
    level thread cp_bots();
    while ( !isdefined( level.inprematchperiod ) || level.inprematchperiod || !level.players.size )
        wait 0.1;
    wait 1;
    cp.live = 1;
    cp.pointtime = gettime();
    setgameendtime( 0 );
    level thread cp_watch();
    level thread cp_clock();
    level thread cp_wall();
    println( "CAMP: started at step " + ( cp.step + 1 ) + ", entities " + getentarray().size );

    for ( i = cp.step; i < 6; i++ )
    {
        if ( i != cp.step )
        {
            // Only the defenders are moved. The attackers get there by themselves, in the bus or on
            // foot. The road starts where the bomb was charged, so there nobody is moved.
            if ( i != 4 )
                cp_moving( 1 );
            cp.step = i;
            cp.travel = i >= 1 && i <= 3;
            cp.depart = 0;
            cp_enter( i );
            if ( i != 4 )
            {
                cp_moveall();
                cp_moving( 0 );
            }
            if ( cp.travel )
                cp_travel();
            if ( i == 5 && isdefined( cp.skipped ) )
            {
                // the road was skipped, so nobody rode to Town
                list = cp_alive( "a" );
                for ( k = 0; k < list.size; k++ )
                {
                    spot = list[ k ] cp_spot();
                    list[ k ] setorigin( spot.origin );
                }
            }
            cp.skipped = undefined;
        }
        cp_announce();
        setdvar( "camp_skip", 0 );
        switch ( i )
        {
            case 0: cp_depot(); break;
            case 1: cp_diner(); break;
            case 2: cp_farm(); break;
            case 3: cp_power(); break;
            case 4: cp_road(); break;
            case 5: cp_bank(); break;
        }
        cp.takentime = gettime();
        cp_cleanicons();
        cp_bar( 0 );
        println( "CAMP: step " + ( i + 1 ) + " done after " + int( ( gettime() - cp.pointtime ) / 1000 ) + " s" );
        if ( i < 5 )
        {
            cp_reward();
            cp_sound( "a" );
            cp_say( "^2" + cp.steps[ i ].name + " taken!  Back to " + cp.lives + " lives", "^1" + cp.steps[ i ].name + " lost" );
            wait 4;
        }
    }

    if ( !cp.laststandon )
    {
        cp_finish( game[ "attackers" ], "The safe was blown" );
        return;
    }
    cp_laststand();
}

cp_skip()
{
    if ( getdvarint( "camp_skip" ) )
    {
        setdvar( "camp_skip", 0 );
        level.cp.skipped = 1;
        println( "CAMP: step skipped" );
        return 1;
    }
    return 0;
}

// Puts all the points on the real ground, and keeps bots out of the zombies' windows.
cp_prepare()
{
    cp = level.cp;
    keys = getarraykeys( cp.spots );
    for ( i = 0; i < keys.size; i++ )
        for ( k = 0; k < cp.spots[ keys[ i ] ].size; k++ )
            cp.spots[ keys[ i ] ][ k ].origin = cp_ground( cp.spots[ keys[ i ] ][ k ].origin );
    // new places at the Depot that turn out to have no room are left out
    sides = strtok( "a d", " " );
    for ( i = 0; i < sides.size; i++ )
    {
        good = [];
        all = cp.spots[ "0" + sides[ i ] ];
        for ( k = 0; k < all.size; k++ )
        {
            if ( tz_standroom( all[ k ].origin ) )
                good[ good.size ] = all[ k ];
            else
                println( "CAMP: no room for a spawn at " + all[ k ].origin );
        }
        println( "CAMP: depot spawns " + sides[ i ] + " " + good.size + " of " + all.size );
        if ( good.size >= 8 )
            cp.spots[ "0" + sides[ i ] ] = good;
    }
    cp.garage = cp_ground( cp.garage );
    cp.barn = cp_ground( cp.barn );
    cp.house = cp_ground( cp.house );
    cp.charger = cp_ground( cp.charger );
    cp.safe = cp_ground( cp.safe );
    nodes = getallnodes();
    off = 0;
    for ( i = 0; i < nodes.size; i++ )
    {
        if ( isdefined( nodes[ i ].type ) && nodes[ i ].type == "Begin" )
        {
            setenablenode( nodes[ i ], 0 );
            off++;
        }
        if ( i % 400 == 399 )
            wait 0.05;
    }
    println( "CAMP: path nodes " + nodes.size + ", window climbs off " + off + ", safe at " + cp.safe + ", garage " + cp.garage + ", charger " + cp.charger );
}

cp_ground( spot )
{
    t = bullettrace( spot + ( 0, 0, 40 ), spot - ( 0, 0, 140 ), 0, undefined );
    if ( t[ "fraction" ] < 1 )
        return t[ "position" ] + ( 0, 0, 1 );
    return spot;
}

// Everything that belongs to a step: the bus, the crates, the bomb.
cp_enter( step )
{
    cp = level.cp;
    stop = cp.steps[ step ].bus;
    cp.busmin = 0;
    if ( step == 4 )
        cp.busmin = stop;
    cp.stop = tz_routepoint( stop + 140 );
    // it drives there by itself, unless the match starts here or a step was skipped
    if ( !cp.live || ( !cp.travel && abs( level.tz_busat - stop ) > 400 ) )
        level.tz_busjump = stop;
    cp.waves = gettime();
    cp.frac = 0;
    cp.barnzone = undefined;
    cp.housezone = undefined;
    cp_crates( step );
    cp_map( step );
    // cp.role decides which job a bot picks
    for ( i = 0; i < level.players.size; i++ )
    {
        level.players[ i ].cp_role = randomint( 100 );
        level.players[ i ].cp_goalfor = undefined;
    }
    [[ level._setteamscore ]]( game[ "attackers" ], step );
    if ( step == 1 )
        cp_bombhome();
    else if ( step > 1 )
        cp_bombonbus();
    if ( step == 5 && !cp.deflimited )
    {
        cp.deflimited = 1;
        cp_resetlives( "d" );
    }
}

cp_crates( step )
{
    cp = level.cp;
    if ( step == 4 )
        return;
    sides = strtok( "a d", " " );
    for ( i = 0; i < 2; i++ )
    {
        // on the steps with the bus, the attackers' crate is in the bus
        if ( sides[ i ] == "a" && step >= 1 && step <= 3 )
            continue;
        spots = cp.spots[ step + sides[ i ] ];
        if ( step == 0 && sides[ i ] == "a" )
            spots = cp.spots[ "7a" ];
        c = tz_wallcrate( spots[ spots.size - 1 ].origin + ( 0, 0, 20 ) );
        c.team = game[ "defenders" ];
        if ( sides[ i ] == "a" )
            c.team = game[ "attackers" ];
        println( "CAMP: crate " + sides[ i ] + " at " + c.origin );
    }
}

cp_announce()
{
    cp = level.cp;
    s = cp.steps[ cp.step ];
    cp_title( "^3STEP " + ( cp.step + 1 ) + "/6  " + s.name + ":^7 " + s.attack, "^3STEP " + ( cp.step + 1 ) + "/6  " + s.name + ":^7 " + s.defend );
    cp_say( "^3" + s.name + "^7\n" + s.attack, "^3" + s.name + "^7\n" + s.defend );
    println( "CAMP: step " + ( cp.step + 1 ) + " " + s.name );
}

// Fades the defenders out and in again while they are moved to the next area.
cp_moving( on )
{
    for ( i = 0; i < level.players.size; i++ )
    {
        p = level.players[ i ];
        if ( p istestclient() )
            continue;
        if ( on && p cp_mine() == "d" && !isdefined( p.cp_black ) )
        {
            h = newclienthudelem( p );
            h.horzalign = "fullscreen";
            h.vertalign = "fullscreen";
            h.x = 0;
            h.y = 0;
            h.sort = 50;
            h.alpha = 0;
            h setshader( "black", 640, 480 );
            p.cp_black = h;
        }
        if ( !isdefined( p.cp_black ) || ( on && p cp_mine() != "d" ) )
            continue;
        p.cp_black fadeovertime( 0.6 );
        p.cp_black.alpha = on;
    }
    wait 0.7;
}

cp_moveall()
{
    list = cp_alive( "d" );
    for ( i = 0; i < list.size; i++ )
    {
        p = list[ i ];
        spot = p cp_spot();
        p setorigin( spot.origin );
        p setplayerangles( spot.angles );
        p setvelocity( ( 0, 0, 0 ) );
        p.health = p.maxhealth;
        p thread cp_protect();
    }
    wait 0.5;
}

// -------------------------------------------------------------------------------- the ride to the next area

// The attackers get on the bus and ride to the next area. Whoever misses it walks, or comes back
// on the bus after dying.
cp_travel()
{
    cp = level.cp;
    bus = level.tz_thebus;
    name = cp.steps[ cp.step ].name;
    stop = cp.steps[ cp.step ].bus;
    cp.busfrom = level.tz_busat;
    cp_title( "^3GET ON THE BUS:^7 It leaves in a moment for the " + name, "^3GET READY:^7 The attackers are on their way to the " + name );
    cp_say( "^3Get on the bus!^7\nIt goes to the " + name, "^3" + name + "^7\nGet ready, the attackers are coming" );
    println( "CAMP: bus waits for the ride to " + name + " at " + int( level.tz_busat ) );
    if ( !bus.tz_open )
        bus tz_movedoors( 1 );
    cp_icon( "bus", bus.origin + ( 0, 0, 190 ), "waypoint_target", "" );
    skipped = 0;
    cp_timer( max( 1, int( ( cp.takentime + 10000 - gettime() ) / 1000 + 0.5 ) ) );
    for ( ;; )
    {
        wait 0.1;
        cp.pointtime = gettime();       // the 5 minutes start when the bus is there
        if ( cp_skip() )
        {
            skipped = 1;
            break;
        }
        cp_moveicon( "bus", bus localtoworldcoords( ( 140, 0, 190 ) ) );
        cp.target = bus localtoworldcoords( ( 140, 0, 40 ) );
        if ( cp.depart )
        {
            cp.frac = 0;
            cp_bar( ( level.tz_busat - cp.busfrom ) / max( 1, stop - cp.busfrom ) );
            cp_seatbots( 1 );
            if ( level.tz_busat >= stop - 8 )
                break;
            continue;
        }
            // leaves 10 seconds after the point was taken, whoever is on it
        cp_seatbots( 0 );
        if ( gettime() >= cp.takentime + 10000 )
        {
            cp.depart = 1;
            // nobody gets stuck in the closing doors
            list = cp_alive( "a" );
            for ( i = 0; i < list.size; i++ )
            {
                l = bus worldtolocalcoords( list[ i ].origin );
                if ( list[ i ] tz_onbus( bus ) && l[ 1 ] < -38 && l[ 2 ] < 90 )
                    list[ i ] setorigin( bus localtoworldcoords( ( l[ 0 ], -5, 42 ) ) );
            }
            if ( bus.tz_open )
                bus tz_movedoors( 0 );
            if ( isdefined( level.tz_driver ) )
                level.tz_driver tz_say( "doors_close", 5 );
            cp_timer( 0 );
            println( "CAMP: bus leaves after " + int( ( gettime() - cp.takentime ) / 1000 ) + " s" );
        }
    }
    if ( skipped )
    {
        level.tz_busjump = stop;
        wait 0.5;
        list = cp_alive( "a" );
        for ( i = 0; i < list.size; i++ )
        {
            if ( isdefined( list[ i ].cp_seat ) )
                continue;
            spot = list[ i ] cp_busspot();
            list[ i ] setorigin( spot.origin );
        }
    }
    cp_timer( 0 );
    cp.travel = 0;
    cp.depart = 0;
    cp.pointtime = gettime();
    cp.waves = gettime();
    cp_map( cp.step );
    wait 0.3;
    if ( !bus.tz_open )
        bus tz_movedoors( 1 );
    if ( isdefined( level.tz_driver ) )
        level.tz_driver tz_say( "doors_open", 5 );
    cp_unseatbots();
    cp_bar( 0 );
    cp_cleanicons();
    println( "CAMP: bus arrived at " + int( level.tz_busat ) );
}

// Bots can't walk into the bus by themselves. They sit down when they come close to it, and all
// that are left do so when it drives off.
cp_seatbots( all )
{
    bus = level.tz_thebus;
    list = cp_alive( "a" );
    for ( i = 0; i < list.size; i++ )
    {
        p = list[ i ];
        if ( !p istestclient() || isdefined( p.cp_seat ) )
            continue;
        if ( all || distance( p.origin, bus localtoworldcoords( ( 140, 0, 20 ) ) ) < 330 )
            p cp_sit();
    }
}

cp_sit()
{
    for ( i = 0; i < level.cp.seats.size; i++ )
    {
        s = level.cp.seats[ i ];
        if ( isdefined( s.user ) && isalive( s.user ) && isdefined( s.user.cp_seat ) && s.user.cp_seat == s )
            continue;
        if ( !isalive( self ) )
            return;
        s.user = self;
        self.cp_seat = s;
        self cancelgoal( "cp" );
        self setorigin( s.origin );
        self playerlinkto( s );
        return;
    }
}

cp_unseatbots()
{
    list = cp_alive( "a" );
    for ( i = 0; i < list.size; i++ )
    {
        p = list[ i ];
        if ( !isdefined( p.cp_seat ) )
            continue;
        p.cp_seat = undefined;
        p unlink();
        spot = p cp_besidebus();
        p setorigin( spot.origin );
        p thread cp_protect();
        p.cp_goalfor = undefined;
    }
}

// Inside the bus, at the free place farthest from the others.
cp_busspot()
{
    bus = level.tz_thebus;
    if ( self istestclient() && !level.cp.travel )
        return self cp_besidebus();
    best = 140;
    bestfar = -1;
    for ( x = 20; x <= 290; x += 45 )
    {
        o = bus localtoworldcoords( ( x, 0, 42 ) );
        far = 999 + randomint( 50 );
        for ( k = 0; k < level.players.size; k++ )
            if ( level.players[ k ] != self && isalive( level.players[ k ] ) )
                far = min( far, distance( level.players[ k ].origin, o ) );
        if ( far > bestfar )
        {
            bestfar = far;
            best = x;
        }
    }
    s = spawnstruct();
    s.origin = bus localtoworldcoords( ( best, 0, 42 ) ) + level.tz_busvel * 0.05;
    s.angles = ( 0, bus.angles[ 1 ], 0 );
    s.onbus = 1;
    return s;
}

// A path point next to the bus, for bots.
cp_besidebus()
{
    bus = level.tz_thebus;
    mid = bus localtoworldcoords( ( 140, 0, 0 ) );
    s = spawnstruct();
    s.angles = ( 0, bus.angles[ 1 ], 0 );
    nodes = getnodesinradius( mid, 520, 0, 200, "Path" );
    good = [];
    for ( i = 0; i < nodes.size; i++ )
    {
        l = bus worldtolocalcoords( nodes[ i ].origin );
        if ( abs( l[ 1 ] ) > 105 || l[ 0 ] < -130 || l[ 0 ] > 420 )
            good[ good.size ] = nodes[ i ];
    }
    if ( good.size )
        s.origin = cp_ground( good[ randomint( good.size ) ].origin ) + ( 0, 0, 2 );
    else
        s.origin = cp_ground( bus localtoworldcoords( ( randomintrange( 30, 320 ), -140, 40 ) ) ) + ( 0, 0, 2 );
    return s;
}

// The attackers' own ammo crate travels at the back of the bus.
cp_buscrate()
{
    bus = level.tz_thebus;
    c = spawn( "script_model", bus localtoworldcoords( ( -62, 28, 39 ) ) );
    c setmodel( "rgg_ammo_crate" );
    c linkto( bus, "", ( -62, 28, 39 ), ( 0, 0, 0 ) );
    c.team = game[ "attackers" ];
    c.tz_reach = 46;
    level.tz_crates[ level.tz_crates.size ] = c;
    // the seats for bots
    level.cp.seats = [];
    for ( i = 0; i < 10; i++ )
    {
        o = ( 285 - int( i / 2 ) * 52, 31 - ( i % 2 ) * 62, 41 );
        s = spawn( "script_origin", bus localtoworldcoords( o ) );
        s.angles = bus.angles;
        s linkto( bus, "", o, ( 0, 0, 0 ) );
        level.cp.seats[ i ] = s;
    }
}

// A point was taken: lives back to the top and the 5 minutes start again.
cp_reward()
{
    level.cp.pointtime = gettime();
    level.cp.finalpush = 0;
    cp_resetlives( "a" );
    if ( level.cp.deflimited )
        cp_resetlives( "d" );
}

cp_resetlives( side )
{
    for ( i = 0; i < level.players.size; i++ )
        if ( level.players[ i ] cp_mine() == side )
            level.players[ i ].cp_lives = cp_maxlives( side );
}

cp_maxlives( side )
{
    if ( side == "a" )
        return level.cp.lives;
    return level.cp.deflifemax;
}

cp_haslives( side )
{
    return side == "a" || level.cp.deflimited;
}

cp_finish( winner, text )
{
    if ( isdefined( level.cp.finished ) )
        return;
    level.cp.finished = 1;
    team = game[ "attackers" ];
    done = level.cp.step * 100 + int( level.cp.frac * 99 );
    if ( level.cp.laststand )
        done = 600;
    if ( winner == team )
        done = 1000;
    if ( !isdefined( game[ "cp_done" ] ) )
        game[ "cp_done" ] = [];
    game[ "cp_done" ][ team ] = done;
    println( "CAMP: round over, winner " + winner + ", " + text + ", attackers got " + done );
    thread maps\mp\gametypes\_globallogic::endgame( winner, text );
}

// After both rounds: whoever got farther.
cp_matchwinner( winner )
{
    a = 0;
    b = 0;
    if ( isdefined( game[ "cp_done" ] ) )
    {
        if ( isdefined( game[ "cp_done" ][ "allies" ] ) )
            a = game[ "cp_done" ][ "allies" ];
        if ( isdefined( game[ "cp_done" ][ "axis" ] ) )
            b = game[ "cp_done" ][ "axis" ];
    }
    println( "CAMP: match over, allies " + a + " axis " + b );
    if ( a > b )
        return "allies";
    if ( b > a )
        return "axis";
    return "tie";
}

// Ends the round when one side has nobody left who can come back.
cp_watch()
{
    level endon( "game_ended" );
    seen = 0;
    for ( ;; )
    {
        wait 0.5;
        cp = level.cp;
        a = 0;
        d = 0;
        ateam = 0;
        dteam = 0;
        for ( i = 0; i < level.players.size; i++ )
        {
            p = level.players[ i ];
            side = p cp_mine();
            if ( side == "" )
                continue;
            left = isalive( p ) || p cp_mayspawn();
            if ( side == "a" )
            {
                ateam++;
                a += left;
            }
            else
            {
                dteam++;
                d += left;
            }
            // someone on 0 lives got one back from a dog tag, or a point was taken
            if ( !isalive( p ) && p.sessionstate == "spectator" && p cp_mayspawn() && isdefined( p.cp_out ) && isdefined( p.hasspawned ) && p.hasspawned )
            {
                p.cp_out = undefined;
                p thread [[ level.spawnclient ]]();
            }
            else if ( !isalive( p ) && !p cp_mayspawn() )
                p.cp_out = 1;
        }
        if ( !ateam || !dteam )
        {
            seen = 0;
            continue;
        }
        seen++;
        if ( seen < 20 )
            continue;
        if ( !a && cp.laststand )
            cp_finish( "tie", "Everyone is dead, but the safe was blown" );
        else if ( !a )
            cp_finish( game[ "defenders" ], "The attackers are out of lives" );
        else if ( !d && cp.laststand )
            cp_finish( game[ "attackers" ], "Every defender is dead" );
    }
}

// Lives run away when nothing is taken: 20 percent every 5 minutes, then the Final Push.
cp_clock()
{
    level endon( "game_ended" );
    cp = level.cp;
    mark = cp.pointtime;
    losses = 0;
    for ( ;; )
    {
        wait 0.5;
        if ( cp.pointtime != mark )
        {
            mark = cp.pointtime;
            losses = 0;
        }
        if ( cp.laststand || cp.planted )
            continue;
        gone = ( gettime() - mark ) / 1000;
        if ( gone >= ( losses + 1 ) * 300 && losses < 4 )
        {
            losses++;
            if ( losses == 4 )
            {
                cp.finalpush = 1;
                cp_say( "^1FINAL PUSH!^7  No more respawns.  2 minutes to take it", "^2FINAL PUSH!^7  Hold on for 2 more minutes" );
                println( "CAMP: final push" );
                continue;
            }
            for ( i = 0; i < level.players.size; i++ )
            {
                p = level.players[ i ];
                if ( p cp_mine() == "a" && isdefined( p.cp_lives ) )
                    p.cp_lives -= int( p.cp_lives * cp.loss / 100 + 0.5 );
            }
            cp_say( "^1Too slow!^7  You lost some of your lives", "^2The attackers lost some of their lives" );
        }
        if ( cp.finalpush && gone >= 1320 )
            cp_finish( game[ "defenders" ], "The Final Push failed" );
    }
}

// -------------------------------------------------------------------------------- the steps

// One zone: attackers fill it in this many seconds, a defender inside stops them.
cp_zone( origin, radius, need )
{
    z = spawnstruct();
    z.origin = origin;
    z.radius = radius;
    z.need = need;
    z.done = 0;
    z.taken = 0;
    z.state = "free";
    z.name = "";
    return z;
}

// Gives a zone the shape that was drawn on the map: its corners, and from which height to which.
cp_zoneshape( z, text, low, high )
{
    list = strtok( text, ";" );
    z.px = [];
    z.py = [];
    for ( i = 0; i < list.size; i++ )
    {
        p = strtok( list[ i ], " " );
        z.px[ i ] = float( p[ 0 ] );
        z.py[ i ] = float( p[ 1 ] );
    }
    z.low = low;
    z.high = high;
    // the places in it where bots can stand
    z.spots = [];
    nodes = getnodesinradius( z.origin, 900, 0, 200, "Path" );
    lava = getentarray( "lava_damage", "targetname" );
    probe = spawn( "script_origin", z.origin );
    hot = 0;
    for ( i = 0; i < nodes.size; i++ )
    {
        o = nodes[ i ].origin;
        if ( !cp_inzone( z, o ) || o[ 2 ] < low + 20 )
            continue;
        if ( o[ 0 ] > -6442 && o[ 1 ] < 5280 )
            continue;       // behind the counter, no bot can walk there
        if ( cp_inlava( probe, lava, o ) )
        {
            hot++;
            continue;
        }
        z.spots[ z.spots.size ] = o;
    }
    probe delete();
    println( "CAMP: zone left out " + hot + " places in the lava" );
    println( "CAMP: zone with " + z.px.size + " corners, " + z.spots.size + " places for bots" );
}

// Would somebody standing here burn?
cp_inlava( probe, lava, o )
{
    ground = cp_ground( o );
    for ( k = 0; k < 5; k++ )
    {
        side = ( 0, 0, 4 );
        if ( k )
            side = anglestoforward( ( 0, k * 90, 0 ) ) * 26 + ( 0, 0, 4 );
        probe.origin = ground + side;
        for ( i = 0; i < lava.size; i++ )
            if ( probe istouching( lava[ i ] ) )
                return 1;
    }
    return 0;
}

cp_inzone( z, o )
{
    if ( !isdefined( z.px ) )
        return distance2d( o, z.origin ) < z.radius && abs( o[ 2 ] - z.origin[ 2 ] ) < 110;
    if ( o[ 2 ] < z.low || o[ 2 ] > z.high )
        return 0;
    // crossing an odd number of its sides on the way out means it is inside
    inside = 0;
    k = z.px.size - 1;
    for ( i = 0; i < z.px.size; i++ )
    {
        if ( ( z.py[ i ] > o[ 1 ] ) != ( z.py[ k ] > o[ 1 ] ) && o[ 0 ] < ( z.px[ k ] - z.px[ i ] ) * ( o[ 1 ] - z.py[ i ] ) / ( z.py[ k ] - z.py[ i ] ) + z.px[ i ] )
            inside = !inside;
        k = i;
    }
    return inside;
}

cp_countzone( side, z )
{
    list = cp_alive( side );
    n = 0;
    for ( i = 0; i < list.size; i++ )
        n += cp_inzone( z, list[ i ].origin );
    return n;
}

cp_zonetick( z, step )
{
    a = cp_countzone( "a", z );
    d = cp_countzone( "d", z );
    z.state = "free";
    if ( a && d )
        z.state = "contested";
    else if ( a && !z.taken )
    {
        z.state = "capturing";
        z.done = min( 1, z.done + step / z.need );
    }
    else if ( d && z.taken )
    {
        // only the farm can be taken back, in 45 seconds
        z.state = "losing";
        z.done = max( 0, z.done - step / 45 );
    }
    if ( !z.taken && z.done >= 1 )
    {
        z.taken = 1;
        return 1;
    }
    if ( z.taken && z.done <= 0 )
    {
        z.taken = 0;
        return -1;
    }
    return 0;
}

cp_depot()
{
    cp = level.cp;
    z = cp_zone( cp_ground( ( -6690, 5330, -24 ) ), 420, 30 );
    // the whole inside of the station
    cp_zoneshape( z, "-7182 5482;-6935 5482;-6935 5649;-6323 5649;-6323 4980;-6410 4980;-6609 5165;-6700 5135;-7182 5135", -80, 50 );
    cp.zone = z;
    cp.target = z.origin;
    cp_icon( "zone", z.origin + ( 0, 0, 60 ), "waypoint_capture", "waypoint_defend" );
    was = "";
    for ( ;; )
    {
        wait 0.2;
        if ( cp_zonetick( z, 0.2 ) || cp_skip() )
            return;
        cp_bar( z.done );
        cp.frac = z.done;
        if ( z.state != was )
        {
            was = z.state;
            println( "CAMP: station " + was + " " + int( z.done * 100 ) );
            if ( was == "contested" )
                cp_say( "^1A defender is in the station", "^2The capture is stopped" );
        }
    }
}

cp_diner()
{
    cp = level.cp;
    cp_icon( "bus", cp.stop + ( 0, 0, 170 ), "waypoint_target", "" );
    cp_icon( "bomb", cp.bomb.ent.origin + ( 0, 0, 70 ), "waypoint_bomb", "waypoint_defend" );
    back = 0;
    bomb = cp.bomb;
    for ( ;; )
    {
        wait 0.1;
        if ( cp_skip() )
            break;
        if ( bomb.state == "carried" )
        {
            c = bomb.carrier;
            if ( !isdefined( c ) || !isalive( c ) || c.sessionstate != "playing" || c cp_mine() != "a" )
            {
                cp_drop();
                continue;
            }
            bomb.last = c.origin;
            cp.target = c.origin;
            cp_moveicon( "bomb", c.origin + ( 0, 0, 90 ) );
            cp.frac = max( 0, 1 - distance2d( c.origin, cp.stop ) / distance2d( cp.garage, cp.stop ) );
            if ( distance2d( c.origin, cp.stop ) < 260 && abs( c.origin[ 2 ] - cp.stop[ 2 ] ) < 140 )
            {
                println( "CAMP: bomb delivered by " + c.name );
                maps\mp\gametypes\_globallogic_score::_setplayerscore( c, c.pers[ "score" ] + 500 );
                cp_uncarry( c );
                break;
            }
            continue;
        }
        cp.target = bomb.ent.origin;
        // pick it up by walking over it
        list = cp_alive( "a" );
        for ( i = 0; i < list.size; i++ )
        {
            p = list[ i ];
            if ( distance2d( p.origin, bomb.ent.origin ) < 62 && abs( p.origin[ 2 ] - bomb.ent.origin[ 2 ] ) < 70 && !isdefined( p.tz_vaulting ) )
            {
                cp_carry( p );
                break;
            }
        }
        if ( bomb.state != "dropped" )
            continue;
        holding = 0;
        list = cp_alive( "d" );
        for ( i = 0; i < list.size; i++ )
            if ( distance( list[ i ].origin, bomb.ent.origin ) < 90 && ( list[ i ] istestclient() || list[ i ] usebuttonpressed() ) )
                holding = 1;
        if ( holding )
            back += 0.1;
        else
            back = 0;
        cp_bar( back / 3 );
        if ( back >= 3 || gettime() > bomb.dropped + 30000 )
        {
            back = 0;
            cp_bar( 0 );
            cp_bombhome();
            cp_moveicon( "bomb", bomb.ent.origin + ( 0, 0, 70 ) );
            cp_say( "^1The bomb is back in the garage", "^2The bomb is back in the garage" );
            cp_sound( "d" );
        }
    }
    if ( bomb.state == "carried" && isdefined( bomb.carrier ) )
        cp_uncarry( bomb.carrier );
    cp_bombonbus();
}

cp_farm()
{
    cp = level.cp;
    barn = cp_zone( cp.barn, 230, 30 );
    house = cp_zone( cp.house, 200, 30 );
    cp.barnzone = barn;
    cp.housezone = house;
    cp.target = barn.origin;
    cp_icon( "barn", barn.origin + ( 0, 0, 70 ), "waypoint_capture", "waypoint_defend" );
    cp_icon( "house", house.origin + ( 0, 0, 70 ), "waypoint_capture", "waypoint_defend" );
    barn.name = "barn";
    house.name = "house";
    barn.icon = "barn";
    house.icon = "house";
    zones = [];
    zones[ 0 ] = barn;
    zones[ 1 ] = house;
    cp_bar( 0 );
    cp_farmbar( barn, -75, "Barn" );
    cp_farmbar( house, 75, "House" );
    for ( ;; )
    {
        wait 0.2;
        if ( cp_skip() )
            break;
        for ( i = 0; i < 2; i++ )
        {
            z = zones[ i ];
            r = cp_zonetick( z, 0.2 );
            if ( r == 1 )
            {
                cp_say( "^2You hold the " + z.name, "^1They took the " + z.name );
                cp_sound( "a" );
                cp_changeicon( z.icon, "waypoint_defend", "waypoint_capture" );
                if ( !isdefined( z.once ) )
                {
                    z.once = 1;     // only the first time gives the lives back
                    cp_reward();
                }
                println( "CAMP: " + z.name + " taken" );
            }
            else if ( r == -1 )
            {
                cp_say( "^1You lost the " + z.name, "^2You took the " + z.name + " back" );
                cp_sound( "d" );
                cp_changeicon( z.icon, "waypoint_capture", "waypoint_defend" );
                println( "CAMP: " + z.name + " lost" );
            }
        }
        cp.frac = ( barn.done + house.done ) / 2;
        cp_farmbarnow( barn );
        cp_farmbarnow( house );
        if ( barn.taken && house.taken )
            break;
    }
    cp_farmbaroff( barn );
    cp_farmbaroff( house );
}

// The barn and the house each have their own bar, next to each other, with the name above it.
cp_farmbar( z, x, title )
{
    z.title = title;
    z.bars = [];
    z.labels = [];
    sides = strtok( "a d", " " );
    for ( i = 0; i < 2; i++ )
    {
        team = game[ "attackers" ];
        color = ( 0.4, 0.9, 0.4 );
        if ( sides[ i ] == "d" )
        {
            team = game[ "defenders" ];
            color = ( 1, 0.4, 0.3 );
        }
        h = createserverfontstring( "default", 1.3, team );
        h setpoint( "TOP", "TOP", x, 44 );
        h.hidewheninmenu = 1;
        h settext( title );
        z.labels[ i ] = h;
        b = createserverbar( color, 120, 8, undefined, team );
        b setpoint( "TOP", "TOP", x, 62 );
        b.hidewheninmenu = 1;
        b.bar.hidewheninmenu = 1;
        b.alpha = 0.5;
        b.bar.alpha = 0;
        z.bars[ i ] = b;
    }
}

cp_farmbarnow( z )
{
    if ( !isdefined( z.shown ) || abs( z.shown - z.done ) >= 0.004 || ( z.done > 0 ) != ( z.shown > 0 ) )
    {
        z.shown = z.done;
        for ( i = 0; i < 2; i++ )
        {
            z.bars[ i ].bar.alpha = z.done > 0;
            if ( z.done > 0 )
                z.bars[ i ] updatebar( z.done );
        }
    }
    if ( isdefined( z.toldheld ) && z.toldheld == z.taken )
        return;
    z.toldheld = z.taken;
    if ( z.taken )
    {
        z.labels[ 0 ] settext( "^2" + z.title + ": yours" );
        z.labels[ 1 ] settext( "^1" + z.title + ": lost" );
        return;
    }
    z.labels[ 0 ] settext( z.title );
    z.labels[ 1 ] settext( z.title );
}

cp_farmbaroff( z )
{
    for ( i = 0; i < 2; i++ )
    {
        z.bars[ i ].bar destroy();
        if ( isdefined( z.bars[ i ].barframe ) && z.bars[ i ].barframe != z.bars[ i ] )
            z.bars[ i ].barframe destroy();
        z.bars[ i ] destroy();
        z.labels[ i ] destroy();
    }
}


cp_power()
{
    cp = level.cp;
    cp.target = cp.charger;
    cp_bombat( cp.charger, 0 );
    cp_icon( "charge", cp.charger + ( 0, 0, 80 ), "waypoint_bomb", "waypoint_defend" );
    done = 0;
    said = 0;
    was = "";
    for ( ;; )
    {
        wait 0.2;
        if ( cp_skip() )
            return;
        a = cp_countnear( "a", cp.charger, 150, 90 );
        d = cp_countnear( "d", cp.charger, 150, 90 );
        now = "waiting";
        if ( a && d )
            now = "blocked";
        else if ( a )
        {
            now = "charging";
            done = min( 1, done + 0.2 / 90 );
        }
        // it loses its charge again while nobody charges it, or while a defender blocks it
        if ( now != "charging" )
            done = max( 0, done - 0.2 / cp.draintime );
        if ( now != was )
        {
            was = now;
            println( "CAMP: bomb " + now + " " + int( done * 100 ) );
        }
        cp.frac = done;
        cp_bar( done );
        if ( done >= ( said + 1 ) * 0.25 )
        {
            said++;
            if ( said < 4 )
                cp_say( "^2The bomb is at " + said * 25 + " percent", "^1The bomb is at " + said * 25 + " percent" );
        }
        if ( done >= 1 )
            return;
    }
}

cp_road()
{
    cp = level.cp;
    start = cp.steps[ 4 ].bus;
    end = cp.steps[ 5 ].bus;
    cp.busmin = start;
    cp.busstate = "";
    cp_icon( "bus", level.tz_thebus.origin + ( 0, 0, 190 ), "waypoint_defend", "waypoint_kill" );
    for ( ;; )
    {
        wait 0.1;
        if ( cp_skip() )
            return;
        cp.target = level.tz_thebus localtoworldcoords( ( 140, 0, 40 ) );
        cp_moveicon( "bus", cp.target + ( 0, 0, 150 ) );
        cp.frac = max( 0, ( level.tz_busat - start ) / ( end - start ) );
        cp_bar( cp.frac );
        // checkpoints at every quarter of the road
        k = start + int( cp.frac * 4 ) * ( end - start ) / 4;
        if ( k > cp.busmin )
        {
            cp.busmin = k;
            cp_say( "^2Checkpoint reached", "^1The bus reached a checkpoint" );
        }
        if ( level.tz_busat >= end - 30 )
            return;
    }
}

cp_bank()
{
    cp = level.cp;
    cp.target = cp.safe;
    for ( ;; )
    {
        cp_cleanicons();
        cp_icon( "safe", cp.safe + ( 0, 0, 60 ), "waypoint_bomb", "waypoint_defend" );
        cp.planted = 0;
        cp.frac = 0;
        cp.use = cp_use( "a", cp.safe, 75, "Hold ^3[{+activate}]^7 to plant the bomb" );
        skip = cp_hold( 5 );
        cp.planted = 1;
        cp.waves = gettime();
        cp.frac = 0.5;
        cp_bombat( cp.safe, 1 );
        cp_changeicon( "safe", "waypoint_defend", "waypoint_bomb" );
        cp_say( "^2The bomb is planted!^7  Protect it", "^1The bomb is planted!^7  Defuse it" );
        cp_sound( "a" );
        println( "CAMP: bomb planted" );
        cp_title( "^3STEP 6/6  Town:^7 Protect the bomb", "^3STEP 6/6  Town:^7 Defuse the bomb" );
        cp.use = cp_use( "d", cp.safe, 75, "Hold ^3[{+activate}]^7 to defuse the bomb" );
        end = gettime() + cp.bombtime * 1000;
        cp_timer( cp.bombtime );
        defuse = 0;
        beep = 0;
        while ( gettime() < end && defuse < 7 && !skip )
        {
            wait 0.1;
            if ( cp_skip() )
                break;
            if ( cp_using( cp.use ) )
                defuse += 0.1;
            else
                defuse = 0;
            cp_bar( defuse / 7 );
            left = ( end - gettime() ) / 1000;
            if ( gettime() >= beep )
            {
                beep = gettime() + 200 + left * 13;
                cp.bomb.ent playsound( "mpl_sab_ui_suitcasebomb_timer" );
            }
        }
        cp_timer( 0 );
        cp_bar( 0 );
        cp.use = undefined;
        if ( defuse < 7 )
            break;
        cp_say( "^1The bomb was defused.^7  Plant it again!", "^2The bomb was defused!" );
        cp_sound( "d" );
        println( "CAMP: bomb defused" );
        cp_bombonbus();
        cp_title( "^3STEP 6/6  Town:^7 Plant the bomb on the safe", "^3STEP 6/6  Town:^7 Guard the safe" );
    }
    // boom
    o = cp.bomb.ent.origin;
    playfx( level._effect[ "cp_boom" ], o );
    cp.bomb.ent playsound( "mpl_sd_exp_suitcase_bomb_main" );
    earthquake( 0.9, 2.5, o, 3000 );
    radiusdamage( o + ( 0, 0, 40 ), 420, 300, 60, undefined, "MOD_EXPLOSIVE" );
    cp.bomb.ent hide();
    println( "CAMP: the safe is blown" );
}

// After the safe: no more defender respawns, and attackers must kill every one of them.
cp_laststand()
{
    cp = level.cp;
    cp.laststand = 1;
    cp.target = cp.safe;
    cp_title( "^1LAST STAND:^7 Kill every defender", "^1LAST STAND:^7 No more respawns.  Kill them all" );
    cp_say( "^1LAST STAND^7\nKill every defender", "^1LAST STAND^7\nNo more respawns" );
    println( "CAMP: last stand" );
    start = gettime();
    shown = 0;
    while ( !isdefined( cp.finished ) )
    {
        wait 0.5;
        if ( !shown && gettime() > start + 60000 )
        {
            shown = 1;
            cp.showdefenders = 1;
            cp_say( "^2The defenders are on your map now", "^1They can see you on their map now" );
        }
    }
}

// Somebody has to stand at a spot and hold Use. Bots count when they are there.
cp_use( side, origin, radius, text )
{
    u = spawnstruct();
    u.side = side;
    u.origin = origin;
    u.radius = radius;
    u.text = text;
    return u;
}

cp_using( u )
{
    list = cp_alive( u.side );
    for ( i = 0; i < list.size; i++ )
    {
        p = list[ i ];
        if ( distance2d( p.origin, u.origin ) > u.radius || abs( p.origin[ 2 ] - u.origin[ 2 ] ) > 80 )
            continue;
        if ( p istestclient() || p usebuttonpressed() )
            return 1;
    }
    return 0;
}

cp_hold( seconds )
{
    done = 0;
    while ( done < seconds )
    {
        wait 0.1;
        if ( cp_skip() )
            return 1;
        if ( cp_using( level.cp.use ) )
            done += 0.1;
        else
            done = 0;
        cp_bar( done / seconds );
    }
    return 0;
}

// -------------------------------------------------------------------------------- the bomb

cp_bombent()
{
    if ( isdefined( level.cp.bomb ) )
        return level.cp.bomb;
    b = spawnstruct();
    b.ent = spawn( "script_model", level.cp.garage );
    b.ent setmodel( "rgg_trinity" );
    b.state = "home";
    level.cp.bomb = b;
    return b;
}

cp_bombhome()
{
    b = cp_bombent();
    b.ent unlink();
    b.ent show();
    b.ent setmodel( "rgg_trinity" );
    b.ent.origin = level.cp.garage;
    b.ent.angles = ( 0, 20, 0 );
    b.state = "home";
    b.carrier = undefined;
}

cp_bombat( origin, planted )
{
    b = cp_bombent();
    b.ent unlink();
    b.ent show();
    b.ent setmodel( "rgg_trinity" );
    b.ent.origin = origin;
    b.ent.angles = ( 0, 60, 0 );
    b.state = "fixed";
    b.carrier = undefined;
}

// On the floor at the back of the bus.
cp_bombonbus()
{
    b = cp_bombent();
    b.ent unlink();
    b.ent show();
    b.ent setmodel( "rgg_trinity_carry" );
    b.state = "fixed";
    b.carrier = undefined;
    b.ent linkto( level.tz_thebus, "", ( -62, -26, 49 ), ( 0, 0, 0 ) );
}

cp_carry( p )
{
    b = level.cp.bomb;
    b.state = "carried";
    b.carrier = p;
    b.last = p.origin;
    b.ent setmodel( "rgg_trinity_carry" );
    b.ent linkto( p, "j_spine4", ( -4, -13, 0 ), ( 0, 0, 90 ) );
    p.cp_carrying = 1;
    p notify( "cp_exposed" );
    // a pistol and nothing else
    p.cp_pistol = undefined;
    if ( !p hasweapon( "fiveseven_mp" ) )
    {
        p giveweapon( "fiveseven_mp" );
        p.cp_pistol = 1;
    }
    p setweaponammostock( "fiveseven_mp", tz_spare( "fiveseven_mp" ) );
    p.cp_oldgun = p getcurrentweapon();
    p switchtoweapon( "fiveseven_mp" );
    p thread cp_carrierlimits();
    if ( p istestclient() )
        p thread cp_botdeliver();
    cp_say( "^2" + p.name + " has the bomb!^7  Get it to the bus", "^1" + p.name + " has the bomb!" );
    cp_changeicon( "bomb", "waypoint_defend", "waypoint_kill" );
    println( "CAMP: " + p.name + " picked the bomb up" );
}

cp_carrierlimits()
{
    self endon( "disconnect" );
    self endon( "cp_nobomb" );
    self endon( "death" );
    wait 0.9;
    for ( ;; )
    {
        self setmovespeedscale( 0.9 );
        gun = self getcurrentweapon();
        if ( gun != "fiveseven_mp" && gun != "none" )
            self switchtoweapon( "fiveseven_mp" );
        wait 0.4;
    }
}

// A bot with the bomb runs to the bus and nothing else. It shoots back on the way, but it doesn't
// chase anyone or hide. The bus stands on its stop, so it goes for a place next to it.
cp_botdeliver()
{
    self endon( "disconnect" );
    self endon( "cp_nobomb" );
    self endon( "death" );
    cp = level.cp;
    self cancelgoal( "cp" );
    self.cp_goalname = "deliver";
    self.cp_leaving = undefined;
    spot = undefined;
    next = 0;
    best = distance2d( self.origin, cp.stop );
    bettertime = gettime();
    for ( ;; )
    {
        far = distance2d( self.origin, cp.stop );
        if ( far < best - 60 )
        {
            best = far;
            bettertime = gettime();
        }
        // no closer for 12 seconds: on to a path point nearer to the bus
        if ( gettime() > bettertime + 12000 )
        {
            nodes = getnodesinradius( self.origin, 450, 60, 200, "Path" );
            go = undefined;
            near = far;
            for ( i = 0; i < nodes.size; i++ )
                if ( distance2d( nodes[ i ].origin, cp.stop ) < near )
                {
                    near = distance2d( nodes[ i ].origin, cp.stop );
                    go = nodes[ i ].origin;
                }
            println( "CPBOT: " + self.name + " is stuck with the bomb at " + self.origin );
            if ( isdefined( go ) )
                self setorigin( cp_ground( go ) + ( 0, 0, 4 ) );
            best = near;
            bettertime = gettime();
            next = 0;
        }
        if ( !isdefined( spot ) || gettime() > next )
        {
            spot = self cp_dropoff();
            next = gettime() + 4000;
            self cancelgoal( "cp" );
        }
        self cancelgoal( "enemy_patrol" );
        self cancelgoal( "cover" );
        self cancelgoal( "flee" );
        self.cp_goalfor = spot;
        if ( !self hasgoal( "cp" ) )
            self addgoal( spot, 24, 4, "cp" );
        wait 0.15;
    }
}

// The closest place next to the bus that this bot has a way to.
cp_dropoff()
{
    cp = level.cp;
    nodes = getnodesinradius( cp.stop, 235, 0, 200, "Path" );
    best = undefined;
    any = undefined;
    for ( i = 0; i < nodes.size; i++ )
    {
        o = nodes[ i ].origin;
        l = level.tz_thebus worldtolocalcoords( o );
        if ( abs( l[ 1 ] ) < 85 && l[ 0 ] > -130 && l[ 0 ] < 420 )
            continue;       // under the bus
        if ( !isdefined( any ) || distance2d( o, self.origin ) < distance2d( any, self.origin ) )
            any = o;
        if ( isdefined( best ) && distance2d( o, self.origin ) >= distance2d( best, self.origin ) )
            continue;
        if ( findpath( self.origin, o, undefined, 0, 1 ) )
            best = o;
    }
    if ( isdefined( best ) )
        return best;
    if ( isdefined( any ) )
        return any;
    return cp_besidebus().origin;
}

cp_uncarry( p )
{
    b = level.cp.bomb;
    b.ent unlink();
    b.carrier = undefined;
    b.state = "fixed";
    if ( !isdefined( p ) )
        return;
    p notify( "cp_nobomb" );
    p.cp_carrying = undefined;
    if ( !isalive( p ) )
        return;
    p setmovespeedscale( 1 );
    if ( isdefined( p.cp_oldgun ) && p.cp_oldgun != "none" && p hasweapon( p.cp_oldgun ) )
        p switchtoweapon( p.cp_oldgun );
    if ( isdefined( p.cp_pistol ) )
        p takeweapon( "fiveseven_mp" );
}

cp_drop()
{
    b = level.cp.bomb;
    spot = b.last;
    c = b.carrier;
    cp_uncarry( c );
    // a carrier who died behind the death wall loses it for good
    if ( isdefined( c ) && isdefined( c.cp_walled ) )
    {
        c.cp_walled = undefined;
        cp_bombhome();
        cp_moveicon( "bomb", b.ent.origin + ( 0, 0, 70 ) );
        return;
    }
    b.ent setmodel( "rgg_trinity_carry" );
    b.ent.origin = cp_ground( spot + ( 0, 0, 10 ) ) + ( 0, 0, 9 );
    b.ent.angles = ( 0, randomint( 360 ), 0 );
    b.state = "dropped";
    b.dropped = gettime();
    cp_moveicon( "bomb", b.ent.origin + ( 0, 0, 50 ) );
    cp_changeicon( "bomb", "waypoint_bomb", "waypoint_return" );
    cp_say( "^1The bomb was dropped^7  Pick it up!", "^2The bomb was dropped^7  Hold ^3[{+activate}]^7 on it to send it back" );
    println( "CAMP: bomb dropped at " + b.ent.origin );
}

// -------------------------------------------------------------------------------- the bus

// Drives the attackers to the next area, and is pushed along the Road to Town. Returns the speed
// it wants.
cp_buswant( bus )
{
    cp = level.cp;
    level.tz_busmin = cp.busmin;
    level.tz_busmax = cp.steps[ 5 ].bus;
    if ( cp.travel )
    {
        left = cp.steps[ cp.step ].bus - level.tz_busat;
        if ( !cp.depart || left <= 0 )
            return 0;
        level.tz_busmax = cp.steps[ cp.step ].bus;
        return min( cp.busspeed, max( 40, left * 0.9 ) );
    }
    if ( cp.step != 4 || !cp.live )
        return 0;
    a = 0;
    d = 0;
    beside = 0;
    middle = bus localtoworldcoords( ( 140, 0, 20 ) );
    for ( i = 0; i < level.players.size; i++ )
    {
        p = level.players[ i ];
        if ( !isalive( p ) || p.sessionstate != "playing" )
            continue;
        on = p tz_onbus( bus );
        close = distance( p.origin, middle ) < 330;
        // bots can't walk into a driving bus, so they push it by staying next to it
        if ( p istestclient() && close )
            on = 1;
        if ( p cp_mine() == "a" )
        {
            a += on;
            if ( close )
                beside = 1;
        }
        else if ( p cp_mine() == "d" )
            d += on;
    }
    want = 0;
    now = "waiting for attackers";
    if ( a && d )
        now = "stopped by a defender";
    else if ( a )
    {
        want = 150;
        now = "driving";
    }
    else if ( d && !beside )
    {
        want = -80;
        now = "rolling back";
    }
    if ( cp.busstate != now )
    {
        cp.busstate = now;
        println( "CAMP: bus " + now + " at " + int( level.tz_busat ) );
    }
    return want;
}

// -------------------------------------------------------------------------------- spawning

cp_spawnunified()
{
    self cp_spawnplayer( 0 );
}

cp_spawnplayer( predicted )
{
    self.usingobj = undefined;
    spot = self cp_spot();
    if ( isdefined( predicted ) && predicted )
    {
        self predictspawnpoint( spot.origin, spot.angles );
        return;
    }
    self spawn( spot.origin, spot.angles, "tdm" );
    if ( level.cp.step == 4 )
        println( "CAMP: " + self.name + " " + self cp_mine() + " comes in at " + spot.origin + ", bus at " + int( level.tz_busat ) );
    if ( !isdefined( self.cp_role ) )
        self.cp_role = randomint( 100 );
    self.cp_out = undefined;
    self.cp_carrying = undefined;
    self.cp_seat = undefined;
    self thread cp_protect();
    self.cp_leaving = undefined;
    if ( self istestclient() )
        self thread cp_botpeace();
    if ( self istestclient() && level.cp.travel && self cp_mine() == "a" )
        self thread cp_sit();
    if ( self istestclient() && isdefined( spot.exit ) && spot.exit )
        self thread cp_botout( spot.exit );
}

// The ways out of the spawns at the depot: 1 the garage window, 2 the gap next to it, 3 and 4 the
// two back windows of the station.
cp_exit( number )
{
    cp = level.cp;
    if ( !isdefined( cp.exits ) )
    {
        if ( !isdefined( level.tz_walls ) || level.tz_walls.size < 38 )
            return undefined;
        cp.exits = [];
        list = strtok( "-6956 4041 1;-6655 4095 1;-6450 5653 -1;-7062 5481 -1", ";" );
        for ( i = 0; i < list.size; i++ )
        {
            p = strtok( list[ i ], " " );
            for ( k = 0; k < level.tz_walls.size; k++ )
            {
                w = level.tz_walls[ k ];
                if ( isdefined( w.bus ) || distance2d( w.origin, ( float( p[ 0 ] ), float( p[ 1 ] ), 0 ) ) > 60 )
                    continue;
                w.cp_go = ( 0, float( p[ 2 ] ), 0 );
                cp.exits[ i + 1 ] = w;
            }
        }
        println( "CAMP: ways out of the spawns " + cp.exits.size );
    }
    return cp.exits[ number ];
}

// Keeps a bot from fighting the bus and its driver. The game takes them for enemy vehicles.
cp_botpeace()
{
    self notify( "cp_botpeace" );
    self endon( "cp_botpeace" );
    self endon( "disconnect" );
    self endon( "death" );
    told = 0;
    for ( ;; )
    {
        wait 0.05;
        if ( !isdefined( self.bot ) || !isdefined( self.bot.ignore_entity ) )
            continue;
        later = gettime() + 1000000;
        self.bot.ignore_entity[ level.tz_thebus getentitynumber() ] = later;
        if ( isdefined( level.tz_driver ) )
            self.bot.ignore_entity[ level.tz_driver getentitynumber() ] = later;
        if ( !isdefined( self.bot.threat ) || !isdefined( self.bot.threat.entity ) )
            continue;
        e = self.bot.threat.entity;
        if ( isplayer( e ) || distance( e.origin, level.tz_thebus.origin ) > 700 || ( isdefined( e.owner ) && isplayer( e.owner ) ) )
            continue;
        name = "";
        if ( isdefined( e.targetname ) )
            name = e.targetname;
        if ( !told )
            println( "CPBOT: " + self.name + " leaves " + e.classname + " " + name + " alone" );
        told = 1;
        self.bot.ignore_entity[ e getentitynumber() ] = later;
        self.bot.threat.entity = undefined;
        self allowattack( 0 );
        self pressads( 0 );
        self clearlookat();
    }
}

cp_exitopen( number )
{
    w = cp_exit( number );
    return isdefined( w ) && !w tz_wallcount();
}

// Bots have no path through a window. They walk up to it, and this takes them through.
cp_botout( number )
{
    self endon( "disconnect" );
    self endon( "death" );
    w = cp_exit( number );
    if ( !isdefined( w ) )
        return;
    self.cp_leaving = 1;
    self.cp_goalfor = undefined;
    go = w.cp_go;
    // nobody can walk before the match has started
    while ( !isdefined( level.inprematchperiod ) || level.inprematchperiod )
        wait 0.2;
    end = gettime() + 25000;
    near = cp_ground( w.origin - go * 36 + ( 0, 0, 10 ) );
    from = gettime();
    wait randomfloatrange( 0.3, 1.5 );
    out = 0;
    while ( gettime() < end && level.cp.step == 0 && !w tz_wallcount() )
    {
        if ( vectordot( self.origin - w.origin, go ) > 8 )
        {
            out = 1;
            break;
        }
        // right at the window, or as close as its paths lead
        far = distance2d( self.origin, w.origin );
        if ( far < 75 || ( far < 170 && gettime() > from + 3500 ) )
        {
            if ( far >= 75 )
            {
                // the last steps to the window
                step = spawn( "script_origin", self.origin );
                self cancelgoal( "cp" );
                self playerlinkto( step );
                step moveto( near + ( 0, 0, 2 ), far / 190 );
                wait far / 190;
                self unlink();
                step delete();
            }
            s = spawnstruct();
            s.wall = w;
            s.go = go;
            s.land = cp_ground( w.origin + go * 48 + ( randomintrange( -14, 14 ), 0, 10 ) ) + ( 0, 0, 1 );
            self cancelgoal( "cp" );
            self tz_windowvault( s );
            out = 1;
            break;
        }
        if ( !self hasgoal( "cp" ) )
            self addgoal( near, 24, 4, "cp" );
        wait 0.2;
    }
    self cancelgoal( "cp" );
    self.cp_leaving = undefined;
    if ( !out && level.cp.step == 0 )
    {
        println( "CPBOT: " + self.name + " didn't get out through " + number + " at " + self.origin );
        spots = level.cp.spots[ "7" + self cp_mine() ];
        self setorigin( spots[ randomint( spots.size ) ].origin );
    }
}

cp_spot()
{
    cp = level.cp;
    side = self cp_mine();
    if ( side == "" )
        side = "d";
    if ( cp.step == 4 )
        return cp_roadspot( side );
    step = cp.step;
    if ( side == "a" && step >= 1 && step <= 3 )
    {
        spot = self cp_farmspot();
        if ( isdefined( spot ) )
            return spot;
        return self cp_busspot();
    }
    if ( step == 5 && side == "a" && ( cp.planted || cp.laststand ) )
        step = 6;
    spots = cp.spots[ step + side ];
    if ( step == 0 && self istestclient() )
    {
        // bots only come in where they can get out
        open = [];
        for ( i = 0; i < spots.size; i++ )
            if ( !spots[ i ].exit || ( spots[ i ].exit > 0 && cp_exitopen( spots[ i ].exit ) ) )
                open[ open.size ] = spots[ i ];
        spots = open;
        if ( !spots.size )
            spots = cp.spots[ "7" + side ];
    }
    // the emptiest of a few random ones
    best = spots[ randomint( spots.size ) ];
    bestfar = -1;
    for ( i = 0; i < 6; i++ )
    {
        s = spots[ randomint( spots.size ) ];
        far = 100000;
        for ( k = 0; k < level.players.size; k++ )
            if ( level.players[ k ] != self && isalive( level.players[ k ] ) )
                far = min( far, distance( level.players[ k ].origin, s.origin ) );
        if ( isdefined( s.used ) && gettime() - s.used < 1500 )
            far = 0;
        if ( far > bestfar )
        {
            bestfar = far;
            best = s;
        }
    }
    best.used = gettime();
    return best;
}

// Once the attackers hold the barn or the house and no defender is in it, they come in there.
cp_farmspot()
{
    cp = level.cp;
    if ( cp.step != 2 || cp.travel || !isdefined( cp.barnzone ) || !isdefined( cp.housezone ) )
        return undefined;
    z = cp.barnzone;
    if ( !z.taken )
        z = cp.housezone;
    if ( !z.taken || cp_countnear( "d", z.origin, z.radius + 150, 160 ) )
        return undefined;
    nodes = getnodesinradius( z.origin, z.radius, 0, 60, "Path" );
    if ( !nodes.size )
        return undefined;
    s = spawnstruct();
    s.origin = cp_ground( nodes[ randomint( nodes.size ) ].origin ) + ( 0, 0, 2 );
    s.angles = ( 0, randomint( 360 ), 0 );
    return s;
}

// On the road the spawns move along with the bus: attackers come in a short run behind it,
// defenders ahead of it. The emptiest of a few places.
cp_roadspot( side )
{
    best = undefined;
    bestfar = -1;
    for ( i = 0; i < 5; i++ )
    {
        s = cp_roadplace( side );
        far = 100000;
        for ( k = 0; k < level.players.size; k++ )
            if ( level.players[ k ] != self && isalive( level.players[ k ] ) )
                far = min( far, distance( level.players[ k ].origin, s.origin ) );
        if ( far > bestfar )
        {
            bestfar = far;
            best = s;
        }
    }
    return best;
}

cp_roadplace( side )
{
    at = level.tz_busat - 550;
    look = 200;
    if ( side == "d" )
    {
        at = min( level.tz_busat + 1400, level.cp.steps[ 5 ].bus + 600 );
        look = -200;
    }
    at += randomintrange( -120, 120 );
    p = tz_routepoint( at );
    yaw = vectortoangles( tz_routepoint( at + look ) - p )[ 1 ];
    s = spawnstruct();
    s.origin = cp_ground( p + anglestoright( ( 0, yaw, 0 ) ) * randomintrange( -90, 90 ) + ( 0, 0, 20 ) ) + ( 0, 0, 2 );
    s.angles = ( 0, yaw, 0 );
    return s;
}

// How long until this player comes back.
cp_respawndelay()
{
    cp = level.cp;
    side = self cp_mine();
    if ( !cp.live )
        return 1;
    if ( cp.step == 0 && side == "a" )
        return 3;
    left = cp_nextwave( side );
    if ( left < 0 )
        return 3;
    every = cp.waved;
    if ( ( side == "a" ) != ( cp.planted && !cp.laststand ) )
        every = cp.wavea;
    if ( left < 2 )
        left += every;
    return left;
}

cp_mayspawn()
{
    cp = level.cp;
    side = self cp_mine();
    if ( side == "" || !cp.live )
        return 1;
    if ( isdefined( cp.finished ) )
        return 0;
    if ( !isdefined( self.cp_lives ) )
        self.cp_lives = cp_maxlives( side );
    if ( side == "a" )
        return self.cp_lives > 0 && !cp.finalpush;
    if ( cp.laststand )
        return 0;
    return !cp.deflimited || self.cp_lives > 0;
}

// Can't be hurt in your own spawn until you leave it or attack.
cp_protect()
{
    self notify( "cp_protect" );
    self endon( "cp_protect" );
    self endon( "disconnect" );
    self endon( "death" );
    self.cp_safe = 1;
    self thread cp_attacks();
    wait 0.1;
    from = self.origin;
    bus = level.tz_thebus;
    onbus = self tz_onbus( bus );
    while ( isdefined( self.cp_safe ) )
    {
        // on the bus it lasts until you get off, or shoot
        if ( onbus && distance( self.origin, bus localtoworldcoords( ( 140, 0, 20 ) ) ) > 330 )
            break;
        if ( !onbus && distance( self.origin, from ) > 380 )
            break;
        wait 0.1;
    }
    self.cp_safe = undefined;
    self notify( "cp_exposed" );
}

cp_attacks()
{
    self endon( "disconnect" );
    self endon( "death" );
    self endon( "cp_protect" );
    self waittill_any( "weapon_fired", "grenade_fire", "missile_fire", "weapon_melee", "cp_exposed" );
    self.cp_safe = undefined;
}

cp_damage( einflictor, eattacker, idamage, idflags, smeansofdeath, sweapon, vpoint, vdir, shitloc, psoffsettime )
{
    if ( isdefined( self.cp_safe ) && smeansofdeath != "MOD_SUICIDE" )
        return 0;
    return self tz_playerdamage( einflictor, eattacker, idamage, idflags, smeansofdeath, sweapon, vpoint, vdir, shitloc, psoffsettime );
}

// -------------------------------------------------------------------------------- lives and dog tags

cp_killed( einflictor, attacker, idamage, smeansofdeath, sweapon, vdir, shitloc, psoffsettime, deathanimduration )
{
    cp = level.cp;
    self.cp_safe = undefined;
    if ( isdefined( self.cp_seat ) )
    {
        self.cp_seat = undefined;
        self unlink();
    }
    side = self cp_mine();
    if ( !cp.live || side == "" )
        return;
    if ( !cp_haslives( side ) || ( cp.laststand && side == "d" ) )
        return;
    if ( !isdefined( self.cp_lives ) )
        self.cp_lives = cp_maxlives( side );
    self.cp_lives = int( max( 0, self.cp_lives - 1 ) );
    if ( !isdefined( self.cp_walled ) )
        level thread cp_tag( self, side, self.origin );
    if ( !isdefined( self.cp_carrying ) )
        self.cp_walled = undefined;
    if ( !self.cp_lives )
    {
        self iprintlnbold( "^1Out of lives!^7  A teammate can save you with your dog tag" );
        println( "CAMP: " + self.name + " is out of lives" );
    }
}

// Lies there for 30 seconds. A teammate gives the life back with it, an enemy destroys it.
cp_tag( owner, side, origin )
{
    level endon( "game_ended" );
    // flat on the ground, also when its owner died in the air
    trace = bullettrace( origin + ( 0, 0, 12 ), origin - ( 0, 0, 1000 ), 0, owner );
    ground = origin;
    if ( trace[ "fraction" ] < 1 )
        ground = trace[ "position" ];
    t = spawn( "script_model", ground + ( 0, 0, 2.3 ) );
    t setmodel( "p6_dogtags" );
    t.angles = ( 90, randomint( 360 ), 0 );
    level.cp.tags[ level.cp.tags.size ] = t;
    t.side = side;
    end = gettime() + 30000;
    wait 0.5;
    while ( gettime() < end && isdefined( owner ) )
    {
        wait 0.1;
        for ( i = 0; i < level.players.size; i++ )
        {
            p = level.players[ i ];
            if ( p == owner || !isalive( p ) || p.sessionstate != "playing" || distance( p.origin + ( 0, 0, 25 ), t.origin ) > 55 )
                continue;
            if ( p cp_mine() == side )
            {
                if ( owner.cp_lives < cp_maxlives( side ) )
                    owner.cp_lives++;
                owner iprintlnbold( "^2" + p.name + " saved your life" );
                p iprintln( "^2You saved a life of " + owner.name );
                maps\mp\gametypes\_globallogic_score::_setplayerscore( p, p.pers[ "score" ] + 50 );
            }
            else
            {
                owner iprintln( "^1" + p.name + " destroyed your dog tag" );
                p iprintln( "You destroyed the dog tag of " + owner.name );
            }
            p playlocalsound( "mpl_killconfirm_tags_pickup" );
            end = 0;
            break;
        }
    }
    arrayremovevalue( level.cp.tags, t );
    t delete();
}

// -------------------------------------------------------------------------------- the death wall and being marked

cp_allowed( origin )
{
    cp = level.cp;
    for ( i = 0; i <= cp.step; i++ )
        if ( distance2d( origin, cp.steps[ i ].middle ) < 3300 )
            return 1;
    if ( distance2d( origin, level.tz_thebus.origin ) < 3500 )
        return 1;
    // the whole road up to here is open too, for those who walk
    for ( s = 0; s < cp.steps[ cp.step ].bus; s += 700 )
        if ( distance2d( origin, tz_routepoint( s ) ) < 1500 )
            return 1;
    return 0;
}

cp_wall()
{
    level endon( "game_ended" );
    for ( ;; )
    {
        wait 0.25;
        for ( i = 0; i < level.players.size; i++ )
        {
            p = level.players[ i ];
            if ( !isalive( p ) || p.sessionstate != "playing" || p cp_mine() == "" )
                continue;
            if ( cp_allowed( p.origin ) )
            {
                p.cp_wallend = undefined;
            }
            else
            {
                if ( !isdefined( p.cp_wallend ) )
                {
                    p.cp_wallend = gettime() + 5000;
                    p.cp_wallsaid = 99;
                }
                left = int( ( p.cp_wallend - gettime() ) / 1000 ) + 1;
                if ( gettime() >= p.cp_wallend )
                {
                    println( "CAMP: " + p.name + " died at the death wall " + p.origin );
                    p.cp_wallend = undefined;
                    p.cp_walled = 1;
                    p.cp_safe = undefined;
                    p suicide();
                }
                else if ( left != p.cp_wallsaid )
                {
                    p.cp_wallsaid = left;
                    p iprintlnbold( "^1GO BACK!^7  You die in " + left );
                    p playlocalsound( "mpl_wager_humiliate" );
                }
            }
            p cp_marking();
        }
    }
}

// In the other team's spawn you show up on their minimap, after 1 second and until 3 seconds after.
cp_marking()
{
    cp = level.cp;
    side = self cp_mine();
    bad = 0;
    if ( cp.step != 4 && !cp.travel && !( cp.step == 5 && cp.planted ) && !cp.laststand )
    {
        other = "d";
        if ( side == "d" )
            other = "a";
        spots = cp.spots[ cp.step + other ];
        at = spots[ 0 ].origin;
        if ( other == "a" && cp.step >= 1 && cp.step <= 3 )
            at = level.tz_thebus localtoworldcoords( ( 140, 0, 0 ) );
        bad = distance2d( self.origin, at ) < 450;
        if ( cp.step == 0 || cp.step == 5 )
        {
            // big spawns: close to any of their places
            bad = 0;
            for ( i = 0; i < spots.size && !bad; i++ )
                bad = distance2d( self.origin, spots[ i ].origin ) < 230;
        }
    }
    if ( cp.step == 0 && isdefined( cp.zone ) && cp_inzone( cp.zone, self.origin ) )
        bad = 0;        // fighting for the station is what they are here for
    if ( isdefined( cp.showdefenders ) && side == "d" )
        bad = 1;
    if ( bad )
    {
        if ( !isdefined( self.cp_badsince ) )
            self.cp_badsince = gettime();
        if ( gettime() > self.cp_badsince + 1000 || isdefined( cp.showdefenders ) )
        {
            if ( !isdefined( self.cp_markend ) )
                self iprintlnbold( "^1Enemy territory!^7  They can see you on their map" );
            self.cp_markend = gettime() + 3000;
        }
    }
    else
        self.cp_badsince = undefined;
    on = isdefined( self.cp_markend ) && gettime() < self.cp_markend;
    if ( !on )
        self.cp_markend = undefined;
    if ( on && !isdefined( self.cp_markid ) )
    {
        self.cp_markid = maps\mp\gametypes\_gameobjects::getnextobjid();
        objective_add( self.cp_markid, "active", self.origin, "compass_waypoint_kill" );
        team = game[ "attackers" ];
        if ( side == "a" )
            team = game[ "defenders" ];
        objective_team( self.cp_markid, team );
        self thread cp_markgone( self.cp_markid );
    }
    if ( !isdefined( self.cp_markid ) )
        return;
    if ( on )
    {
        objective_position( self.cp_markid, self.origin );
        objective_state( self.cp_markid, "active" );
    }
    else
        objective_state( self.cp_markid, "invisible" );
}

cp_markgone( id )
{
    self waittill_any( "disconnect", "death" );
    objective_delete( id );
    maps\mp\gametypes\_gameobjects::releaseobjid( id );
    if ( isdefined( self ) )
    {
        self.cp_markid = undefined;
        self.cp_markend = undefined;
    }
}

// -------------------------------------------------------------------------------- what you see

cp_hud()
{
    cp = level.cp;
    cp.hud = [];
    cp.bars = [];
    cp.timers = [];
    sides = strtok( "a d", " " );
    for ( i = 0; i < 2; i++ )
    {
        team = game[ "attackers" ];
        color = ( 0.4, 0.9, 0.4 );
        if ( sides[ i ] == "d" )
        {
            team = game[ "defenders" ];
            color = ( 1, 0.4, 0.3 );
        }
        h = createserverfontstring( "default", 1.6, team );
        h setpoint( "TOP", "TOP", 0, 22 );
        h.hidewheninmenu = 1;
        cp.hud[ sides[ i ] ] = h;
        b = createserverbar( color, 200, 8, undefined, team );
        b setpoint( "TOP", "TOP", 0, 46 );
        b.hidewheninmenu = 1;
        b.bar.hidewheninmenu = 1;
        b.alpha = 0;
        b.bar.alpha = 0;
        cp.bars[ sides[ i ] ] = b;
        t = createservertimer( "objective", 2, team );
        t setpoint( "TOP", "TOP", 0, 60 );
        t.hidewheninmenu = 1;
        t.alpha = 0;
        cp.timers[ sides[ i ] ] = t;
    }
}

// The objective at the top: shows when it changes, and fades away after a few seconds.
cp_title( a, d )
{
    level.cp.hud[ "a" ] settext( a );
    level.cp.hud[ "d" ] settext( d );
    level thread cp_titlefade();
}

cp_titlefade()
{
    level notify( "cp_title" );
    level endon( "cp_title" );
    cp = level.cp;
    sides = strtok( "a d", " " );
    for ( i = 0; i < 2; i++ )
    {
        cp.hud[ sides[ i ] ] fadeovertime( 0.5 );
        cp.hud[ sides[ i ] ].alpha = 1;
    }
    // before the match starts it stays
    while ( !cp.live )
        wait 0.2;
    wait 7;
    for ( i = 0; i < 2; i++ )
    {
        cp.hud[ sides[ i ] ] fadeovertime( 1.5 );
        cp.hud[ sides[ i ] ].alpha = 0;
    }
}

cp_bar( frac )
{
    cp = level.cp;
    frac = max( 0, min( 1, frac ) );
    if ( isdefined( cp.barnow ) && abs( cp.barnow - frac ) < 0.004 && ( frac > 0 ) == ( cp.barnow > 0 ) )
        return;
    cp.barnow = frac;
    sides = strtok( "a d", " " );
    for ( i = 0; i < 2; i++ )
    {
        b = cp.bars[ sides[ i ] ];
        b.alpha = ( frac > 0 ) * 0.5;
        b.bar.alpha = frac > 0;
        if ( frac > 0 )
            b updatebar( frac );
    }
}

cp_timer( seconds )
{
    sides = strtok( "a d", " " );
    for ( i = 0; i < 2; i++ )
    {
        t = level.cp.timers[ sides[ i ] ];
        t.alpha = seconds > 0;
        if ( seconds > 0 )
            t settimer( seconds );
    }
}

// An icon in the world, with its own picture for each side.
cp_icon( name, origin, a, d )
{
    i = spawnstruct();
    i.a = cp_iconfor( game[ "attackers" ], origin, a );
    i.d = cp_iconfor( game[ "defenders" ], origin, d );
    level.cp.icons[ name ] = i;
}

cp_iconfor( team, origin, shader )
{
    if ( shader == "" )
        return undefined;
    h = newteamhudelem( team );
    h.x = origin[ 0 ];
    h.y = origin[ 1 ];
    h.z = origin[ 2 ];
    h.alpha = 0.85;
    h.archived = 1;
    h setshader( shader, 8, 8 );
    h setwaypoint( 1, shader );
    return h;
}

cp_moveicon( name, origin )
{
    i = level.cp.icons[ name ];
    if ( !isdefined( i ) )
        return;
    if ( isdefined( i.a ) )
        cp_puticon( i.a, origin );
    if ( isdefined( i.d ) )
        cp_puticon( i.d, origin );
}

cp_puticon( h, origin )
{
    h.x = origin[ 0 ];
    h.y = origin[ 1 ];
    h.z = origin[ 2 ];
}

cp_changeicon( name, a, d )
{
    i = level.cp.icons[ name ];
    if ( !isdefined( i ) )
        return;
    if ( isdefined( i.a ) )
        i.a setwaypoint( 1, a );
    if ( isdefined( i.d ) )
        i.d setwaypoint( 1, d );
}

cp_cleanicons()
{
    keys = getarraykeys( level.cp.icons );
    for ( k = 0; k < keys.size; k++ )
    {
        i = level.cp.icons[ keys[ k ] ];
        if ( isdefined( i.a ) )
            i.a destroy();
        if ( isdefined( i.d ) )
            i.d destroy();
    }
    level.cp.icons = [];
}

// Seconds until a side's next spawn wave, or -1 when it has none right now.
cp_nextwave( side )
{
    cp = level.cp;
    if ( !cp.live || isdefined( cp.finished ) )
        return -1;
    if ( side == "d" && cp.laststand )
        return -1;      // no more defenders come
    if ( side == "a" && ( cp.finalpush || cp.step == 0 ) )
        return -1;      // nobody comes back, or everyone by themselves
    every = cp.waved;
    if ( side == "a" )
        every = cp.wavea;
    // the jobs swap while the bomb is planted, and so do the waves
    if ( cp.planted && !cp.laststand )
    {
        every = cp.wavea;
        if ( side == "a" )
            every = cp.waved;
    }
    gone = ( gettime() - cp.waves ) / 1000;
    return every - ( gone - int( gone / every ) * every );
}

// Counts down to the next wave of the enemy team, and says how many of them are waiting for it.
cp_wavetimer()
{
    self endon( "disconnect" );
    cp = level.cp;
    text = self cp_cornertext( 12, -142 );
    number = self cp_cornertext( 98, -142 );
    waiting = self cp_cornertext( 118, -142 );
    text settext( "Enemy wave in" );
    old = -5;
    oldwait = -1;
    for ( ;; )
    {
        wait 0.1;
        other = "a";
        if ( self cp_mine() == "a" )
            other = "d";
        left = cp_nextwave( other );
        if ( self cp_mine() == "" )
            left = -1;
        n = 0;
        if ( left >= 0 )
        {
            left = int( left ) + 1;
            for ( i = 0; i < level.players.size; i++ )
            {
                p = level.players[ i ];
                if ( p cp_mine() == other && !isalive( p ) && p cp_mayspawn() )
                    n++;
            }
        }
        if ( left != old )
        {
            old = left;
            show = left >= 0;
            text.alpha = show;
            number.alpha = show;
            waiting.alpha = show * 0.8;
            if ( show )
            {
                number setvalue( left );
                number.color = ( 1, 0.8, 0.3 );
                if ( left <= 3 )
                    number.color = ( 1, 0.25, 0.2 );
            }
        }
        if ( n != oldwait )
        {
            oldwait = n;
            if ( n )
                waiting settext( "(" + n + " waiting)" );
            else
                waiting settext( "" );
        }
    }
}

// Defenders see how many lives the attackers have left, all of them together. In the Final Push
// nobody comes back, so then it counts the attackers who are still alive.
cp_enemylives()
{
    self endon( "disconnect" );
    cp = level.cp;
    text = self cp_cornertext( 12, -166 );
    number = self cp_cornertext( 106, -166 );
    old = -1;
    oldpush = -1;
    for ( ;; )
    {
        wait 0.2;
        n = -1;
        if ( self cp_mine() == "d" && cp.live && !isdefined( cp.finished ) )
        {
            n = 0;
            for ( i = 0; i < level.players.size; i++ )
            {
                p = level.players[ i ];
                if ( p cp_mine() != "a" )
                    continue;
                if ( cp.finalpush )
                    n += isalive( p );
                else if ( isdefined( p.cp_lives ) )
                    n += p.cp_lives;
                else
                    n += cp_maxlives( "a" );
            }
        }
        if ( cp.finalpush != oldpush )
        {
            oldpush = cp.finalpush;
            if ( oldpush )
                text settext( "Attackers left" );
            else
                text settext( "Attacker lives" );
        }
        if ( n == old )
            continue;
        old = n;
        text.alpha = n >= 0;
        number.alpha = n >= 0;
        if ( n < 0 )
            continue;
        number setvalue( n );
        number.color = ( 1, 0.8, 0.3 );
        if ( n <= 5 )
            number.color = ( 1, 0.25, 0.2 );
    }
}

cp_cornertext( x, y )
{
    h = self createfontstring( "objective", 1.4 );
    h.horzalign = "user_left";
    h.vertalign = "user_bottom";
    h.alignx = "left";
    h.aligny = "bottom";
    h.x = x;
    h.y = y;
    h.alpha = 0;
    h.hidewheninmenu = 1;
    return h;
}

// Attackers who missed the bus can get onto it while it drives to the next area, by holding Use.
cp_catchup()
{
    self endon( "disconnect" );
    cp = level.cp;
    for ( ;; )
    {
        wait 0.1;
        if ( !self cp_leftbehind() || !self usebuttonpressed() || isdefined( self tz_nearcrate() ) || isdefined( self tz_nearwall() ) )
            continue;
        bar = self createprimaryprogressbar();
        bar updatebar( 0, 1 );
        start = gettime();
        full = 0;
        while ( self cp_leftbehind() && self usebuttonpressed() && !full )
        {
            wait 0.05;
            full = gettime() >= start + 1000;
        }
        bar destroyelem();
        if ( !full || !self cp_leftbehind() )
            continue;
        spot = self cp_busspot();
        self setvelocity( ( 0, 0, 0 ) );
        self setorigin( spot.origin );
        self setplayerangles( spot.angles );
        self thread cp_protect();
        println( "CAMP: " + self.name + " caught up with the bus at " + int( level.tz_busat ) );
        wait 1;
    }
}

cp_leftbehind()
{
    cp = level.cp;
    return cp.travel && cp.depart && isalive( self ) && self.sessionstate == "playing" && self cp_mine() == "a" && !isdefined( self.tz_vaulting ) && !self tz_onbus( level.tz_thebus );
}

// Each player's own corner: how many lives are left, and what they can do right here.
cp_player()
{
    self endon( "disconnect" );
    if ( self istestclient() )
        return;
    self waittill( "spawned_player" );
    self thread cp_catchup();
    self thread cp_wavetimer();
    self thread cp_enemylives();
    lives = self createfontstring( "objective", 1.6 );
    lives.horzalign = "user_left";
    lives.vertalign = "user_bottom";
    lives.alignx = "left";
    lives.aligny = "bottom";
    lives.x = 12;
    lives.y = -118;
    lives.hidewheninmenu = 1;
    tip = self createfontstring( "default", 1.6 );
    tip setpoint( "CENTER", "CENTER", 0, 90 );
    tip.hidewheninmenu = 1;
    old = "";
    oldtip = "";
    for ( ;; )
    {
        wait 0.1;
        cp = level.cp;
        side = self cp_mine();
        text = "";
        if ( cp.live && side != "" && cp_haslives( side ) && isdefined( self.cp_lives ) && !( cp.laststand && side == "d" ) )
            text = "Lives: ^3" + self.cp_lives;
        if ( cp.finalpush && side == "a" )
            text = "^1Final Push";
        if ( text != old )
        {
            old = text;
            lives settext( text );
        }
        t = "";
        if ( isalive( self ) )
        {
            u = cp.use;
            if ( isdefined( u ) && u.side == side && distance2d( self.origin, u.origin ) < u.radius && abs( self.origin[ 2 ] - u.origin[ 2 ] ) < 80 )
                t = u.text;
            else if ( self cp_leftbehind() )
                t = "You missed the bus!  Hold ^3[{+activate}]^7 to get on it";
            else if ( isdefined( self.cp_safe ) && cp.live )
                t = "^2Spawn protection";
            else if ( cp.step == 1 && side == "d" && isdefined( cp.bomb ) && cp.bomb.state == "dropped" && distance( self.origin, cp.bomb.ent.origin ) < 90 )
                t = "Hold ^3[{+activate}]^7 to send the bomb back";
            else if ( cp.step == 0 && cp.live && isdefined( cp.zone ) && cp_inzone( cp.zone, self.origin ) )
            {
                t = "^2You are in the zone^7  Stay to capture it";
                if ( side == "d" )
                    t = "^2You are in the zone^7  Attackers can't capture it now";
                else if ( cp.zone.state == "contested" )
                    t = "^1A defender is in the zone!";
            }
            else if ( cp.step == 3 && side == "a" && distance2d( self.origin, cp.charger ) < 150 )
                t = "Stay here to charge the bomb";
        }
        if ( t != oldtip )
        {
            oldtip = t;
            tip settext( t );
        }
    }
}

// -------------------------------------------------------------------------------- bots

// One bot too many, because a real player joined. A dead one goes first, a living one after 15 seconds.
cp_botleave( side )
{
    pick = undefined;
    for ( i = 0; i < level.players.size; i++ )
    {
        p = level.players[ i ];
        if ( !p istestclient() || p cp_mine() != side || isdefined( p.cp_carrying ) )
            continue;
        if ( !isalive( p ) )
        {
            pick = p;
            break;
        }
        if ( gettime() - level.cp.toomany > 15000 )
            pick = p;
    }
    if ( !isdefined( pick ) )
        return;
    println( "CAMP: " + pick.name + " leaves to keep the teams even" );
    kick( pick getentitynumber() );
}

// Both teams get the same size: at least 4, or as many as the team with the most real players.
cp_bots()
{
    level endon( "game_ended" );
    cp = level.cp;
    if ( !cp.botson )
        return;
    diff = cp.botdiff;
    if ( diff < 0 || diff > 3 )
        diff = 1;
    setdvar( "bot_difficulty", diff );
    level.bot_difficulty = undefined;
    maps\mp\bots\_bot::bot_set_difficulty();
    while ( !level.players.size )
        wait 0.5;
    // wait for the first real player to have a team
    for ( i = 0; i < 40 && level.players[ 0 ] cp_mine() == ""; i++ )
        wait 0.5;
    wait 1;
    fails = 0;
    joined = 0;
    for ( ;; )
    {
        n = [];
        n[ "a" ] = 0;
        n[ "d" ] = 0;
        real = [];
        real[ "a" ] = 0;
        real[ "d" ] = 0;
        for ( i = 0; i < level.players.size; i++ )
        {
            at = level.players[ i ] cp_mine();
            if ( at == "" )
                continue;
            n[ at ]++;
            if ( !level.players[ i ] istestclient() )
                real[ at ]++;
        }
        want = min( 9, max( cp.teamsize, max( real[ "a" ], real[ "d" ] ) ) );
        many = "";
        if ( n[ "a" ] > want && n[ "a" ] > real[ "a" ] )
            many = "a";
        else if ( n[ "d" ] > want && n[ "d" ] > real[ "d" ] )
            many = "d";
        if ( many != "" )
        {
            if ( !isdefined( cp.toomany ) )
                cp.toomany = gettime();
            cp_botleave( many );
            wait 1;
            continue;
        }
        cp.toomany = undefined;
        side = "";
        if ( n[ "d" ] < want && n[ "d" ] <= n[ "a" ] )
            side = "d";
        else if ( n[ "a" ] < want )
            side = "a";
        else if ( n[ "d" ] < want )
            side = "d";
        if ( side == "" || level.players.size >= 18 )
        {
            if ( joined )
                println( "CAMP: " + n[ "a" ] + " attackers, " + n[ "d" ] + " defenders" );
            joined = 0;
            wait 5;
            continue;
        }
        team = game[ "defenders" ];
        if ( side == "a" )
            team = game[ "attackers" ];
        if ( maps\mp\bots\_bot::spawn_bot( team ) )
        {
            fails = 0;
            joined++;
            wait 0.4;
            continue;
        }
        fails++;
        println( "CAMP: a bot could not join, try " + fails );
        // the first map after starting BO2 refuses bots, loading it once more fixes that
        if ( fails == 4 && !isdefined( game[ "cp_reloaded" ] ) && level.inprematchperiod )
        {
            game[ "cp_reloaded" ] = 1;
            println( "CAMP: reloading so bots can join" );
            map_restart( 1 );
            return;
        }
        wait 2;
    }
}

// Called a few times a second for every bot, after its own fighting code.
cp_botthink()
{
    cp = level.cp;
    if ( !isdefined( cp ) || !isalive( self ) )
        return;
    now = gettime();
    if ( isdefined( self.cp_next ) && now < self.cp_next )
        return;
    self.cp_next = now + 500;
    if ( !isdefined( self.cp_role ) )
        self.cp_role = randomint( 100 );

    if ( isdefined( self.cp_seat ) )
    {
        self cp_busboards();
        return;
    }
    if ( isdefined( self.cp_leaving ) || isdefined( self.cp_carrying ) )
        return;     // cp_botdeliver moves the one with the bomb
    self cp_botboards();
    self cp_botstuck();

    side = self cp_mine();
    job = self cp_botjob( side );
    if ( !isdefined( job ) )
        return;
    // keep the goal while it is still right
    moved = !isdefined( self.cp_goalfor ) || distance( self.cp_goalfor, job.origin ) > 150 || self.cp_goalname != job.name;
    if ( !moved && self hasgoal( "cp" ) && now < self.cp_repick )
        return;
    self.cp_goalfor = job.origin;
    self.cp_goalname = job.name;
    self.cp_repick = now + randomintrange( 7000, 15000 );
    if ( job.prio >= 4 )
        self.cp_repick = now + randomintrange( 12000, 20000 );      // stay in the point
    spot = job.origin;
    if ( isdefined( job.spots ) )
        spot = job.spots[ randomint( job.spots.size ) ];
    else if ( job.radius > 60 )
    {
        nodes = getnodesinradius( job.origin, job.radius, 0, 120, "Path" );
        if ( nodes.size )
            spot = nodes[ randomint( nodes.size ) ].origin;
    }
    self cancelgoal( "cp" );
    self addgoal( spot, 32, job.prio, "cp" );
}

cp_job( name, origin, radius, prio )
{
    j = spawnstruct();
    j.name = name;
    j.origin = origin;
    j.radius = radius;
    j.prio = prio;
    return j;
}

// A bot's place in its team: 0 for the first, 1 for the second... It keeps it all match, so the
// work is always shared out evenly.
cp_number( side )
{
    n = 0;
    for ( i = 0; i < level.players.size; i++ )
    {
        if ( level.players[ i ] == self )
            return n;
        if ( level.players[ i ] cp_mine() == side )
            n++;
    }
    return n;
}

// Is this bot one of the closest of its team to this spot? They are the ones who react.
cp_closest( side, origin, count )
{
    mine = distance( self.origin, origin );
    list = cp_alive( side );
    for ( i = 0; i < list.size; i++ )
        if ( list[ i ] != self && distance( list[ i ].origin, origin ) < mine )
            count--;
    return count > 0;
}

// Is the enemy busy at this spot?
cp_alarm( side, origin, radius )
{
    other = "a";
    if ( side == "a" )
        other = "d";
    return cp_countnear( other, origin, radius, 130 ) > 0;
}

// One point that can be taken, for both sides.
cp_zonejob( side, z, name, own )
{
    inside = z.radius - 40;
    alarm = cp_alarm( side, z.origin, z.radius + 60 );
    if ( isdefined( z.px ) )
    {
        other = "a";
        if ( side == "a" )
            other = "d";
        alarm = cp_countzone( other, z ) > 0;
    }
    // the side that wants it: "a" when it isn't taken yet, "d" when it is
    if ( ( side == "a" ) != z.taken )
    {
        // somebody has to stand in it. One in four covers the others, until there is an enemy inside
        if ( alarm || own % 4 != 3 )
            return cp_zoneplace( z, "take " + name, inside, 4 );
        return cp_job( "cover " + name, z.origin, min( z.radius + 260, 560 ), 2 );
    }
    // the side that has it: everyone comes back when it is being taken
    if ( alarm || z.state == "capturing" || z.state == "losing" || z.state == "contested" )
        return cp_zoneplace( z, "save " + name, inside, 4 );
    if ( own % 2 )
        return cp_job( "guard " + name, z.origin, min( z.radius + 300, 560 ), 2 );
    return cp_zoneplace( z, "hold " + name, inside, 3 );
}

// A job anywhere inside a zone.
cp_zoneplace( z, name, inside, prio )
{
    j = cp_job( name, z.origin, inside, prio );
    if ( isdefined( z.px ) && z.spots.size )
        j.spots = z.spots;
    return j;
}

cp_botjob( side )
{
    cp = level.cp;
    role = self.cp_role;
    own = self cp_number( side );
    // a teammate's dog tag close by comes first, but not for the only one standing in a point
    // and the bomb comes before the tags
    fetch = side == "a" && cp.step == 1 && !cp.travel && isdefined( cp.bomb ) && !isdefined( cp.bomb.carrier ) && self cp_closest( "a", cp.bomb.ent.origin, 2 );
    if ( cp_haslives( side ) && !fetch && !isdefined( self.cp_carrying ) && !self cp_needed( side ) )
        for ( i = 0; i < cp.tags.size; i++ )
            if ( isdefined( cp.tags[ i ] ) && cp.tags[ i ].side == side && distance( self.origin, cp.tags[ i ].origin ) < 300 && self cp_closest( side, cp.tags[ i ].origin, 1 ) )
                return cp_job( "tag", cp.tags[ i ].origin, 0, 3 );
    if ( cp.laststand )
    {
        if ( side == "d" )
            return cp_job( "survive", cp.safe, 700, 2 );
        list = cp_alive( "d" );
        if ( !list.size )
            return undefined;
        return cp_job( "hunt", list[ own % list.size ].origin, 200, 3 );
    }
    if ( cp.travel )
    {
        if ( side == "a" )
            return cp_job( "get on the bus", cp_ground( level.tz_thebus localtoworldcoords( ( 59, -130, 30 ) ) ), 0, 4 );
        if ( cp.step == 1 )
            return cp_job( "wait at garage", cp.garage, 420, 2 );
        if ( cp.step == 2 && own % 2 )
            return cp_job( "wait at house", cp.house, 300, 2 );
        if ( cp.step == 2 )
            return cp_job( "wait at barn", cp.barn, 300, 2 );
        return cp_job( "wait at charger", cp.charger, 450, 2 );
    }
    switch ( cp.step )
    {
        case 0:
            if ( !isdefined( cp.zone ) || !isdefined( cp.zone.state ) )
                return cp_job( "station", cp.target, 190, 3 );
            return cp_zonejob( side, cp.zone, "station", own );
        case 1:
            return self cp_bombjob( side, own );
        case 2:
            return self cp_farmjob( side, own );
        case 3:
            near = cp_alarm( side, cp.charger, 260 );
            if ( side == "a" )
            {
                // two charge, the others keep the defenders away from them
                if ( near || self cp_closest( "a", cp.charger, 2 ) )
                    return cp_job( "charge the bomb", cp.charger, 120, 4 );
                return cp_job( "cover the bomb", cp.charger, 420, 2 );
            }
            if ( near )
                return cp_job( "stop the charging", cp.charger, 120, 4 );
            if ( own % 2 )
                return cp_job( "guard the bomb", cp.charger, 450, 2 );
            return cp_job( "hold the bomb", cp.charger, 120, 3 );
        case 4:
            return cp_job( "bus", cp_busside( own ), 0, 3 );
        case 5:
            near = cp_alarm( side, cp.safe, 260 );
            // the side with work at the safe: attackers plant it, defenders defuse it
            if ( cp.planted == ( side == "d" ) )
            {
                if ( self cp_closest( side, cp.safe, 2 ) )
                    return cp_job( "work on the safe", cp.safe, 0, 4 );
                if ( near )
                    return cp_job( "clear the safe", cp.safe, 200, 3 );
                return cp_job( "cover the safe", cp.safe, 380, 2 );
            }
            if ( near )
                return cp_job( "save the safe", cp.safe, 130, 4 );
            if ( own % 2 )
                return cp_job( "guard the bank", cp.safe, 480, 2 );
            return cp_job( "hold the safe", cp.safe, 220, 3 );
    }
    return undefined;
}

// A place next to the bus, a little ahead of its middle because it drives on. Under the bus there
// is no path, a bot sent there would stay where it is.
cp_busside( own )
{
    bus = level.tz_thebus;
    y = 150;
    if ( own % 2 )
        y = -150;
    want = bus localtoworldcoords( ( 200 - int( own / 2 ) % 2 * 120, y, 20 ) );
    mid = bus localtoworldcoords( ( 140, 0, 20 ) );
    nodes = getnodesinradius( mid, 400, 0, 200, "Path" );
    best = undefined;
    bestfar = 100000;
    for ( i = 0; i < nodes.size; i++ )
    {
        o = nodes[ i ].origin;
        l = bus worldtolocalcoords( o );
        if ( abs( l[ 1 ] ) < 85 && l[ 0 ] > -130 && l[ 0 ] < 420 )
            continue;
        far = distance2d( o, want );
        if ( far < bestfar )
        {
            bestfar = far;
            best = o;
        }
    }
    if ( isdefined( best ) )
        return best;
    return cp_ground( want );
}

// Nobody else of this team is in the point.
cp_needed( side )
{
    cp = level.cp;
    spots = [];
    if ( cp.step == 0 && isdefined( cp.zone ) )
        spots[ 0 ] = cp.zone;
    if ( cp.step == 2 && isdefined( cp.barnzone ) && isdefined( cp.housezone ) )
    {
        spots[ 0 ] = cp.barnzone;
        spots[ 1 ] = cp.housezone;
    }
    for ( i = 0; i < spots.size; i++ )
        if ( cp_inzone( spots[ i ], self.origin ) && cp_countzone( side, spots[ i ] ) < 2 )
            return 1;
    return cp.step == 3 && side == "a" && distance2d( self.origin, cp.charger ) < 150 && cp_countnear( "a", cp.charger, 150, 90 ) < 2;
}

// The Diner: get the bomb to the bus, or stop that.
cp_bombjob( side, own )
{
    cp = level.cp;
    b = cp.bomb;
    if ( !isdefined( b ) || !isdefined( cp.stop ) )
        return undefined;
    if ( b.state == "carried" && isdefined( b.carrier ) )
    {
        if ( b.carrier == self )
            return cp_job( "deliver", cp_ground( cp.stop + ( 0, 0, 20 ) ), 0, 4 );
        if ( side == "a" )
            return cp_job( "escort", b.carrier.origin, 180, 3 );
        // two cut off the way to the bus, the others go after the carrier
        if ( own % 3 == 2 )
            return cp_job( "cut off", ( b.carrier.origin + cp.stop ) / 2, 250, 3 );
        return cp_job( "catch the carrier", b.carrier.origin, 0, 4 );
    }
    if ( b.state == "dropped" )
    {
        if ( self cp_closest( side, b.ent.origin, 2 ) )
        {
            if ( side == "a" )
                return cp_job( "pick up the bomb", b.ent.origin, 0, 4 );
            return cp_job( "send the bomb back", b.ent.origin, 0, 4 );
        }
        return cp_job( "cover the bomb", b.ent.origin, 260, 3 );
    }
    if ( side == "a" )
    {
        if ( own % 4 == 3 )
            return cp_job( "cover the garage", b.ent.origin, 380, 2 );
        return cp_job( "get the bomb", b.ent.origin, 0, 3 );
    }
    if ( cp_alarm( "d", b.ent.origin, 320 ) )
        return cp_job( "save the bomb", b.ent.origin, 120, 4 );
    if ( own % 3 == 2 )
        return cp_job( "watch the road", cp.garage + ( cp.stop - cp.garage ) * 0.3, 350, 2 );
    return cp_job( "hold the garage", b.ent.origin, 300, 3 );
}

// The Farm: attackers need the barn and the house at the same time, so one that is lost again
// undoes their work. Defenders go for the one that was taken.
cp_farmjob( side, own )
{
    cp = level.cp;
    if ( !isdefined( cp.barnzone ) || !isdefined( cp.housezone ) || !isdefined( cp.barnzone.state ) || !isdefined( cp.housezone.state ) )
        return undefined;
    z = [];
    z[ 0 ] = cp.barnzone;
    z[ 1 ] = cp.housezone;
    pick = own % 2;
    if ( z[ 0 ].taken != z[ 1 ].taken )
    {
        lost = z[ 1 ].taken;        // the number of the one the attackers hold
        open = 1 - lost;
        if ( side == "a" )
        {
            // one stays behind, two when it is under attack. The rest takes the other one
            stay = 1 + cp_alarm( "a", z[ lost ].origin, 500 );
            pick = open;
            if ( self cp_closest( "a", z[ lost ].origin, stay ) )
                pick = lost;
        }
        else
        {
            // two thirds take it back, the others hold the one that is left
            pick = lost;
            if ( own % 3 == 2 )
                pick = open;
        }
    }
    else if ( side == "d" )
    {
        // both free: whoever is closest helps the one under attack
        for ( i = 0; i < 2; i++ )
            if ( cp_alarm( "d", z[ i ].origin, z[ i ].radius + 60 ) && !cp_alarm( "d", z[ 1 - i ].origin, z[ 1 - i ].radius + 60 ) && self cp_closest( "d", z[ i ].origin, 4 ) )
                pick = i;
    }
    return cp_zonejob( side, z[ pick ], z[ pick ].name, int( own / 2 ) );
}

cp_enemynear( radius )
{
    other = "a";
    if ( self cp_mine() == "a" )
        other = "d";
    list = cp_alive( other );
    for ( i = 0; i < list.size; i++ )
        if ( distance( self.origin, list[ i ].origin ) < radius )
            return 1;
    return 0;
}

// Bots that sit in the bus board up the windows closest to them, one board every few seconds, as
// long as there is no enemy around. The windshield stays open.
cp_busboards()
{
    now = gettime();
    if ( isdefined( self.cp_nextboard ) && now < self.cp_nextboard )
        return;
    self.cp_nextboard = now + randomintrange( 2200, 3400 );
    if ( self cp_enemynear( 1500 ) )
        return;
    best = undefined;
    bestfar = 230;
    for ( i = 0; i < level.tz_walls.size; i++ )
    {
        w = level.tz_walls[ i ];
        if ( !isdefined( w.bus ) || w.localout[ 0 ] > 0.5 || w tz_wallcount() >= w.boards.size )
            continue;
        w tz_wallnow();
        far = distance( self.origin, w.origin );
        if ( far < bestfar && !w tz_wallblocked() )
        {
            bestfar = far;
            best = w;
        }
    }
    if ( isdefined( best ) )
        best thread tz_addboard( self );
}

// Boards up an opening they stand next to, when nobody is around to shoot at.
cp_botboards()
{
    now = gettime();
    if ( isdefined( self.cp_nextboard ) && now < self.cp_nextboard )
        return;
    self.cp_nextboard = now + 1300;
    if ( isdefined( self.bot ) && isdefined( self.bot.threat ) && isdefined( self.bot.threat.entity ) )
        return;
    w = self tz_nearwall();
    if ( isdefined( w ) && isdefined( w.bus ) )
    {
        // the bus is the attackers'. They close it up while there is nobody to fight
        if ( self cp_mine() == "a" && !self cp_enemynear( 1500 ) && abs( w.localout[ 0 ] ) < 0.5 && w tz_wallcount() < w.boards.size && !w tz_wallblocked() )
            w thread tz_addboard( self );
        return;
    }
    if ( !isdefined( w ) || w tz_wallcount() >= w.boards.size || w tz_wallblocked() )
        return;
    if ( level.cp.step == 0 && isdefined( w.cp_go ) )
        return;     // somebody's way out of the spawn
    if ( self cp_mine() == "a" && randomint( 3 ) )
        return;     // mostly a job for the defenders
    w thread tz_addboard( self );
}

// The zombies paths were never made for bots: if one doesn't get anywhere for 15 seconds, it is
// put on the next path point, and the place is written to the log.
cp_botstuck()
{
    now = gettime();
    if ( !isdefined( self.cp_from ) || distance( self.cp_from, self.origin ) > 90 || self atgoal( "cp" ) || !self hasgoal( "cp" ) )
    {
        self.cp_from = self.origin;
        self.cp_fromtime = now;
        return;
    }
    if ( now - self.cp_fromtime < 15000 )
        return;
    self.cp_fromtime = now;
    nodes = getnodesinradius( self.origin, 500, 100, 200, "Path" );
    println( "CPBOT: stuck at " + self.origin + " going for " + self.cp_goalname + " nodes " + nodes.size );
    if ( nodes.size )
        self setorigin( cp_ground( nodes[ randomint( nodes.size ) ].origin ) + ( 0, 0, 4 ) );
    self cancelgoal( "cp" );
}

// Every half minute: what everyone is doing, to see afterwards how the match went.
cp_report()
{
    level endon( "game_ended" );
    for ( ;; )
    {
        wait 30;
        cp = level.cp;
        println( "CAMP: step " + ( cp.step + 1 ) + " progress " + int( cp.frac * 100 ) + " alive a " + cp_alive( "a" ).size + " d " + cp_alive( "d" ).size + " travel " + cp.travel + " bus " + int( level.tz_busat ) );
        for ( i = 0; i < level.players.size; i++ )
        {
            p = level.players[ i ];
            if ( !p istestclient() || !isalive( p ) )
                continue;
            goal = "none";
            if ( isdefined( p.cp_goalname ) )
                goal = p.cp_goalname;
            far = -1;
            if ( isdefined( p.cp_goalfor ) )
                far = int( distance( p.origin, p.cp_goalfor ) );
            println( "CPBOT: " + p.name + " " + p cp_mine() + " " + goal + " far " + far + " at " + int( p.origin[ 0 ] ) + " " + int( p.origin[ 1 ] ) + " " + int( p.origin[ 2 ] ) );
        }
    }
}

// ============================================================================================
//                                     SCORESTREAKS AND MINIMAP
// TranZit has none of the invisible points that scorestreaks fly by, so they are made here. They
// all sit around one middle point that moves along with the match from area to area.
// ============================================================================================

sk_precache()
{
    list = strtok( "depot diner farm power town all", " " );
    for ( i = 0; i < list.size; i++ )
        precacheshader( "compass_map_tz_" + list[ i ] );
}

sk_setup()
{
    level.sk_ents = [];
    level.sk_center = ( -6785, 5000, 0 );
    // name, next point, forward, left, height, yaw
    sk_ent( "minimap_corner", "", 3600, 3600, 0, 0 );
    sk_ent( "minimap_corner", "", -3600, -3600, 0, 0 );
    // three ways in for helicopters, and one of its own for the VTOL Warship
    sk_path( "heli_start", "sk_a", "-9500 0 1050;-9400 0 1050;-4500 200 1200;-1500 100 1500", "sk_dest" );
    sk_path( "heli_start", "sk_b", "300 9500 1050;300 9400 1050;200 4500 1200;100 1500 1500", "sk_dest" );
    sk_path( "heli_start", "sk_c", "9500 300 1050;9400 300 1050;4500 200 1200;1500 100 1500", "sk_dest" );
    sk_path( "heli_start", "sk_p", "0 -12000 1750;0 -11900 1750;100 -4500 1750;200 -1500 1700", "sk_pdest" );
    level.sk_ents[ level.sk_ents.size - 4 ].script_noteworthy = "primary";
    sk_ent( "sk_dest", "", 200, 200, 1750, 0 );
    sk_ent( "sk_pdest", "", 600, 700, 1900, 0 );
    sk_ent( "heli_dest", "sk_dest", 180, 180, 1750, 0 );
    sk_ent( "heli_dest", "sk_pdest", 560, 690, 1900, 0 );
    // the round they fly, and the way down when they are shot
    sk_ent( "heli_loop_start", "sk_loop0", 1000, 1000, 1900, 0 );
    spots = strtok( "1200 1100 1900;-300 1900 1750;-1700 900 1900;-1600 -900 1650;0 -1900 1850;1700 -700 1700", ";" );
    for ( i = 0; i < spots.size; i++ )
    {
        p = strtok( spots[ i ], " " );
        sk_ent( "sk_loop" + i, "sk_loop" + ( i + 1 ) % spots.size, float( p[ 0 ] ), float( p[ 1 ] ), float( p[ 2 ] ), 0 );
    }
    sk_path( "heli_crash_start", "sk_x", "0 0 1900;100 0 1900;2800 -1600 1200;4200 -2900 900;5700 -3900 800", "" );
    sk_ent( "heli_leave", "", 10500, 1000, 1050, 0 );
    sk_ent( "heli_leave", "", -10500, 0, 1050, 0 );
    sk_ent( "heli_leave", "", 0, 10500, 1050, 0 );
    sk_ent( "heli_leave", "", 0, -10500, 1050, 0 );
    // where the VTOL Warship hangs, each looking at a part of the area
    sk_ent( "heli_attack_area", "sk_g0", 0, -1000, 0, 0 );
    sk_ent( "sk_g0", "", 0, -2900, 1850, 90 );
    sk_ent( "heli_attack_area", "sk_g1", 1000, 0, 0, 0 );
    sk_ent( "sk_g1", "", 2900, 0, 1850, 180 );
    sk_ent( "heli_attack_area", "sk_g2", -1000, 0, 0, 0 );
    sk_ent( "sk_g2", "", -2900, 0, 1850, 0 );
    sk_ent( "heli_attack_area", "sk_g3", 0, 1000, 0, 0 );
    sk_ent( "sk_g3", "", 0, 2900, 1850, 270 );
    // Hellstorm: starts high up and looks at one of these spots
    spots = strtok( "0 0;1100 400;-1100 -400;300 -1200;-300 1200", ";" );
    for ( i = 0; i < spots.size; i++ )
    {
        p = strtok( spots[ i ], " " );
        sk_ent( "remoteMissileSpawn", "sk_h" + i, float( p[ 0 ] ) * 0.1, float( p[ 1 ] ) * 0.1, 3050, 0 );
        sk_ent( "sk_h" + i, "", float( p[ 0 ] ), float( p[ 1 ] ), 20, 0 );
    }
    // how high planes fly: this one is not an object but a list entry
    s = spawnstruct();
    s.targetname = "air_support_height";
    s.angles = ( 0, 0, 0 );
    level.sk_height = s;
    if ( isdefined( level.struct_class_names ) )
    {
        level.struct_class_names[ "targetname" ][ "air_support_height" ] = [];
        level.struct_class_names[ "targetname" ][ "air_support_height" ][ 0 ] = s;
    }
    else
        println( "SK: no structs on this map" );
    sk_center( level.sk_center );
    replacefunc( maps\mp\killstreaks\_spyplane::swayuavrig, ::sk_sway );
    println( "SK: " + level.sk_ents.size + " points, north " + getnorthyaw() );
}

sk_ent( name, next, x, y, z, yaw )
{
    e = spawn( "script_origin", level.sk_center );
    e.targetname = name;
    if ( next != "" )
        e.target = next;
    e.sk_off = ( x, y, z );
    e.angles = ( 0, yaw, 0 );
    level.sk_ents[ level.sk_ents.size ] = e;
}

// A row of points, each leading to the next one.
sk_path( name, next, text, last )
{
    list = strtok( text, ";" );
    for ( i = 0; i < list.size; i++ )
    {
        p = strtok( list[ i ], " " );
        o = ( float( p[ 0 ] ), float( p[ 1 ] ), float( p[ 2 ] ) );
        yaw = vectortoangles( ( 0, 0, o[ 2 ] ) - o )[ 1 ];
        own = name;
        if ( i )
            own = next + i;
        to = next + ( i + 1 );
        if ( i + 1 == list.size )
            to = last;
        sk_ent( own, to, o[ 0 ], o[ 1 ], o[ 2 ], yaw );
    }
}

// Moves every point to a new middle.
sk_center( o )
{
    level.sk_center = o;
    for ( i = 0; i < level.sk_ents.size; i++ )
        level.sk_ents[ i ].origin = o + level.sk_ents[ i ].sk_off;
    level.sk_height.origin = ( o[ 0 ], o[ 1 ], o[ 2 ] + 1250 );
}

// The area the match is in now. The minimap has one sharp picture for each area, and one of
// everything for the time on the bus.
sk_area( name, o, size )
{
    sk_center( o );
    if ( isdefined( level.remotemortarrig ) )
        level.remotemortarrig.origin = o;
    level.mapcenter = o;
    setmapcenter( o );
    level.spawnmins = o - ( 3600, 3600, 400 );
    level.spawnmaxs = o + ( 3600, 3600, 500 );
    if ( isdefined( level.sk_picture ) && level.sk_picture == name )
        return;
    level.sk_picture = name;
    m = o;
    if ( name == "all" )
        m = ( 500, 0, 0 );
    // north on the minimap is +x, like on every multiplayer map
    setminimap( "compass_map_tz_" + name, m[ 0 ] + size, m[ 1 ] + size, m[ 0 ] - size, m[ 1 ] - size );
    println( "SK: map " + name );
}

// The spy planes circle around this point.
sk_sway()
{
    for ( ;; )
    {
        time = randomintrange( 3, 6 );
        self moveto( level.sk_center + ( 0, 0, 1100 + randomintrange( -200, 200 ) ), time, 1, 1 );
        wait time;
    }
}

// The game has set its scorestreaks up by now. Two of them need something the map file must have.
sk_change()
{
    for ( i = 0; i < 50 && !isdefined( level.killstreaks ); i++ )
        wait 0.1;
    if ( !isdefined( level.killstreaks ) )
        return;
    if ( isdefined( level.killstreaks[ "straferun_mp" ] ) )
        level.killstreaks[ "straferun_mp" ].usefunction = ::sk_strafe;
    if ( isdefined( level.killstreaks[ "dogs_mp" ] ) )
        level.killstreaks[ "dogs_mp" ].usefunction = ::sk_dogs;
    n = 0;
    if ( isdefined( level.heli_paths ) && level.heli_paths.size )
        n = level.heli_paths[ 0 ].size;
    println( "SK: helicopter ways " + n + ", own way " + isdefined( level.heli_primary_path ) + ", streaks " + level.killstreaks.size );
}

sk_dogs( type )
{
    self iprintlnbold( "^1The K9 Unit can't come to this map.^7  Your scorestreak is not used up" );
    return 0;
}

// The Warthog, flown by this script: four passes over the enemies.
sk_strafe( type )
{
    id = self maps\mp\killstreaks\_killstreakrules::killstreakstart( "straferun_mp", self.team, 0, 1 );
    if ( id == -1 )
        return 0;
    self maps\mp\killstreaks\_killstreaks::playkillstreakstartdialog( "straferun_mp", self.pers[ "team" ] );
    level.globalkillstreakscalled++;
    self addweaponstat( "straferun_mp", "used", 1 );
    level thread sk_strafes( self, self.team, id );
    return 1;
}

sk_strafes( owner, team, id )
{
    println( "SK: warthog for " + owner.name );
    wait 2;
    for ( i = 0; i < 4 && isdefined( owner ) && owner.team == team && !level.gameended; i++ )
    {
        if ( sk_pass( owner, team ) )
            break;      // shot down
        wait 3;
    }
    maps\mp\killstreaks\_killstreakrules::killstreakstop( "straferun_mp", team, id );
}

sk_enemies( team )
{
    list = [];
    for ( i = 0; i < level.players.size; i++ )
        if ( isalive( level.players[ i ] ) && level.players[ i ].sessionstate == "playing" && level.players[ i ].team != team )
            list[ list.size ] = level.players[ i ];
    return list;
}

sk_pass( owner, team )
{
    list = sk_enemies( team );
    mid = level.sk_center;
    if ( list.size )
        mid = list[ randomint( list.size ) ].origin;
    dir = ( 0, randomint( 360 ), 0 );
    fwd = anglestoforward( dir );
    side = anglestoright( dir );
    high = ( mid[ 0 ], mid[ 1 ], level.sk_center[ 2 ] + 1500 );
    plane = spawn( "script_model", high - fwd * 15000 );
    plane.angles = dir;
    plane setmodel( level.straferunmodel );
    plane setenemymodel( level.straferunmodelenemy );
    plane setteam( team );
    plane.team = team;
    plane.owner = owner;
    plane.sk_hurt = 0;
    plane thread sk_planehit();
    wait 0.1;
    playfxontag( level.straferuncontrailfx, plane, "tag_origin" );
    plane playloopsound( "veh_a10_engine_loop", 1 );
    plane moveto( high + fwd * 15000, 10 );      // 3000 inches a second
    shot = gettime();
    rockets = 0;
    shooting = 0;
    for ( t = 0; t < 200 && isdefined( owner ) && plane.sk_hurt < 1000; t++ )
    {
        wait 0.05;
        // how far it still is to the target
        far = vectordot( mid - plane.origin, fwd );
        if ( far > 4000 || far < 600 )
        {
            if ( shooting )
                plane stoploopsound( 0.2 );
            shooting = 0;
            continue;
        }
        if ( !shooting )
        {
            shooting = 1;
            plane playloopsound( level.straferungunsound );
        }
        nose = plane.origin + fwd * 260 - ( 0, 0, 70 );
        // the bullets walk over the ground from in front of the target to behind it
        aim = plane.origin + fwd * 2300 + side * randomintrange( -230, 230 );
        ground = bullettrace( aim, ( aim[ 0 ], aim[ 1 ], aim[ 2 ] - 4000 ), 0, plane )[ "position" ];
        magicbullet( level.straferungunweapon, nose, ground, owner );
        if ( t % 8 == 0 && rockets < 5 )
        {
            best = undefined;
            list = sk_enemies( team );
            for ( i = 0; i < list.size; i++ )
                if ( distance2d( list[ i ].origin, mid ) < 1600 && vectordot( list[ i ].origin - plane.origin, fwd ) > 700 && bullettracepassed( nose, list[ i ].origin + ( 0, 0, 40 ), 0, plane ) )
                    best = list[ i ];
            if ( isdefined( best ) )
            {
                rockets++;
                magicbullet( level.straferunrocketweapon, nose + side * ( rockets % 2 * 300 - 150 ), best.origin + ( randomintrange( -90, 90 ), randomintrange( -90, 90 ), 10 ), owner );
            }
        }
    }
    dead = plane.sk_hurt >= 1000;
    if ( dead )
    {
        playfx( level.straferunexplodefx, plane.origin );
        plane playsound( level.straferunexplodesound );
        println( "SK: warthog shot down" );
    }
    plane stoploopsound( 0.1 );
    wait 0.1;
    plane delete();
    return dead;
}

sk_planehit()
{
    self endon( "death" );
    self setcandamage( 1 );
    self.health = 99999;
    for ( ;; )
    {
        self waittill( "damage", damage, attacker, dir, point, mod );
        self.health = 99999;
        if ( !isdefined( attacker ) || !isplayer( attacker ) || attacker.team == self.team )
            continue;
        if ( mod == "MOD_PROJECTILE" || mod == "MOD_PROJECTILE_SPLASH" || mod == "MOD_EXPLOSIVE" )
            damage += 1000;
        self.sk_hurt += damage;
    }
}

// ============================================================================================
//                         WINDOWS TO CLIMB THROUGH, AND THE EDGE OF THE MAP
// ============================================================================================

// A window in front of this player that can be climbed through: all its boards are gone, and
// there is room to stand on the other side. Bus windows only work from the inside.
tz_windowspot()
{
    if ( !isdefined( level.tz_walls ) )
        return undefined;
    bus = level.tz_thebus;
    onbus = isdefined( bus ) && self tz_onbus( bus );
    ahead = anglestoforward( ( 0, self getplayerangles()[ 1 ], 0 ) );
    best = undefined;
    bestfar = 999;
    for ( i = 0; i < level.tz_walls.size; i++ )
    {
        w = level.tz_walls[ i ];
        deep = 62;
        if ( isdefined( w.bus ) )
        {
            if ( !onbus )
                continue;
            deep = 80;
        }
        else if ( onbus || distance( self.origin, w.origin ) > 130 )
            continue;
        l = w tz_walllocal( self.origin );
        if ( abs( l[ 0 ] ) > deep || abs( l[ 1 ] ) > w.wide / 2 + 14 || l[ 2 ] > -10 || l[ 2 ] < -84 )
            continue;
        if ( isdefined( w.bus ) && l[ 0 ] > 0 )
            continue;
        if ( w tz_wallcount() )
            continue;
        side = 1;
        if ( l[ 0 ] > 0 )
            side = -1;
        w tz_wallnow();
        if ( vectordot( ahead, w.out ) * side < 0.45 || abs( l[ 0 ] ) > bestfar )
            continue;
        bestfar = abs( l[ 0 ] );
        best = w;
        bestside = side;
    }
    if ( !isdefined( best ) )
        return undefined;
    w = best;
    go = w.out * bestside;
    mid = w.origin + ( 0, 0, 24 );
    if ( !isdefined( w.bus ) && !bullettracepassed( mid - go * 18, mid + go * 30, 0, self ) )
        return undefined;
    for ( d = 36; d <= 84; d += 16 )
    {
        p = mid + go * d;
        if ( isdefined( w.bus ) )
            p += go * 16;
        t = bullettrace( p, p - ( 0, 0, 190 ), 0, self );
        if ( t[ "fraction" ] == 1 || t[ "fraction" ] < 0.02 )
            continue;
        up = tz_standroom( t[ "position" ] );
        if ( !up )
            continue;
        s = spawnstruct();
        s.wall = w;
        s.go = go;
        s.land = t[ "position" ] + ( 0, 0, up );
        return s;
    }
    return undefined;
}

// Can a whole player stand here? Gives how far above the ground, more on slopes. 0 is no.
tz_standroom( o )
{
    for ( up = 2; up <= 26; up += 8 )
    {
        a = o + ( 0, 0, up );
        if ( distance( playerphysicstrace( a, a + ( 0, 0, 4 ) ), a ) > 3 )
        {
            if ( tz_solidfloor( a ) )
                return up;
            return 0;
        }
    }
    return 0;
}

// A lot of the ground outside TranZit's own border can be seen but isn't solid.
tz_solidfloor( a )
{
    return playerphysicstrace( a, a - ( 0, 0, 62 ) )[ 2 ] > a[ 2 ] - 61;
}

tz_windowvault( s )
{
    w = s.wall;
    moving = ( 0, 0, 0 );
    if ( isdefined( w.bus ) )
        moving = level.tz_busvel;
    else
        self notify( "cp_exposed" );    // spawn protection stays outside
    println( "TZVAULT: " + self.name + " climbs through a window at " + w.origin + " to " + s.land );
    self.tz_vaulting = 1;
    mover = spawn( "script_origin", self.origin );
    mover.angles = self.angles;
    self playerlinkto( mover );
    self disableweapons();
    mover moveto( w.origin - s.go * 12 + ( 0, 0, 3 ) + moving * 0.22, 0.22, 0.05, 0.05 );
    wait 0.22;
    mover moveto( w.origin + s.go * 16 + ( 0, 0, 3 ) + moving * 0.38, 0.16 );
    wait 0.16;
    fall = 0.12 + ( w.origin[ 2 ] - s.land[ 2 ] ) * 0.0012;
    fall = max( 0.1, fall );
    mover moveto( s.land + moving * 0.4, fall, fall * 0.4, 0 );
    wait fall;
    if ( isdefined( self ) )
    {
        self unlink();
        self enableweapons();
        if ( isalive( self ) )
            self setvelocity( s.go * 90 + moving * 0.4 );
        self.tz_vaulting = undefined;
        self.tz_spot = undefined;
    }
    mover delete();
}

// ---------------------------------------------------------------- climbing over things

// Fences, railings, cars, dumpsters: anything in front that is low enough, with room to stand
// behind it or on top of it. Works from where the jump started.
tz_hopspot( me )
{
    fwd = anglestoforward( ( 0, self getplayerangles()[ 1 ], 0 ) );
    side = anglestoright( ( 0, self getplayerangles()[ 1 ], 0 ) );
    a = me + ( 0, 0, 19 );
    near = distance( playerphysicstrace( a, a + fwd * 30 ), a );
    self.tz_why = "nothing in front";
    if ( near > 27 )
        return undefined;
    // How high is it? Railings are mostly air, so this looks at many places.
    top = 20;
    for ( x = -14; x <= 14; x += 4 )
        for ( z = 74; z > top; z -= 4 )
        {
            p = me + side * x + ( 0, 0, z );
            if ( !bullettracepassed( p, p + fwd * ( near + 34 ), 0, self ) )
            {
                top = z + 2;
                break;
            }
        }
    self.tz_why = "too high, " + top;
    if ( top > 72 )
        return undefined;
    self.tz_why = "no place to land behind it, height " + top;
    high = me + ( 0, 0, top + 20 );
    for ( d = near + 30; d <= near + 105; d += 12 )
    {
        p = high + fwd * d;
        if ( !bullettracepassed( high, p, 0, self ) )
            return undefined;
        t = bullettrace( p, p - ( 0, 0, top + 170 ), 0, self );
        if ( t[ "fraction" ] == 1 || t[ "fraction" ] < 0.02 || !tz_inside( p ) )
            continue;
        up = tz_standroom( t[ "position" ] );
        wade = 0;
        if ( !up )
        {
            // only an invisible wall in the way: the walk through it starts up there
            if ( !tz_isopen( t[ "position" ] ) || !bullettracepassed( t[ "position" ] + ( 0, 0, 8 ), t[ "position" ] + ( 0, 0, 66 ), 0, self ) )
                continue;
            wade = 1;
            up = 2;
        }
        land = t[ "position" ] + ( 0, 0, up );
        // nobody climbs into the bus from the ground
        if ( isdefined( level.tz_thebus ) )
        {
            l = level.tz_thebus worldtolocalcoords( land );
            if ( l[ 0 ] > -120 && l[ 0 ] < 410 && abs( l[ 1 ] ) < 90 )
                return undefined;
        }
        s = spawnstruct();
        s.top = top;
        s.near = near;
        s.fwd = fwd;
        s.land = land;
        s.wade = wade;
        return s;
    }
    return undefined;
}

tz_hop( me, s )
{
    println( "TZVAULT: " + self.name + " climbs over, height " + s.top + ", from " + me + " to " + s.land );
    self.tz_vaulting = 1;
    mover = spawn( "script_origin", self.origin );
    mover.angles = self.angles;
    self playerlinkto( mover );
    self disableweapons();
    top = max( me[ 2 ] + s.top + 2, s.land[ 2 ] );
    rise = 0.1 + s.top * 0.0024;
    mover moveto( ( me[ 0 ], me[ 1 ], top ) + s.fwd * min( 10, s.near ), rise, rise * 0.2, rise * 0.3 );
    wait rise;
    go = max( 0.14, distance2d( me, s.land ) * 0.0032 );
    mover moveto( ( s.land[ 0 ], s.land[ 1 ], top ), go );
    wait go;
    fall = ( top - s.land[ 2 ] ) * 0.0026;
    if ( fall > 0.06 )
    {
        mover moveto( s.land, fall, fall * 0.5, 0 );
        wait fall;
    }
    if ( isdefined( self ) )
    {
        self unlink();
        self enableweapons();
        if ( isalive( self ) )
        {
            if ( !s.wade )
                self setvelocity( s.fwd * 110 );
        }
        self.tz_vaulting = undefined;
        self.tz_spot = undefined;
    }
    mover delete();
    if ( s.wade && isdefined( self ) && isalive( self ) )
        self tz_wade( 1 );
}

// ---------------------------------------------------------------- the edge of the map

// The border that was drawn on the map, as rows of 96 inches: where each row is inside it.
tz_edgeload()
{
    level.tz_edge = [];
    tz_edgerows( "0 0;0 0;0 0;0 0;0 0;0 0;0 0;0 0;0 0;0 0;0 0;0 0;0 0;0 0;0 0;0 0;94 102;85 103;76 79 82 103;73 105;69 106;68 107;67 108;66 109" );
    tz_edgerows( "66 110;66 67 68 110 122 126;63 67 68 69 76 110 120 128;61 111 118 130;59 130;57 131;53 133;51 134;49 135;48 135;48 135 226 231;47 135 221 224 226 231 232 245;47 135 213 247;38 42 44 135 212 213 217 219 222 234 241 249;35 135 207 223 224 226 227 249;33 135 204 250;31 135 201 250;31 135 199 250;30 135 197 250;29 135 195 250;29 117 118 135 138 139 159 170 191 250;28 117 119 135 138 140 158 250;27 135 137 140 158 250;25 55 56 143 157 250" );
    tz_edgerows( "24 52 60 67 69 110 111 140 156 250;24 50 71 109 113 139 155 250;23 49 73 108 113 139 148 151 153 249;22 48 73 106 113 249;22 47 74 105 114 249;22 46 75 104 114 249;21 45 76 103 116 192 198 248;21 43 76 101 117 175 202 248;21 43 77 99 119 173 203 243 244 248;21 42 79 97 121 171 205 248;21 42 84 88 92 96 121 170 206 248;21 41 122 169 206 247;20 41 124 168 207 247;19 42 127 167 206 247;19 42 132 165 206 208 210 218 219 246;19 42 136 165 205 218 219 243 244 246;19 42 138 166 206 233;19 41 141 167 206 218 219 230;18 41 144 168 206 207 208 220 225 229;18 41 151 168 206 229;18 41 151 170 206 207 208 230;18 41 152 171 207 241;18 40 152 172 208 241;18 40 152 172 207 241" );
    tz_edgerows( "18 40 152 172 208 241;18 41 152 172 209 241;18 42 152 174 209 241;18 42 152 174 210 242;18 42 151 174 210 266;18 42 150 152 153 174 210 272;18 42 150 176 211 279;18 42 149 176 211 283;18 43 149 176 212 284;18 43 148 176 212 286;18 43 147 176 213 287;18 43 146 176 214 288;18 43 145 176 214 290;18 43 144 176 215 291;18 43 142 176 216 292;18 43 140 175 217 293;18 43 138 176 218 293;18 43 136 176 218 293;18 42 134 177 219 293;18 42 131 178 219 294;18 42 129 179 219 294;18 42 127 180 219 294;18 42 125 180 219 294;18 42 124 180 219 294" );
    tz_edgerows( "18 42 124 181 218 294;18 43 93 103 124 181 216 294;18 43 101 111 124 181 215 294;18 43 86 111 124 181 215 294;18 43 85 111 124 181 215 294;18 43 85 108 124 182 215 294;18 44 85 182 215 294;18 44 86 182 215 294;18 45 86 182 215 294;18 46 86 182 214 294;18 44 87 182 214 294;18 42 87 182 214 293;18 37 87 107 108 111 124 182 214 293;18 36 86 107 108 111 124 182 214 292;18 35 86 107 108 111 124 182 215 292;18 35 86 111 124 182 215 291;18 36 86 111 124 183 216 291;18 36 86 111 124 183 216 290;18 36 86 111 126 183 217 290;19 36 86 111 126 182 218 288;19 36 86 111 128 181 219 285;20 37 86 110 129 179 220 275;21 38 86 108 129 178 222 266;22 38 86 108 130 176 225 259" );
    tz_edgerows( "24 39 86 106 131 175 226 253;24 40 86 102 103 105 131 174 227 249;25 40 86 102 103 104 133 173 229 247;26 41 86 101 103 104 144 172 229 246;27 41 86 96 145 171 229 243;28 42 86 95 103 104 152 171 229 241;29 42 86 95 96 100 103 106 153 171 229 240;29 42 86 95 96 100 103 106 153 171 229 240;29 43 86 95 96 100 103 106 154 172 228 240;29 43 86 95 96 100 103 105 154 175 228 240;28 43 85 94 95 100 103 105 155 178 228 240;28 44 85 94 95 100 103 105 155 180 228 239;29 45 85 94 95 100 102 104 156 181 228 239;29 46 85 100 101 102 103 104 156 182 228 239;29 47 84 93 95 100 101 104 156 183 229 239;29 47 84 93 95 100 101 104 157 184 229 240;29 47 83 93 95 100 101 104 158 184 229 240;30 48 83 94 95 100 101 104 158 185 228 240;30 49 82 94 95 100 101 103 158 186 228 240;30 50 80 94 95 100 101 103 159 186 228 240;30 50 77 95 96 100 101 103 159 187 227 240;31 50 59 62 73 95 96 100 101 103 160 189 226 240;31 51 54 95 96 100 101 103 160 187 188 189 225 240;38 53 54 95 96 100 101 102 160 187 188 190 225 240" );
    tz_edgerows( "39 95 96 100 101 102 161 187 188 190 224 240;35 36 39 95 96 100 161 187 188 190 224 240;35 95 96 100 161 187 188 190 224 240;36 95 96 100 162 187 188 191 224 240;36 94 95 100 163 188 190 192 224 240;36 93 95 100 164 196 224 240;36 93 94 100 165 198 224 239;34 84 85 100 166 199 224 239;36 100 167 206 224 239;36 100 168 209 224 239;36 100 170 209 225 239;37 100 171 174 176 211 225 239;38 100 172 174 176 213 226 239;39 100 173 174 176 213 226 240;39 95 99 100 174 213 226 250;41 94 99 100 174 214 227 252;44 100 175 214 227 255;45 90 91 99 176 214 227 256;46 66 68 98 177 215 227 256;47 66 68 98 178 215 227 257;47 66 68 98 179 216 227 256;48 66 68 89 91 98 179 216 227 256;49 67 68 89 92 98 180 217 227 255;51 89 90 98 181 217 227 254" );
    tz_edgerows( "54 89 93 98 182 217 227 253;54 60 61 97 182 217 227 254;55 60 61 92 93 97 182 218 227 255;56 60 61 96 182 218 228 257;57 60 61 96 183 218 228 261;58 60 61 96 183 219 229 262;59 95 184 219 230 265;59 74 75 76 87 94 184 220 231 267;60 94 185 220 231 270;61 71 72 92 186 221 231 240 241 273;61 92 186 221 233 277;63 91 187 221 241 278;64 90 187 221 244 280;66 88 187 221 246 281;68 86 188 222 247 276 278 279 280 283;70 85 188 224 247 276 277 279 280 284;72 83 188 225 247 262 269 284;78 81 189 226 248 262 263 285;189 228 248 285;190 229 248 282 283 285;190 231 248 279 280 285;191 233 248 286;192 235 248 286;192 236 248 286" );
    tz_edgerows( "193 237 247 286;194 238 247 286;195 238 244 277 278 286;196 239 242 277 278 286;197 286;198 286;198 260 261 286;199 258 263 276 277 286;200 285;202 284;206 280;208 259 261 262 263 279;212 277;215 274;220 249;223 244;226 239;226 238;231 236;0 0;0 0;0 0;0 0;0 0" );
    tz_edgerows( "0 0;0 0;0 0;0 0;0 0;0 0;0 0" );
    println( "TZEDGE: " + level.tz_edge.size + " rows" );
}

tz_edgerows( text )
{
    list = strtok( text, ";" );
    for ( i = 0; i < list.size; i++ )
    {
        p = strtok( list[ i ], " " );
        row = [];
        for ( k = 0; k < p.size; k++ )
            row[ k ] = int( p[ k ] );
        level.tz_edge[ level.tz_edge.size ] = row;
    }
}

tz_inside( o )
{
    y = int( ( o[ 1 ] + 10500 ) / 96 );
    if ( o[ 1 ] < -10500 || y >= level.tz_edge.size )
        return 0;
    x = ( o[ 0 ] + 14000 ) / 96;
    row = level.tz_edge[ y ];
    for ( i = 0; i + 1 < row.size; i += 2 )
        if ( x >= row[ i ] && x < row[ i + 1 ] )
            return 1;
    return 0;
}

// Works like a wall: you slide along it and can't get past it.
tz_edger()
{
    self endon( "disconnect" );
    told = 0;
    good = undefined;
    for ( ;; )
    {
        wait 0.05;
        if ( !isalive( self ) || self.sessionstate != "playing" || isdefined( self.tz_vaulting ) || ( isdefined( level.tz_thebus ) && self tz_onbus( level.tz_thebus ) ) )
        {
            good = undefined;
            continue;
        }
        o = self.origin;
        if ( tz_inside( o ) )
        {
            good = o;
            continue;
        }
        if ( !isdefined( good ) || distance( good, o ) > 300 )
            continue;       // came from somewhere else, like a spawn
        v = self getvelocity();
        a = ( o[ 0 ], good[ 1 ], o[ 2 ] );
        b = ( good[ 0 ], o[ 1 ], o[ 2 ] );
        if ( tz_inside( a ) )
        {
            self setorigin( a );
            self setvelocity( ( v[ 0 ], 0, v[ 2 ] ) );
        }
        else if ( tz_inside( b ) )
        {
            self setorigin( b );
            self setvelocity( ( 0, v[ 1 ], v[ 2 ] ) );
        }
        else
        {
            self setorigin( ( good[ 0 ], good[ 1 ], o[ 2 ] ) );
            self setvelocity( ( 0, 0, v[ 2 ] ) );
        }
        if ( gettime() > told )
        {
            told = gettime() + 6000;
            self iprintln( "^3This is the edge of the map" );
            println( "TZEDGE: " + self.name + " at the edge " + o );
        }
    }
}

// Remembers which walking keys are held. With a controller, hold Use instead.
tz_keys()
{
    self.tz_key = [];
    list = strtok( "forward back moveleft moveright", " " );
    for ( i = 0; i < list.size; i++ )
    {
        self.tz_key[ list[ i ] ] = 0;
        self notifyonplayercommand( "tz_on_" + list[ i ], "+" + list[ i ] );
        self notifyonplayercommand( "tz_off_" + list[ i ], "-" + list[ i ] );
        self thread tz_keywatch( list[ i ] );
    }
}

tz_keywatch( key )
{
    self endon( "disconnect" );
    self thread tz_keyoff( key );
    for ( ;; )
    {
        self waittill( "tz_on_" + key );
        self.tz_key[ key ] = 1;
    }
}

tz_keyoff( key )
{
    self endon( "disconnect" );
    for ( ;; )
    {
        self waittill( "tz_off_" + key );
        self.tz_key[ key ] = 0;
    }
}

// The way this player wants to walk, or nothing.
tz_walkdir()
{
    yaw = ( 0, self getplayerangles()[ 1 ], 0 );
    ahead = self.tz_key[ "forward" ] - self.tz_key[ "back" ];
    if ( self usebuttonpressed() )
        ahead = 1;
    right = self.tz_key[ "moveright" ] - self.tz_key[ "moveleft" ];
    if ( !ahead && !right )
        return undefined;
    return vectornormalize( anglestoforward( yaw ) * ahead + anglestoright( yaw ) * right );
}

// The hole in the front of the station. There are two invisible walls in it, so whoever runs at it
// is taken through both in one go. It starts before the first one is touched, and at the speed the
// player already has, so there is no stop in it.
tz_hole()
{
    self endon( "disconnect" );
    for ( ;; )
    {
        wait 0.05;
        if ( !isalive( self ) || self.sessionstate != "playing" || isdefined( self.tz_vaulting ) )
            continue;
        o = self.origin;
        if ( o[ 0 ] < -6660 || o[ 0 ] > -6430 || o[ 1 ] < 4880 || o[ 1 ] > 5012 || o[ 2 ] > 0 )
            continue;
        dir = self tz_walkdir();
        if ( !isdefined( dir ) || abs( dir[ 1 ] ) < 0.35 )
            continue;
        // where would this player walk through the wall?
        cross = o[ 0 ] + dir[ 0 ] * ( 4972 - o[ 1 ] ) / dir[ 1 ];
        if ( cross < -6600 || cross > -6490 )
            continue;
        if ( dir[ 1 ] > 0 && o[ 1 ] < 4962 )
        {
            // in: the wall starts at 4953, the block next to the bench already at 4915
            edge = 4953;
            if ( o[ 0 ] + dir[ 0 ] * 20 > -6537 )
                edge = 4915;
            if ( o[ 1 ] < edge - 16 )
                continue;
            to = ( max( -6572, min( -6512, cross + dir[ 0 ] * 20 ) ), 4996, 0 );
        }
        else if ( dir[ 1 ] < 0 && o[ 1 ] > 4984 && o[ 1 ] < 5008 )
            to = ( max( -6590, min( -6540, cross + dir[ 0 ] * 20 ) ), 4938, 0 );
        else
            continue;
        self tz_glide( to, dir );
    }
}

// The garage at the depot: its second roll-up door is only painted on the outside, so from inside
// it looks open. Players run through it, both ways.
tz_garage()
{
    self endon( "disconnect" );
    for ( ;; )
    {
        wait 0.05;
        if ( !isalive( self ) || self.sessionstate != "playing" || isdefined( self.tz_vaulting ) )
            continue;
        o = self.origin;
        if ( o[ 0 ] < -7560 || o[ 0 ] > -7340 || o[ 1 ] < 4084 || o[ 1 ] > 4172 || o[ 2 ] > 10 || o[ 2 ] < -100 )
            continue;
        dir = self tz_walkdir();
        if ( !isdefined( dir ) || abs( dir[ 1 ] ) < 0.35 )
            continue;
        cross = o[ 0 ] + dir[ 0 ] * ( 4128 - o[ 1 ] ) / dir[ 1 ];
        if ( cross < -7535 || cross > -7360 )
            continue;
        // on the outside a fence and a barrel stand in front of the left half
        if ( dir[ 1 ] > 0 && o[ 1 ] < 4118 )
            to = ( max( -7438, min( -7372, cross + dir[ 0 ] * 20 ) ), 4156, 0 );
        else if ( dir[ 1 ] < 0 && o[ 1 ] > 4138 )
            to = ( max( -7520, min( -7372, cross + dir[ 0 ] * 20 ) ), 4098, 0 );
        else
            continue;
        self tz_glide( to, dir );
    }
}

// The same door stops bullets too. So every shot that hits it goes on from its other side.
tz_garageshots()
{
    self endon( "disconnect" );
    for ( ;; )
    {
        self waittill( "weapon_fired", gun );
        if ( !isdefined( gun ) )
            gun = self getcurrentweapon();
        eye = self geteye();
        // most shots are fired nowhere near it
        if ( distance2d( eye, ( -7447, 4128, 0 ) ) > 3000 )
            continue;
        kind = weaponclass( gun );
        if ( kind == "rocketlauncher" || kind == "grenade" || kind == "item" )
            continue;
        aim = self getplayerangles();
        loose = 2.2 * ( 1 - self playerads() );        // from the hip they don't all go straight
        aim = ( aim[ 0 ] + randomfloatrange( -1, 1 ) * loose, aim[ 1 ] + randomfloatrange( -1, 1 ) * loose, 0 );
        dir = anglestoforward( aim );
        if ( abs( dir[ 1 ] ) < 0.05 )
            continue;
        hit = bullettrace( eye, eye + dir * 3000, 0, self )[ "position" ];
        if ( hit[ 0 ] < -7544 || hit[ 0 ] > -7350 || hit[ 1 ] < 4122 || hit[ 1 ] > 4134 || hit[ 2 ] < -64 || hit[ 2 ] > 84 )
            continue;
        other = 4134;
        if ( dir[ 1 ] < 0 )
            other = 4122;
        out = eye + dir * ( ( other - eye[ 1 ] ) / dir[ 1 ] );
        magicbullet( gun, out, out + dir * 8000, self );
    }
}

// One smooth move to a place close by, at the speed the player already has.
tz_glide( to, dir )
{
    o = self.origin;
    t = bullettrace( ( to[ 0 ], to[ 1 ], o[ 2 ] + 45 ), ( to[ 0 ], to[ 1 ], o[ 2 ] - 60 ), 0, self );
    if ( t[ "fraction" ] == 1 )
        return;
    up = tz_standroom( t[ "position" ] );
    if ( !up )
    {
        println( "TZHOLE: no room at " + t[ "position" ] );
        wait 0.3;
        return;
    }
    to = t[ "position" ] + ( 0, 0, up );
    v = self getvelocity();
    speed = max( 170, min( 300, length( ( v[ 0 ], v[ 1 ], 0 ) ) ) );
    time = max( 0.1, int( distance( o, to ) / speed * 20 + 0.5 ) / 20 );
    self.tz_vaulting = 1;
    mover = spawn( "script_origin", o );
    mover.angles = self.angles;
    self playerlinkto( mover );
    mover moveto( to, time );
    wait time;
    if ( isdefined( self ) )
    {
        self unlink();
        if ( isalive( self ) )
            self setvelocity( dir * speed );
        self.tz_vaulting = undefined;
        println( "TZHOLE: " + self.name + " from " + o + " to " + to + " in " + time + " now " + self.origin );
    }
    mover delete();
    wait 0.1;
}

// Where walking through TranZit's own invisible walls is allowed: rows of 48 inches, worked out
// from the map. Every prop, wall and building is cut out of it, so those stay solid.
tz_openload()
{
    level.tz_open = [];
    // Every row holds how far it is to the next change, one sign each: 0-9 a-z and so on up to 49,
    // more than that is | and two signs. Written out in numbers it was too much text for one script.
    level.tz_signs = [];
    signs = "0123456789abcdefghijklmnopqrstuvwxyz!$*+,-.:<=>?@_";
    for ( i = 0; i < signs.size; i++ )
        level.tz_signs[ getsubstr( signs, i, i + 1 ) ] = i;
    tz_openrows( "~;~;~;~;~;~;~;~;~;~;~;~;~;~" );
    tz_openrows( "~;~;~;~;~;~;~;~;~;~;~;~;~;~" );
    tz_openrows( "~;~;~;~;|3+e;|3nw;|3kz;|3b=;|33m9e45;|2?rc9a5;|2>re7c5;|2-1427if6d4;|2+34271a2k5e5;|2$623-4e6" );
    tz_openrows( "|2zd.3e7;|2zd.3f7;|2zdu2a2b238;|2xgt2n239;|2xkp2n23a;|2wkq2n23b;|2vlq2n23b;|2um51k2n23cp4;|2w93851l1n23cn8;|2w938|15ejh;|2w938|16dii;|2p25938|17dfm;|2n45k|17een;|2j94k|19g6r" );
    tz_openrows( "|2jx|1929l6c;|2e*|1993j9b;|2c65t|1h23iab;|2995t91|1814gda;|27b5t|1i23ffa;|23f5w|1g13eia;|23f57dc|1h12dka;|20b7137ea71|1b12cn9;|1_ba432e9|1nbp8;|1?dx8|1oas7;|1=e91o8|1p8t7;|1.h91o7|1t4u8;|1-iy6|1v2v8|3w9;|1+ga2q6|1l5$9|3wo4611" );
    tz_openrows( "|1*g92s5|1g2>9|3m1964q;|1yk82t1|2i9|3ad92am15;|1wm72|2_9|36h91dr;|1tn73|30a|2_huj18;|1rm83|31b|2?jvs;|1oi1672|33c|2<lxg1b;|1lk34|3dc|2-oy513421b;|1hl61|3gc|2!78ey2eb;|1fo|3mc|2zba9|10b;|1ej|3rd|2wga7|11b;|1de|302vd|2tjb6|11b;|1cd<6-2|188qe|2qid7|11b;|1bd:ez2m154q9pe|2pfj5|11b;|1ad.jx1mbobo195|2lgm4|11b" );
    tz_openrows( "|19e+n|11fiin195|2kgo116>b;|19e32c2ir?ha12ow6|2fjp125>b;|19d!v<i127sw6|2eiq131n174ec;|17ev12!.i127tv6|28ms131v4ec;|17446t24$+jaux4+m<nt131v4dd;|16382v15+$j961px4*|1*u131v4dd;|154>:yj922tw4*|1!w131v2df;|144><zi912v82l5!|1h5cz122<h;|135==!g921i8674k6z|1067b6+591x819;|125<?*e911ia467j6y21=1291|1a491x729;|115>>d2od821ia368j6zmcc|1n591y629;_6@63!d2od812ia288i6wkha|1p594v719;_6o1j141a,62pa912ja1d5h6vgn7|1s2b3wh;?7<3jd6gx7b12b36a1!5uc|3bh" );
    tz_openrows( "?7:4k2hgx582534355a1$4t8|1$4|1ph;?7z164:ew431b44274a1r167f298|222|1fg;>8-4=e92m2329a84$ff55a|1x2g3|1eg;=8!9?e78g24jb3$ffk|1u5g2|1ff;=8z9_e59f15jc3!gfl|1q8|1xf;<8!9|10a8ac26gf3!gem|1nbc1m3v1df;<8z9|119aaa26hg7vhek|1lec2l3d1ug;:8w118|158ab817gi7vhek|1jgc2l2e1we;:8x9|158ac526ij6vhellk469oc3k2e1xd;:7x8|187ad326il5e2fhfjkm46anc4j2e1xb;:7q249|196ag6jn4e3f547fijya,i3d1h1fb;.9p247|1c5af4lpd42i265hgi!a5eli2e1h1fb;.9p336|1e4ae5kr4,5hfgo8795jih2d1i1fb;.aob|1g3ab7jw1,4iehk|15fh2w1618b" );
    tz_openrows( ".bnb|1g3ad3k|1o4hfhj|17fg2w1617c;.ek9|1k1av|111t1ieig|1cdg2+k;.dl9|1k1av|112@515kg|1dcg2+j;.dl9|1m*|133|142c18f|1gbg2+j;.cm8|1oz|154|1g26g|1iag2c1qj;.cm7|1us|175|1d46f|1k9g23173pi;-dja|1vn|1b6|1b47e|1m9f23181qi;,en6|3f7|1957d|1n9f861qi;,en6|3cb|1938c|1p8d43281pi;+ed1a6|3g8|1ja|1r8da21ui;+dp6|3g9|1gb|1s8ddrl;*eq6|3l4|1g8|1sadb12pm;*er5|3p1c2|126|1tadep6;*es4|3*3|115|1uadb1112n6" );
    tz_openrows( "*es4|3v155|114|23gn6;*es4|3*5|105|22g;*fs3|3,611.9|21g;*fs3|3:ex9|20i;*et2|3=oma|1_j;*et2|3_mid|1@p;*et2|42lge|1@o;*et2|45kfe|1?ooa;*du2|49ifd|1?qla;*cu3|4iafd|1>vfc;*bv3|4j9fe|1l1n|18;y13bt4|4l9fe|1<|18;y13bt4|4l9fe|1=|17;x23bt4|4l9gf|1:|17" );
    tz_openrows( "x23bt3|4m9gf|1:mbo;x23bt3|4mafg|1.mbo;x23au3|4m9hg|1-mbo;x239v3|4m8ih|1i7hkbp;w339v3|4m622hh|1i6hkbp;v438w3|4m433hi|1i5ijbq;v438w3|4m235h296|1k4kd22bq;u538v6|4k127h296|1l4je21br;u539t7|4m8h296|1l4jb13ds;t639s9|4l8h296|1m3ja33cs;t6|5i127i196|1m4w3bt;t6|5i127i196|1m4w3bw;s73bob|4j225j196|1m4w3b|1c;s73b92db|4j315t6|1n3w3b|1o" );
    tz_openrows( "r83b92dc|4i32492i6|1o3w|1*;r83ba1dc|4e81492i7|1m4wr7|1f;r83c91dc|4e823a1ic|1i3wr6|1i;r83cmd|4e913l31g|1i3wr5|1o;r83cmd|4e923k22g|1i4vr4|1s;r83b21kd|4db23j22g|1jcmr3|1w;r83761je|4cd1271b31h|1lblr242|1s;r853te|4bd4131ek|1lckr154|1s;r8$e|4be1313e23f|1ldk82d725|1r;r8!f|49j24c33f|1mdl2c772119|1o;r7$f|49j14d24f|1ndk1r2138|1o;r7$f|47l14d42f|1ne|1c|1o;r7$f|46m14dl|1oe|1426|1o;r7$f|45n12fl|1of|1336|1o" );
    tz_openrows( "q8d1nf|44k62el|1og|1246|1o;p9d2mf|42n61el|1qf|1156|1p;p9d2mf|41q1121el|1qj?66|1o;p9d2ne|3_s41cm|1sl.86|1q;p9d1pd|3@t32|2dc1b,57$3$;p9d1pd|3=xz2|1vb1e+25,4$;oa,c|3<yh5|1?a2i-,5!;oa!13c|3-vn4|1_a1n!,6e2k;nb!13c|3-vn4|20$s<6d413664;na$13c|3*ox4g1|1xa1up|1b243592;nb!13c|3$o38n4g2|1x.ok579j1cb1;nb!13b|3*o38n4g2|1x73w42jimi1d;nb!13b|3wu38n4g3|1x64v45i3!g2534;nb!13b|3uw38n4g4|1w64.|15f7132" );
    tz_openrows( "nb!13b|3sy38y814|1w38:|13f71k1;nb!13b|3q!u2d816|1u29<+94e11r1;ncz13b|3p*<14316|1u29=ql4d26m1;mdz13b|3k31k8e1141y14318|1*adoew4d16n1;mc!13b|3jo9a$1714318|1$5nldw5io1;mc,b|3gr9a|10319|1z4sjcx4c14p1;mc,b|3gr9a.16419|1y3bbahcx4ho2;ld,b|3et9a.16419|1x39h8gcx4go3;ld.9|3eh2a9e@147|1u46o6fdw4go3;ld:8|3ahb59e|155|1t47p7ddw4hn3;lc=7|38eu824<295|1s49o8cdw5fi1;lc=7|36fv824|166|1q2624mabew4e;lce2u7|20b37wgw824|166|1p3535k51vv4e;lce2v7|1>d4|14x923|166|1p255558643uv4e" );
    tz_openrows( "lce2v7|1?c4|14x923|166|1p24751e254vt4e52;ldd2h1d7|1!66a5|14xeu2o5|1h17348p7tt4e;ldd1w7|1z7786|14xeu2o6|1g1724anmfu4d;ld>7|1x9777|14x543w2o6|1g1634a797lgu4d;lc@6|1x-!7|236|1g1624b5d661dgu4d;lc@6|1w.!7|236|1g1624a4i443cgu4d;lc@6|1w.!7|282|1f2433a4j533cew4d;ld?6|1w.!6|2a2|1e242494l524bew5cr2;ld?6|1wo241|13|1-2a162|1e422484n433cdx47x1;le75x8|1vk|3g262|1ej5n523dcx;le65y8|1vh|3hc|1ei7n424cdwc4;le38z8|1uf|2*2i1ac|1ei8m424cdw3e;le38z8|1ud|3a1a156|1ei8m424cdw3f;md38za|1sb|3t6|1ei8m425bdw3f" );
    tz_openrows( "md38za|1s9|176|2i6|1ei8m425bdv4f;nc38zb|1r7|187|2a383|1d512568m425bcw4f;nc|2y6|188|2a473|1d422585n4266gw4g31;nc|2y6|179|23b73|1c432593o4akw4h;nc38y6|1x6+w|1@7b2|1d343493o48mw4h;ob38w5|1z7|3$2|1d3524a3m49mu6h;pa38r5|1,7|52352594l48njhh;q938|2m7|3$2|1d3534a3k4857c9sg;r838|2m7|3$2|1e2624a4i5848_g;t638|2m6,w|2g2|1f163478f6749@42bd7;t638|2m6,w|2g2|1f17255bb9649+a5b5267;v438|2m6,w|2g3|1e17352g6c459tk5bc7;v438|2m6,w|1$1r4|1n2c4j2524bjv4cb7;x238|2m6,w|2i1|1f173a7f5513cd$4d89" );
    tz_openrows( "x238|2m6,w|29a|1n38bb88cc*3k29;y138|2m6o1fw|2aa|1o26w6cd*2l28;y139|2l6o1fw|29b|1o35x4dd*1m27;*9|2l6,w|2aa|1q35u4de|1k;*a|2k6,u|2921a|1r36q5ce|1m;*a|2k6pyi6|1>21a|1s37m6bf|1l;*a|2l5owl6|1=d|1l1939f7bh|1k;*9|2m5osp6|1<e|1l293sbi|1i;*9|2m5nsq6l511|1o4|1n395obj|1h;*9|2m5nqs6l511|1o3|1p3a8eel|1c;+8|2m5nou6|1!i|1r38d5go|15;+9|2l5nnv6|1zh|1w17wq.;,9|2l4nmw6|1wi|20ms!;:7|2k4nk!4|1ui|22kuo" );
    tz_openrows( ":7|2k4nk!4|1uh|23ize;=5|2l3nj+2|1uf|25h!7;>5|2k3mj-1|1ue|26fp3a1;?4e1|253in:2|1rc|28dn7;@3|2k1kn<1|1rc|28co7;_2|2k1jn|195|19b|29bf285;_3|2j1io_yl1ia|2aadg;|112i181|1,3fp|13e2s31lb|2c7dg;|112r1|1,3eq|1lroa|2xe;|131o4|1,2eq|1npl11a|2xd;|132k8|1+2ep|1pol129|2xc;|151m5|1+2ep|1qn22h127|2yc;|152l5|1+3dp|1ze22g326|2yb;|161l6|1*3dp|1-821h324|2zb" );
    tz_openrows( "|161l6|1*3c41l|1.722g324|2za;|171k7|2241l|1:622g415|2x8;|171m5|2241l|1:623f416|2w8;|173n2|22p|1=524ec|2v8;|173d192|1!1f41k|1=524fc|2t9;|173d283|1z1e51j|1?424fe|2r9;|173e183|1z1e51j|1?423gg|2p9;|173e183|1z4bp|1@314g3c4|2la;|173f174|1y4bp|1@314i1c8|2ha;|164f147|1y4aq|1@315ub|2ea;|165e247|1x4ap|209tc|2db;|175e238|1u6ao|228te|2bb;|175e284|1t114ao|229sf|2ab;|175f194|1s111do|22arg|29a" );
    tz_openrows( "|176o5|1r111en|22arh|28a;|176f186|1q3en|23aqi|279;|178e176|1q111en|23aqi|278;|179d159|1o1hn|249qj|268;|188j9|1n1in|249qj|268;|18ac149|1n1im|269ht|248;|18ad149|1m1im|279gt|247;|199d293|1k1km|279ht|237;|199e193|1k1km|279hu|218;|19ad285|1+l|298it|219;|19bd185|1,k|298iu|1x2f9;|19be159|1*k|2a8it|1x2f9;|19b31a249|1*31g|2a9hs|1y2f9;|1aaf14g_4r41f|2b9it|1w3da" );
    tz_openrows( "|1aajm<4s32e|2baht|1v4da;|1b9ktuas32e|2cahv|1r6ca;|1bakwocs32e|2dagw|1q6ca;|1bak|1is33d|2dbgx|1m8ca;|1bbk|1ht23d|2dcghb4|1m8ca;|1.|1ht23d|2ebhgb4|1kabb;|1.42|1d21o23d|2echfb4|1kabb;|1+1324|1cr23d|2edheb5|1jabb;|1dbe2414|1cr23d|2fdgeb5|1icab;|1dco|1dq23d|2fegdb5|1hdab;|1dcs|1074o23d|2feibb5|1hd9c;|1ecr.4474o14d|2gem6b5|1g9ec;|1ec52lacbd374n23e|2gfm5b6|1eaec;|1ec52lac71b537821g14f|2gfm4b7|1dbdc" );
    tz_openrows( "|1ec52n8c7179ib5224f|2gg!8|1ccbd;|1ecv7c715bib5214g|2hjw9|1bdac;|1ecr137c534d56313a5124g|2ihrg|1adac;|1fas236c534s2b5123h|2ihsi|17cbc;|1f9s426c534s1c5122i|2jgsh|18cbc;|1f8tcc624+a2i|2kfsj|17bca;|1f8vac14124*b2i|2mdtq|109da;|1f8v5h14211,c2i|2ncuq_9da;|1g7v9d142-d2i|2obc1ya@9da;|1h6v8e7,c112i|2q9c2<2=9da;|1i6d2e98156p3cd3j|2q9c3<a!9da;|1j6c3d314f6x15b6j|2s7c4:gv8da;|1k5c4y2d191k89i|2t7c6.ht8da;|1l4c5w2n1l89i|2v5c8,hu7da" );
    tz_openrows( "|1l4c6?163l89i|2x3ca,457t7da;|1m3c6|1s89i|2y2bd,267s7da;|1n2g1|1>i|2zr>8s6da;|1o2f221|1.h|2*r<bp5ea;|1p886|1-h|2*r:cq4ea;|1q786|1v19h|2+q>ap4ea;|1q786|1v19h|2,p>ap4ea;|1r687>62112l29g|2-o@ap3ec;|1s588:ewg|2.l|119p3eu;|1tk:851wf|2<j|129p89lb3;|1tk:761wf|2<ix1k9p6al;|1xf<epl|2>gxad8p79c;|1zd<a31pk|2?ezbc8p79cr1;|1$b51|1rj|2_a*db8o892" );
    tz_openrows( "|1*h|1qj|309$fb7o8a1;|1+h|1pi|328$ga115o8a1;|1,h|1oi|337$gc6n8;|1-g|1oi|346!hb7n1;|1.g|1jm|355!j98;|1:f|1in|364p28l97|1n4;|1<e|1ho|373p37m87|1mb;|1=b|1i52h|392q18m98|1jb;|1=b|1f81i|392zm98|1hc;|1?8|1f54i|3@l98|1gc;|1?a12|1945j|3_jb7|1ee;|1_b|1655l|41ee8|1cd;|1_b|131145n|43ag8|1af;|219c3*46n|45522h8|18e" );
    tz_openrows( "|237b752!p|4c2h8|16g;|26l-r|4d2h8ic51kg;|27i:r|4d2h8ic51kh;|28g<r|4d1i8ic52ji;|29f<q|3j2.2i8ibth;|2adp4fr|3k2-2hai9vj;|2bco6eq|3l282d2g2hai9xi;|2cbo7cr|3m265a3g2hbi8zk;|2dan9as|3m347r3hbj7$l;|2e9n1ew|3m429q3hbk6*m;|2f8m2fu|3n41b>ak4.l;|2f9k3ft|3qe>cj3<m;|2g9j3ft|3qe>ck2=n;|2h9j2fs|3re>dk1?o" );
    tz_openrows( "|2heb5cu|3teh1sc|1iq;|2icc>|3vd?c|1ht;|2icb?|3vd@b|1hv;|2jb6|11|3xc_a|1h$;|2k8332|11|3yb_bw2x!;|2le8.|3!c_awap.;|2me7.|3!d?b$bj<;|2nd7-|3*f52$b$hd?;|2oc7,|3+i13$b$id?;|2q98,|3,l$b-fc@;|2r79*|3.mzd-ec|10;|2t211a$|3<lzd>9ch697c;|2u1b$|3=lzd@8cf86d9;|2-!|3@kzd_7j884ga" );
    tz_openrows( "|2,z|40k!d_6k7a1m6;|2*z|42k!f?6k7z6;|2$z|43k!g>6k7!5;|2+u|46h,f12<5k7*5;|2-s|47g-e22:4l232,3;|2<n|49f.h=331|1f2;|2?j|4bd<g21.331|1g1;|31c|4ec=2921223,5|1i2;|367|4f9|18217,5p1.2;|7s215h2,417*5p2-2;|7t114i3+32315!5|1i2;|7t114|1agy5|1h4;|7t114|1ahx5<1l5;|7u574|12881u5>1i6" );
    tz_openrows( "|7vf|13783s5|1e7;|7vf|13785q4|1da;|7wd|14786p4|1cb;|7xc|14788n4|1cb;|7y118n2u789m4|1bd;|7z9n3t7c5m4|1bd;|7z8n5s7c6l4|1bd;|7$6n6r7c7j5|1ae;|7$6m7r7c7i6|19f;|7+4m8q9a8f8|18h;|7+4lajfa8d9|19h;|7,472aehea98d|1bf;|7-4629ieee6c8|1bg;|7.4fmcdf7a8r1yf" );
    tz_openrows( "|7:4cqadf7a8|1cf;|7<4asacf7a8|1cf;|7=39v9ag7a8|1cf;|7=38wa9g115b7|1cf;|7=45za8g7a7|1df;|7?:a6h7a7|1de;|7?:b5h897|1de;|7_.vbv1<f;|7_:x5y1x38e;|81-|1m3v45e;|82-|1l471ml;|85*|1l381lk;|86*|23g;|8cx|21f" );
    tz_openrows( "|8ev|1_f;|8ht|1$o;|8kq|1b4lp;|8pn|158ft;|8ro|10b8x;|8uora6f8u;|8zlmres;|8-fjm;|8=bfl;|8>afa24;|8?9fa31;|8_7f4;|9159372;|9339a" );
    tz_openrows( "|9fa;|9f7;~;~;~;~;~;~;~;~;~;~;~;~" );
    tz_openrows( "~;~;~;~;~;~;~;~;~;~;~;~;~;~" );
    println( "TZ: " + level.tz_open.size + " open rows, row 300: " + level.tz_open[ 300 ] );
}

tz_openrows( text )
{
    list = strtok( text, ";" );
    for ( i = 0; i < list.size; i++ )
    {
        row = "-";
        at = 0;
        if ( list[ i ] != "~" )
        {
            row = "";
            for ( k = 0; k < list[ i ].size; k++ )
            {
                c = getsubstr( list[ i ], k, k + 1 );
                if ( c == "|" )
                {
                    at += level.tz_signs[ getsubstr( list[ i ], k + 1, k + 2 ) ] * 50 + level.tz_signs[ getsubstr( list[ i ], k + 2, k + 3 ) ];
                    k += 2;
                }
                else
                    at += level.tz_signs[ c ];
                row += at + " ";
            }
        }
        level.tz_open[ level.tz_open.size ] = row;
    }
}

tz_isopen( o )
{
    // the way out of the gap next to the garage
    if ( o[ 0 ] > -6700 && o[ 0 ] < -6608 && o[ 1 ] > 4060 && o[ 1 ] < 4136 && o[ 2 ] < 20 )
        return 1;
    // the hole in the front of the station has its own way in, see tz_hole
    if ( o[ 0 ] > -6690 && o[ 0 ] < -6400 && o[ 1 ] > 4890 && o[ 1 ] < 5200 && o[ 2 ] < 60 )
        return 0;
    // the concrete roof of the stairs next to the station
    if ( o[ 0 ] > -6316 && o[ 0 ] < -6172 && o[ 1 ] > 5040 && o[ 1 ] < 5324 && o[ 2 ] > -30 )
        return 1;
    y = int( ( o[ 1 ] + 10500 ) / 48 );
    if ( o[ 1 ] < -10500 || y >= level.tz_open.size )
        return 0;
    x = ( o[ 0 ] + 14000 ) / 48;
    row = strtok( level.tz_open[ y ], " " );
    for ( i = 0; i + 1 < row.size; i += 2 )
        if ( x >= int( row[ i ] ) && x < int( row[ i + 1 ] ) )
            return 1;
    return 0;
}

// Whoever walks into one of those walls walks on through it. The player steers all the way:
// letting go of the keys stops right there.
tz_passer()
{
    self endon( "disconnect" );
    self tz_keys();
    self thread tz_catcher();
    self thread tz_hole();
    self thread tz_garage();
    self thread tz_garageshots();
    held = 0;
    for ( ;; )
    {
        wait 0.05;
        if ( !isalive( self ) || self.sessionstate != "playing" || isdefined( self.tz_vaulting ) || !self isonground() || self getstance() == "prone" || self tz_atbus() )
        {
            held = 0;
            continue;
        }
        dir = self tz_walkdir();
        if ( !isdefined( dir ) || !tz_isopen( self.origin + dir * 22 ) )
        {
            held = 0;
            continue;
        }
        g = tz_wadestep( self.origin, dir * 22, self );
        if ( !isdefined( g ) )
        {
            held = 0;
            continue;
        }
        // blocked by something that can't be seen, or visible ground that isn't solid?
        a = self.origin + ( 0, 0, 20 );
        blocked = distance( playerphysicstrace( a, a + dir * 14 ), a ) < 10;
        if ( !blocked && abs( g[ 2 ] - self.origin[ 2 ] ) < 60 && !tz_solidfloor( g + ( 0, 0, 20 ) ) )
            blocked = 1;
        if ( !blocked )
        {
            held = 0;
            continue;
        }
        self tz_through( dir );
        wait 0.1;
    }
}

// A thin wall: straight to the other side in one smooth move. A thick one is walked through.
tz_through( dir )
{
    at = self.origin;
    path = [];
    for ( d = 10; d <= 110; d += 10 )
    {
        g = tz_wadestep( at, dir * 10, self );
        if ( !isdefined( g ) )
            break;
        at = g;
        path[ path.size ] = g;
        up = tz_standroom( g );
        if ( d < 30 || !up )
            continue;
        println( "TZPASS: " + self.name + " through a thin wall, " + d + ", at " + self.origin );
        self.tz_vaulting = 1;
        mover = spawn( "script_origin", self.origin );
        mover.angles = self.angles;
        self playerlinkto( mover );
        time = d / 200;
        mover moveto( g + ( 0, 0, up ), time );
        wait time;
        if ( isdefined( self ) )
        {
            self unlink();
            if ( isalive( self ) )
                self setvelocity( dir * 180 );
            self.tz_vaulting = undefined;
        }
        mover delete();
        return;
    }
    self tz_wade( 0 );
}

// The ground one step further, or nothing if that isn't a place to go.
tz_wadestep( from, step, who )
{
    p = from + step;
    if ( !tz_inside( p ) )
        return undefined;
    t = bullettrace( p + ( 0, 0, 50 ), p - ( 0, 0, 70 ), 0, who );
    if ( t[ "fraction" ] < 0.02 )
        return undefined;
    g = t[ "position" ];
    if ( t[ "fraction" ] == 1 )
    {
        // a ledge, or no ground at all. Without any ground the floor just goes on level
        t = bullettrace( p + ( 0, 0, 50 ), p - ( 0, 0, 3000 ), 0, who );
        if ( t[ "fraction" ] == 1 )
            g = p;
        else if ( t[ "position" ][ 2 ] > p[ 2 ] - 250 )
            g = t[ "position" ];
        else
            return undefined;
    }
    // over the whole size of a player nothing may be in the way
    side = anglestoright( vectortoangles( step ) ) * 13;
    far = step + vectornormalize( step ) * 14;
    for ( i = -1; i <= 1; i++ )
        for ( z = 30; z <= 62; z += 16 )
            if ( !bullettracepassed( from + side * i + ( 0, 0, z ), ( from[ 0 ], from[ 1 ], g[ 2 ] ) + far + side * i + ( 0, 0, z ), 0, who ) )
                return undefined;
    return g;
}

// Walking inside an invisible wall. Ends as soon as there is room to stand normally.
tz_wade( within )
{
    println( "TZPASS: " + self.name + " walks into an invisible wall at " + self.origin );
    self.tz_vaulting = 1;
    mover = spawn( "script_origin", self.origin );
    mover.angles = self.angles;
    self playerlinkto( mover );
    at = self.origin;
    steps = 0;
    while ( isalive( self ) && self.sessionstate == "playing" )
    {
        dir = self tz_walkdir();
        if ( isdefined( dir ) )
        {
            g = tz_wadenext( at, dir * 9.5, self );       // 190 inches a second
            if ( !isdefined( g ) )
                g = tz_wadenext( at, ( dir[ 0 ] * 9.5, 0, 0 ), self );      // slide along it
            if ( !isdefined( g ) )
                g = tz_wadenext( at, ( 0, dir[ 1 ] * 9.5, 0 ), self );
            if ( isdefined( g ) )
            {
                steps++;
                up = tz_standroom( g );
                if ( up && ( within || steps > 5 ) )
                {
                    mover moveto( g + ( 0, 0, up ), 0.1 );
                    wait 0.1;
                    break;
                }
                if ( !up )
                    within = 1;
                at = g;
                mover moveto( g + ( 0, 0, 2 ), 0.1 );
            }
        }
        wait 0.05;
        if ( !isdefined( self ) )
            break;
    }
    if ( isdefined( self ) )
    {
        self unlink();
        self.tz_vaulting = undefined;
        println( "TZPASS: " + self.name + " out again after " + steps + " steps at " + self.origin );
    }
    mover delete();
}

tz_wadenext( at, step, who )
{
    if ( length( step ) < 2 )
        return undefined;
    g = tz_wadestep( at, step, who );
    if ( !isdefined( g ) || ( !tz_isopen( g ) && !tz_standroom( g ) ) )
        return undefined;
    return g;
}

// A plain concrete wall at the bottom of the station's stairs, where you could look out of the map.
tz_panels()
{
    p = spawn( "script_model", ( -6546.5, 5378, -272 ) );
    p setmodel( "rgg_panel" );
}

// Solid, invisible floors under ground that TranZit only shows: size, place, pitch and roll.
// Only the ones close to a player exist, to stay far away from the limit of objects.
tz_floors()
{
    level.tz_floors = [];
    tz_floorrows( "512 -4784 -8967 149.4 -0.0 -35.0;512 -6705 -8709 86.4 14.8 -16.6;512 -7216 -8581 96.3 -1.1 -9.5;512 -7472 -8324 65.8 1.2 -3.1;512 -6577 -8325 -29.4 8.4 -7.8;512 -3633 -8324 -145.4 10.8 3.6;512 -7216 -8196 56.5 1.0 -1.0;512 7888 -7171 74.7 -1.0 7.0;512 8528 -7172 79.4 1.1 3.8;512 9040 -7172 70.4 0.6 2.4;512 9424 -7044 78.2 -1.2 3.2;512 9680 -6916 90.1 -0.5 4.0;512 9552 -6660 102.1 -0.1 2.4;512 9808 -6532 105.9 -0.1 -0.1;512 -1200 -6404 -78.7 -1.0 0.9;512 9552 -6276 93.7 0.0 -5.0;512 9808 -6148 86.7 -0.8 -3.9;512 -2736 -5892 -68.8 0.7 -0.3;512 9552 -5892 64.1 -2.4 -2.4;512 9680 -5636 67.4 -4.3 0.7;512 9552 -5380 58.3 -5.3 0.2;512 -6193 -5122 -4.1 11.0 28.1;512 -5552 -5123 -66.2 5.6 12.2;512 9681 -5124 73.8 -5.9 1.1" );
    tz_floorrows( "512 -4912 -4996 -67.5 1.1 0.6;512 9425 -4740 47.9 -5.7 -0.7;512 -3760 -1028 -55.0 3.4 -1.2;512 -3377 124 -58.6 6.4 0.3;512 -3505 380 -44.9 6.5 -0.7;512 -4528 1788 232.9 -4.3 2.7;512 -4016 1788 640.8 -4.2 1.9;512 -4657 2557 308.9 11.1 6.0;512 4304 3450 96.1 -5.5 -27.6;512 -4529 3836 294.1 13.6 -1.7;512 -4529 4092 289.5 12.7 -0.1;512 -4529 4348 295.4 15.5 3.5;512 -4783 5244 29.5 -17.1 -0.1;512 -4783 5500 29.4 -17.2 0.0;512 -4783 5884 29.4 -17.2 0.0;512 -8496 6012 -56.6 -0.1 0.1;512 -5424 6012 -64.3 1.1 -0.3;512 -5296 6140 -66.3 -0.4 -0.4;512 11472 6268 -490.9 -1.2 4.7;512 -5424 6396 -67.0 1.0 -0.3;512 11600 6524 -462.9 -2.4 5.7;512 11985 6524 -423.5 -6.8 2.9;512 -6704 6652 -26.1 -0.9 -0.4;512 -6448 6652 -23.7 -0.2 -1.6" );
    tz_floorrows( "512 -6192 6652 -28.8 2.6 -3.8;512 12240 6652 -402.4 -1.2 -0.5;512 -7215 6780 -64.4 -8.6 1.8;512 -5936 6780 -49.9 3.5 -4.3;512 -5424 6780 -69.0 0.6 -0.4;512 11600 6780 -439.1 -3.2 4.6;512 12497 6780 -379.0 -9.3 -0.2;512 -6832 6908 -32.4 -0.4 -1.8;512 -6320 6908 -33.6 1.1 -1.7;512 13137 7036 -255.3 -8.6 0.5;512 13393 7547 -243.9 -9.4 -7.5;512 13137 7804 -317.6 -9.8 -5.8;512 13009 7932 -348.4 -9.3 -1.6;512 13265 8060 -309.0 -8.9 0.6;512 13009 8316 -333.0 -8.3 5.5;512 13265 8445 -280.7 -8.6 6.7;512 13009 8701 -291.1 -7.9 6.2;512 12368 8956 -308.1 -3.0 5.1;512 11729 9213 -338.6 -8.9 5.8;256 -5296 -8967 131.9 -3.6 -35.0;256 -4401 -8967 139.6 7.1 -35.0;256 -5936 -8839 40.9 0.9 -35.0;256 -5680 -8839 37.2 1.2 -35.0;256 -5424 -8839 34.5 -2.3 -35.0" );
    tz_floorrows( "256 -5168 -8839 49.9 -3.9 -35.0;256 -4401 -8839 50.2 7.0 -34.9;256 -4145 -8839 11.9 8.9 -34.8;256 -6961 -8325 50.8 6.8 -7.8;256 -6961 -8068 37.7 11.9 -0.6;256 -6705 -8068 -34.7 9.7 -3.8;256 -3761 -8067 -100.6 9.5 7.4;256 -3504 -8067 -133.1 5.3 13.5;256 -2224 -8071 -105.1 -3.5 -32.8;256 -1968 -8071 -76.4 -2.3 -35.0;256 -9010 -7557 267.5 27.6 -17.9;256 -8753 -7557 159.6 16.9 -10.0;256 -9265 -7430 312.8 11.0 -24.3;256 -9010 -7430 222.5 26.6 -21.1;256 -9265 -7302 255.4 12.2 -24.4;256 7376 -7172 -126.5 -1.5 0.7;256 -9393 -7045 180.4 6.9 -16.6;256 6481 -7044 -105.4 -11.7 0.0;256 6736 -7044 -68.2 -0.8 -1.1;256 7120 -7044 -131.0 -0.0 -0.0;256 7376 -7044 -124.1 -3.6 1.7;256 7634 -6916 62.1 -25.1 3.1;256 -2608 -5636 -72.4 0.6 -1.1;256 -5937 -4994 19.9 9.9 22.8" );
    tz_floorrows( "256 -5296 -4995 -53.4 2.7 5.8;256 5838 -4611 -42.1 30.5 12.4;256 9552 -4484 56.2 -4.0 -1.3;256 6096 -4356 -69.0 -2.2 1.4;256 7249 -3972 18.8 -13.7 -3.6;256 7504 -3972 58.2 -2.3 -3.3;256 2258 -3844 143.7 -20.6 -2.3;256 -5296 -1156 74.0 0.0 0.0;256 -5040 -1156 71.6 2.4 -0.5;256 -4784 -1156 56.6 3.9 -1.3;256 -4528 -1156 41.0 3.8 -2.2;256 -4273 -1156 12.7 12.2 -2.5;256 -4145 -1028 -21.5 12.0 -2.7;256 -3504 -1028 -67.0 0.0 -0.0;256 -3376 -900 -67.0 0.0 0.0;256 2512 508 -61.0 -0.0 -0.0;256 -3633 636 -33.0 5.9 0.8;256 -3633 764 -29.6 5.8 2.4;256 -3377 764 -56.2 6.1 2.1;256 2512 764 -66.1 0.2 -2.3;256 2512 892 -69.0 0.0 -0.0;256 2512 1020 -69.0 0.0 0.0;256 2512 1148 -69.0 0.0 0.0;256 -4784 2045 238.2 -2.5 8.0" );
    tz_floorrows( "256 -4528 2044 243.6 -1.6 2.4;256 -4015 2044 648.0 -9.2 1.8;256 -4784 2173 263.4 4.1 13.4;256 -4528 2172 250.7 1.0 4.2;256 -4015 2172 649.7 -10.9 -0.6;256 -4015 2300 649.1 -12.8 -0.9;256 -4014 2556 653.9 -20.1 0.3;256 -4785 2812 356.9 13.8 0.3;256 -4529 2812 294.7 13.6 0.5;256 -4657 2940 332.0 15.0 5.8;256 -4657 3068 344.1 17.0 5.4;256 -4529 3068 306.2 15.9 3.4;256 -4658 3196 352.5 18.6 2.2;256 -4658 3324 358.3 19.6 2.7;256 -4530 3324 312.9 19.4 2.0;256 -4658 3452 356.8 18.3 -4.1;256 -4785 3836 346.1 11.5 -2.2;256 -10673 3964 179.6 11.0 1.3;256 -4784 4349 353.8 5.1 10.8;256 2638 4351 81.1 24.7 35.0;256 -4784 4604 377.6 2.9 -1.3;256 -4530 4604 309.1 19.4 2.3;256 2638 4606 262.5 29.8 32.3;256 -4783 4988 30.9 -16.4 -1.3" );
    tz_floorrows( "256 -5039 5500 -39.0 -8.2 -0.4;256 -5808 6012 -61.7 -2.6 4.1;256 -4911 6140 -10.1 -17.2 -0.0;256 -8240 6396 -55.6 -0.3 -0.0;256 -5039 6396 -48.2 -13.5 -0.5;256 -5808 6523 -17.9 0.0 -13.0;256 11344 6652 -462.3 -4.1 4.4;256 11856 6908 -418.8 -0.9 5.5;256 12112 6908 -410.1 -1.3 -0.9;256 12753 6908 -328.0 -12.6 0.4;256 -7215 7036 -56.6 -6.0 -0.8;256 -5936 7036 -60.4 3.4 1.4;256 11217 7036 -487.4 -17.2 -5.8;256 11473 7036 -434.3 -6.0 0.0;256 11728 7036 -410.3 -3.4 3.1;256 -6960 7164 -47.3 -0.8 -5.6;256 -6704 7163 -46.4 -0.0 -6.3;256 -6448 7163 -46.4 -0.0 -6.3;256 -6192 7163 -48.5 1.9 -6.2;256 -6320 7291 -60.8 -0.0 -6.3;256 12752 8060 -382.4 -2.6 2.9;256 12240 8701 -345.6 -3.2 9.8;256 12624 8829 -308.7 -1.1 7.7;256 11601 8956 -374.1 -7.0 -1.0" );
    tz_floorrows( "256 11857 8956 -338.8 -7.2 2.9;256 11984 8956 -327.1 -3.3 4.1;256 12752 8957 -288.5 -3.1 7.0;256 10705 9214 -478.6 -19.5 29.3;256 10832 9214 -446.1 -6.1 22.2;256 10960 9214 -439.9 1.6 18.1;256 11985 9213 -301.2 -6.6 11.0;256 11216 9340 -405.6 -5.7 4.4;128 -7600 -8004 59.5 -1.8 0.7;128 -2480 -8005 -187.7 -4.4 -11.0;128 -1776 -8007 -128.3 0.7 -35.0;128 -9522 -7238 323.5 35.0 -35.0;128 8208 -7171 70.9 5.4 8.5;128 6926 -7045 -82.3 23.4 -9.5;128 6925 -6916 -89.5 32.1 -0.2;128 7378 -6852 -122.0 -24.1 -3.4;128 7506 -6724 2.2 -29.6 3.3;128 7634 -6724 83.0 -17.7 1.8;128 -1136 -6084 -72.4 -1.4 -0.1;128 -1072 -6020 -71.4 -1.2 -0.4;128 10000 -5828 82.6 -3.0 -2.6;128 10000 -5699 86.3 -4.1 8.2;128 -6513 -5057 92.4 15.3 31.6;128 -4592 -5060 -69.0 -0.0 0.0" );
    tz_floorrows( "128 -5873 -4802 88.1 13.7 26.9;128 -5745 -4802 50.3 16.9 18.9;128 -5617 -4803 8.5 16.2 13.9;128 9744 -4804 80.0 -4.6 -1.6;128 9744 -4676 76.4 -4.6 -1.6;128 5709 -4418 118.3 35.0 29.6;128 5837 -4418 11.2 35.0 21.1;128 5901 -4355 -26.2 35.0 12.7;128 5773 -4291 124.9 35.0 18.5;128 6993 -4291 -70.5 -12.4 8.7;128 5837 -4228 64.9 35.0 -0.1;128 5966 -4228 -55.5 24.4 -1.7;128 5773 -4164 135.7 35.0 -0.0;128 6032 -4164 -70.0 0.9 -3.2;128 5837 -4100 64.9 35.0 0.1;128 7632 -4100 66.3 0.3 -1.4;128 5901 -4036 -6.1 35.0 0.2;128 5773 -3972 136.3 35.0 0.1;128 7696 -3972 64.7 -1.9 -0.9;128 5837 -3908 65.5 35.0 0.1;128 5901 -3844 -5.4 35.0 0.1;128 2449 -3781 199.4 -14.3 -9.2;128 5837 -3716 65.7 35.0 0.3;128 2321 -3651 166.9 -15.5 7.7" );
    tz_floorrows( "128 2450 -3651 208.1 -22.9 15.9;128 5901 -3652 -4.6 35.0 0.4;128 2515 -3586 274.7 -34.2 28.9;128 2322 -3523 190.8 -23.6 16.7;128 2451 -3522 266.7 -34.2 28.9;128 9617 -3271 105.8 -10.9 -35.0;128 -3697 956 -15.2 6.0 2.2;128 -4017 1087 112.4 16.7 35.0;128 -3889 1087 74.1 16.7 35.0;128 -4081 1215 296.4 16.7 35.0;128 -3953 1215 258.1 16.7 35.0;128 -4081 1343 461.2 16.7 35.0;128 2512 1340 -69.0 -0.0 0.0;128 -4080 1471 611.2 0.3 35.0;128 -4205 2236 526.5 -35.0 -3.1;128 -4974 2302 289.8 -26.2 19.5;128 -4269 2364 444.8 -35.0 -3.1;128 -4205 2428 516.0 -35.0 -3.1;128 -4269 2492 437.8 -35.0 -3.1;128 -4205 2556 509.0 -35.0 -3.1;128 -4269 2620 432.4 -35.0 -0.2;128 -4205 2684 508.7 -35.0 3.2;128 -4269 2748 437.7 -35.0 3.3;128 -4141 2748 583.7 -35.0 0.8" );
    tz_floorrows( "128 -4269 2876 444.0 -35.0 2.0;128 -4141 2876 584.2 -35.0 -0.0;128 -4269 3004 446.2 -35.0 0.1;128 -4141 3004 584.2 -35.0 0.0;128 4048 3066 286.7 -2.4 -29.2;128 -4269 3132 446.2 -35.0 0.0;128 -4141 3132 584.2 -35.0 0.0;128 4112 3130 253.4 -2.1 -29.5;128 -4269 3260 442.6 -35.0 -6.3;128 -4141 3259 576.7 -35.0 -9.4;128 -4269 3387 419.4 -35.0 -11.5;128 -4402 3452 268.8 20.1 0.0;128 -4466 3516 290.8 18.9 -2.5;128 4304 3770 -64.3 -6.4 -26.0;128 4433 3770 -49.1 -7.2 -26.0;128 -4912 3964 376.7 2.7 0.6;128 -4849 4028 370.2 10.4 -2.3;128 -4911 4090 353.0 -16.2 -18.4;128 -10673 4157 187.4 7.6 6.0;128 -4847 4155 346.1 -8.0 -13.3;128 6097 4283 60.9 -10.4 -16.0;128 2447 4415 202.7 13.7 35.0;128 -4402 4732 267.7 18.9 0.0;128 2765 4734 248.3 35.0 25.8" );
    tz_floorrows( "128 -4655 4860 71.1 -15.8 -2.6;128 -4527 4860 108.6 -16.8 -0.4;128 -4402 4860 266.6 17.6 -0.8;128 2765 4861 297.8 35.0 17.8;128 -5423 4989 16.6 -14.5 11.0;128 -4527 4988 108.4 -17.2 -0.0;128 -5360 5564 -42.3 1.1 -0.2;128 -5232 5564 -44.8 1.1 -0.2;128 -8944 5693 8.9 0.5 9.9;128 -8688 5693 -71.7 -0.5 8.7;128 -8560 5693 -73.4 -0.3 12.1;128 -8432 5693 -68.3 -3.7 11.0;128 -8304 5693 -66.5 1.3 8.2;128 -8819 5756 -39.7 35.0 -3.4;128 -5103 5756 -63.7 -8.0 1.1;128 -5744 5820 -64.3 -3.3 0.7;128 -5744 6204 -48.8 0.0 -0.3;128 -6703 6333 -66.3 -8.4 6.9;128 -7024 6461 -58.0 -5.4 13.8;128 11281 6844 -460.2 -6.6 2.0;128 3983 6908 -93.5 17.2 0.8;128 -6000 7228 -61.8 0.9 -3.3;128 -6512 7356 -67.8 -0.1 -5.7;128 11217 7419 -541.5 -15.3 -7.8" );
    tz_floorrows( "128 11345 7419 -501.2 -17.0 -9.9;128 12560 8124 -378.4 0.7 2.7;128 11537 8190 -476.9 -11.2 27.5;128 11665 8190 -449.4 -12.0 24.4;128 11793 8189 -426.8 -8.3 14.5;128 12496 8573 -353.1 -2.5 8.7;128 9040 8636 -588.0 -0.0 0.0;128 12432 8637 -345.8 -2.7 9.3;128 11536 8764 -380.5 -3.2 4.9;128 13328 8764 -248.2 -5.7 -0.8;128 10829 9021 -500.7 35.0 8.5;128 11280 9020 -489.0 -0.0 -0.0;128 11408 9020 -489.0 -0.0 0.0;128 11088 9084 -489.0 0.0 0.0;128 11152 9151 -448.9 -3.9 35.0;128 11280 9151 -441.1 -3.7 35.0;128 11409 9151 -431.5 -7.5 35.0;128 11409 9277 -386.6 -11.5 8.0;128 12176 9277 -289.8 -1.0 6.8;128 12304 9276 -286.3 -2.2 3.8" );
    println( "TZFLOOR: " + level.tz_floors.size + " floors" );
    for ( ;; )
    {
        wait 0.25;
        who = [];
        for ( i = 0; i < level.players.size; i++ )
            if ( !level.players[ i ] istestclient() && isalive( level.players[ i ] ) )
                who[ who.size ] = level.players[ i ].origin;
        for ( i = 0; i < level.tz_floors.size; i++ )
        {
            f = level.tz_floors[ i ];
            far = 99999;
            for ( k = 0; k < who.size; k++ )
                far = min( far, distance2d( who[ k ], f.origin ) );
            if ( far < 1500 && !isdefined( f.ent ) )
            {
                f.ent = spawn( "script_model", f.origin, 1 );
                f.ent.angles = f.angles;
                f.ent setmodel( f.model );
            }
            else if ( far > 2200 && isdefined( f.ent ) )
                f.ent delete();
        }
    }
}

tz_floorrows( text )
{
    list = strtok( text, ";" );
    for ( i = 0; i < list.size; i++ )
    {
        p = strtok( list[ i ], " " );
        f = spawnstruct();
        f.origin = ( float( p[ 1 ] ), float( p[ 2 ] ), float( p[ 3 ] ) );
        f.angles = ( float( p[ 4 ] ), 0, float( p[ 5 ] ) );
        f.model = "collision_clip_" + p[ 0 ] + "x" + p[ 0 ] + "x10";
        level.tz_floors[ level.tz_floors.size ] = f;
    }
}

// Nobody falls out of the map: whoever drops through ground that isn't solid, or has nothing at
// all below, is put back on the last solid place.
tz_catcher()
{
    self endon( "disconnect" );
    good = undefined;
    for ( ;; )
    {
        wait 0.1;
        if ( !isalive( self ) || self.sessionstate != "playing" )
        {
            good = undefined;
            continue;
        }
        o = self.origin;
        if ( isdefined( self.tz_vaulting ) )
            continue;
        if ( self isonground() )
        {
            good = o;
            continue;
        }
        if ( !isdefined( good ) || distance2d( good, o ) > 900 )
        {
            good = undefined;
            continue;
        }
        if ( o[ 2 ] > good[ 2 ] - 40 )
            continue;
        why = "";
        if ( o[ 2 ] < good[ 2 ] - 260 && playerphysicstrace( o, o - ( 0, 0, 150 ) )[ 2 ] < o[ 2 ] - 145 )
            why = "a very deep fall";
        else
        if ( playerphysicstrace( o, o - ( 0, 0, 3000 ) )[ 2 ] < o[ 2 ] - 2990 )
            why = "nothing below";
        else
        {
            // is there ground to be seen above, that was fallen through?
            t = bullettrace( ( o[ 0 ], o[ 1 ], good[ 2 ] + 60 ), o + ( 0, 0, 76 ), 0, self );
            if ( t[ "fraction" ] < 1 && t[ "fraction" ] > 0.02 && t[ "normal" ][ 2 ] > 0.6 )
                why = "fell through the ground";
        }
        if ( why == "" )
            continue;
        println( "TZFLOOR: " + self.name + " caught, " + why + ", at " + o + ", back to " + good );
        self setvelocity( ( 0, 0, 0 ) );
        self setorigin( good + ( 0, 0, 2 ) );
    }
}

// On the bus or right up against it.
tz_atbus()
{
    if ( !isdefined( level.tz_thebus ) || distance( self.origin, level.tz_thebus.origin ) > 600 )
        return 0;
    l = level.tz_thebus worldtolocalcoords( self.origin );
    return l[ 0 ] > -150 && l[ 0 ] < 440 && abs( l[ 1 ] ) < 112;
}

// What bots never fight: the bus. The game sees it as an enemy vehicle, so they shot at its
// middle and hit the driver. The rest is as the game has it.
tz_botignore( entity )
{
    if ( isdefined( level.tz_thebus ) && entity == level.tz_thebus )
        return 1;
    until = self.bot.ignore_entity[ entity getentitynumber() ];
    return isdefined( until ) && gettime() < until;
}

// ============================================================================================
//                                   THE FILM BEFORE THE MATCH
// A tour of all six places. Attackers fly in over the ground they will cross, defenders look
// down on what they have to hold. 40 seconds in all. It is over when everyone has pressed Use, or by itself.
//   camp_intro 1         0 = no film
// ============================================================================================

cf_setup()
{
    cp = level.cp;
    cp.intro = cp_set( "camp_intro", 1 );
    cp.film = [];
    //       place  side  camera from          looking at           camera to            looking at
    cf_shot( 0, "a", ( -6250, 3700, 330 ), ( -6690, 5330, 60 ), ( -6600, 4250, 280 ), ( -6690, 5330, 60 ), "Take the station.  Stand in it for 30 seconds" );
    cf_shot( 0, "d", ( -7950, 6150, 420 ), ( -6690, 5330, 0 ), ( -6700, 6350, 520 ), ( -6690, 5330, 0 ), "Hold the station.  One of you inside stops the capture" );
    cf_shot( 1, "a", ( -6300, -6300, 330 ), ( -4838, -7690, -24 ), ( -5350, -6800, 200 ), ( -4838, -7690, -24 ), "Steal the bomb from the garage and bring it to the bus" );
    cf_shot( 1, "d", ( -3900, -6700, 330 ), ( -4838, -7690, -24 ), ( -4700, -6600, 380 ), ( -4838, -7690, -24 ), "Guard the bomb in the garage.  Send it back if they drop it" );
    cf_shot( 2, "a", ( 6300, -5600, 200 ), ( 8100, -5750, 80 ), ( 6900, -5690, 250 ), ( 8100, -5750, 80 ), "Take the barn and the house, and hold both" );
    cf_shot( 2, "d", ( 9700, -6700, 650 ), ( 8100, -5750, 80 ), ( 9400, -6050, 680 ), ( 8100, -5750, 80 ), "Keep the barn or the house.  You can take them back" );
    cf_shot( 3, "a", ( 9900, 6600, -250 ), ( 10760, 7850, -500 ), ( 10350, 7150, -350 ), ( 10760, 7850, -500 ), "Charge the bomb with the power of the station" );
    cf_shot( 3, "d", ( 11500, 7600, -120 ), ( 10760, 7850, -500 ), ( 11200, 7050, -200 ), ( 10760, 7850, -500 ), "Keep them away from the charger" );
    cf_shot( 4, "a", ( 6420, 7300, 170 ), ( 6250, 5600, -60 ), ( 6290, 6000, 140 ), ( 5700, 4600, -40 ), "Ride the bus to Town and keep it moving" );
    cf_shot( 4, "d", ( 6190, 5300, 210 ), ( 6450, 6900, -230 ), ( 6250, 5900, 220 ), ( 6600, 7500, -300 ), "Get on the bus to stop it" );
    cf_shot( 5, "a", ( 1750, -1900, 330 ), ( 440, 566, 0 ), ( 1400, -950, 230 ), ( 440, 566, 0 ), "Plant the bomb on the safe in the bank, and protect it" );
    cf_shot( 5, "d", ( 1950, -700, 450 ), ( 700, 400, 80 ), ( 1750, -50, 470 ), ( 700, 400, 80 ), "Guard the safe.  Defuse the bomb if they plant it" );
    replacefunc( maps\mp\gametypes\_globallogic::prematchperiod, ::cf_prematch );
}

cf_shot( place, side, from, look, to, lookto, text )
{
    s = spawnstruct();
    s.from = from;
    s.angles = vectortoangles( look - from );
    s.to = to;
    a = vectortoangles( lookto - to );
    // the short way round
    s.toangles = ( s.angles[ 0 ] + angleclamp180( a[ 0 ] - s.angles[ 0 ] ), s.angles[ 1 ] + angleclamp180( a[ 1 ] - s.angles[ 1 ] ), 0 );
    s.text = text;
    level.cp.film[ place + side ] = s;
}

// The game's own wait before a match, with the film in front of the countdown.
cf_prematch()
{
    setmatchflag( "hud_hardcore", level.hardcoremode );
    level endon( "game_ended" );
    if ( level.cp.intro && isdefined( game[ "roundsplayed" ] ) && game[ "roundsplayed" ] == 0 && !isdefined( game[ "cf_shown" ] ) )
    {
        level thread cf_play();
        // whatever happens in there, the match starts
        for ( i = 0; i < 1500 && !isdefined( level.cp.filmdone ); i++ )
            wait 0.1;
        if ( !isdefined( level.cp.filmdone ) )
            println( "CAMP: the film took too long" );
    }
    if ( level.prematchperiod > 0 )
    {
        level thread maps\mp\gametypes\_globallogic::matchstarttimer();
        maps\mp\gametypes\_globallogic::waitforplayers();
        wait( level.prematchperiod );
    }
    else
    {
        maps\mp\gametypes\_globallogic::matchstarttimerskip();
        wait 0.05;
    }
    level.inprematchperiod = 0;
    for ( i = 0; i < level.players.size; i++ )
    {
        level.players[ i ] maps\mp\_utility::freeze_player_controls( 0 );
        level.players[ i ] enableweapons();
    }
    maps\mp\gametypes\_wager::prematchperiod();
}

// The real players who can watch.
cf_viewers()
{
    list = [];
    for ( i = 0; i < level.players.size; i++ )
    {
        p = level.players[ i ];
        if ( !p istestclient() && isalive( p ) && p.sessionstate == "playing" && p cp_mine() != "" )
            list[ list.size ] = p;
    }
    return list;
}

cf_play()
{
    level endon( "game_ended" );
    cp = level.cp;
    // the others get 15 seconds to pick a class once the first one is in
    first = 0;
    for ( i = 0; i < 600; i++ )
    {
        wait 0.1;
        real = 0;
        for ( k = 0; k < level.players.size; k++ )
            real += !level.players[ k ] istestclient();
        ready = cf_viewers().size;
        if ( ready )
            first++;
        if ( first > 10 && ( ready >= real || first > 150 ) )
            break;
    }
    if ( !cf_viewers().size )
    {
        println( "CAMP: nobody there to watch the film" );
        cp.filmdone = 1;
        return;
    }
    while ( !isdefined( level.tz_busat ) || !isdefined( level.tz_route ) )
        wait 0.1;
    println( "CAMP: film starts for " + cf_viewers().size );
    cp.cams = [];
    sides = strtok( "a d", " " );
    for ( i = 0; i < 2; i++ )
    {
        cam = spawn( "script_model", cp.film[ "0" + sides[ i ] ].from );
        cam setmodel( "tag_origin" );
        cam.angles = cp.film[ "0" + sides[ i ] ].angles;
        cp.cams[ sides[ i ] ] = cam;
    }
    began = gettime();
    cp.filming = 1;
    cp.filmplace = -1;
    cp.filmdark = 1;
    level thread cf_crew();
    if ( !cf_wait( 3.4 ) )
        for ( place = 0; place < 6; place++ )
        {
            // dark while the next area is loaded
            cp.filmplace = place;
            for ( i = 0; i < 2; i++ )
            {
                cam = cp.cams[ sides[ i ] ];
                cam.origin = cp.film[ place + sides[ i ] ].from;
                cam.angles = cp.film[ place + sides[ i ] ].angles;
            }
            if ( cf_wait( 1.4 ) )
                break;
            for ( i = 0; i < 2; i++ )
            {
                s = cp.film[ place + sides[ i ] ];
                cp.cams[ sides[ i ] ] moveto( s.to, 4.4, 0.5, 0.5 );
                cp.cams[ sides[ i ] ] rotateto( s.toangles, 4.4, 0.5, 0.5 );
            }
            cp.filmdark = 0;
            if ( cf_wait( 3.9 ) )
                break;
            cp.filmdark = 1;
            if ( cf_wait( 0.4 ) )
                break;
        }
    cp.filmdark = 1;
    wait 0.5;
    cp.filming = undefined;
    println( "CAMP: film over at place " + ( cp.filmplace + 1 ) + " after " + int( ( gettime() - began ) / 1000 ) + " s" );
    wait 1.7;       // the Depot is loaded again behind the black
    game[ "cf_shown" ] = 1;
    cp.filmdone = 1;
    wait 1;
    for ( i = 0; i < 2; i++ )
        cp.cams[ sides[ i ] ] delete();
}

// Waits, unless everyone wants to skip.
cf_wait( seconds )
{
    end = gettime() + seconds * 1000;
    while ( gettime() < end )
    {
        wait 0.05;
        list = cf_viewers();
        votes = 0;
        for ( i = 0; i < list.size; i++ )
            votes += isdefined( list[ i ].cf_vote );
        level.cp.filmvotes = votes;
        level.cp.filmneed = list.size;
        if ( votes >= list.size )
        {
            println( "CAMP: film skipped, votes " + votes + " of " + list.size );
            return 1;
        }
    }
    return 0;
}

// Takes in everyone who is there, also those who come in later.
cf_crew()
{
    level endon( "game_ended" );
    while ( isdefined( level.cp.filming ) )
    {
        list = cf_viewers();
        for ( i = 0; i < list.size; i++ )
            if ( !isdefined( list[ i ].cf_on ) )
                list[ i ] thread cf_watch();
        wait 0.1;
    }
}

cf_text( y, scale, font )
{
    h = newclienthudelem( self );
    h.horzalign = "center";
    h.vertalign = "bottom";
    h.alignx = "center";
    h.aligny = "middle";
    h.x = 0;
    h.y = y;
    h.font = font;
    h.fontscale = scale;
    h.sort = 70;
    h.foreground = 1;
    h.hidewheninmenu = 1;
    h.alpha = 1;
    return h;
}

cf_black( y, height, alpha, sort )
{
    h = newclienthudelem( self );
    h.horzalign = "fullscreen";
    h.vertalign = "fullscreen";
    h.x = 0;
    h.y = y;
    h.sort = sort;
    h.alpha = alpha;
    h setshader( "black", 640, height );
    return h;
}

// One player's view of it.
cf_watch()
{
    self endon( "disconnect" );
    cp = level.cp;
    self.cf_on = 1;
    self.cf_vote = undefined;
    black = self cf_black( 0, 480, 1, 60 );
    top = self cf_black( 0, 50, 1, 61 );
    low = self cf_black( 410, 70, 1, 61 );
    name = self cf_text( -98, 2.4, "objective" );
    text = self cf_text( -38, 1.7, "default" );
    skip = self cf_text( -14, 1.2, "default" );
    name.color = ( 1, 0.75, 0.25 );
    self setclientuivisibilityflag( "hud_visible", 0 );
    self hide();
    self disableweapons();
    side = self cp_mine();
    place = -2;
    dark = 1;
    votes = -1;
    pressed = self usebuttonpressed();      // a key that is still down from before doesn't count
    while ( isdefined( cp.filming ) )
    {
        if ( side != self cp_mine() && self cp_mine() != "" )
        {
            side = self cp_mine();
            place = -2;
        }
        if ( place != cp.filmplace )
        {
            place = cp.filmplace;
            if ( place < 0 )
            {
                name settext( "BANDITS IN TRANSIT" );
                if ( side == "a" )
                    text settext( "You are ^2ATTACKING^7.  Take one place after another, with " + cp.lives + " lives each" );
                else
                    text settext( "You are ^1DEFENDING^7.  Stop them before they blow up the safe" );
            }
            else
            {
                name settext( ( place + 1 ) + "/6   " + cp.steps[ place ].name );
                text settext( cp.film[ place + side ].text );
            }
            // the area around the player is the one that gets loaded
            if ( place == 4 )
                self setorigin( cp_ground( tz_routepoint( 57800 ) + ( 0, 0, 20 ) ) + ( 0, 0, 2 ) );
            else if ( place > 0 )
            {
                spots = cp.spots[ place + side ];
                self setorigin( spots[ self getentitynumber() % spots.size ].origin );
            }
            self camerasetposition( cp.cams[ side ] );
            self camerasetlookat();
            self cameraactivate( 1 );
            self setclientdvar( "r_fog", 0 );       // the views are wider than the fog allows
            self hide();
        }
        if ( dark != cp.filmdark )
        {
            dark = cp.filmdark;
            black fadeovertime( 0.4 );
            black.alpha = dark;
        }
        if ( self usebuttonpressed() )
        {
            if ( !pressed && !isdefined( self.cf_vote ) )
            {
                self.cf_vote = 1;
                self playlocalsound( "uin_start_count_down" );
            }
            pressed = 1;
        }
        else
            pressed = 0;
        now = 0;
        if ( isdefined( cp.filmvotes ) )
            now = cp.filmvotes * 100 + cp.filmneed + isdefined( self.cf_vote ) * 10000;
        if ( now != votes )
        {
            votes = now;
            n = "";
            if ( isdefined( cp.filmneed ) && cp.filmneed > 1 )
                n = "   ^3" + cp.filmvotes + "/" + cp.filmneed;
            if ( isdefined( self.cf_vote ) )
                skip settext( "^2You voted to skip^7" + n );
            else
                skip settext( "Press ^3[{+activate}]^7 to skip" + n );
        }
        wait 0.05;
    }
    // back to the own spawn, behind the black
    black.alpha = 1;
    name.alpha = 0;
    text.alpha = 0;
    skip.alpha = 0;
    if ( isalive( self ) )
    {
        spot = self cp_spot();
        self setorigin( spot.origin );
        self setplayerangles( spot.angles );
    }
    self cameraactivate( 0 );
    self show();
    self setclientuivisibilityflag( "hud_visible", 1 );
    fog = 1;
    if ( isdefined( self.tz_lookno ) )
        fog = level.tz_looks[ self.tz_lookno ].fog;
    self setclientdvar( "r_fog", fog );
    while ( !isdefined( cp.filmdone ) )
        wait 0.05;
    black fadeovertime( 0.8 );
    top fadeovertime( 0.8 );
    low fadeovertime( 0.8 );
    black.alpha = 0;
    top.alpha = 0;
    low.alpha = 0;
    wait 0.9;
    black destroy();
    top destroy();
    low destroy();
    name destroy();
    text destroy();
    skip destroy();
}
