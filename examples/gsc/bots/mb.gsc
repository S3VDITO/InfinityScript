// Minimal GSC bots for TeknoMW3 via the InfinityScript GSC loader.
//
// Bots are REAL testclients: the d3d9 proxy implements GI_AddTestClient (Tekno stubbed
// it to 0), so addtestclient() now returns a player entity. The engine's own
// SV_BotUsercmd presses buttons / moves the body randomly (testClients_do* dvars);
// THIS script owns the brain: team, loadout, navigation, aiming and shooting.
// Every tunable is a level.bot_* so other scripts / a menu can change it live.
//
// Loaded as a brand-new script (custom_scripts/maps/mp/bots/mb + _preload.txt),
// called from the gametype script via maps\mp\bots\mb::init().

main()
{
    iprintlnbold( "MB: main()" );
    level thread init();
}

init()
{
    iprintlnbold( "MB: init()" );
    level.bot_count        = 4;      // bots to keep in the match
    level.bot_speed        = 140;    // moveto speed (units/s)
    level.bot_think        = 0.3;    // seconds between AI ticks
    level.bot_range        = 2500;   // max engage distance (units)
    level.bot_fire_delay   = 0.25;   // seconds between shots
    level.bot_lead         = 0.5;    // aim jitter (units)


    level thread mb_manage();
    // immediate probe: does init() run at all? (native log shows "addtestclient: slot N")
    probe = addtestclient();
    if ( isdefined( probe ) )
        probe.pers["isBot"] = true;
}

// keep level.bot_count bots in the match
mb_manage()
{
    level endon( "game_ended" );
    wait 10;   // let the map settle
    iprintlnbold( "MB: managing, target " + level.bot_count );

    for ( ;; )
    {
        alive = 0;
        foreach ( p in level.players )
            if ( isdefined( p.pers["isBot"] ) && p.pers["isBot"] )
                alive++;

        if ( alive < level.bot_count )
        {
            bot = addtestclient();
            iprintlnbold( "MB: addtestclient -> " + ( isdefined( bot ) ? "entity" : "undefined" ) );
            if ( isdefined( bot ) )
            {
                bot.pers["isBot"] = true;
                bot thread mb_lifecycle();
            }
        }
        wait 2;
    }
}

mb_lifecycle()
{
    iprintlnbold( "MB: lifecycle " + self getentitynumber() );
    self endon( "disconnect" );

    // pick a team once (alternating so TDM stays balanced)
    if ( !isdefined( self.team ) || self.team == "spectator" )
    {
        if ( self getentitynumber() & 1 )
            self notify( "menuresponse", game["menu_team"], "axis" );
        else
            self notify( "menuresponse", game["menu_team"], "allies" );
    }

    for ( ;; )
    {
        self waittill( "spawned_player" );
        self thread mb_brain();
    }
}

mb_brain()
{
    self endon( "death" );
    self endon( "disconnect" );

    // loadout: random primary + pistol
    self takeallweapons();
    prim = randomint( 2 ) ? "iw5_m4" : "iw5_ak47";
    self giveweapon( prim );
    self giveweapon( "iw5_usp45" );
    self setweaponammoclip( prim, 999 );
    self switchtoweapon( prim );

    for ( ;; )
    {
        target = mb_find_enemy();
        if ( isdefined( target ) )
            mb_engage( target );
        else
            mb_wander();
        wait level.bot_think;
    }
}

mb_find_enemy()
{
    if ( !isdefined( self.team ) || self.team == "spectator" )
        return undefined;

    best = undefined;
    bestd = level.bot_range;
    foreach ( e in level.players )
    {
        if ( e == self || !isalive( e ) )
            continue;
        if ( isdefined( e.team ) && e.team == self.team && getdvarint( "g_gametype" ) != "dm" )
            continue;
        d = distance( self.origin, e.origin );
        if ( d < bestd && bullettracepassed( self gettagorigin( "j_head" ), e gettagorigin( "j_head" ), false, self ) )
        {
            best = e;
            bestd = d;
        }
    }
    return best;
}

mb_engage( target )
{
    if ( !isalive( target ) )
        return;

    dir = vectornormalize( target gettagorigin( "j_head" ) - self gettagorigin( "j_head" ) );
    self setplayerangles( vectortoangles( dir ) );

    for ( i = 0; i < 3; i++ )
    {
        if ( !isalive( target ) || !isalive( self ) )
            return;
        aim = target gettagorigin( "j_head" ) + ( randomfloat( level.bot_lead ) - level.bot_lead / 2,
              randomfloat( level.bot_lead ) - level.bot_lead / 2, randomfloat( level.bot_lead ) - level.bot_lead / 2 );
        magicbullet( self getcurrentweapon(), self gettagorigin( "j_head" ), aim, self );
        wait level.bot_fire_delay;
    }
}

mb_wander()
{
    if ( !isdefined( level.spawnPoints ) || level.spawnPoints.size == 0 )
        return;
    dst = level.spawnPoints[ randomint( level.spawnPoints.size ) ].origin;
    self moveto( dst, distance( self.origin, dst ) / level.bot_speed, level.bot_speed, level.bot_speed );
}
