#include maps\mp\_utility;
#include maps\mp\bots\_bot_utility;
#include maps\mp\bots\_bot;

bw_init()
{
	setdvar( "developer", 1 );
	setdvar( "developer_script", 1 );
	maps\mp\bots\_bw_adapter::bw_init();

	setdvar( "bots_main", 1 );
	setdvar( "bots_manage_fill", 4 );
	setdvar( "bots_manage_fill_spec", 0 );
	setdvar( "bots_manage_fill_kick", 0 );
	setdvar( "bots_team", "autoassign" );
	setdvar( "bots_skill", 1 );
	setdvar( "bots_main_debug", 1 );
	thread maps\mp\bots\_bot::bw_init();
}
