// _bw_adapter.gsc - Tekno port of Bot Warfare's platform layer (replaces bots_adapter_piw5.gsc).
// gsc-tool only knows stock IW5 builtin names, so every Plutonium bot builtin is routed through
// the stock builtin "setrank" (method slot 364, emptied by Tekno) whose handler is our dispatcher:
//     setrank( "botaction", "+attack" )  ==  Plutonium  self botaction( "+attack" )
bw_init()
{
	level.bot_builtins[ "printconsole" ]      = ::do_printconsole;
	level.bot_builtins[ "filewrite" ]         = ::do_filewrite;
	level.bot_builtins[ "fileread" ]          = ::do_fileread;
	level.bot_builtins[ "fileexists" ]        = ::do_fileexists;
	level.bot_builtins[ "botaction" ]         = ::do_botaction;
	level.bot_builtins[ "botstop" ]           = ::do_botstop;
	level.bot_builtins[ "botmovement" ]       = ::do_botmovement;
	level.bot_builtins[ "botmeleeparams" ]    = ::do_botmeleeparams;
	level.bot_builtins[ "botremoteangles" ]   = ::do_botremoteangles;
	level.bot_builtins[ "botangles" ]         = ::do_botangles;
	level.bot_builtins[ "botisclientvisible" ] = ::do_botisclientvisible;
}

do_printconsole( s )
{
	// function form: the stock "setarchive" slot (333, emptied by Tekno) carries our dispatcher
	setarchive( "printconsole", s );
}

do_filewrite( file, contents, mode )
{
	// no filesystem builtins on Tekno; Bot Warfare only uses it for the waypoint editor
}

do_fileread( file )
{
	return undefined;
}

do_fileexists( file )
{
	return false;
}

do_botaction( action )
{
	self setrank( "botaction", action );
}

do_botstop()
{
	self setrank( "botstop" );
}

do_botmovement( forward, right )
{
	self setrank( "botmovement", forward, right );
}

do_botmeleeparams( entnum, dist )
{
	self setrank( "botmeleeparams", entnum, dist );
}

do_botremoteangles( pitch, yaw )
{
	self setrank( "botremoteangles", pitch, yaw );
}

do_botangles( angles )
{
	self setrank( "botangles", angles[ 0 ], angles[ 1 ], angles[ 2 ] );
}

do_botisclientvisible( ent )
{
	return true;
}
