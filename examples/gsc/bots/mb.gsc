// Minimal GSC bots for TeknoMW3 via the InfinityScript GSC loader.
//
// Pure stock IW5 GSC - no Plutonium builtins. Bots are real testclients created by
// addtestclient(); they pick a team/class, respawn like players, wander between
// spawn points, and shoot visible enemies with magicbullet(). Not Combat Training,
// but living, moving, shooting targets for a LAN/offline match.
//
// Loaded by overriding maps/mp/gametypes/dm (stock dm.gsc + this file's additions).

main()
{
    println( "MB: main() executed" );
    level thread init();
}

init()
{
    level.bot_count = 4;              // how many bots to keep in the match
    level.bot_speed = 140;            // moveto speed (units/s)
    level.bot_think_interval = 0.4;   // seconds between AI ticks
    level.bot_fire_range = 2500;      // max engage distance
    level.bot_fire_delay = 0.35;      // seconds between shots
    level.bot_damage = 20;            // damage per magicbullet hit

    setdvar( "testclients_doreload", true );   // keep testclients across map restarts

    level thread mb_manage();
}

mb_manage()
{
    level endon( "game_ended" );
    wait 5;   // let the map settle before adding bots

    for ( ;; )
    {
        alive = 0;
        foreach ( p in level.players )
            if ( isdefined( p.pers["isBot"] ) && p.pers["isBot"] )
                alive++;

        if ( alive < level.bot_count )
        {
            bot = addtestclient();
            println( "MB: addtestclient -> " + ( isdefined( bot ) ? "OK" : "undefined" ) );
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
    println( "MB: lifecycle start for " + self getentitynumber() );
    self endon( "disconnect" );
    self endon( "game_ended" );

    // testclients join as spectators; pick a team on the first connect
    if ( !isdefined( self.team ) || self.team == "spectator" )
    {
        if ( getdvarint( "g_gametype" ) == "war" || getdvarint( "g_gametype" ) == "dm" )
        {
            // FFA / TDM: alternate teams so TDM is balanced
            if ( randomint( 2 ) )
                self notify( "menuresponse", game["menu_team"], "axis" );
            else
                self notify( "menuresponse", game["menu_team"], "allies" );
        }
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

    // basic loadout: random primary + pistol, some perks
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
        {
            mb_engage( target );
        }
        else
        {
            mb_wander();
        }
        wait level.bot_think_interval;
    }
}

mb_find_enemy()
{
    if ( !isdefined( self.team ) || self.team == "spectator" )
        return undefined;

    list = getentarray( "player", "classname" );
    best = undefined;
    bestd = level.bot_fire_range;

    foreach ( e in list )
    {
        if ( !isdefined( e.team ) || e.team == self.team )
            continue;
        if ( e == self || !isalive( e ) )
            continue;
        if ( !isdefined( e.pers["isBot"] ) && getdvarint( "g_gametype" ) == "dm" )
        {
            // FFA: everyone is an enemy
        }
        else if ( isdefined( e.pers["isBot"] ) && getdvarint( "g_gametype" ) == "dm" )
        {
            // FFA bots fight each other too
        }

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

    // face the target
    dir = vectornormalize( target.origin - self.origin );
    self setplayerangles( vectortoangles( dir ) );

    // fire with a bit of inaccuracy
    for ( i = 0; i < 3; i++ )
    {
        if ( !isalive( target ) || !isalive( self ) )
            return;
        aim = target gettagorigin( "j_head" ) + ( randomfloat( 40 ) - 20, randomfloat( 40 ) - 20, randomfloat( 40 ) - 20 );
        magicbullet( self getcurrentweapon(), self gettagorigin( "j_head" ), aim, self );
        wait level.bot_fire_delay;
    }
}

mb_wander()
{
    // pick a spawn point / random player-free spot and walk there
    pts = [];
    if ( isdefined( level.spawnPoints ) )
        pts = level.spawnPoints;
    if ( pts.size == 0 )
        return;

    dst = pts[ randomint( pts.size ) ].origin;
    self moveto( dst, distance( self.origin, dst ) / level.bot_speed, level.bot_speed, level.bot_speed );
}
