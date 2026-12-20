// mb.gsc - Tekno entry point for bots.
//
// What works today (verified live, see native/gsc_hook/botcmd.c):
//   addtestclient()                  -> a real CS_ACTIVE client slot (test client) with gentity
//   self setrank("botaction", "+attack")   == Plutonium  self botaction("+attack")
//   self setrank("botmovement", f, r)      == Plutonium  self botmovement(f, r)
//   self setrank("botangles", p, y, r)     == Plutonomous  self botangles(p, y, r)
//   self setrank("botstop")                == Plutonium  self botstop()
// The full Bot Warfare merge (20k lines) does not load yet: brand-new scripts loaded from
// custom_scripts/ cannot resolve their far-function table the way FastFile scripts do.
#include maps\mp\bots\_bw_adapter;

init()
{
	level thread maps\mp\bots\_bw_adapter::init();

	level.bot_count      = 1;
	level.bot_forward    = 127;    // -127..127
	level.bot_strafe     = 0;
	level.bot_yaw        = 90;     // degrees
	level.bot_attack     = true;
	level.bot_walk_time  = 3;      // seconds of input per burst

	level thread mb_manage();
}

mb_manage()
{
	level endon( "game_ended" );
	wait 25;   // map settle + native dispatcher slots asserted

	for ( ;; )
	{
		bot = addtestclient();
		if ( isdefined( bot ) && !isdefined( level.mb_lifecycle_started ) )
		{
			level.mb_lifecycle_started = true;
			bot thread mb_lifecycle();
		}
		wait 1;
	}
}

mb_lifecycle()
{
	self endon( "disconnect" );

	// smoke test of the Bot Warfare input path through the Tekno adapter
	if ( level.bot_attack )
		self [[ level.bot_builtins[ "botaction" ] ]]( "+attack" );
	self [[ level.bot_builtins[ "botangles" ] ]]( 0, level.bot_yaw, 0 );
	self [[ level.bot_builtins[ "botmovement" ] ]]( level.bot_forward, level.bot_strafe );
	wait level.bot_walk_time;
	self [[ level.bot_builtins[ "botstop" ] ]]();
}
