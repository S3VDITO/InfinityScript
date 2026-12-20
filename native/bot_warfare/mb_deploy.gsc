#include maps\mp\_utility;
#include maps\mp\killstreaks\_adv_predator;
#include maps\mp\killstreaks\_adv_pavelow;

init()
{
	// killstreak overrides: advanced predator + pave low (bots off for now)
	setdvar( "bots_main", 0 );
	maps\mp\killstreaks\_adv_predator::adv_init();
	maps\mp\killstreaks\_adv_pavelow::adv_pavelow_init();
}
