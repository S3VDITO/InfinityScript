// _adv_predator.gsc - Advanced Predator for TeknoMW3. GSC port of InfectedServer's RemoteMissile.cs
// (https://github.com/S3VDITO/InfectedServer): a Predator drone model is created above the map,
// linked to the stock uav rig; the player rides it (PlayerLinkWeaponviewToDelta = mouse steers the
// view, thermal, ac130 overlay); +attack fires a Predator missile from the drone along the view and
// the player takes control of it (MissileEyes: CameraLinkTo + ControlsLinkTo).

#include maps\mp\_utility;
#include common_scripts\utility;
#include maps\mp\killstreaks\_remotemissile;
#include maps\mp\killstreaks\_killstreaks;

adv_init()
{
	precacheShader( "ac130_overlay_105mm" );
	precacheShader( "ac130_overlay_grain" );
	precachemodel( "vehicle_predator_b" );
	precacheitem( "remotemissile_projectile_mp" );
	level.adv_predator_duration = 15.0;
	level.adv_predator_uav = undefined;
	level thread adv_predator_install();
}

// dm::main -> Callback_StartGameType -> _killstreaks::init (killstreakfuncs = []) -> _remotemissile::init
adv_predator_install()
{
	level endon( "game_ended" );
	level waittill( "prematch_over" );

	while ( !isdefined( level.killstreakfuncs ) || !isdefined( level.killstreakfuncs["predator_missile"] ) )
		wait 0.05;

	level.killstreakfuncs["predator_missile"] = ::tryuseadvpredator;
	iprintln( "adv_predator: installed" );
}

// --- entry point: stock contract tryuse(lifeid) -> 1/0 (self = player) --------------------
tryuseadvpredator( var_0 )
{
	if ( isdefined( level.adv_predator_uav ) && isdefined( level.adv_predator_owner ) )
	{
		self iprintlnbold( "Drone busy" );
		return 0;
	}
	if ( !maps\mp\_utility::validateusestreak() )
		return 0;

	maps\mp\_utility::setusingremote( "remotemissile" );
	level.adv_predator_owner = self;
	level.adv_predator_lifeid = var_0;
	thread adv_spawnuav();
	thread adv_rideuav( self );
	return 1;
}

// --- the drone (as RemoteMissile.SpawnUAV) ----------------------------------------------
adv_spawnuav()
{
	if ( !isdefined( level.uavrig ) )
		return;

	level.adv_predator_uav = spawn( "script_model", level.uavrig gettagorigin( "tag_origin" ) );
	level.adv_predator_uav setmodel( "vehicle_predator_b" );
	var_0 = 6300;
	var_1 = 0;
	var_2 = 6100;
	var_3 = cos( var_1 ) * var_2;
	var_4 = sin( var_1 ) * var_2;
	var_5 = vectornormalize( ( var_3, var_4, var_0 ) );
	var_5 *= 6100;
	level.adv_predator_uav linkto( level.uavrig, "tag_origin", var_5, ( 0, var_1 - 90, 10 ) );
}

// --- phase 1: ride the drone (as RemoteMissile.RideUAV) ---------------------------------
adv_rideuav( var_0 )
{
	var_0 endon( "disconnect" );
	level endon( "game_ended" );
	var_0 endon( "death" );
	// wait for the drone to exist
	while ( !isdefined( level.adv_predator_uav ) )
		wait 0.05;

	maps\mp\_utility::teamplayercardsplash( "used_remote_mortar", var_0 );
	var_0 thermalvisionfofoverlayon();
	var_0 thermalvisionon();
	// dark screen overlay that fades in (spawn transition)
	var_1 = newclienthudelem( var_0 );
	var_1.x = 0;
	var_1.y = 0;
	var_1.alignx = "left";
	var_1.aligny = "top";
	var_1.horzalign = "fullscreen";
	var_1.vertalign = "fullscreen";
	var_1 setshader( "black", 640, 480 );
	var_1.sort = -10;
	var_1.alpha = 1;
	wait 0.1;
	var_1 fadeovertime( 1.0 );
	var_1.alpha = 0;
	// ac130 overlay
	var_2 = newclienthudelem( var_0 );
	var_2.x = 0;
	var_2.y = 0;
	var_2.alignx = "left";
	var_2.aligny = "top";
	var_2.horzalign = "fullscreen";
	var_2.vertalign = "fullscreen";
	var_2 setshader( "ac130_overlay_105mm", 640, 480 );
	var_2.sort = -10;
	var_2.archive = 1;
	// attach the player's view to the drone
	var_0 playerlinkweaponviewtodelta( level.adv_predator_uav, "tag_player", 1.0, 40, 40, 25, 40 );
	var_3 = level.adv_predator_uav;
	wait 0.25;
	var_0 setplayerangles( vectortoangles( level.uavrig.origin - var_0 geteye() ) );
	var_0 disableoffhandweapons();
	var_0 disableweaponswitch();
	// fire waiter: +attack launches the missile; the ride also ends after the duration
	var_4 = level.adv_predator_duration;
	var_5 = 0;

	while ( var_4 > 0 && !var_0 attackbuttonpressed() )
	{
		wait 0.05;
		var_4 -= 0.05;
	}

	var_2 destroy();

	if ( var_4 <= 0 )
	{
		// timer: just leave the drone
		var_0 unlink();
		var_0 thermalvisionfofoverlayoff();
		var_0 thermalvisionoff();
		var_0 enableoffhandweapons();
		var_0 enableweaponswitch();
		var_0 enableweapons();
		maps\mp\_utility::clearusingremote();
		level.adv_predator_uav = undefined;
		level.adv_predator_owner = undefined;
		return;
	}

	// --- fire: missile from the drone along the view, player takes control
	var_6 = var_3.origin - ( 0, 0, 25 );
	var_7 = anglestoforward( var_0 getplayerangles() ) * 15000;
	var_8 = magicbullet( "remotemissile_projectile_mp", var_6, var_7, var_0 );

	if ( !isdefined( var_8 ) )
	{
		var_0 unlink();
		var_0 thermalvisionfofoverlayoff();
		var_0 thermalvisionoff();
		var_0 enableoffhandweapons();
		var_0 enableweaponswitch();
		level.adv_predator_uav = undefined;
		level.adv_predator_owner = undefined;
		return;
	}

	var_8.lifeid = level.adv_predator_lifeid;
	var_8.type = "remote";
	var_8 thread maps\mp\gametypes\_weapons::addmissiletosighttraces( var_0.team );
	var_8 thread maps\mp\killstreaks\_remotemissile::handledamage();
	// leave the drone BEFORE the missile takes the camera (stock missileeyes does not unlink
	// the player itself; InfectedServer's RemoteMissile.cs does the same "player.Call(\"unlink\")" first)
	var_0 unlink();
	var_0 thermalvisionfofoverlayoff();
	var_0 thermalvisionoff();
	var_0 enableoffhandweapons();
	var_0 enableweaponswitch();
	var_0 enableweapons();
	maps\mp\killstreaks\_remotemissile::missileeyes( var_0, var_8 );
	level.adv_predator_uav = undefined;
	level.adv_predator_owner = undefined;
}

// --- phase 2: missile control = the stock missileeyes() (full exit on missile death) -------
// Stock maps\mp\killstreaks::_remotemissile::missileeyes(player, missile): visionsetmissilecamforplayer,
// thermal, delayedfofoverlay, cameralinkto + controlslinkto, waits for the missile's death, then
// thermalvisionoff, logkillstreakevent, controlsunlink, freezecontrolswrapper, staticeffect,
// thermalvisionfofoverlayoff, cameraunlink, setthirdpersondof, clearusingremote. It also installs the
// stock cleanup threads (game ended / team change / disconnect).
