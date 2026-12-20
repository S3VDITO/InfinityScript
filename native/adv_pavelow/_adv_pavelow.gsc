// _adv_pavelow.gsc - Pave Low for TeknoMW3. Direct GSC port of InfectedServer's PaveLow.cs
// (StartPavelow / RemoteTurret / ThermalVision / SetVehGoalPos / HeliMove / DamageHandler /
// DestroyPavelow / HeliSetup / GetPathStart), one GSC function per C# method, same call order.
// Hooks the stock "helicopter_flares" killstreak (the stock Pave Low).

#include maps\mp\_utility;
#include common_scripts\utility;

// ---------------------------------------------------------------- constructor
adv_pavelow_init()
{
	maps\mp\killstreaks\_helicopter::precachehelicopter( "vehicle_pavelow", "pavelow" );
	precachevehicle( "pavelow_mp" );
	precacheturret( "pavelow_minigun_mp" );
	precachemodel( "vehicle_pavelow" );
	precachemodel( "weapon_minigun" );
	precacheitem( "heli_remote_mp" );
	precacheitem( "stinger_mp" );
	level.adv_pavelow_fx["explode"] = loadfx( "explosions/tanker_explosion" );
	level.adv_pavelow_airheight = getent( "airstrikeheight", "targetname" ).origin[2];
	level.adv_pavelow_heli = undefined;
	level thread adv_pavelow_install();
}

adv_pavelow_install()
{
	level endon( "game_ended" );
	level waittill( "prematch_over" );

	while ( !isdefined( level.killstreakfuncs ) || !isdefined( level.killstreakfuncs["helicopter_flares"] ) )
		wait 0.05;

	level.killstreakfuncs["helicopter_flares"] = ::tryuseadvpavelow;
	iprintln( "adv_pavelow: installed" );
}

// ---------------------------------------------------------------- StartPavelow(player)
// tryuse(lifeid) -> 1 : self = player
tryuseadvpavelow( var_0 )
{
	if ( isdefined( level.adv_pavelow_heli ) )
	{
		self iprintlnbold( "Pave Low busy" );
		return 0;
	}
	if ( !maps\mp\_utility::validateusestreak() )
		return 0;

	self.old_pos = self.origin;
	maps\mp\_utility::_giveweapon( "heli_remote_mp" );
	self switchtoweapon( "heli_remote_mp" );
	var_1 = adv_pavelow_helisetup( self, self.angles[1] );
	var_1 setmaxpitchroll( 35, 35 );
	var_1 setyawspeed( 80, 80 );
	var_1 vehicle_setspeed( 100, 95 );
	var_1.owner = self;
	var_1.lifeid = var_0;
	level.adv_pavelow_heli = var_1;
	thread adv_pavelow_remoteturret( self, var_1 );
	var_2 = ( self.origin[0], self.origin[1], level.adv_pavelow_airheight );
	thread adv_pavelow_setvehgoalpos( self, var_1, var_2 );
	self setperk( "specialty_explosivebullets", true, true );
	return 1;
}

// ---------------------------------------------------------------- HeliSetup(owner, yaw)
adv_pavelow_helisetup( var_0, var_1 )
{
	return spawnhelicopter( var_0, adv_pavelow_getpathstart( var_0.origin, var_1 ), ( 0, var_1, 0 ), "pavelow_mp", "vehicle_pavelow" );
}

// ---------------------------------------------------------------- RemoteTurret(player, heli)
adv_pavelow_remoteturret( var_0, var_1 )
{
	var_2 = spawnturret( "misc_turret", var_1.origin, "pavelow_minigun_mp" );
	var_2 linkto( var_1, "tag_origin", ( 310, 0, -120 ), var_1.angles );
	var_2 setmodel( "weapon_minigun" );
	var_2.owner = var_0;
	var_2 setsentryowner( var_0 );
	var_2 setturretmodechangewait( 1 );
	var_2 setmode( "manual" );
	var_1.turret = var_2;
	var_0 playerlinkweaponviewtodelta( var_2, "tag_player", 0, 180, 180, 180, 80, 0 );
	var_0 playerlinkedsetviewznear( 0 );
	var_0 playerlinkedsetusebaseangleforviewclamp( 1 );
	var_0 remotecontrolturret( var_2 );
	var_0 thermalvisionfofoverlayon();
	var_0 notifyonplayercommand( "adv_pavelow_thermal", "+usereload" );
	var_0 notifyonplayercommand( "adv_pavelow_thermal", "+activate" );
	var_0 thread adv_pavelow_thermal( var_0 );
}

// ---------------------------------------------------------------- ThermalVision(player)
adv_pavelow_thermal( var_0 )
{
	var_1 = 0;

	for ( ;; )
	{
		var_0 waittill( "adv_pavelow_thermal" );

		if ( var_0 getcurrentweapon() != "heli_remote_mp" )
			continue;

		if ( !var_1 )
			var_0 thermalvisionon();
		else
			var_0 thermalvisionoff();

		var_1 = 1 - var_1;
	}
}

// ---------------------------------------------------------------- SetVehGoalPos(goal, heli, endPos)
adv_pavelow_setvehgoalpos( var_0, var_1, var_2 )
{
	if ( isdefined( var_1.delete ) )
		return;

	var_1 setvehgoalpos( var_2, true );

	for ( ;; )
	{
		if ( isdefined( var_1.delete ) )
			return;

		if ( distance2d( var_1.origin, var_2 ) <= 50 )
		{
			// action_goal: DamageHandler(heli); HeliMove(player, heli)
			var_1 thread adv_pavelow_damagehandler( var_0 );
			var_1 thread adv_pavelow_helimove( var_0, var_1 );
			return;
		}
		wait 0.5;
	}
}

// ---------------------------------------------------------------- DamageHandler(heli)
adv_pavelow_damagehandler( var_0 )
{
	self setcandamage( 1 );
	self.health = 1000;
	self.maxhealth = 1000;

	for ( ;; )
	{
		self waittill( "damage", var_1, var_2, var_3, var_4, var_5, var_6, var_7, var_8, var_9, var_10, var_11 );

		if ( isdefined( self.delete ) )
			continue;

		if ( issubstr( var_11, "stinger" ) )
		{
			self thread adv_pavelow_destroy( var_0, 1 );
			return;
		}
	}
}

// ---------------------------------------------------------------- HeliMove(player, heli)
adv_pavelow_helimove( var_0, var_1 )
{
	var_1.owner notifyonplayercommand( "adv_pavelow_fwd_on", "+forward" );
	var_1.owner notifyonplayercommand( "adv_pavelow_fwd_off", "-forward" );
	var_1.owner notifyonplayercommand( "adv_pavelow_back_on", "+back" );
	var_1.owner notifyonplayercommand( "adv_pavelow_back_off", "-back" );
	var_1.owner notifyonplayercommand( "adv_pavelow_left_on", "+moveleft" );
	var_1.owner notifyonplayercommand( "adv_pavelow_left_off", "-moveleft" );
	var_1.owner notifyonplayercommand( "adv_pavelow_right_on", "+moveright" );
	var_1.owner notifyonplayercommand( "adv_pavelow_right_off", "-moveright" );
	var_1.keys = [];
	var_1 thread adv_pavelow_key( "adv_pavelow_fwd_on", "adv_pavelow_fwd_off", "fwd" );
	var_1 thread adv_pavelow_key( "adv_pavelow_back_on", "adv_pavelow_back_off", "back" );
	var_1 thread adv_pavelow_key( "adv_pavelow_left_on", "adv_pavelow_left_off", "left" );
	var_1 thread adv_pavelow_key( "adv_pavelow_right_on", "adv_pavelow_right_off", "right" );

	for ( ;; )
	{
		wait 0.1;

		if ( isdefined( var_1.delete ) )
			return;

		if ( !( var_1.keys["fwd"] || var_1.keys["back"] || var_1.keys["left"] || var_1.keys["right"] ) )
			continue;

		var_2 = var_1.angles;
		var_3 = var_1.origin;
		var_4 = anglestoforward( var_2 );

		if ( var_1.keys["fwd"] )
			var_1 setvehgoalpos( ( var_3[0] + var_4[0] * 256, var_3[1] + var_4[1] * 256, var_3[2] ), true );

		if ( var_1.keys["back"] )
			var_1 setvehgoalpos( ( var_3[0] - var_4[0] * 256, var_3[1] - var_4[1] * 256, var_3[2] ), true );

		if ( var_1.keys["left"] )
			var_1 setgoalyaw( var_2[1] + 25 );

		if ( var_1.keys["right"] )
			var_1 setgoalyaw( var_2[1] - 25 );
	}
}

// one thread per key: the player notifies the heli (self) on press / release
adv_pavelow_key( var_1, var_2, var_3 )
{
	// the heli's owner is the only one who can press keys: wait for his notifies on the heli
	self endon( "death" );

	for ( ;; )
	{
		self.owner waittill( var_1 );
		self.keys[var_3] = 1;
		self.owner waittill( var_2 );
		self.keys[var_3] = 0;
	}
}

// ---------------------------------------------------------------- DestroyPavelow(heli, isExplosive)
adv_pavelow_destroy( var_0, var_1 )
{
	if ( isdefined( self.delete ) )
		return;

	self.delete = 1;
	var_2 = randomint( 360 );
	var_3 = spawnfx( level.adv_pavelow_fx["explode"], self.origin, ( 0, 0, 1 ), ( cos( var_2 ), sin( var_2 ), 0 ) );
	triggerfx( var_3 );
	level.adv_pavelow_heli = undefined;

	if ( isdefined( self.turret ) )
		self.turret delete();

	self delete();
	var_0 unlink();
	var_0 thermalvisionfofoverlayoff();
	var_0 thermalvisionoff();
	var_0 takeweapon( "heli_remote_mp" );
	var_0 switchtoweapon( common_scripts\utility::getlastweapon() );
}

// ---------------------------------------------------------------- GetPathStart(coord, yaw)
adv_pavelow_getpathstart( var_0, var_1 )
{
	var_2 = 100;
	var_3 = 15000;
	var_4 = ( 0, var_1, 0 );
	var_5 = var_0 + anglestoforward( var_4 ) * ( -1 * var_3 );
	var_5 = var_5 + ( ( randomfloat( 2 ) - 1 ) * var_2, ( randomfloat( 2 ) - 1 ) * var_2, level.adv_pavelow_airheight );
	var_5[2] = level.adv_pavelow_airheight;
	return var_5;
}
