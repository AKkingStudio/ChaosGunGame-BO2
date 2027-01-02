// Campaigns - the game mode. The rules are in the map's own script, maps/mp/zm_transit.gsc.
// (The short code is "tdef" because BO2 already ships settings for that unused name.)

main()
{
    if ( getdvar( "mapname" ) == "mp_background" )
        return;

    // the rounds, teams and bots start out like Team Deathmatch
    maps\mp\gametypes\tdm::main();
    println( "CAMP: game mode started on " + getdvar( "mapname" ) );
    if ( getdvar( "mapname" ) != "zm_transit" )
        level thread camp_wrongmap();
}

// Campaigns has its own maps.
camp_wrongmap()
{
    for ( i = 15; i > 0; i-- )
    {
        iprintlnbold( "^3Campaigns^7 only works on ^3Bandits In Transit^7.  Back to the lobby in " + i );
        wait 1;
    }
    exitlevel( 0 );
}
