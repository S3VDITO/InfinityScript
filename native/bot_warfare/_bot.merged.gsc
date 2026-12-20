// _bot.gsc - Bot Warfare for Tekno: the four mod files merged into ONE script (brand-new scripts
// cannot resolve ::-calls into each other while loading, and the mod files depend on each other
// cyclically). Cross-file calls are local; stock _utility functions are called qualified.
// _bot.gsc - Bot Warfare for Tekno: the four mod files merged into ONE script, because
// brand-new scripts loaded from custom_scripts/ cannot resolve ::-calls into each other while
// they are being loaded (the engine demands every dependency be loaded first, and the mod's
// files depend on each other cyclically). Cross-file calls were rewritten to local ones.

init()
{
	level.bw_version = "2.3.0";
	
	if ( getdvar( "bots_main" ) == "" )
	{
		setdvar( "bots_main", true );
	}
	
	if ( !getdvarint( "bots_main" ) )
	{
		return;
	}
	
	if ( !wait_for_builtins() )
	{
		println( "FATAL: NO BUILT-INS FOR BOTS" );
	}
	
	thread load_waypoints();
	thread hook_callbacks();
	
	if ( getdvar( "bots_main_GUIDs" ) == "" )
	{
		setdvar( "bots_main_GUIDs", "" ); // guids of players who will be given host powers, comma seperated
	}
	
	if ( getdvar( "bots_main_firstIsHost" ) == "" )
	{
		setdvar( "bots_main_firstIsHost", false ); // first play to connect is a host
	}
	
	if ( getdvar( "bots_main_waitForHostTime" ) == "" )
	{
		setdvar( "bots_main_waitForHostTime", 10.0 ); // how long to wait to wait for the host player
	}
	
	if ( getdvar( "bots_main_awareness_quality" ) == "" )
	{
		setdvar( "bots_main_awareness_quality", 0 );
	}
	
	updateTargetUpdateInterval();
	thread target_burst_limit();
	
	if ( getdvar( "bots_main_kickBotsAtEnd" ) == "" )
	{
		setdvar( "bots_main_kickBotsAtEnd", false ); // kicks the bots at game end
	}
	
	if ( getdvar( "bots_manage_add" ) == "" )
	{
		setdvar( "bots_manage_add", 0 ); // amount of bots to add to the game
	}
	
	if ( getdvar( "bots_manage_fill" ) == "" )
	{
		setdvar( "bots_manage_fill", 0 ); // amount of bots to maintain
	}
	
	if ( getdvar( "bots_manage_fill_spec" ) == "" )
	{
		setdvar( "bots_manage_fill_spec", true ); // to count for fill if player is on spec team
	}
	
	if ( getdvar( "bots_manage_fill_mode" ) == "" )
	{
		setdvar( "bots_manage_fill_mode", 0 ); // fill mode, 0 adds everyone, 1 just bots, 2 maintains at maps, 3 is 2 with 1
	}
	
	if ( getdvar( "bots_manage_fill_kick" ) == "" )
	{
		setdvar( "bots_manage_fill_kick", false ); // kick bots if too many
	}
	
	if ( getdvar( "bots_manage_fill_watchplayers" ) == "" )
	{
		setdvar( "bots_manage_fill_watchplayers", false ); // add bots when player exists, kick if not
	}
	
	if ( getdvar( "bots_team" ) == "" )
	{
		setdvar( "bots_team", "autoassign" ); // which team for bots to join
	}
	
	if ( getdvar( "bots_team_amount" ) == "" )
	{
		setdvar( "bots_team_amount", 0 ); // amount of bots on axis team
	}
	
	if ( getdvar( "bots_team_force" ) == "" )
	{
		setdvar( "bots_team_force", false ); // force bots on team
	}
	
	if ( getdvar( "bots_team_mode" ) == "" )
	{
		setdvar( "bots_team_mode", 0 ); // counts just bots when 1
	}
	
	if ( getdvar( "bots_skill" ) == "" )
	{
		setdvar( "bots_skill", 0 ); // 0 is random, 1 is easy 7 is hard, 8 is custom, 9 is completely random
	}
	
	if ( getdvar( "bots_skill_axis_hard" ) == "" )
	{
		setdvar( "bots_skill_axis_hard", 0 ); // amount of hard bots on axis team
	}
	
	if ( getdvar( "bots_skill_axis_med" ) == "" )
	{
		setdvar( "bots_skill_axis_med", 0 );
	}
	
	if ( getdvar( "bots_skill_allies_hard" ) == "" )
	{
		setdvar( "bots_skill_allies_hard", 0 );
	}
	
	if ( getdvar( "bots_skill_allies_med" ) == "" )
	{
		setdvar( "bots_skill_allies_med", 0 );
	}
	
	if ( getdvar( "bots_skill_min" ) == "" )
	{
		setdvar( "bots_skill_min", 1 );
	}
	
	if ( getdvar( "bots_skill_max" ) == "" )
	{
		setdvar( "bots_skill_max", 7 );
	}
	
	if ( getdvar( "bots_loadout_reasonable" ) == "" ) // filter out the bad 'guns' and perks
	{
		setdvar( "bots_loadout_reasonable", false );
	}
	
	if ( getdvar( "bots_loadout_allow_op" ) == "" ) // allows jug, marty and laststand
	{
		setdvar( "bots_loadout_allow_op", true );
	}
	
	if ( getdvar( "bots_loadout_rank" ) == "" ) // what rank the bots should be around, -1 is around the players, 0 is all random
	{
		setdvar( "bots_loadout_rank", -1 );
	}
	
	if ( getdvar( "bots_loadout_prestige" ) == "" ) // what pretige the bots will be, -1 is the players, -2 is random
	{
		setdvar( "bots_loadout_prestige", -1 );
	}
	
	if ( getdvar( "bots_play_move" ) == "" ) // bots move
	{
		setdvar( "bots_play_move", true );
	}
	
	if ( getdvar( "bots_play_knife" ) == "" ) // bots knife
	{
		setdvar( "bots_play_knife", true );
	}
	
	if ( getdvar( "bots_play_fire" ) == "" ) // bots fire
	{
		setdvar( "bots_play_fire", true );
	}
	
	if ( getdvar( "bots_play_nade" ) == "" ) // bots grenade
	{
		setdvar( "bots_play_nade", true );
	}
	
	if ( getdvar( "bots_play_take_carepackages" ) == "" ) // bots take carepackages
	{
		setdvar( "bots_play_take_carepackages", true );
	}
	
	if ( getdvar( "bots_play_obj" ) == "" ) // bots play the obj
	{
		setdvar( "bots_play_obj", true );
	}
	
	if ( getdvar( "bots_play_camp" ) == "" ) // bots camp and follow
	{
		setdvar( "bots_play_camp", true );
	}
	
	if ( getdvar( "bots_play_jumpdrop" ) == "" ) // bots jump and dropshot
	{
		setdvar( "bots_play_jumpdrop", true );
	}
	
	if ( getdvar( "bots_play_target_other" ) == "" ) // bot target non play ents (vehicles)
	{
		setdvar( "bots_play_target_other", true );
	}
	
	if ( getdvar( "bots_play_killstreak" ) == "" ) // bot use killstreaks
	{
		setdvar( "bots_play_killstreak", true );
	}
	
	if ( getdvar( "bots_play_ads" ) == "" ) // bot ads
	{
		setdvar( "bots_play_ads", true );
	}
	
	if ( getdvar( "bots_play_aim" ) == "" )
	{
		setdvar( "bots_play_aim", true );
	}
	
	if ( !isdefined( game[ "botWarfare" ] ) )
	{
		game[ "botWarfare" ] = true;
		game[ "botWarfareInitTime" ] = gettime();
	}
	
	level.bot_inittime = gettime();
	
	level.defuseobject = undefined;
	level.bots_smokelist = List();
	level.bots_fraglist = List();
	
	level.bots_minsprintdistance = 315;
	level.bots_minsprintdistance *= level.bots_minsprintdistance;
	level.bots_mingrenadedistance = 256;
	level.bots_mingrenadedistance *= level.bots_mingrenadedistance;
	level.bots_maxgrenadedistance = 1024;
	level.bots_maxgrenadedistance *= level.bots_maxgrenadedistance;
	level.bots_maxknifedistance = 128;
	level.bots_maxknifedistance *= level.bots_maxknifedistance;
	level.bots_goaldistance = 27.5;
	level.bots_goaldistance *= level.bots_goaldistance;
	level.bots_noadsdistance = 200;
	level.bots_noadsdistance *= level.bots_noadsdistance;
	level.bots_maxshotgundistance = 500;
	level.bots_maxshotgundistance *= level.bots_maxshotgundistance;
	level.bots_listendist = 100;
	
	level.smokeradius = 255;
	
	level.bots = [];
	
	level.bots_fullautoguns = [];
	level.bots_fullautoguns[ "fmg9" ] = true;
	level.bots_fullautoguns[ "skorpion" ] = true;
	level.bots_fullautoguns[ "mp9" ] = true;
	level.bots_fullautoguns[ "g18" ] = true;
	level.bots_fullautoguns[ "mp5" ] = true;
	level.bots_fullautoguns[ "m9" ] = true;
	level.bots_fullautoguns[ "p90" ] = true;
	level.bots_fullautoguns[ "pp90m1" ] = true;
	level.bots_fullautoguns[ "ump45" ] = true;
	level.bots_fullautoguns[ "mp7" ] = true;
	level.bots_fullautoguns[ "ak47" ] = true;
	level.bots_fullautoguns[ "m4" ] = true;
	level.bots_fullautoguns[ "fad" ] = true;
	level.bots_fullautoguns[ "acr" ] = true;
	level.bots_fullautoguns[ "scar" ] = true;
	level.bots_fullautoguns[ "g36c" ] = true;
	level.bots_fullautoguns[ "cm901" ] = true;
	level.bots_fullautoguns[ "aa12" ] = true;
	level.bots_fullautoguns[ "m60" ] = true;
	level.bots_fullautoguns[ "mk46" ] = true;
	level.bots_fullautoguns[ "pecheneg" ] = true;
	level.bots_fullautoguns[ "sa80" ] = true;
	level.bots_fullautoguns[ "mg36" ] = true;
	
	level.bots_fullautoguns[ "ak74u" ] = true;
	
	level.bots_fullautoguns[ "25mm" ] = true;
	level.bots_fullautoguns[ "40mm" ] = true;
	level.bots_fullautoguns[ "105mm" ] = true;
	level.bots_fullautoguns[ "remote" ] = true;
	
	level thread fixGamemodes();
	level thread fixPredMissile();
	
	level thread onPlayerConnect();
	level thread addNotifyOnAirdrops();
	level thread watchScrabler();
	level thread watchRadar();
	level thread auditModels();
	
	level thread handleBots();
	level thread onPlayerChat();
	
	maps\mp\_utility::array_thread( getentarray( "misc_turret", "classname" ), ::turret_monitoruse_watcher );
}

// ===== _bot_utility =====
/*
	_bot_utility
	Author: INeedGames
	Date: 05/07/2021
	The shared functions for bots
*/


/*
	Waits for the built-ins to be defined
*/
wait_for_builtins()
{
	for ( i = 0; i < 20; i++ )
	{
		if ( isdefined( level.bot_builtins ) )
		{
			return true;
		}
		
		if ( i < 18 )
		{
			waittillframeend;
		}
		else
		{
			wait 0.05;
		}
	}
	
	return false;
}

/*
	Prints to console without dev script on
*/
BotBuiltinPrintConsole( s )
{
	if ( isdefined( level.bot_builtins ) && isdefined( level.bot_builtins[ "printconsole" ] ) )
	{
		[[ level.bot_builtins[ "printconsole" ] ]]( s );
	}
}

/*
	Writes to the file, mode can be "append" or "write"
*/
BotBuiltinFileWrite( file, contents, mode )
{
	if ( isdefined( level.bot_builtins ) && isdefined( level.bot_builtins[ "filewrite" ] ) )
	{
		[[ level.bot_builtins[ "filewrite" ] ]]( file, contents, mode );
	}
}

/*
	Returns the whole file as a string
*/
BotBuiltinFileRead( file )
{
	if ( isdefined( level.bot_builtins ) && isdefined( level.bot_builtins[ "fileread" ] ) )
	{
		return [[ level.bot_builtins[ "fileread" ] ]]( file );
	}
	
	return undefined;
}

/*
	Test if a file exists
*/
BotBuiltinFileExists( file )
{
	if ( isdefined( level.bot_builtins ) && isdefined( level.bot_builtins[ "fileexists" ] ) )
	{
		return [[ level.bot_builtins[ "fileexists" ] ]]( file );
	}
	
	return false;
}

/*
	Returns undefined when the adapter has no visibility cache.
*/
BotBuiltinBotIsClientVisible( tar )
{
	if ( isdefined( level.bot_builtins ) && isdefined( level.bot_builtins[ "botisclientvisible" ] ) )
	{
		return self [[ level.bot_builtins[ "botisclientvisible" ] ]]( tar );
	}
	
	return undefined;
}

/*
	Bot action, does a bot action
	<client> botaction(<action string (+ or - then action like frag or smoke)>)
*/
BotBuiltinBotAction( action )
{
	if ( isdefined( level.bot_builtins ) && isdefined( level.bot_builtins[ "botaction" ] ) )
	{
		self [[ level.bot_builtins[ "botaction" ] ]]( action );
	}
}

/*
	Clears the bot from movement and actions
	<client> botstop()
*/
BotBuiltinBotStop()
{
	if ( isdefined( level.bot_builtins ) && isdefined( level.bot_builtins[ "botstop" ] ) )
	{
		self [[ level.bot_builtins[ "botstop" ] ]]();
	}
}

/*
	Sets the bot's movement
	<client> botmovement(<int forward>, <int right>)
*/
BotBuiltinBotMovement( forward, right )
{
	if ( isdefined( level.bot_builtins ) && isdefined( level.bot_builtins[ "botmovement" ] ) )
	{
		self [[ level.bot_builtins[ "botmovement" ] ]]( forward, right );
	}
}

/*
	Sets melee params
*/
BotBuiltinBotMeleeParams( entNum, dist )
{
	if ( isdefined( level.bot_builtins ) && isdefined( level.bot_builtins[ "botmeleeparams" ] ) )
	{
		self [[ level.bot_builtins[ "botmeleeparams" ] ]]( entNum, dist );
	}
}

/*
	Sets remote angles
*/
BotBuiltinBotRemoteAngles( pitch, yaw )
{
	if ( isdefined( level.bot_builtins ) && isdefined( level.bot_builtins[ "botremoteangles" ] ) )
	{
		self [[ level.bot_builtins[ "botremoteangles" ] ]]( pitch, yaw );
	}
}

/*
	Sets angles
*/
BotBuiltinBotAngles( angles )
{
	if ( isdefined( level.bot_builtins ) && isdefined( level.bot_builtins[ "botangles" ] ) )
	{
		self [[ level.bot_builtins[ "botangles" ] ]]( angles );
	}
}

/*
	Returns if player is the host
*/
is_host()
{
	reduce_a_copy = self.pers[ "bot_host" ]; // t4 and all of iw copies arrays off of ent fields, even into temporaries
	return ( isdefined( reduce_a_copy ) && reduce_a_copy );
}

/*
	Setups the host variable on the player
*/
doHostCheck()
{
	self.pers[ "bot_host" ] = false;
	
	if ( self is_bot() )
	{
		return;
	}
	
	result = false;
	
	if ( getdvar( "bots_main_firstIsHost" ) != "0" )
	{
		BotBuiltinPrintConsole( "WARNING: bots_main_firstIsHost is enabled" );
		
		if ( getdvar( "bots_main_firstIsHost" ) == "1" )
		{
			setdvar( "bots_main_firstIsHost", self getguid() );
		}
		
		if ( getdvar( "bots_main_firstIsHost" ) == self getguid() + "" )
		{
			result = true;
		}
	}
	
	DvarGUID = getdvar( "bots_main_GUIDs" );
	
	if ( DvarGUID != "" )
	{
		guids = strtok( DvarGUID, "," );
		
		for ( i = 0; i < guids.size; i++ )
		{
			if ( self getguid() + "" == guids[ i ] )
			{
				result = true;
			}
		}
	}
	
	if ( !self ishost() && !result )
	{
		return;
	}
	
	self.pers[ "bot_host" ] = true;
}

/*
	Returns if the player is a bot.
*/
is_bot()
{
	assert( isdefined( self ) );
	assert( isplayer( self ) );
	
	reduce_a_copy = self.pers;
	isBot = reduce_a_copy[ "isBot" ];
	isBotWarfare = reduce_a_copy[ "isBotWarfare" ];
	
	return ( ( isdefined( isBot ) && isBot ) || ( isdefined( isBotWarfare ) && isBotWarfare ) || issubstr( self getguid() + "", "bot" ) );
}

/*
	Set the bot's stance
*/
BotSetStance( stance )
{
	switch ( stance )
	{
		case "stand":
			self stand();
			break;
			
		case "crouch":
			self crouch();
			break;
			
		case "prone":
			self prone();
			break;
	}
}

/*
	Bot presses the frag button for time.
*/
BotPressFrag( time )
{
	self frag( time );
}

/*
	Bot presses the smoke button for time.
*/
BotPressSmoke( time )
{
	self smoke( time );
}

/*
	Bot presses the use button for time.
*/
BotPressUse( time )
{
	self use( time );
}

/*
	Bot will press the ads button for the time
*/
BotpressADS( time )
{
	self pressADS( time );
}

/*
	Bots will press the attack button for a time
*/
BotPressAttack( time )
{
	self pressFire( time );
}

/*
	Returns a random number thats different everytime it changes target
*/
BotGetTargetRandom()
{
	if ( !isdefined( self.bot.target ) )
	{
		return undefined;
	}
	
	return self.bot.target.rand;
}

/*
	Returns the bot's random assigned number.
*/
BotGetRandom()
{
	return self.bot.rand;
}

/*
	Returns if the bot is pressing frag button.
*/
IsBotFragging()
{
	return self.bot.isfraggingafter;
}

/*
	Returns if the bot is pressing smoke button.
*/
IsBotSmoking()
{
	return self.bot.issmokingafter;
}

/*
	Returns if the bot is sprinting.
*/
IsBotSprinting()
{
	return self.bot.issprinting;
}

/*
	Returns if the bot is reloading.
*/
IsBotReloading()
{
	return self.bot.isreloading;
}

/*
	Is bot knifing
*/
IsBotKnifing()
{
	return self.bot.isknifingafter;
}

/*
	Freezes the bot's controls.
*/
BotFreezeControls( what )
{
	self.bot.isfrozen = what;
	
	if ( what )
	{
		self notify( "kill_goal" );
	}
}

/*
	Returns if the bot is script frozen.
*/
BotIsFrozen()
{
	return self.bot.isfrozen;
}

/*
	Bot will stop moving
*/
BotStopMoving( what )
{
	self.bot.stop_move = what;
	
	if ( what )
	{
		self notify( "kill_goal" );
	}
}

/*
	Waits till frame end so that if two notifies happen in the same frame, the other will not be missed.
*/
BotNotifyBotEvent_( msg, a, b, c, d, e, f, g )
{
	self endon( "disconnect" );
	waittillframeend; // wait for the waittills to setup again
	self notify( "bot_event", msg, a, b, c, d, e, f, g );
}

/*
	Notify the bot chat message
*/
BotNotifyBotEvent( msg, a, b, c, d, e, f, g )
{
	self thread BotNotifyBotEvent_( msg, a, b, c, d, e, f, g );
}

/*
	Returns if the bot has a script goal.
	(like t5 gsc bot)
*/
HasScriptGoal()
{
	return ( isdefined( self GetScriptGoal() ) );
}

/*
	Sets the bot's goal, will acheive it when dist away from it.
*/
SetScriptGoal( goal, dist )
{
	if ( !isdefined( dist ) )
	{
		dist = 16;
	}
	
	self.bot.script_goal = goal;
	self.bot.script_goal_dist = dist;
	waittillframeend;
	self notify( "new_goal_internal" );
	self notify( "new_goal" );
}

/*
	Returns the pos of the bot's goal
*/
GetScriptGoal()
{
	return self.bot.script_goal;
}

/*
	Clears the bot's goal.
*/
ClearScriptGoal()
{
	self SetScriptGoal( undefined, 0 );
}

/*
	Returns the location of the bot's javelin target
*/
HasBotJavelinLocation()
{
	return isdefined( self.bot.jav_loc );
}

/*
	Returns whether the bot has a priority objective
*/
HasPriorityObjective()
{
	return self.bot.prio_objective;
}

/*
	Sets the bot to prioritize the objective over targeting enemies
*/
SetPriorityObjective()
{
	self.bot.prio_objective = true;
	self notify( "kill_goal" );
}

/*
	Clears the bot's priority objective to allow the bot to target enemies automatically again
*/
ClearPriorityObjective()
{
	self.bot.prio_objective = false;
	self notify( "kill_goal" );
}

/*
	Sets the aim position of the bot
*/
SetScriptAimPos( pos )
{
	self.bot.script_aimpos = pos;
}

/*
	Clears the aim position of the bot
*/
ClearScriptAimPos()
{
	self SetScriptAimPos( undefined );
}

/*
	Returns the aim position of the bot
*/
GetScriptAimPos()
{
	return self.bot.script_aimpos;
}

/*
	Returns if the bot has a aim pos
*/
HasScriptAimPos()
{
	return isdefined( self GetScriptAimPos() );
}

/*
	Sets the bot's javelin target location
*/
SetBotJavelinLocation( loc )
{
	self.bot.jav_loc = loc;
	self notify( "new_enemy" );
}

/*
	Clears the bot's javelin location
*/
ClearBotJavelinLocation()
{
	self SetBotJavelinLocation( undefined );
}

/*
	Sets the bot's target to be this ent.
*/
setAttacker( att )
{
	self.bot.target_this_frame = att;
}

/*
	Sets the script enemy for a bot.
*/
SetScriptEnemy( enemy, offset )
{
	self.bot.script_target = enemy;
	self.bot.script_target_offset = offset;
}

/*
	Removes the script enemy of the bot.
*/
ClearScriptEnemy()
{
	self SetScriptEnemy( undefined, undefined );
}

/*
	Returns the entity of the bot's target.
*/
getThreat()
{
	if ( !isdefined( self.bot.target ) )
	{
		return undefined;
	}
	
	return self.bot.target.entity;
}

/*
	Returns if the bot has a script enemy.
*/
HasScriptEnemy()
{
	return ( isdefined( self.bot.script_target ) );
}

/*
	Returns if the bot has a threat.
*/
hasThreat()
{
	return ( isdefined( self getThreat() ) );
}

/*
	If the player is defusing
*/
isDefusing()
{
	return ( isdefined( self.isdefusing ) && self.isdefusing );
}

/*
	If the play is planting
*/
isPlanting()
{
	return ( isdefined( self.isplanting ) && self.isplanting );
}

/*
	If the player is carrying a bomb
*/
isBombCarrier()
{
	return ( isdefined( self.isbombcarrier ) && self.isbombcarrier );
}

/*
	If the site is in use
*/
isInUse()
{
	return ( isdefined( self.inuse ) && self.inuse );
}

/*
	If the player is in laststand
*/
inLastStand()
{
	return ( isdefined( self.laststand ) && self.laststand );
}

/*
	Is being revived
*/
isBeingRevived()
{
	return ( isdefined( self.beingrevived ) && self.beingrevived );
}

/*
	If the player is in final stand
*/
inFinalStand()
{
	return ( isdefined( self.infinalstand ) && self.infinalstand );
}

/*
	If the player is the flag carrier
*/
isFlagCarrier()
{
	return ( isdefined( self.carryflag ) && self.carryflag );
}

/*
	Returns if we are stunned.
*/
isStunned()
{
	return ( isdefined( self.concussionendtime ) && self.concussionendtime > gettime() );
}

/*
	Returns if we are beingArtilleryShellshocked
*/
isArtShocked()
{
	return ( isdefined( self.beingartilleryshellshocked ) && self.beingartilleryshellshocked );
}

/*
	Returns a valid grenade launcher weapon
*/
getValidTube()
{
	weaps = self getweaponslistall();
	
	for ( i = 0; i < weaps.size; i++ )
	{
		weap = weaps[ i ];
		
		if ( !self getammocount( weap ) )
		{
			continue;
		}
		
		if ( ( issubstr( weap, "alt_" ) && ( issubstr( weap, "_m320" ) || issubstr( weap, "_gl" ) || issubstr( weap, "_gp25" ) ) ) || weap == "m320_mp" )
		{
			return weap;
		}
	}
	
	return undefined;
}

/*
	helper
*/
waittill_either_return_( str1, str2 )
{
	self endon( str1 );
	self waittill( str2 );
	return true;
}

/*
	Returns which string gets notified first
*/
waittill_either_return( str1, str2 )
{
	if ( !isdefined( self waittill_either_return_( str1, str2 ) ) )
	{
		return str1;
	}
	
	return str2;
}

/*
	Returns a random grenade in the bot's inventory.
*/
getValidGrenade()
{
	grenadeTypes = [];
	grenadeTypes[ grenadeTypes.size ] = "frag_grenade_mp";
	grenadeTypes[ grenadeTypes.size ] = "smoke_grenade_mp";
	grenadeTypes[ grenadeTypes.size ] = "flash_grenade_mp";
	grenadeTypes[ grenadeTypes.size ] = "concussion_grenade_mp";
	grenadeTypes[ grenadeTypes.size ] = "semtex_mp";
	grenadeTypes[ grenadeTypes.size ] = "throwingknife_mp";
	grenadeTypes[ grenadeTypes.size ] = "emp_grenade_mp";
	
	possibles = [];
	
	for ( i = 0; i < grenadeTypes.size; i++ )
	{
		if ( !self hasweapon( grenadeTypes[ i ] ) )
		{
			continue;
		}
		
		if ( !self getammocount( grenadeTypes[ i ] ) )
		{
			continue;
		}
		
		possibles[ possibles.size ] = grenadeTypes[ i ];
	}
	
	return maps\mp\_utility::random( possibles );
}

/*
	If the weapon is not a script weapon (bomb, killstreak, etc, grenades)
*/
isWeaponPrimary( weap )
{
	return ( maps\mp\gametypes\_weapons::isprimaryweapon( weap ) || maps\mp\gametypes\_weapons::isaltmodeweapon( weap ) );
}

/*
	If the ent is a vehicle
*/
entIsVehicle( ent )
{
	return ( !isplayer( ent ) && ( ent.classname == "script_vehicle" || ent.model == "vehicle_uav_static_mp" || ent.model == "vehicle_ac130_coop" || ent.model == "vehicle_predator_b" || ent.model == "vehicle_phantom_ray" ) );
}

/*
	Returns if the given weapon is full auto.
*/
WeaponIsFullAuto( weap )
{
	weaptoks = strtok( weap, "_" );
	
	if ( weaptoks.size < 2 )
	{
		return false;
	}
	
	return isdefined( level.bots_fullautoguns[ weaptoks[ 1 ] ] );
}

/*
	If weap is a secondary gnade
*/
isSecondaryGrenade( gnade )
{
	return ( gnade == "concussion_grenade_mp" || gnade == "flash_grenade_mp" || gnade == "smoke_grenade_mp" || gnade == "trophy_mp" || gnade == "emp_grenade_mp" || gnade == "flare_mp" || gnade == "scrambler_mp" || gnade == "portable_radar_mp" );
}

/*
	If the weapon  is allowed to be dropped
*/
isWeaponDroppable( weap )
{
	return ( maps\mp\gametypes\_weapons::maydropweapon( weap ) );
}

/*
	Does a notify after a delay
*/
notifyAfterDelay( delay, not )
{
	wait delay;
	self notify( not );
}

/*
	Returns a bot to be kicked
*/
getBotToKick()
{
	bots = getBotArray();
	
	if ( !isdefined( bots ) || !isdefined( bots.size ) || bots.size <= 0 || !isdefined( bots[ 0 ] ) )
	{
		return undefined;
	}
	
	tokick = undefined;
	axis = 0;
	allies = 0;
	team = getdvar( "bots_team" );
	
	// count teams
	for ( i = 0; i < bots.size; i++ )
	{
		bot = bots[ i ];
		
		if ( !isdefined( bot ) || !isdefined( bot.team ) )
		{
			continue;
		}
		
		if ( bot.team == "allies" )
		{
			allies++;
		}
		else if ( bot.team == "axis" )
		{
			axis++;
		}
		else // choose bots that are not on a team first
		{
			return bot;
		}
	}
	
	// search for a bot on the other team
	if ( team == "custom" || team == "axis" )
	{
		team = "allies";
	}
	else if ( team == "autoassign" )
	{
		// get the team with the most bots
		team = "allies";
		
		if ( axis > allies )
		{
			team = "axis";
		}
	}
	else
	{
		team = "axis";
	}
	
	// get the bot on this team with lowest skill
	for ( i = 0; i < bots.size; i++ )
	{
		bot = bots[ i ];
		
		if ( !isdefined( bot ) || !isdefined( bot.team ) )
		{
			continue;
		}
		
		if ( bot.team != team )
		{
			continue;
		}
		
		if ( !isdefined( bot.bot_pers ) || !isdefined( bot.bot_pers.skill ) || !isdefined( bot.bot_pers.skill.base ) )
		{
			continue;
		}
		
		if ( isdefined( tokick ) && bot.bot_pers.skill.base > tokick.bot_pers.skill.base )
		{
			continue;
		}
		
		tokick = bot;
	}
	
	if ( isdefined( tokick ) )
	{
		return tokick;
	}
	
	// just kick lowest skill
	for ( i = 0; i < bots.size; i++ )
	{
		bot = bots[ i ];
		
		if ( !isdefined( bot ) || !isdefined( bot.team ) )
		{
			continue;
		}
		
		if ( !isdefined( bot.bot_pers ) || !isdefined( bot.bot_pers.skill ) || !isdefined( bot.bot_pers.skill.base ) )
		{
			continue;
		}
		
		if ( isdefined( tokick ) && bot.bot_pers.skill.base > tokick.bot_pers.skill.base )
		{
			continue;
		}
		
		tokick = bot;
	}
	
	return tokick;
}

/*
	Gets a player who is host
*/
GetHostPlayer()
{
	for ( i = 0; i < level.players.size; i++ )
	{
		player = level.players[ i ];
		
		if ( !player is_host() )
		{
			continue;
		}
		
		return player;
	}
	
	return undefined;
}

/*
    Waits for a host player
*/
bot_wait_for_host()
{
	host = undefined;
	
	while ( !isdefined( level ) || !isdefined( level.players ) )
	{
		wait 0.05;
	}
	
	for ( i = getdvarfloat( "bots_main_waitForHostTime" ); i > 0; i -= 0.05 )
	{
		host = GetHostPlayer();
		
		if ( isdefined( host ) )
		{
			break;
		}
		
		wait 0.05;
	}
	
	if ( !isdefined( host ) )
	{
		return;
	}
	
	for ( i = getdvarfloat( "bots_main_waitForHostTime" ); i > 0; i -= 0.05 )
	{
		if ( isdefined( host.team ) )
		{
			break;
		}
		
		wait 0.05;
	}
	
	if ( !isdefined( host.team ) )
	{
		return;
	}
	
	for ( i = getdvarfloat( "bots_main_waitForHostTime" ); i > 0; i -= 0.05 )
	{
		if ( host.team == "allies" || host.team == "axis" )
		{
			break;
		}
		
		wait 0.05;
	}
}

/*
	Pezbot's line sphere intersection.
	http://paulbourke.net/geometry/circlesphere/raysphere.c
*/
RaySphereIntersect( start, end, spherePos, radius )
{
	// check if the start or end points are in the sphere
	r2 = radius * radius;
	
	if ( distancesquared( start, spherePos ) < r2 )
	{
		return true;
	}
	
	if ( distancesquared( end, spherePos ) < r2 )
	{
		return true;
	}
	
	// check if the line made by start and end intersect the sphere
	dp = end - start;
	a = dp[ 0 ] * dp[ 0 ] + dp[ 1 ] * dp[ 1 ] + dp[ 2 ] * dp[ 2 ];
	b = 2 * ( dp[ 0 ] * ( start[ 0 ] - spherePos[ 0 ] ) + dp[ 1 ] * ( start[ 1 ] - spherePos[ 1 ] ) + dp[ 2 ] * ( start[ 2 ] - spherePos[ 2 ] ) );
	c = spherePos[ 0 ] * spherePos[ 0 ] + spherePos[ 1 ] * spherePos[ 1 ] + spherePos[ 2 ] * spherePos[ 2 ];
	c += start[ 0 ] * start[ 0 ] + start[ 1 ] * start[ 1 ] + start[ 2 ] * start[ 2 ];
	c -= 2.0 * ( spherePos[ 0 ] * start[ 0 ] + spherePos[ 1 ] * start[ 1 ] + spherePos[ 2 ] * start[ 2 ] );
	c -= radius * radius;
	bb4ac = b * b - 4.0 * a * c;
	
	if ( abs( a ) < 0.0001 || bb4ac < 0 )
	{
		return false;
	}
	
	mu1 = ( 0 - b + sqrt( bb4ac ) ) / ( 2 * a );
	// mu2 = (0-b - sqrt(bb4ac)) / (2 * a);
	
	// intersection points of the sphere
	ip1 = start + mu1 * dp;
	// ip2 = start + mu2 * dp;
	
	myDist = distancesquared( start, end );
	
	// check if both intersection points far
	if ( distancesquared( start, ip1 ) > myDist/* && distancesquared(start, ip2) > myDist*/ )
	{
		return false;
	}
	
	dpAngles = vectortoangles( dp );
	
	// check if the point is behind us
	if ( getConeDot( ip1, start, dpAngles ) < 0/* || getConeDot(ip2, start, dpAngles) < 0*/ )
	{
		return false;
	}
	
	return true;
}

/*
	Returns if a smoke grenade would intersect start to end line.
*/
SmokeTrace( start, end, rad )
{
	for ( i = level.bots_smokelist.count - 1; i >= 0; i-- )
	{
		nade = level.bots_smokelist.data[ i ];
		
		if ( nade.state != "smoking" )
		{
			continue;
		}
		
		if ( !RaySphereIntersect( start, end, nade.origin, rad ) )
		{
			continue;
		}
		
		return false;
	}
	
	return true;
}

/*
	Returns the cone dot (like fov, or distance from the center of our screen).
*/
getConeDot( to, from, dir )
{
	dirToTarget = vectornormalize( to - from );
	forward = anglestoforward( dir );
	return vectordot( dirToTarget, forward );
}

/*
	Use the forward vector already computed for this scan.
*/
getConeDotForward( to, from, forward )
{
	return vectordot( vectornormalize( to - from ), forward );
}

/*
	Returns the distance squared in a 2d space
*/
distancesquared2D( to, from )
{
	to = ( to[ 0 ], to[ 1 ], 0 );
	from = ( from[ 0 ], from[ 1 ], 0 );
	
	return distancesquared( to, from );
}

/*
	Rounds to the nearest whole number.
*/
Round( x )
{
	y = int( x );
	
	if ( abs( x ) - abs( y ) > 0.5 )
	{
		if ( x < 0 )
		{
			return y - 1;
		}
		else
		{
			return y + 1;
		}
	}
	else
	{
		return y;
	}
}

/*
	converts a string into a float
*/
float_old( num )
{
	setdvar( "temp_dvar_bot_util", num );
	
	return getdvarfloat( "temp_dvar_bot_util" );
}

/*
	If the string starts with
*/
isStrStart( string1, subStr )
{
	return ( getsubstr( string1, 0, subStr.size ) == subStr );
}

/*
	Parses tokens into a waypoint obj
*/
parseTokensIntoWaypoint( tokens )
{
	waypoint = spawnstruct();
	
	orgStr = tokens[ 0 ];
	orgToks = strtok( orgStr, " " );
	waypoint.origin = ( float_old( orgToks[ 0 ] ), float_old( orgToks[ 1 ] ), float_old( orgToks[ 2 ] ) );
	
	childStr = tokens[ 1 ];
	childToks = strtok( childStr, " " );
	waypoint.children = [];
	
	for ( j = 0; j < childToks.size; j++ )
	{
		waypoint.children[ j ] = int( childToks[ j ] );
	}
	
	type = tokens[ 2 ];
	waypoint.type = type;
	
	anglesStr = tokens[ 3 ];
	
	if ( isdefined( anglesStr ) && anglesStr != "" )
	{
		anglesToks = strtok( anglesStr, " " );
		
		if ( anglesToks.size >= 3 )
		{
			waypoint.angles = ( float_old( anglesToks[ 0 ] ), float_old( anglesToks[ 1 ] ), float_old( anglesToks[ 2 ] ) );
		}
	}
	
	javStr = tokens[ 4 ];
	
	if ( isdefined( javStr ) && javStr != "" )
	{
		javToks = strtok( javStr, " " );
		
		if ( javToks.size >= 3 )
		{
			waypoint.jav_point = ( float_old( javToks[ 0 ] ), float_old( javToks[ 1 ] ), float_old( javToks[ 2 ] ) );
		}
	}
	
	return waypoint;
}

/*
	Function to extract lines from a file specified by 'filename' and store them in a result structure.
*/
getWaypointLinesFromFile( filename )
{
	// Create a structure to store the result, including an array to hold individual lines.
	result = spawnstruct();
	result.lines = [];
	
	// Read the entire content of the file into the 'waypointStr' variable.
	// Note: max string length in GSC is 65535.
	waypointStr = BotBuiltinFileRead( filename );
	
	// If the file is empty or not defined, return the empty result structure.
	if ( !isdefined( waypointStr ) )
	{
		return result;
	}
	
	// Variables to track the current line's character count and starting position.
	linecount = 0;
	linestart = 0;
	
	// Iterate through each character in the 'waypointStr'.
	for ( i = 0; i < waypointStr.size; i++ )
	{
		// Check for newline characters '\n' or '\r'.
		if ( waypointStr[ i ] == "\n" || waypointStr[ i ] == "\r" )
		{
			// Extract the current line using 'getsubstr' and store it in the result array.
			result.lines[ result.lines.size ] = getsubstr( waypointStr, linestart, linestart + linecount );
			
			// If the newline is '\r\n', skip the next character.
			if ( waypointStr[ i ] == "\r" && i < waypointStr.size - 1 && waypointStr[ i + 1 ] == "\n" )
			{
				i++;
			}
			
			// Reset linecount and update linestart for the next line.
			linecount = 0;
			linestart = i + 1;
			continue;
		}
		
		// Increment linecount for the current line.
		linecount++;
	}
	
	// Store the last line (or the only line if there are no newline characters) in the result array.
	result.lines[ result.lines.size ] = getsubstr( waypointStr, linestart, linestart + linecount );
	
	// Return the result structure containing the array of extracted lines.
	return result;
}

/*
	Loads waypoints from file
*/
readWpsFromFile( mapname )
{
	waypoints = [];
	filename = "waypoints/" + mapname + "_wp.csv";
	
	if ( !BotBuiltinFileExists( filename ) )
	{
		return waypoints;
	}
	
	res = getWaypointLinesFromFile( filename );
	
	if ( !res.lines.size )
	{
		return waypoints;
	}
	
	BotBuiltinPrintConsole( "Attempting to read waypoints from " + filename );
	
	waypointCount = int( res.lines[ 0 ] );
	
	for ( i = 1; i <= waypointCount; i++ )
	{
		tokens = strtok( res.lines[ i ], "," );
		
		waypoint = parseTokensIntoWaypoint( tokens );
		
		waypoints[ i - 1 ] = waypoint;
	}
	
	return waypoints;
	
	return [];
}

/*
	Loads the waypoints. Populating everything needed for the waypoints.
*/
load_waypoints()
{
	level.waypointusage = [];
	level.waypointusage[ "allies" ] = [];
	level.waypointusage[ "axis" ] = [];
	
	if ( !isdefined( level.waypoints ) )
	{
		level.waypoints = [];
	}
	
	mapname = getdvar( "mapname" );
	
	wps = readWpsFromFile( mapname );
	
	if ( wps.size )
	{
		level.waypoints = wps;
		BotBuiltinPrintConsole( "Loaded " + wps.size + " waypoints from csv." );
	}
	else
	{
		switch ( mapname )
		{
			default:
				maps\mp\bots\waypoints\_custom_map::main( mapname );
				break;
		}
		
		if ( level.waypoints.size )
		{
			BotBuiltinPrintConsole( "Loaded " + level.waypoints.size + " waypoints from script." );
		}
	}
	
	if ( !level.waypoints.size )
	{
		BotBuiltinPrintConsole( "No waypoints loaded!" );
	}
	
	for ( i = level.waypoints.size - 1; i >= 0; i-- )
	{
		if ( !isdefined( level.waypoints[ i ].children ) || !isdefined( level.waypoints[ i ].children.size ) )
		{
			level.waypoints[ i ].children = [];
		}
		
		if ( !isdefined( level.waypoints[ i ].origin ) )
		{
			level.waypoints[ i ].origin = ( 0, 0, 0 );
		}
		
		if ( !isdefined( level.waypoints[ i ].type ) )
		{
			level.waypoints[ i ].type = "crouch";
		}
	}
}

/*
	Is bot near any of the given waypoints
*/
nearAnyOfWaypoints( dist, waypoints )
{
	dist *= dist;
	
	for ( i = 0; i < waypoints.size; i++ )
	{
		waypoint = level.waypoints[ waypoints[ i ] ];
		
		if ( distancesquared( waypoint.origin, self.origin ) > dist )
		{
			continue;
		}
		
		return true;
	}
	
	return false;
}

/*
	Returns the waypoints that are near
*/
waypointsNear( waypoints, dist )
{
	dist *= dist;
	
	answer = [];
	
	for ( i = 0; i < waypoints.size; i++ )
	{
		wp = level.waypoints[ waypoints[ i ] ];
		
		if ( distancesquared( wp.origin, self.origin ) > dist )
		{
			continue;
		}
		
		answer[ answer.size ] = waypoints[ i ];
	}
	
	return answer;
}

/*
	Returns nearest waypoint of waypoints
*/
getNearestWaypointOfWaypoints( waypoints )
{
	answer = undefined;
	closestDist = 2147483647;
	
	for ( i = 0; i < waypoints.size; i++ )
	{
		waypoint = level.waypoints[ waypoints[ i ] ];
		thisDist = distancesquared( self.origin, waypoint.origin );
		
		if ( isdefined( answer ) && thisDist > closestDist )
		{
			continue;
		}
		
		answer = waypoints[ i ];
		closestDist = thisDist;
	}
	
	return answer;
}

/*
	Returns all waypoints of type
*/
getWaypointsOfType( type )
{
	answer = [];
	
	for ( i = level.waypoints.size - 1; i >= 0; i-- )
	{
		wp = level.waypoints[ i ];
		
		if ( type == "camp" )
		{
			if ( wp.type != "crouch" )
			{
				continue;
			}
			
			if ( wp.children.size != 1 )
			{
				continue;
			}
		}
		else if ( type != wp.type )
		{
			continue;
		}
		
		answer[ answer.size ] = i;
	}
	
	return answer;
}

/*
	Returns the waypoint for index
*/
getWaypointForIndex( i )
{
	if ( !isdefined( i ) )
	{
		return undefined;
	}
	
	return level.waypoints[ i ];
}

/*
	Returns the friendly user name for a given map's codename
*/
getMapName( mapname )
{
	switch ( mapname )
	{
		case "mp_dome":
			return "Dome";
			
		default:
			return mapname;
	}
}

/*
	Returns a good amount of players.
*/
getGoodMapAmount()
{
	switch ( getdvar( "mapname" ) )
	{
		case "mp_dome":
			if ( level.teambased )
			{
				return 8;
			}
			else
			{
				return 5;
			}
			
		default:
			return 2;
	}
}

/*
	Matches a num to a char
*/
keyCodeToString( a )
{
	b = "";
	
	switch ( a )
	{
		case 0:
			b = "a";
			break;
			
		case 1:
			b = "b";
			break;
			
		case 2:
			b = "c";
			break;
			
		case 3:
			b = "d";
			break;
			
		case 4:
			b = "e";
			break;
			
		case 5:
			b = "f";
			break;
			
		case 6:
			b = "g";
			break;
			
		case 7:
			b = "h";
			break;
			
		case 8:
			b = "i";
			break;
			
		case 9:
			b = "j";
			break;
			
		case 10:
			b = "k";
			break;
			
		case 11:
			b = "l";
			break;
			
		case 12:
			b = "m";
			break;
			
		case 13:
			b = "n";
			break;
			
		case 14:
			b = "o";
			break;
			
		case 15:
			b = "p";
			break;
			
		case 16:
			b = "q";
			break;
			
		case 17:
			b = "r";
			break;
			
		case 18:
			b = "s";
			break;
			
		case 19:
			b = "t";
			break;
			
		case 20:
			b = "u";
			break;
			
		case 21:
			b = "v";
			break;
			
		case 22:
			b = "w";
			break;
			
		case 23:
			b = "x";
			break;
			
		case 24:
			b = "y";
			break;
			
		case 25:
			b = "z";
			break;
			
		case 26:
			b = ".";
			break;
			
		case 27:
			b = " ";
			break;
	}
	
	return b;
}

/*
	Returns an array of all the bots in the game.
*/
getBotArray()
{
	result = [];
	playercount = level.players.size;
	
	for ( i = 0; i < playercount; i++ )
	{
		player = level.players[ i ];
		
		if ( !player is_bot() )
		{
			continue;
		}
		
		result[ result.size ] = player;
	}
	
	return result;
}

/*
	We return a balanced KDTree from the waypoints.
*/
WaypointsToKDTree()
{
	kdTree = KDTree();
	
	kdTree _WaypointsToKDTree( level.waypoints, 0 );
	
	return kdTree;
}

/*
	Recurive function. We construct a balanced KD tree by sorting the waypoints using heap sort.
*/
_WaypointsToKDTree( waypoints, dem )
{
	if ( !waypoints.size )
	{
		return;
	}
	
	callbacksort = undefined;
	
	switch ( dem )
	{
		case 0:
			callbacksort = ::HeapSortCoordX;
			break;
			
		case 1:
			callbacksort = ::HeapSortCoordY;
			break;
			
		case 2:
			callbacksort = ::HeapSortCoordZ;
			break;
	}
	
	heap = NewHeap( callbacksort );
	
	for ( i = 0; i < waypoints.size; i++ )
	{
		heap HeapInsert( waypoints[ i ] );
	}
	
	sorted = [];
	
	while ( heap.data.size )
	{
		sorted[ sorted.size ] = heap.data[ 0 ];
		heap HeapRemove();
	}
	
	median = int( sorted.size / 2 ); // use divide and conq
	
	left = [];
	right = [];
	
	for ( i = 0; i < sorted.size; i++ )
	{
		if ( i < median )
		{
			right[ right.size ] = sorted[ i ];
		}
		else if ( i > median )
		{
			left[ left.size ] = sorted[ i ];
		}
	}
	
	self KDTreeInsert( sorted[ median ] );
	
	_WaypointsToKDTree( left, ( dem + 1 ) % 3 );
	
	_WaypointsToKDTree( right, ( dem + 1 ) % 3 );
}

/*
	Returns a new list.
*/
List()
{
	list = spawnstruct();
	list.count = 0;
	list.data = [];
	
	return list;
}

/*
	Adds a new thing to the list.
*/
ListAdd( thing )
{
	self.data[ self.count ] = thing;
	
	self.count++;
}

/*
	Adds to the start of the list.
*/
ListAddFirst( thing )
{
	for ( i = self.count - 1; i >= 0; i-- )
	{
		self.data[ i + 1 ] = self.data[ i ];
	}
	
	self.data[ 0 ] = thing;
	self.count++;
}

/*
	Removes the thing from the list.
*/
ListRemove( thing )
{
	for ( i = 0; i < self.count; i++ )
	{
		if ( self.data[ i ] == thing )
		{
			while ( i < self.count - 1 )
			{
				self.data[ i ] = self.data[ i + 1 ];
				i++;
			}
			
			self.data[ i ] = undefined;
			self.count--;
			break;
		}
	}
}

/*
	Returns a new KDTree.
*/
KDTree()
{
	kdTree = spawnstruct();
	kdTree.root = undefined;
	kdTree.count = 0;
	
	return kdTree;
}

/*
	Called on a KDTree. Will insert the object into the KDTree.
*/
KDTreeInsert( data ) // as long as what you insert has a .origin attru, it will work.
{
	self.root = self _KDTreeInsert( self.root, data, 0, -2147483647, -2147483647, -2147483647, 2147483647, 2147483647, 2147483647 );
}

/*
	Recurive function that insert the object into the KDTree.
*/
_KDTreeInsert( node, data, dem, x0, y0, z0, x1, y1, z1 )
{
	if ( !isdefined( node ) )
	{
		r = spawnstruct();
		r.data = data;
		r.left = undefined;
		r.right = undefined;
		r.x0 = x0;
		r.x1 = x1;
		r.y0 = y0;
		r.y1 = y1;
		r.z0 = z0;
		r.z1 = z1;
		
		self.count++;
		
		return r;
	}
	
	switch ( dem )
	{
		case 0:
			if ( data.origin[ 0 ] < node.data.origin[ 0 ] )
			{
				node.left = self _KDTreeInsert( node.left, data, 1, x0, y0, z0, node.data.origin[ 0 ], y1, z1 );
			}
			else
			{
				node.right = self _KDTreeInsert( node.right, data, 1, node.data.origin[ 0 ], y0, z0, x1, y1, z1 );
			}
			
			break;
			
		case 1:
			if ( data.origin[ 1 ] < node.data.origin[ 1 ] )
			{
				node.left = self _KDTreeInsert( node.left, data, 2, x0, y0, z0, x1, node.data.origin[ 1 ], z1 );
			}
			else
			{
				node.right = self _KDTreeInsert( node.right, data, 2, x0, node.data.origin[ 1 ], z0, x1, y1, z1 );
			}
			
			break;
			
		case 2:
			if ( data.origin[ 2 ] < node.data.origin[ 2 ] )
			{
				node.left = self _KDTreeInsert( node.left, data, 0, x0, y0, z0, x1, y1, node.data.origin[ 2 ] );
			}
			else
			{
				node.right = self _KDTreeInsert( node.right, data, 0, x0, y0, node.data.origin[ 2 ], x1, y1, z1 );
			}
			
			break;
	}
	
	return node;
}

/*
	Called on a KDTree, will return the nearest object to the given origin.
*/
KDTreeNearest( origin )
{
	if ( !isdefined( self.root ) )
	{
		return undefined;
	}
	
	return self _KDTreeNearest( self.root, origin, self.root.data, distancesquared( self.root.data.origin, origin ), 0 );
}

/*
	Recurive function that will retrieve the closest object to the query.
*/
_KDTreeNearest( node, point, closest, closestdist, dem )
{
	if ( !isdefined( node ) )
	{
		return closest;
	}
	
	thisDis = distancesquared( node.data.origin, point );
	
	if ( thisDis < closestdist )
	{
		closestdist = thisDis;
		closest = node.data;
	}
	
	if ( node Rectdistancesquared( point ) < closestdist )
	{
		near = node.left;
		far = node.right;
		
		if ( point[ dem ] > node.data.origin[ dem ] )
		{
			near = node.right;
			far = node.left;
		}
		
		closest = self _KDTreeNearest( near, point, closest, closestdist, ( dem + 1 ) % 3 );
		
		closest = self _KDTreeNearest( far, point, closest, distancesquared( closest.origin, point ), ( dem + 1 ) % 3 );
	}
	
	return closest;
}

/*
	Called on a rectangle, returns the distance from origin to the rectangle.
*/
Rectdistancesquared( origin )
{
	dx = 0;
	dy = 0;
	dz = 0;
	
	if ( origin[ 0 ] < self.x0 )
	{
		dx = origin[ 0 ] - self.x0;
	}
	else if ( origin[ 0 ] > self.x1 )
	{
		dx = origin[ 0 ] - self.x1;
	}
	
	if ( origin[ 1 ] < self.y0 )
	{
		dy = origin[ 1 ] - self.y0;
	}
	else if ( origin[ 1 ] > self.y1 )
	{
		dy = origin[ 1 ] - self.y1;
	}
	
	
	if ( origin[ 2 ] < self.z0 )
	{
		dz = origin[ 2 ] - self.z0;
	}
	else if ( origin[ 2 ] > self.z1 )
	{
		dz = origin[ 2 ] - self.z1;
	}
	
	return dx * dx + dy * dy + dz * dz;
}

/*
	Does the extra check when adding bots
*/
doExtraCheck()
{
	checkTheBots();
}

/*
	A heap invarient comparitor, used for objects, objects with a higher X coord will be first in the heap.
*/
HeapSortCoordX( item, item2 )
{
	return item.origin[ 0 ] > item2.origin[ 0 ];
}

/*
	A heap invarient comparitor, used for objects, objects with a higher Y coord will be first in the heap.
*/
HeapSortCoordY( item, item2 )
{
	return item.origin[ 1 ] > item2.origin[ 1 ];
}

/*
	A heap invarient comparitor, used for objects, objects with a higher Z coord will be first in the heap.
*/
HeapSortCoordZ( item, item2 )
{
	return item.origin[ 2 ] > item2.origin[ 2 ];
}

/*
	A heap invarient comparitor, used for numbers, numbers with the highest number will be first in the heap.
*/
Heap( item, item2 )
{
	return item > item2;
}

/*
	A heap invarient comparitor, used for numbers, numbers with the lowest number will be first in the heap.
*/
ReverseHeap( item, item2 )
{
	return item < item2;
}

/*
	A heap invarient comparitor, used for traces. Wanting the trace with the largest length first in the heap.
*/
HeapTraceFraction( item, item2 )
{
	return item[ "fraction" ] > item2[ "fraction" ];
}

/*
	Returns a new heap.
*/
NewHeap( compare )
{
	heap_node = spawnstruct();
	heap_node.data = [];
	heap_node.compare = compare;
	
	return heap_node;
}

/*
	Inserts the item into the heap. Called on a heap.
*/
HeapInsert( item )
{
	insert = self.data.size;
	self.data[ insert ] = item;
	
	current = insert + 1;
	
	while ( current > 1 )
	{
		last = current;
		current = int( current / 2 );
		
		if ( ![[ self.compare ]]( item, self.data[ current - 1 ] ) )
		{
			break;
		}
		
		self.data[ last - 1 ] = self.data[ current - 1 ];
		self.data[ current - 1 ] = item;
	}
}

/*
	Helper function to determine what is the next child of the bst.
*/
_HeapNextChild( node, hsize )
{
	left = node * 2;
	right = left + 1;
	
	if ( left > hsize )
	{
		return -1;
	}
	
	if ( right > hsize )
	{
		return left;
	}
	
	if ( [[ self.compare ]]( self.data[ left - 1 ], self.data[ right - 1 ] ) )
	{
		return left;
	}
	else
	{
		return right;
	}
}

/*
	Removes an item from the heap. Called on a heap.
*/
HeapRemove()
{
	remove = self.data.size;
	
	if ( !remove )
	{
		return remove;
	}
	
	move = self.data[ remove - 1 ];
	self.data[ 0 ] = move;
	self.data[ remove - 1 ] = undefined;
	remove--;
	
	if ( !remove )
	{
		return remove;
	}
	
	last = 1;
	next = self _HeapNextChild( 1, remove );
	
	while ( next != -1 )
	{
		if ( [[ self.compare ]]( move, self.data[ next - 1 ] ) )
		{
			break;
		}
		
		self.data[ last - 1 ] = self.data[ next - 1 ];
		self.data[ next - 1 ] = move;
		
		last = next;
		next = self _HeapNextChild( next, remove );
	}
	
	return remove;
}

/*
	A heap invarient comparitor, used for the astar's nodes, wanting the node with the lowest f to be first in the heap.
*/
ReverseHeapAStar( item, item2 )
{
	return item.f < item2.f;
}

/*
	Removes the waypoint usage
*/
RemoveWaypointUsage( wp, team )
{
	if ( !isdefined( level.waypointusage ) )
	{
		return;
	}
	
	wpstr = wp + "";
	
	if ( !isdefined( level.waypointusage[ team ][ wpstr ] ) )
	{
		return;
	}
	
	level.waypointusage[ team ][ wpstr ]--;
	
	if ( level.waypointusage[ team ][ wpstr ] <= 0 )
	{
		level.waypointusage[ team ][ wpstr ] = undefined;
	}
}

/*
	Will linearly search for the nearest waypoint to pos that has a direct line of sight.
*/
GetNearestWaypointWithSight( pos )
{
	candidate = undefined;
	dist = 2147483647;
	
	for ( i = level.waypoints.size - 1; i >= 0; i-- )
	{
		curdis = distancesquared( level.waypoints[ i ].origin, pos );
		
		if ( curdis > dist )
		{
			continue;
		}
		
		if ( !bullettracepassed( pos + ( 0, 0, 15 ), level.waypoints[ i ].origin + ( 0, 0, 15 ), false, undefined ) )
		{
			continue;
		}
		
		dist = curdis;
		candidate = i;
	}
	
	return candidate;
}

/*
	Will linearly search for the nearest waypoint
*/
getNearestWaypoint( pos )
{
	candidate = undefined;
	dist = 2147483647;
	
	for ( i = level.waypoints.size - 1; i >= 0; i-- )
	{
		curdis = distancesquared( level.waypoints[ i ].origin, pos );
		
		if ( curdis > dist )
		{
			continue;
		}
		
		dist = curdis;
		candidate = i;
	}
	
	return candidate;
}

/*
	Modified Pezbot astar search.
	This makes use of sets for quick look up and a heap for a priority queue instead of simple lists which require to linearly search for elements everytime.
	It is also modified to make paths with bots already on more expensive and will try a less congested path first. Thus spliting up the bots onto more paths instead of just one (the smallest).
*/
AStarSearch( start, goal, team, greedy_path )
{
	open = NewHeap( ::ReverseHeapAStar ); // heap
	openset = []; // set for quick lookup
	closed = []; // set for quick lookup
	
	
	startWp = getNearestWaypoint( start );
	
	if ( !isdefined( startWp ) )
	{
		return [];
	}
	
	_startwp = undefined;
	
	if ( !bullettracepassed( start + ( 0, 0, 15 ), level.waypoints[ startWp ].origin + ( 0, 0, 15 ), false, undefined ) )
	{
		_startwp = GetNearestWaypointWithSight( start );
	}
	
	if ( isdefined( _startwp ) )
	{
		startWp = _startwp;
	}
	
	
	goalWp = getNearestWaypoint( goal );
	
	if ( !isdefined( goalWp ) )
	{
		return [];
	}
	
	_goalwp = undefined;
	
	if ( !bullettracepassed( goal + ( 0, 0, 15 ), level.waypoints[ goalWp ].origin + ( 0, 0, 15 ), false, undefined ) )
	{
		_goalwp = GetNearestWaypointWithSight( goal );
	}
	
	if ( isdefined( _goalwp ) )
	{
		goalWp = _goalwp;
	}
	
	
	node = spawnstruct();
	node.g = 0; // path dist so far
	node.h = distancesquared( level.waypoints[ startWp ].origin, level.waypoints[ goalWp ].origin ); // herustic, distance to goal for path finding
	node.f = node.h + node.g; // combine path dist and heru, use reverse heap to sort the priority queue by this attru
	node.index = startWp;
	node.parent = undefined; // we are start, so we have no parent
	
	// push node onto queue
	openset[ node.index + "" ] = node;
	open HeapInsert( node );
	
	// while the queue is not empty
	while ( open.data.size )
	{
		// pop bestnode from queue
		bestNode = open.data[ 0 ];
		open HeapRemove();
		bestNodeStr = bestNode.index + "";
		openset[ bestNodeStr ] = undefined;
		wp = level.waypoints[ bestNode.index ];
		
		// check if we made it to the goal
		if ( bestNode.index == goalWp )
		{
			path = [];
			
			while ( isdefined( bestNode ) )
			{
				bestNodeStr = bestNode.index + "";
				
				if ( isdefined( team ) && isdefined( level.waypointusage ) )
				{
					if ( !isdefined( level.waypointusage[ team ][ bestNodeStr ] ) )
					{
						level.waypointusage[ team ][ bestNodeStr ] = 0;
					}
					
					level.waypointusage[ team ][ bestNodeStr ]++;
				}
				
				// construct path
				path[ path.size ] = bestNode.index;
				
				bestNode = bestNode.parent;
			}
			
			return path;
		}
		
		// for each child of bestnode
		for ( i = wp.children.size - 1; i >= 0; i-- )
		{
			child = wp.children[ i ];
			childStr = child + "";
			childWp = level.waypoints[ child ];
			
			penalty = 1;
			
			if ( !greedy_path && isdefined( team ) && isdefined( level.waypointusage ) )
			{
				temppen = 1;
				
				if ( isdefined( level.waypointusage[ team ][ childStr ] ) )
				{
					temppen = level.waypointusage[ team ][ childStr ]; // consider how many bots are taking this path
				}
				
				if ( temppen > 1 )
				{
					penalty = temppen;
				}
			}
			
			// have certain types of nodes more expensive
			if ( childWp.type == "climb" || childWp.type == "prone" )
			{
				penalty += 4;
			}
			
			// calc the total path we have took
			newg = bestNode.g + distancesquared( wp.origin, childWp.origin ) * penalty; // bots on same team's path are more expensive
			
			// check if this child is in open or close with a g value less than newg
			inopen = isdefined( openset[ childStr ] );
			
			if ( inopen && openset[ childStr ].g <= newg )
			{
				continue;
			}
			
			inclosed = isdefined( closed[ childStr ] );
			
			if ( inclosed && closed[ childStr ].g <= newg )
			{
				continue;
			}
			
			node = undefined;
			
			if ( inopen )
			{
				node = openset[ childStr ];
			}
			else if ( inclosed )
			{
				node = closed[ childStr ];
			}
			else
			{
				node = spawnstruct();
			}
			
			node.parent = bestNode;
			node.g = newg;
			node.h = distancesquared( childWp.origin, level.waypoints[ goalWp ].origin );
			node.f = node.g + node.h;
			node.index = child;
			
			// check if in closed, remove it
			if ( inclosed )
			{
				closed[ childStr ] = undefined;
			}
			
			// check if not in open, add it
			if ( !inopen )
			{
				open HeapInsert( node );
				openset[ childStr ] = node;
			}
		}
		
		// done with children, push onto closed
		closed[ bestNodeStr ] = bestNode;
	}
	
	return [];
}

/*
	Taken from t5 gsc.
	Returns an array of number's average.
*/
array_average( array )
{
	assert( array.size > 0 );
	total = 0;
	
	for ( i = 0; i < array.size; i++ )
	{
		total += array[ i ];
	}
	
	return ( total / array.size );
}

/*
	Taken from t5 gsc.
	Returns an array of number's standard deviation.
*/
array_std_deviation( array, mean )
{
	assert( array.size > 0 );
	tmp = [];
	
	for ( i = 0; i < array.size; i++ )
	{
		tmp[ i ] = ( array[ i ] - mean ) * ( array[ i ] - mean );
	}
	
	total = 0;
	
	for ( i = 0; i < tmp.size; i++ )
	{
		total = total + tmp[ i ];
	}
	
	return sqrt( total / array.size );
}

/*
	Taken from t5 gsc.
	Will produce a random number between lower_bound and upper_bound but with a bell curve distribution (more likely to be close to the mean).
*/
random_normal_distribution( mean, std_deviation, lower_bound, upper_bound )
{
	x1 = 0;
	x2 = 0;
	w = 1;
	y1 = 0;
	
	while ( w >= 1 )
	{
		x1 = 2 * randomfloatrange( 0, 1 ) - 1;
		x2 = 2 * randomfloatrange( 0, 1 ) - 1;
		w = x1 * x1 + x2 * x2;
	}
	
	w = sqrt( ( -2.0 * log( w ) ) / w );
	y1 = x1 * w;
	number = mean + y1 * std_deviation;
	
	if ( isdefined( lower_bound ) && number < lower_bound )
	{
		number = lower_bound;
	}
	
	if ( isdefined( upper_bound ) && number > upper_bound )
	{
		number = upper_bound;
	}
	
	return ( number );
}

/*
	Patches the plant sites so it exposes the defuseObject
*/
onUsePlantObjectFix( player )
{
	if ( !maps\mp\gametypes\_gameobjects::isfriendlyteam( player.pers[ "team" ] ) )
	{
		level thread bombPlantedFix( self, player );
		
		for ( i = 0; i < level.bombzones.size; i++ )
		{
			if ( level.bombzones[ i ] == self )
			{
				continue;
			}
			
			level.bombzones[ i ] maps\mp\gametypes\_gameobjects::disableobject();
		}
		
		player playsound( "mp_bomb_plant" );
		player notify( "bomb_planted" );
		player notify( "objective", "plant" );
		player maps\mp\_utility::incpersstat( "plants", 1 );
		player maps\mp\gametypes\_persistence::statsetchild( "round", "plants", player.pers[ "plants" ] );
		
		if ( isdefined( level.sd_loadout ) && isdefined( level.sd_loadout[ player.team ] ) )
		{
			player thread maps\mp\gametypes\sd::removebombcarrierclass();
		}
		
		maps\mp\_utility::leaderdialog( "bomb_planted" );
		level thread maps\mp\_utility::teamplayercardsplash( "callout_bombplanted", player );
		level.bombowner = player;
		player thread maps\mp\gametypes\_hud_message::splashnotify( "plant", maps\mp\gametypes\_rank::getscoreinfovalue( "plant" ) );
		player thread maps\mp\gametypes\_rank::giverankxp( "plant" );
		player.bombplantedtime = gettime();
		maps\mp\gametypes\_gamescore::giveplayerscore( "plant", player );
		player thread maps\mp\_matchdata::loggameevent( "plant", player.origin );
	}
}

/*
	Patches the plant sites so it exposes the defuseObject
*/
bombPlantedFix( var_0, var_1 )
{
	maps\mp\gametypes\_gamelogic::pausetimer();
	level.bombplanted = 1;
	var_0.visuals[ 0 ] thread maps\mp\gametypes\_gamelogic::playtickingsound();
	level.tickingobject = var_0.visuals[ 0 ];
	level.timelimitoverride = 1;
	setgameendtime( int( gettime() + level.bombtimer * 1000 ) );
	setdvar( "ui_bomb_timer", 1 );
	
	if ( !level.multibomb )
	{
		level.sdbomb maps\mp\gametypes\_gameobjects::allowcarry( "none" );
		level.sdbomb maps\mp\gametypes\_gameobjects::setvisibleteam( "none" );
		level.sdbomb maps\mp\gametypes\_gameobjects::setdropped();
		level.sdbombmodel = level.sdbomb.visuals[ 0 ];
	}
	else
	{
		for ( var_2 = 0; var_2 < level.players.size; var_2++ )
		{
			if ( isdefined( level.players[ var_2 ].carryicon ) )
			{
				level.players[ var_2 ].carryicon maps\mp\gametypes\_hud_util::destroyelem();
			}
		}
		
		var_3 = bullettrace( var_1.origin + ( 0, 0, 20 ), var_1.origin - ( 0, 0, 2000 ), 0, var_1 );
		var_4 = randomfloat( 360 );
		var_5 = ( cos( var_4 ), sin( var_4 ), 0 );
		var_5 = vectornormalize( var_5 - var_3[ "normal" ] * vectordot( var_5, var_3[ "normal" ] ) );
		var_6 = vectortoangles( var_5 );
		level.sdbombmodel = spawn( "script_model", var_3[ "position" ] );
		level.sdbombmodel.angles = var_6;
		level.sdbombmodel setmodel( "prop_suitcase_bomb" );
	}
	
	var_0 maps\mp\gametypes\_gameobjects::allowuse( "none" );
	var_0 maps\mp\gametypes\_gameobjects::setvisibleteam( "none" );
	var_7 = var_0 maps\mp\gametypes\_gameobjects::getlabel();
	var_8 = var_0.bombdefusetrig;
	var_8.origin = level.sdbombmodel.origin;
	var_9 = [];
	defuseObject = maps\mp\gametypes\_gameobjects::createuseobject( game[ "defenders" ], var_8, var_9, ( 0, 0, 32 ) );
	defuseObject maps\mp\gametypes\_gameobjects::allowuse( "friendly" );
	defuseObject maps\mp\gametypes\_gameobjects::setusetime( level.defusetime );
	defuseObject maps\mp\gametypes\_gameobjects::setusetext( &"MP_DEFUSING_EXPLOSIVE" );
	defuseObject maps\mp\gametypes\_gameobjects::setusehinttext( &"PLATFORM_HOLD_TO_DEFUSE_EXPLOSIVES" );
	defuseObject maps\mp\gametypes\_gameobjects::setvisibleteam( "any" );
	defuseObject maps\mp\gametypes\_gameobjects::set2dicon( "friendly", "waypoint_defuse" + var_7 );
	defuseObject maps\mp\gametypes\_gameobjects::set2dicon( "enemy", "waypoint_defend" + var_7 );
	defuseObject maps\mp\gametypes\_gameobjects::set3dicon( "friendly", "waypoint_defuse" + var_7 );
	defuseObject maps\mp\gametypes\_gameobjects::set3dicon( "enemy", "waypoint_defend" + var_7 );
	defuseObject.label = var_7;
	defuseObject.onbeginuse = maps\mp\gametypes\sd::onbeginuse;
	defuseObject.onenduse = maps\mp\gametypes\sd::onenduse;
	defuseObject.onuse = maps\mp\gametypes\sd::onusedefuseobject;
	defuseObject.useweapon = "briefcase_bomb_defuse_mp";
	
	level.defuseobject = defuseObject;
	
	maps\mp\gametypes\sd::bombtimerwait();
	setdvar( "ui_bomb_timer", 0 );
	var_0.visuals[ 0 ] maps\mp\gametypes\_gamelogic::stoptickingsound();
	
	if ( level.gameended || level.bombdefused )
	{
		return;
	}
	
	level.bombexploded = 1;
	var_11 = level.sdbombmodel.origin;
	level.sdbombmodel hide();
	
	if ( isdefined( var_1 ) )
	{
		var_0.visuals[ 0 ] radiusdamage( var_11, 512, 200, 20, var_1, "MOD_EXPLOSIVE", "bomb_site_mp" );
		var_1 maps\mp\_utility::incpersstat( "destructions", 1 );
		var_1 maps\mp\gametypes\_persistence::statsetchild( "round", "destructions", var_1.pers[ "destructions" ] );
	}
	else
	{
		var_0.visuals[ 0 ] radiusdamage( var_11, 512, 200, 20, undefined, "MOD_EXPLOSIVE", "bomb_site_mp" );
	}
	
	var_12 = randomfloat( 360 );
	var_13 = spawnfx( level._effect[ "bombexplosion" ], var_11 + ( 0, 0, 50 ), ( 0, 0, 1 ), ( cos( var_12 ), sin( var_12 ), 0 ) );
	triggerfx( var_13 );
	playrumbleonposition( "grenade_rumble", var_11 );
	earthquake( 0.75, 2.0, var_11, 2000 );
	thread maps\mp\_utility::playsoundinspace( "exp_suitcase_bomb_main", var_11 );
	
	if ( isdefined( var_0.exploderindex ) )
	{
		common_scripts\utility::exploder( var_0.exploderindex );
	}
	
	for ( var_2 = 0; var_2 < level.bombzones.size; var_2++ )
	{
		level.bombzones[ var_2 ] maps\mp\gametypes\_gameobjects::disableobject();
	}
	
	defuseObject maps\mp\gametypes\_gameobjects::disableobject();
	setgameendtime( 0 );
	wait 3;
	maps\mp\gametypes\sd::sd_endgame( game[ "attackers" ], game[ "strings" ][ "target_destroyed" ] );
}

/*
	Patches giveLoadout so that it doesn't use IsItemUnlocked
*/
botGiveLoadout( team, class, allowCopycat, setPrimarySpawnWeapon ) // setPrimarySpawnWeapon only when called during spawn
{
	self endon( "death" );
	
	self takeallweapons();
	self.changingweapon = undefined;
	teamName = "none";
	
	if ( !isdefined( setPrimarySpawnWeapon ) )
	{
		setPrimarySpawnWeapon = true;
	}
	
	primaryIndex = 0;
	
	// initialize specialty array
	self.specialty = [];
	
	if ( !isdefined( allowCopycat ) )
	{
		allowCopycat = true;
	}
	
	primaryWeapon = undefined;
	var_7 = 0;
	
	//	set in game mode custom class
	loadoutKillstreak1 = undefined;
	loadoutKillstreak2 = undefined;
	loadoutKillstreak3 = undefined;
	
	if ( issubstr( class, "axis" ) )
	{
		teamName = "axis";
	}
	else if ( issubstr( class, "allies" ) )
	{
		teamName = "allies";
	}
	
	clonedLoadout = [];
	
	if ( isdefined( self.pers[ "copyCatLoadout" ] ) && self.pers[ "copyCatLoadout" ][ "inUse" ] && allowCopycat )
	{
		self maps\mp\gametypes\_class::setclass( "copycat" );
		self.class_num = maps\mp\gametypes\_class::getclassindex( "copycat" );
		clonedLoadout = self.pers[ "copyCatLoadout" ];
		loadoutPrimary = clonedLoadout[ "loadoutPrimary" ];
		loadoutPrimaryAttachment = clonedLoadout[ "loadoutPrimaryAttachment" ];
		loadoutPrimaryAttachment2 = clonedLoadout[ "loadoutPrimaryAttachment2" ];
		loadoutPrimaryBuff = clonedLoadout[ "loadoutPrimaryBuff" ];
		loadoutPrimaryCamo = clonedLoadout[ "loadoutPrimaryCamo" ];
		loadoutPrimaryReticle = clonedLoadout[ "loadoutPrimaryReticle" ];
		loadoutSecondary = clonedLoadout[ "loadoutSecondary" ];
		loadoutSecondaryAttachment = clonedLoadout[ "loadoutSecondaryAttachment" ];
		loadoutSecondaryAttachment2 = clonedLoadout[ "loadoutSecondaryAttachment2" ];
		loadoutSecondaryBuff = clonedLoadout[ "loadoutSecondaryBuff" ];
		loadoutSecondaryCamo = clonedLoadout[ "loadoutSecondaryCamo" ];
		loadoutSecondaryReticle = clonedLoadout[ "loadoutSecondaryReticle" ];
		loadoutEquipment = clonedLoadout[ "loadoutEquipment" ];
		loadoutPerk1 = clonedLoadout[ "loadoutPerk1" ];
		loadoutPerk2 = clonedLoadout[ "loadoutPerk2" ];
		loadoutPerk3 = clonedLoadout[ "loadoutPerk3" ];
		loadoutStreakType = clonedLoadout[ "loadoutStreakType" ];
		loadoutOffhand = clonedLoadout[ "loadoutOffhand" ];
		loadoutDeathStreak = clonedLoadout[ "loadoutDeathstreak" ];
		loadoutAmmoType = clonedLoadout[ "loadoutAmmoType" ];
	}
	else if ( teamName != "none" )
	{
		classIndex = maps\mp\gametypes\_class::getclassindex( class );
		loadoutPrimaryAttachment2 = "none";
		loadoutSecondaryAttachment2 = "none";
		loadoutPrimary = getmatchrulesdata( "defaultClasses", teamName, classIndex, "class", "weaponSetups", 0, "weapon" );
		loadoutPrimaryAttachment = getmatchrulesdata( "defaultClasses", teamName, classIndex, "class", "weaponSetups", 0, "attachment", 0 );
		loadoutPrimaryAttachment2 = getmatchrulesdata( "defaultClasses", teamName, classIndex, "class", "weaponSetups", 0, "attachment", 1 );
		loadoutPrimaryBuff = getmatchrulesdata( "defaultClasses", teamName, classIndex, "class", "weaponSetups", 0, "buff" );
		loadoutPrimaryCamo = getmatchrulesdata( "defaultClasses", teamName, classIndex, "class", "weaponSetups", 0, "camo" );
		loadoutPrimaryReticle = getmatchrulesdata( "defaultClasses", teamName, classIndex, "class", "weaponSetups", 0, "reticle" );
		loadoutSecondary = getmatchrulesdata( "defaultClasses", teamName, classIndex, "class", "weaponSetups", 1, "weapon" );
		loadoutSecondaryAttachment = getmatchrulesdata( "defaultClasses", teamName, classIndex, "class", "weaponSetups", 1, "attachment", 0 );
		loadoutSecondaryAttachment2 = getmatchrulesdata( "defaultClasses", teamName, classIndex, "class", "weaponSetups", 1, "attachment", 1 );
		loadoutSecondaryBuff = getmatchrulesdata( "defaultClasses", teamName, classIndex, "class", "weaponSetups", 1, "buff" );
		loadoutSecondaryCamo = getmatchrulesdata( "defaultClasses", teamName, classIndex, "class", "weaponSetups", 1, "camo" );
		loadoutSecondaryReticle = getmatchrulesdata( "defaultClasses", teamName, classIndex, "class", "weaponSetups", 1, "reticle" );
		
		if ( ( loadoutPrimary == "throwingknife" || loadoutPrimary == "none" ) && loadoutSecondary != "none" )
		{
			loadoutPrimary = loadoutSecondary;
			loadoutPrimaryAttachment = loadoutSecondaryAttachment;
			loadoutPrimaryAttachment2 = loadoutSecondaryAttachment2;
			loadoutPrimaryBuff = loadoutSecondaryBuff;
			loadoutPrimaryCamo = loadoutSecondaryCamo;
			loadoutPrimaryReticle = loadoutSecondaryReticle;
			loadoutSecondary = "none";
			loadoutSecondaryAttachment = "none";
			loadoutSecondaryAttachment2 = "none";
			loadoutSecondaryBuff = "specialty_null";
			loadoutSecondaryCamo = "none";
			loadoutSecondaryReticle = "none";
		}
		else if ( ( loadoutPrimary == "throwingknife" || loadoutPrimary == "none" ) && loadoutSecondary == "none" )
		{
			var_7 = 1;
			loadoutPrimary = "iw5_usp45";
			loadoutPrimaryAttachment = "tactical";
		}
		
		loadoutEquipment = getmatchrulesdata( "defaultClasses", teamName, classIndex, "class", "perks", 0 );
		loadoutPerk1 = getmatchrulesdata( "defaultClasses", teamName, classIndex, "class", "perks", 1 );
		loadoutPerk2 = getmatchrulesdata( "defaultClasses", teamName, classIndex, "class", "perks", 2 );
		loadoutPerk3 = getmatchrulesdata( "defaultClasses", teamName, classIndex, "class", "perks", 3 );
		
		if ( loadoutSecondary != "none" && !maps\mp\gametypes\_class::isvalidsecondary( loadoutSecondary, loadoutPerk2, 0 ) )
		{
			loadoutSecondary = maps\mp\gametypes\_class::table_getweapon( level.classtablename, 10, 1 );
			loadoutSecondaryAttachment = "none";
			loadoutSecondaryAttachment2 = "none";
			loadoutSecondaryBuff = "specialty_null";
			loadoutSecondaryCamo = "none";
			loadoutSecondaryReticle = "none";
		}
		
		loadoutStreakType = getmatchrulesdata( "defaultClasses", teamName, classIndex, "class", "perks", 5 );
		
		if ( loadoutStreakType == "specialty_null" )
		{
			loadoutKillstreak1 = "none";
			loadoutKillstreak2 = "none";
			loadoutKillstreak3 = "none";
		}
		else
		{
			loadoutKillstreak1 = maps\mp\gametypes\_class::recipe_getkillstreak( teamName, classIndex, loadoutStreakType, 0 );
			loadoutKillstreak2 = maps\mp\gametypes\_class::recipe_getkillstreak( teamName, classIndex, loadoutStreakType, 1 );
			loadoutKillstreak3 = maps\mp\gametypes\_class::recipe_getkillstreak( teamName, classIndex, loadoutStreakType, 2 );
		}
		
		loadoutOffhand = getmatchrulesdata( "defaultClasses", teamName, classIndex, "class", "perks", 6 );
		
		if ( loadoutOffhand == "specialty_null" )
		{
			loadoutOffhand = "none";
		}
		
		loadoutDeathStreak = getmatchrulesdata( "defaultClasses", teamName, classIndex, "class", "deathstreak" );
		
		if ( getmatchrulesdata( "defaultClasses", teamName, classIndex, "juggernaut" ) )
		{
			self thread maps\mp\_utility::recipeclassapplyjuggernaut( maps\mp\_utility::isjuggernaut() );
			self.isjuggernaut = true;
			self.juggmovespeedscaler = 0.7;
		}
		else if ( maps\mp\_utility::isjuggernaut() )
		{
			self notify( "lost_juggernaut" );
			self.isjuggernaut = false;
			self.movespeedscaler = 1;
		}
	}
	else if ( issubstr( class, "custom" ) )
	{
		class_num = maps\mp\gametypes\_class::getclassindex( class );
		self.class_num = class_num;
		loadoutPrimary = maps\mp\gametypes\_class::cac_getweapon( class_num, 0 );
		loadoutPrimaryAttachment = maps\mp\gametypes\_class::cac_getweaponattachment( class_num, 0 );
		loadoutPrimaryAttachment2 = maps\mp\gametypes\_class::cac_getweaponattachmenttwo( class_num, 0 );
		loadoutPrimaryBuff = maps\mp\gametypes\_class::cac_getweaponbuff( class_num, 0 );
		loadoutPrimaryCamo = maps\mp\gametypes\_class::cac_getweaponcamo( class_num, 0 );
		loadoutPrimaryReticle = maps\mp\gametypes\_class::cac_getweaponreticle( class_num, 0 );
		loadoutSecondary = maps\mp\gametypes\_class::cac_getweapon( class_num, 1 );
		loadoutSecondaryAttachment = maps\mp\gametypes\_class::cac_getweaponattachment( class_num, 1 );
		loadoutSecondaryAttachment2 = maps\mp\gametypes\_class::cac_getweaponattachmenttwo( class_num, 1 );
		loadoutSecondaryBuff = maps\mp\gametypes\_class::cac_getweaponbuff( class_num, 1 );
		loadoutSecondaryCamo = maps\mp\gametypes\_class::cac_getweaponcamo( class_num, 1 );
		loadoutSecondaryReticle = maps\mp\gametypes\_class::cac_getweaponreticle( class_num, 1 );
		loadoutEquipment = maps\mp\gametypes\_class::cac_getperk( class_num, 0 );
		loadoutPerk1 = maps\mp\gametypes\_class::cac_getperk( class_num, 1 );
		loadoutPerk2 = maps\mp\gametypes\_class::cac_getperk( class_num, 2 );
		loadoutPerk3 = maps\mp\gametypes\_class::cac_getperk( class_num, 3 );
		loadoutStreakType = maps\mp\gametypes\_class::cac_getperk( class_num, 5 );
		loadoutOffhand = maps\mp\gametypes\_class::cac_getoffhand( class_num );
		loadoutDeathStreak = maps\mp\gametypes\_class::cac_getdeathstreak( class_num );
	}
	else if ( class == "gamemode" )
	{
		gamemodeLoadout = self.pers[ "gamemodeLoadout" ];
		loadoutPrimary = gamemodeLoadout[ "loadoutPrimary" ];
		loadoutPrimaryAttachment = gamemodeLoadout[ "loadoutPrimaryAttachment" ];
		loadoutPrimaryAttachment2 = gamemodeLoadout[ "loadoutPrimaryAttachment2" ];
		loadoutPrimaryBuff = gamemodeLoadout[ "loadoutPrimaryBuff" ];
		loadoutPrimaryCamo = gamemodeLoadout[ "loadoutPrimaryCamo" ];
		loadoutPrimaryReticle = gamemodeLoadout[ "loadoutPrimaryReticle" ];
		loadoutSecondary = gamemodeLoadout[ "loadoutSecondary" ];
		loadoutSecondaryAttachment = gamemodeLoadout[ "loadoutSecondaryAttachment" ];
		loadoutSecondaryAttachment2 = gamemodeLoadout[ "loadoutSecondaryAttachment2" ];
		loadoutSecondaryBuff = gamemodeLoadout[ "loadoutSecondaryBuff" ];
		loadoutSecondaryCamo = gamemodeLoadout[ "loadoutSecondaryCamo" ];
		loadoutSecondaryReticle = gamemodeLoadout[ "loadoutSecondaryReticle" ];
		
		if ( ( loadoutPrimary == "throwingknife" || loadoutPrimary == "none" ) && loadoutSecondary != "none" )
		{
			loadoutPrimary = loadoutSecondary;
			loadoutPrimaryAttachment = loadoutSecondaryAttachment;
			loadoutPrimaryAttachment2 = loadoutSecondaryAttachment2;
			loadoutPrimaryBuff = loadoutSecondaryBuff;
			loadoutPrimaryCamo = loadoutSecondaryCamo;
			loadoutPrimaryReticle = loadoutSecondaryReticle;
			loadoutSecondary = "none";
			loadoutSecondaryAttachment = "none";
			loadoutSecondaryAttachment2 = "none";
			loadoutSecondaryBuff = "specialty_null";
			loadoutSecondaryCamo = "none";
			loadoutSecondaryReticle = "none";
		}
		else if ( ( loadoutPrimary == "throwingknife" || loadoutPrimary == "none" ) && loadoutSecondary == "none" )
		{
			var_7 = 1;
			loadoutPrimary = "iw5_usp45";
			loadoutPrimaryAttachment = "tactical";
		}
		
		loadoutEquipment = gamemodeLoadout[ "loadoutEquipment" ];
		loadoutOffhand = gamemodeLoadout[ "loadoutOffhand" ];
		
		if ( loadoutOffhand == "specialty_null" )
		{
			loadoutOffhand = "none";
		}
		
		loadoutPerk1 = gamemodeLoadout[ "loadoutPerk1" ];
		loadoutPerk2 = gamemodeLoadout[ "loadoutPerk2" ];
		loadoutPerk3 = gamemodeLoadout[ "loadoutPerk3" ];
		
		if ( loadoutSecondary != "none" && !maps\mp\gametypes\_class::isvalidsecondary( loadoutSecondary, loadoutPerk2, 0 ) )
		{
			loadoutSecondary = maps\mp\gametypes\_class::table_getweapon( level.classtablename, 10, 1 );
			loadoutSecondaryAttachment = "none";
			loadoutSecondaryAttachment2 = "none";
			loadoutSecondaryBuff = "specialty_null";
			loadoutSecondaryCamo = "none";
			loadoutSecondaryReticle = "none";
		}
		
		if ( level.killstreakrewards && isdefined( gamemodeLoadout[ "loadoutStreakType" ] ) && gamemodeLoadout[ "loadoutStreakType" ] != "specialty_null" )
		{
			loadoutStreakType = gamemodeLoadout[ "loadoutStreakType" ];
			loadoutKillstreak1 = gamemodeLoadout[ "loadoutKillstreak1" ];
			loadoutKillstreak2 = gamemodeLoadout[ "loadoutKillstreak2" ];
			loadoutKillstreak3 = gamemodeLoadout[ "loadoutKillstreak3" ];
		}
		else if ( level.killstreakrewards && isdefined( self.streaktype ) )
		{
			loadoutStreakType = maps\mp\gametypes\_class::getloadoutstreaktypefromstreaktype( self.streaktype );
		}
		else
		{
			loadoutStreakType = "streaktype_assault";
			loadoutKillstreak1 = "none";
			loadoutKillstreak2 = "none";
			loadoutKillstreak3 = "none";
		}
		
		loadoutDeathStreak = gamemodeLoadout[ "loadoutDeathstreak" ];
		
		if ( gamemodeLoadout[ "loadoutJuggernaut" ] )
		{
			self.health = self.maxhealth;
			self thread maps\mp\_utility::recipeclassapplyjuggernaut( maps\mp\_utility::isjuggernaut() );
			self.isjuggernaut = true;
			self.juggmovespeedscaler = 0.7;
		}
		else if ( maps\mp\_utility::isjuggernaut() )
		{
			self notify( "lost_juggernaut" );
			self.isjuggernaut = false;
			self.movespeedscaler = 1;
		}
	}
	else if ( class == "juggernaut" )
	{
		loadoutPrimary = "iw5_m60jugg";
		loadoutPrimaryAttachment = "none";
		loadoutPrimaryAttachment2 = "none";
		loadoutPrimaryBuff = "specialty_null";
		loadoutPrimaryCamo = "none";
		loadoutPrimaryReticle = "none";
		loadoutSecondary = "iw5_mp412jugg";
		loadoutSecondaryAttachment = "none";
		loadoutSecondaryAttachment2 = "none";
		loadoutSecondaryBuff = "specialty_null";
		loadoutSecondaryCamo = "none";
		loadoutSecondaryReticle = "none";
		loadoutEquipment = "frag_grenade_mp";
		loadoutPerk1 = "specialty_scavenger";
		loadoutPerk2 = "specialty_quickdraw";
		loadoutPerk3 = "specialty_detectexplosive";
		loadoutStreakType = maps\mp\gametypes\_class::getloadoutstreaktypefromstreaktype( self.streaktype );
		loadoutOffhand = "smoke_grenade_mp";
		loadoutDeathStreak = "specialty_null";
	}
	else if ( class == "juggernaut_recon" )
	{
		loadoutPrimary = "iw5_riotshieldjugg";
		loadoutPrimaryAttachment = "none";
		loadoutPrimaryAttachment2 = "none";
		loadoutPrimaryBuff = "specialty_null";
		loadoutPrimaryCamo = "none";
		loadoutPrimaryReticle = "none";
		loadoutSecondary = "iw5_usp45jugg";
		loadoutSecondaryAttachment = "none";
		loadoutSecondaryAttachment2 = "none";
		loadoutSecondaryBuff = "specialty_null";
		loadoutSecondaryCamo = "none";
		loadoutSecondaryReticle = "none";
		loadoutEquipment = "specialty_portable_radar";
		loadoutPerk1 = "specialty_scavenger";
		loadoutPerk2 = "specialty_coldblooded";
		loadoutPerk3 = "specialty_detectexplosive";
		loadoutStreakType = maps\mp\gametypes\_class::getloadoutstreaktypefromstreaktype( self.streaktype );
		loadoutOffhand = "smoke_grenade_mp";
		loadoutDeathStreak = "specialty_null";
	}
	else
	{
		class_num = maps\mp\gametypes\_class::getclassindex( class );
		self.class_num = class_num;
		loadoutPrimary = maps\mp\gametypes\_class::table_getweapon( level.classtablename, class_num, 0 );
		loadoutPrimaryAttachment = maps\mp\gametypes\_class::table_getweaponattachment( level.classtablename, class_num, 0, 0 );
		loadoutPrimaryAttachment2 = maps\mp\gametypes\_class::table_getweaponattachment( level.classtablename, class_num, 0, 1 );
		loadoutPrimaryBuff = maps\mp\gametypes\_class::table_getweaponbuff( level.classtablename, class_num, 0 );
		loadoutPrimaryCamo = maps\mp\gametypes\_class::table_getweaponcamo( level.classtablename, class_num, 0 );
		loadoutPrimaryReticle = maps\mp\gametypes\_class::table_getweaponreticle( level.classtablename, class_num, 0 );
		loadoutSecondary = maps\mp\gametypes\_class::table_getweapon( level.classtablename, class_num, 1 );
		loadoutSecondaryAttachment = maps\mp\gametypes\_class::table_getweaponattachment( level.classtablename, class_num, 1, 0 );
		loadoutSecondaryAttachment2 = maps\mp\gametypes\_class::table_getweaponattachment( level.classtablename, class_num, 1, 1 );
		loadoutSecondaryBuff = maps\mp\gametypes\_class::table_getweaponbuff( level.classtablename, class_num, 1 );
		loadoutSecondaryCamo = maps\mp\gametypes\_class::table_getweaponcamo( level.classtablename, class_num, 1 );
		loadoutSecondaryReticle = maps\mp\gametypes\_class::table_getweaponreticle( level.classtablename, class_num, 1 );
		loadoutEquipment = maps\mp\gametypes\_class::table_getequipment( level.classtablename, class_num, 0 );
		loadoutPerk1 = maps\mp\gametypes\_class::table_getperk( level.classtablename, class_num, 1 );
		loadoutPerk2 = maps\mp\gametypes\_class::table_getperk( level.classtablename, class_num, 2 );
		loadoutPerk3 = maps\mp\gametypes\_class::table_getperk( level.classtablename, class_num, 3 );
		loadoutStreakType = maps\mp\gametypes\_class::table_getperk( level.classtablename, class_num, 5 );
		loadoutOffhand = maps\mp\gametypes\_class::table_getoffhand( level.classtablename, class_num );
		loadoutDeathStreak = maps\mp\gametypes\_class::table_getdeathstreak( level.classtablename, class_num );
	}
	
	// stop default class op'ness
	allowOp = ( getdvarint( "bots_loadout_allow_op" ) >= 1 );
	
	if ( !allowOp )
	{
		loadoutDeathstreak = "specialty_null";
		
		if ( loadoutSecondary == "iw5_smaw" )
		{
			loadoutSecondary = "iw5_usp";
		}
		
		if ( loadoutPrimaryAttachment == "m320" )
		{
			loadoutPrimaryAttachment = "none";
		}
		
		if ( loadoutPerk2 == "specialty_coldblooded" )
		{
			loadoutPerk2 = "specialty_null";
		}
		
		if ( loadoutPerk1 == "specialty_blindeye" )
		{
			loadoutPerk1 = "specialty_null";
		}
		
		if ( loadoutStreakType == "streaktype_support" )
		{
			loadoutStreakType = "streaktype_assault";
		}
		
		if ( loadoutPrimary == "riotshield" )
		{
			loadoutPrimary = "iw5_m4";
		}
		
		if ( loadoutSecondary == "riotshield" )
		{
			loadoutSecondary = "iw5_m4";
		}
	}
	
	self maps\mp\gametypes\_class::loadoutfakeperks( loadoutStreakType );
	isCustomClass = issubstr( class, "custom" );
	isRecipeClass = issubstr( class, "recipe" );
	isGameModeClass = ( class == "gamemode" );
	
	if ( !isGameModeClass && !isRecipeClass && !( isdefined( self.pers[ "copyCatLoadout" ] ) && self.pers[ "copyCatLoadout" ][ "inUse" ] && allowCopycat ) )
	{
		if ( !maps\mp\gametypes\_class::isvalidprimary( loadoutPrimary ) )
		{
			loadoutPrimary = maps\mp\gametypes\_class::table_getweapon( level.classtablename, 10, 0 );
		}
		
		if ( !maps\mp\gametypes\_class::isvalidattachment( loadoutPrimaryAttachment ) )
		{
			loadoutPrimaryAttachment = maps\mp\gametypes\_class::table_getweaponattachment( level.classtablename, 10, 0, 0 );
		}
		
		if ( !maps\mp\gametypes\_class::isvalidattachment( loadoutPrimaryAttachment2 ) )
		{
			loadoutPrimaryAttachment2 = maps\mp\gametypes\_class::table_getweaponattachment( level.classtablename, 10, 0, 1 );
		}
		
		if ( !maps\mp\gametypes\_class::isvalidweaponbuff( loadoutPrimaryBuff, loadoutPrimary ) )
		{
			loadoutPrimaryBuff = maps\mp\gametypes\_class::table_getweaponbuff( level.classtablename, 10, 0 );
		}
		
		if ( !maps\mp\gametypes\_class::isvalidcamo( loadoutPrimaryCamo ) )
		{
			loadoutPrimaryCamo = maps\mp\gametypes\_class::table_getweaponcamo( level.classtablename, 10, 0 );
		}
		
		if ( !maps\mp\gametypes\_class::isvalidreticle( loadoutPrimaryReticle ) )
		{
			loadoutPrimaryReticle = maps\mp\gametypes\_class::table_getweaponreticle( level.classtablenum, 10, 0 );
		}
		
		if ( !maps\mp\gametypes\_class::isvalidsecondary( loadoutSecondary, loadoutPerk2 ) )
		{
			loadoutSecondary = maps\mp\gametypes\_class::table_getweapon( level.classtablename, 10, 1 );
			loadoutSecondaryAttachment = "none";
			loadoutSecondaryAttachment2 = "none";
			loadoutSecondaryBuff = "specialty_null";
			loadoutSecondaryCamo = "none";
			loadoutSecondaryReticle = "none";
		}
		
		if ( !maps\mp\gametypes\_class::isvalidattachment( loadoutSecondaryAttachment ) )
		{
			loadoutSecondaryAttachment = maps\mp\gametypes\_class::table_getweaponattachment( level.classtablename, 10, 1, 0 );
		}
		
		if ( !maps\mp\gametypes\_class::isvalidattachment( loadoutSecondaryAttachment2 ) )
		{
			loadoutSecondaryAttachment2 = maps\mp\gametypes\_class::table_getweaponattachment( level.classtablename, 10, 1, 1 );
		}
		
		if ( loadoutPerk2 == "specialty_twoprimaries" && !maps\mp\gametypes\_class::isvalidweaponbuff( loadoutSecondaryBuff, loadoutSecondary ) )
		{
			loadoutSecondaryBuff = maps\mp\gametypes\_class::table_getweaponbuff( level.classtablename, 10, 1 );
		}
		
		if ( !maps\mp\gametypes\_class::isvalidcamo( loadoutSecondaryCamo ) )
		{
			loadoutSecondaryCamo = maps\mp\gametypes\_class::table_getweaponcamo( level.classtablename, 10, 1 );
		}
		
		if ( !maps\mp\gametypes\_class::isvalidreticle( loadoutSecondaryReticle ) )
		{
			loadoutSecondaryReticle = maps\mp\gametypes\_class::table_getweaponreticle( level.classtablename, 10, 1 );
		}
		
		if ( !maps\mp\gametypes\_class::isvalidequipment( loadoutEquipment ) )
		{
			loadoutEquipment = maps\mp\gametypes\_class::table_getequipment( level.classtablename, 10, 0 );
		}
		
		if ( !maps\mp\gametypes\_class::isvalidperk1( loadoutPerk1 ) )
		{
			loadoutPerk1 = maps\mp\gametypes\_class::table_getperk( level.classtablename, 10, 1 );
		}
		
		if ( !maps\mp\gametypes\_class::isvalidperk2( loadoutPerk2 ) )
		{
			loadoutPerk2 = maps\mp\gametypes\_class::table_getperk( level.classtablename, 10, 2 );
		}
		
		if ( !maps\mp\gametypes\_class::isvalidperk3( loadoutPerk3 ) )
		{
			loadoutPerk3 = maps\mp\gametypes\_class::table_getperk( level.classtablename, 10, 3 );
		}
		
		if ( !maps\mp\gametypes\_class::isvaliddeathstreak( loadoutDeathStreak ) )
		{
			loadoutDeathStreak = maps\mp\gametypes\_class::table_getdeathstreak( level.classtablename, 10 );
		}
		
		if ( !maps\mp\gametypes\_class::isvalidoffhand( loadoutOffhand ) )
		{
			loadoutOffhand = maps\mp\gametypes\_class::table_getoffhand( level.classtablename, 10 );
		}
		
		if ( loadoutPrimaryAttachment2 != "none" && loadoutPrimaryBuff != "specialty_bling" )
		{
			loadoutPrimaryAttachment2 = "none";
		}
		
		if ( loadoutSecondaryBuff != "specialty_null" && loadoutPerk2 != "specialty_twoprimaries" )
		{
			loadoutSecondaryBuff = "specialty_null";
		}
		
		if ( loadoutSecondaryAttachment2 != "none" && ( loadoutSecondaryBuff != "specialty_bling" || loadoutPerk2 != "specialty_twoprimaries" ) )
		{
			loadoutSecondaryAttachment2 = "none";
		}
	}
	
	self.loadoutprimary = loadoutPrimary;
	self.loadoutprimarycamo = int( tablelookup( "mp/camoTable.csv", 1, loadoutPrimaryCamo, 0 ) );
	self.loadoutsecondary = loadoutSecondary;
	self.loadoutsecondarycamo = int( tablelookup( "mp/camoTable.csv", 1, loadoutSecondaryCamo, 0 ) );
	
	if ( !issubstr( loadoutPrimary, "iw5" ) )
	{
		self.loadoutprimarycamo = 0;
	}
	
	if ( !issubstr( loadoutSecondary, "iw5" ) )
	{
		self.loadoutsecondarycamo = 0;
	}
	
	self.loadoutprimaryreticle = int( tablelookup( "mp/reticleTable.csv", 1, loadoutPrimaryReticle, 0 ) );
	self.loadoutsecondaryreticle = int( tablelookup( "mp/reticleTable.csv", 1, loadoutSecondaryReticle, 0 ) );
	
	if ( !issubstr( loadoutPrimary, "iw5" ) )
	{
		self.loadoutprimaryreticle = 0;
	}
	
	if ( !issubstr( loadoutSecondary, "iw5" ) )
	{
		self.loadoutsecondaryreticle = 0;
	}
	
	if ( loadoutSecondary == "none" )
	{
		secondaryName = "none";
	}
	else
	{
		secondaryName = maps\mp\gametypes\_class::buildweaponname( loadoutSecondary, loadoutSecondaryAttachment, loadoutSecondaryAttachment2, self.loadoutsecondarycamo, self.loadoutsecondaryreticle );
		self maps\mp\_utility::_giveweapon( secondaryName );
		weaponTokens = strtok( secondaryName, "_" );
		
		if ( weaponTokens[ 0 ] == "iw5" )
		{
			weaponTokens[ 0 ] = weaponTokens[ 0 ] + "_" + weaponTokens[ 1 ];
		}
		else if ( weaponTokens[ 0 ] == "alt" )
		{
			weaponTokens[ 0 ] = weaponTokens[ 1 ] + "_" + weaponTokens[ 2 ];
		}
		
		weaponName = weaponTokens[ 0 ];
		curWeaponRank = self maps\mp\gametypes\_rank::getweaponrank( weaponName );
		curWeaponStatRank = self getplayerdata( "weaponRank", weaponName );
		
		if ( curWeaponRank != curWeaponStatRank )
		{
			self setplayerdata( "weaponRank", weaponName, curWeaponRank );
		}
	}
	
	self setoffhandprimaryclass( "other" );
	self maps\mp\_utility::_setactionslot( 1, "" );
	self maps\mp\_utility::_setactionslot( 3, "altMode" );
	self maps\mp\_utility::_setactionslot( 4, "" );
	
	if ( !level.console )
	{
		self maps\mp\_utility::_setactionslot( 5, "" );
		self maps\mp\_utility::_setactionslot( 6, "" );
		self maps\mp\_utility::_setactionslot( 7, "" );
	}
	
	self maps\mp\_utility::_clearperks();
	self maps\mp\gametypes\_class::_detachall();
	
	if ( level.diehardmode )
	{
		self maps\mp\_utility::giveperk( "specialty_pistoldeath", false );
	}
	
	self loadoutallperks( loadoutEquipment, loadoutPerk1, loadoutPerk2, loadoutPerk3, loadoutPrimaryBuff, loadoutSecondaryBuff );
	
	if ( self maps\mp\_utility::_hasperk( "specialty_extraammo" ) && secondaryName != "none" && maps\mp\_utility::getweaponclass( secondaryName ) != "weapon_projectile" )
	{
		self givemaxammo( secondaryName );
	}
	
	self.spawnperk = false;
	
	if ( !self maps\mp\_utility::_hasperk( "specialty_blindeye" ) && self.avoidkillstreakonspawntimer > 0 )
	{
		self thread maps\mp\perks\_perks::giveblindeyeafterspawn();
	}
	
	if ( self.pers[ "cur_death_streak" ] > 0 )
	{
		deathStreaks = [];
		
		if ( loadoutDeathStreak != "specialty_null" )
		{
			deathStreaks[ loadoutDeathStreak ] = int( tablelookup( "mp/perkTable.csv", 1, loadoutDeathStreak, 6 ) );
		}
		
		if ( self getperkupgrade( loadoutPerk1 ) == "specialty_rollover" || self getperkupgrade( loadoutPerk2 ) == "specialty_rollover" || getperkupgrade( loadoutPerk3 ) == "specialty_rollover" )
		{
			foreach ( key, value in deathStreaks )
			{
				deathStreaks[ key ] -= 1;
			}
		}
		
		foreach ( key, value in deathStreaks )
		{
			if ( self.pers[ "cur_death_streak" ] >= value )
			{
				if ( key == "specialty_carepackage" && self.pers[ "cur_death_streak" ] > value )
				{
					continue;
				}
				
				if ( key == "specialty_uav" && self.pers[ "cur_death_streak" ] > value )
				{
					continue;
				}
				
				self thread maps\mp\_utility::giveperk( key, true );
				self thread maps\mp\gametypes\_hud_message::splashnotify( key );
			}
		}
	}
	
	if ( level.killstreakrewards && !isdefined( loadoutKillstreak1 ) && !isdefined( loadoutKillstreak2 ) && !isdefined( loadoutKillstreak3 ) )
	{
		if ( isdefined( self.pers[ "copyCatLoadout" ] ) && self.pers[ "copyCatLoadout" ][ "inUse" ] && allowCopycat )
		{
			loadoutKillstreak1 = clonedLoadout[ "loadoutKillstreak1" ];
			loadoutKillstreak2 = clonedLoadout[ "loadoutKillstreak2" ];
			loadoutKillstreak3 = clonedLoadout[ "loadoutKillstreak3" ];
		}
		else
		{
			defaultKillstreak1 = undefined;
			defaultKillstreak2 = undefined;
			defaultKillstreak3 = undefined;
			playerData = undefined;
			
			switch ( self.streaktype )
			{
				case "support":
					defaultKillstreak1 = maps\mp\gametypes\_class::table_getkillstreak( level.classtablename, 2, 1 );
					defaultKillstreak2 = maps\mp\gametypes\_class::table_getkillstreak( level.classtablename, 2, 2 );
					defaultKillstreak3 = maps\mp\gametypes\_class::table_getkillstreak( level.classtablename, 2, 3 );
					playerData = "defenseStreaks";
					break;
					
				case "specialist":
					defaultKillstreak1 = maps\mp\gametypes\_class::table_getkillstreak( level.classtablename, 1, 1 );
					defaultKillstreak2 = maps\mp\gametypes\_class::table_getkillstreak( level.classtablename, 1, 2 );
					defaultKillstreak3 = maps\mp\gametypes\_class::table_getkillstreak( level.classtablename, 1, 3 );
					playerData = "specialistStreaks";
					break;
					
				default:
					defaultKillstreak1 = maps\mp\gametypes\_class::table_getkillstreak( level.classtablename, 0, 1 );
					defaultKillstreak2 = maps\mp\gametypes\_class::table_getkillstreak( level.classtablename, 0, 2 );
					defaultKillstreak3 = maps\mp\gametypes\_class::table_getkillstreak( level.classtablename, 0, 3 );
					playerData = "assaultStreaks";
					break;
			}
			
			loadoutKillstreak1 = undefined;
			loadoutKillstreak2 = undefined;
			loadoutKillstreak3 = undefined;
			
			if ( issubstr( class, "custom" ) )
			{
				customClassLoc = maps\mp\gametypes\_class::cac_getcustomclassloc();
				loadoutKillstreak1 = self getplayerdata( customClassLoc, self.class_num, playerData, 0 );
				loadoutKillstreak2 = self getplayerdata( customClassLoc, self.class_num, playerData, 1 );
				loadoutKillstreak3 = self getplayerdata( customClassLoc, self.class_num, playerData, 2 );
			}
			
			if ( issubstr( class, "juggernaut" ) || isGameModeClass )
			{
				foreach ( killstreak in self.killstreaks )
				{
					if ( !isdefined( loadoutKillstreak1 ) )
					{
						loadoutKillstreak1 = killstreak;
						continue;
					}
					
					if ( !isdefined( loadoutKillstreak2 ) )
					{
						loadoutKillstreak2 = killstreak;
						continue;
					}
					
					if ( !isdefined( loadoutKillstreak3 ) )
					{
						loadoutKillstreak3 = killstreak;
					}
				}
				
				if ( isGameModeClass && self.streaktype == "specialist" )
				{
					self.pers[ "gamemodeLoadout" ][ "loadoutKillstreak1" ] = loadoutKillstreak1;
					self.pers[ "gamemodeLoadout" ][ "loadoutKillstreak2" ] = loadoutKillstreak2;
					self.pers[ "gamemodeLoadout" ][ "loadoutKillstreak3" ] = loadoutKillstreak3;
				}
			}
			
			if ( !issubstr( class, "custom" ) && !issubstr( class, "juggernaut" ) && !isGameModeClass )
			{
				loadoutKillstreak1 = defaultKillstreak1;
				loadoutKillstreak2 = defaultKillstreak2;
				loadoutKillstreak3 = defaultKillstreak3;
			}
			
			if ( !isdefined( loadoutKillstreak1 ) )
			{
				loadoutKillstreak1 = "none";
			}
			
			if ( !isdefined( loadoutKillstreak2 ) )
			{
				loadoutKillstreak2 = "none";
			}
			
			if ( !isdefined( loadoutKillstreak3 ) )
			{
				loadoutKillstreak3 = "none";
			}
			
			var_56 = 0;
			
			if ( !maps\mp\gametypes\_class::isvalidkillstreak( loadoutKillstreak1 ) )
			{
				var_56 = 1;
			}
			
			if ( !maps\mp\gametypes\_class::isvalidkillstreak( loadoutKillstreak2 ) )
			{
				var_56 = 1;
			}
			
			if ( !maps\mp\gametypes\_class::isvalidkillstreak( loadoutKillstreak3 ) )
			{
				var_56 = 1;
			}
			
			if ( var_56 )
			{
				self.streaktype = "assault";
				loadoutKillstreak1 = maps\mp\gametypes\_class::table_getkillstreak( level.classtablename, 0, 1 );
				loadoutKillstreak2 = maps\mp\gametypes\_class::table_getkillstreak( level.classtablename, 0, 2 );
				loadoutKillstreak3 = maps\mp\gametypes\_class::table_getkillstreak( level.classtablename, 0, 3 );
			}
		}
	}
	else if ( !level.killstreakrewards )
	{
		loadoutKillstreak1 = "none";
		loadoutKillstreak2 = "none";
		loadoutKillstreak3 = "none";
	}
	
	self maps\mp\gametypes\_class::setkillstreaks( loadoutKillstreak1, loadoutKillstreak2, loadoutKillstreak3 );
	
	if ( isdefined( self.lastclass ) && self.lastclass != self.class && !issubstr( self.class, "juggernaut" ) && !issubstr( self.lastclass, "juggernaut" ) && !issubstr( class, "juggernaut" ) )
	{
		if ( maps\mp\_utility::wasonlyround() || self.lastclass != "" )
		{
			streakNames = [];
			inc = 0;
			
			if ( self.pers[ "killstreaks" ].size > 5 )
			{
				for ( i = 5; i < self.pers[ "killstreaks" ].size; i++ )
				{
					streakNames[ inc ] = self.pers[ "killstreaks" ][ i ].streakname;
					inc++;
				}
			}
			
			if ( self.pers[ "killstreaks" ].size )
			{
				for ( i = 1; i < 4; i++ )
				{
					if ( isdefined( self.pers[ "killstreaks" ][ i ] ) && isdefined( self.pers[ "killstreaks" ][ i ].streakname ) && self.pers[ "killstreaks" ][ i ].available && !self.pers[ "killstreaks" ][ i ].isspecialist )
					{
						streakNames[ inc ] = self.pers[ "killstreaks" ][ i ].streakname;
						inc++;
					}
				}
			}
			
			self notify( "givingLoadout" );
			self maps\mp\killstreaks\_killstreaks::clearkillstreaks();
			
			for ( i = 0; i < streakNames.size; i++ )
			{
				self maps\mp\killstreaks\_killstreaks::givekillstreak( streakNames[ i ] );
			}
		}
	}
	
	if ( !issubstr( class, "juggernaut" ) )
	{
		if ( isdefined( self.lastclass ) && self.lastclass != "" && self.lastclass != self.class )
		{
			self maps\mp\_utility::incplayerstat( "mostclasseschanged", 1 );
		}
		
		self.pers[ "lastClass" ] = self.class;
		self.lastclass = self.class;
	}
	
	if ( isdefined( self.gamemode_chosenclass ) )
	{
		self.pers[ "class" ] = self.gamemode_chosenclass;
		self.pers[ "lastClass" ] = self.gamemode_chosenclass;
		self.class = self.gamemode_chosenclass;
		self.lastclass = self.gamemode_chosenclass;
		self.gamemode_chosenclass = undefined;
	}
	
	primaryName = maps\mp\gametypes\_class::buildweaponname( loadoutPrimary, loadoutPrimaryAttachment, loadoutPrimaryAttachment2, self.loadoutprimarycamo, self.loadoutprimaryreticle );
	self maps\mp\_utility::_giveweapon( primaryName );
	self switchtoweapon( primaryName );
	weaponTokens = strtok( primaryName, "_" );
	
	if ( weaponTokens[ 0 ] == "iw5" )
	{
		weaponName = weaponTokens[ 0 ] + "_" + weaponTokens[ 1 ];
	}
	else if ( weaponTokens[ 0 ] == "alt" )
	{
		weaponName = weaponTokens[ 1 ] + "_" + weaponTokens[ 2 ];
	}
	else
	{
		weaponName = weaponTokens[ 0 ];
	}
	
	curWeaponRank = self maps\mp\gametypes\_rank::getweaponrank( weaponName );
	curWeaponStatRank = self getplayerdata( "weaponRank", weaponName );
	
	if ( curWeaponRank != curWeaponStatRank )
	{
		self setplayerdata( "weaponRank", weaponName, curWeaponRank );
	}
	
	if ( primaryName == "riotshield_mp" && level.ingraceperiod )
	{
		self notify( "weapon_change", "riotshield_mp" );
	}
	
	if ( self maps\mp\_utility::_hasperk( "specialty_extraammo" ) )
	{
		self givemaxammo( primaryName );
	}
	
	if ( setPrimarySpawnWeapon )
	{
		self setspawnweapon( primaryName );
	}
	
	self.pers[ "primaryWeapon" ] = weaponName;
	primaryTokens = strtok( primaryName, "_" );
	offhandSecondaryWeapon = loadoutOffhand;
	
	if ( loadoutOffhand == "none" )
	{
		self setoffhandsecondaryclass( "none" );
	}
	else if ( loadoutOffhand == "flash_grenade_mp" )
	{
		self setoffhandsecondaryclass( "flash" );
	}
	else if ( loadoutOffhand == "smoke_grenade_mp" || loadoutOffhand == "concussion_grenade_mp" )
	{
		self setoffhandsecondaryclass( "smoke" );
	}
	else
	{
		self setoffhandsecondaryclass( "flash" );
	}
	
	switch ( offhandSecondaryWeapon )
	{
		case "none":
			break;
			
		case "trophy_mp":
		case "specialty_portable_radar":
		case "specialty_scrambler":
		case "specialty_tacticalinsertion":
			self maps\mp\_utility::giveperk( offhandSecondaryWeapon, 0 );
			break;
			
		default:
			self giveweapon( offhandSecondaryWeapon );
			
			if ( loadoutOffhand == "flash_grenade_mp" )
			{
				self setweaponammoclip( offhandSecondaryWeapon, 2 );
			}
			else if ( loadoutOffhand == "concussion_grenade_mp" )
			{
				self setweaponammoclip( offhandSecondaryWeapon, 2 );
			}
			else
			{
				self setweaponammoclip( offhandSecondaryWeapon, 1 );
			}
			
			break;
	}
	
	primaryWeapon = primaryName;
	self.primaryweapon = primaryWeapon;
	self.secondaryweapon = secondaryName;
	
	if ( var_7 )
	{
		self setweaponammoclip( self.primaryweapon, 0 );
		self setweaponammostock( self.primaryweapon, 0 );
	}
	
	self playerModelForWeapon( self.pers[ "primaryWeapon" ], maps\mp\_utility::getbaseweaponname( secondaryName ) );
	self.issniper = ( weaponclass( self.primaryweapon ) == "sniper" );
	self maps\mp\gametypes\_weapons::updatemovespeedscale();
	self maps\mp\perks\_perks::cac_selector();
	self notify( "changed_kit" );
	self notify( "bot_giveLoadout" );
}

/*
	Patches giveLoadout so that it doesn't use IsItemUnlocked
*/
getperkupgrade( perkName )
{
	perkUpgrade = tablelookup( "mp/perktable.csv", 1, perkName, 8 );
	
	if ( perkUpgrade == "" || perkUpgrade == "specialty_null" )
	{
		return "specialty_null";
	}
	
	if ( !isdefined( self.bot_pers.unlocks[ "upgraded_" + perkName ] ) || !self.bot_pers.unlocks[ "upgraded_" + perkName ] )
	{
		return "specialty_null";
	}
	
	return ( perkUpgrade );
}

/*
	Patches giveLoadout so that it doesn't use IsItemUnlocked
*/
loadoutallperks( loadoutEquipment, loadoutPerk1, loadoutPerk2, loadoutPerk3, loadoutPrimaryBuff, loadoutSecondaryBuff )
{
	loadoutEquipment = maps\mp\perks\_perks::validateperk( 1, loadoutEquipment );
	loadoutPerk1 = maps\mp\perks\_perks::validateperk( 1, loadoutPerk1 );
	loadoutPerk2 = maps\mp\perks\_perks::validateperk( 2, loadoutPerk2 );
	loadoutPerk3 = maps\mp\perks\_perks::validateperk( 3, loadoutPerk3 );
	
	loadoutPrimaryBuff = maps\mp\perks\_perks::validateperk( undefined, loadoutPrimaryBuff );
	
	if ( loadoutPerk2 == "specialty_twoprimaries" )
	{
		loadoutSecondaryBuff = maps\mp\perks\_perks::validateperk( undefined, loadoutSecondaryBuff );
	}
	
	self.loadoutperk1 = loadoutPerk1;
	self.loadoutperk2 = loadoutPerk2;
	self.loadoutperk3 = loadoutPerk3;
	self.loadoutperkequipment = loadoutEquipment;
	self.loadoutprimarybuff = loadoutPrimaryBuff;
	
	if ( loadoutPerk2 == "specialty_twoprimaries" )
	{
		self.loadoutsecondarybuff = loadoutSecondaryBuff;
	}
	
	if ( loadoutEquipment != "specialty_null" )
	{
		self maps\mp\_utility::giveperk( loadoutEquipment, true );
	}
	
	if ( loadoutPerk1 != "specialty_null" )
	{
		self maps\mp\_utility::giveperk( loadoutPerk1, true );
	}
	
	if ( loadoutPerk2 != "specialty_null" )
	{
		self maps\mp\_utility::giveperk( loadoutPerk2, true );
	}
	
	if ( loadoutPerk3 != "specialty_null" )
	{
		self maps\mp\_utility::giveperk( loadoutPerk3, true );
	}
	
	if ( loadoutPrimaryBuff != "specialty_null" )
	{
		self maps\mp\_utility::giveperk( loadoutPrimaryBuff, true );
	}
	
	perkUpgrd[ 0 ] = tablelookup( "mp/perktable.csv", 1, loadoutPerk1, 8 );
	perkUpgrd[ 1 ] = tablelookup( "mp/perktable.csv", 1, loadoutPerk2, 8 );
	perkUpgrd[ 2 ] = tablelookup( "mp/perktable.csv", 1, loadoutPerk3, 8 );
	
	perks[ 0 ] = loadoutPerk1;
	perks[ 1 ] = loadoutPerk2;
	perks[ 2 ] = loadoutPerk3;
	
	for ( i = 0; i < perkUpgrd.size; i++ )
	{
		upgrade = perkUpgrd[ i ];
		perk = perks[ i ];
		
		if ( upgrade == "" || upgrade == "specialty_null" )
		{
			continue;
		}
		
		if ( isdefined( self.bot_pers.unlocks[ "upgraded_" + perk ] ) && self.bot_pers.unlocks[ "upgraded_" + perk ] )
		{
			self maps\mp\_utility::giveperk( upgrade, true );
		}
	}
	
	if ( !self maps\mp\_utility::_hasperk( "specialty_assists" ) )
	{
		self.pers[ "assistsToKill" ] = 0;
	}
}

/*
	Patches giveLoadout so that it doesn't use IsItemUnlocked
*/
playerModelForWeapon( weapon, secondary )
{
	team = self.team;
	
	if ( isdefined( game[ team + "_model" ][ weapon ] ) )
	{
		[[ game[ team + "_model" ][ weapon ] ]]();
		return;
	}
	
	weaponclass = tablelookup( "mp/statstable.csv", 4, weapon, 2 );
	
	switch ( weaponclass )
	{
		case "weapon_smg":
			[[ game[ team + "_model" ][ "SMG" ] ]]();
			break;
			
		case "weapon_assault":
			[[ game[ team + "_model" ][ "ASSAULT" ] ]]();
			break;
			
		case "weapon_sniper":
			if ( level.environment != "" && game[ team ] != "opforce_africa" && isdefined( self.bot_pers.unlocks[ "ghillie" ] ) && self.bot_pers.unlocks[ "ghillie" ] )
			{
				[[ game[ team + "_model" ][ "GHILLIE" ] ]]();
			}
			else
			{
				[[ game[ team + "_model" ][ "SNIPER" ] ]]();
			}
			
			break;
			
		case "weapon_lmg":
			[[ game[ team + "_model" ][ "LMG" ] ]]();
			break;
			
		case "weapon_riot":
			[[ game[ team + "_model" ][ "RIOT" ] ]]();
			break;
			
		case "weapon_shotgun":
			[[ game[ team + "_model" ][ "SHOTGUN" ] ]]();
			break;
			
		default:
			[[ game[ team + "_model" ][ "ASSAULT" ] ]]();
			break;
	}
	
	if ( maps\mp\_utility::isjuggernaut() )
	{
		[[ game[ team + "_model" ][ "JUGGERNAUT" ] ]]();
	}
}

/*
	Make player ref attach to rocket ent
*/
tryUsePredatorMissileFix( lifeId )
{
	if ( isdefined( level.civilianjetflyby ) )
	{
		self iprintlnbold( &"MP_CIVILIAN_AIR_TRAFFIC" );
		return false;
	}
	
	self maps\mp\_utility::setusingremote( "remotemissile" );
	result = self maps\mp\killstreaks\_killstreaks::initridekillstreak();
	
	if ( result != "success" )
	{
		if ( result != "disconnect" )
		{
			self maps\mp\_utility::clearusingremote();
		}
		
		return false;
	}
	
	level thread _fireFix( lifeId, self );
	
	return true;
}

/*
	Make player ref attach to rocket ent
*/
_fireFix( lifeId, player )
{
	remoteMissileSpawnArray = getentarray( "remoteMissileSpawn", "targetname" );
	//assertEX( remoteMissileSpawnArray.size > 0 && getMapCustom( "map" ) != "", "No remote missile spawn points found.  Contact friendly neighborhood designer" );
	
	foreach ( spawn in remoteMissileSpawnArray )
	{
		if ( isdefined( spawn.target ) )
		{
			spawn.targetent = getent( spawn.target, "targetname" );
		}
	}
	
	if ( remoteMissileSpawnArray.size > 0 )
	{
		remoteMissileSpawn = player maps\mp\killstreaks\_remotemissile::getbestspawnpoint( remoteMissileSpawnArray );
	}
	else
	{
		remoteMissileSpawn = undefined;
	}
	
	if ( isdefined( remoteMissileSpawn ) )
	{
		startPos = remoteMissileSpawn.origin;
		targetPos = remoteMissileSpawn.targetent.origin;
		
		//thread drawLine( startPos, targetPos, 30, (0,1,0) );
		
		vector = vectornormalize( startPos - targetPos );
		startPos = vector * 14000 + targetPos;
		
		//thread drawLine( startPos, targetPos, 15, (1,0,0) );
		
		rocket = magicbullet( "remotemissile_projectile_mp", startpos, targetPos, player );
	}
	else
	{
		upVector = ( 0, 0, level.missileremotelaunchvert );
		backDist = level.missileremotelaunchhorz;
		targetDist = level.missileremotelaunchtargetdist;
		
		forward = anglestoforward( player.angles );
		startpos = player.origin + upVector + forward * backDist * -1;
		targetPos = player.origin + forward * targetDist;
		
		rocket = magicbullet( "remotemissile_projectile_mp", startpos, targetPos, player );
	}
	
	if ( !isdefined( rocket ) )
	{
		player maps\mp\_utility::clearusingremote();
		return;
	}
	
	rocket thread maps\mp\gametypes\_weapons::addmissiletosighttraces( player.team );
	
	// rocket thread maps\mp\killstreaks\_remotemissile::handledamage(); // gsc-tool wrong token, its okay, this func is useless anyway
	
	rocket.lifeid = lifeId;
	rocket.type = "remote";
	MissileEyesFix( player, rocket );
}

/*
	Make player ref attach to rocket ent
*/
MissileEyesFix( player, rocket )
{
	//level endon ( "game_ended" );
	player endon( "joined_team" );
	player endon( "joined_spectators" );
	
	rocket thread maps\mp\killstreaks\_remotemissile::rocket_cleanupondeath();
	player thread maps\mp\killstreaks\_remotemissile::player_cleanupongameended( rocket );
	player thread maps\mp\killstreaks\_remotemissile::player_cleanuponteamchange( rocket );
	
	player visionsetmissilecamforplayer( "black_bw", 0 );
	
	player endon ( "disconnect" );
	
	if ( isdefined( rocket ) )
	{
		player visionsetmissilecamforplayer( game["thermal_vision"], 1.0 );
		player thermalvisionon();
		player thread maps\mp\killstreaks\_remotemissile::delayedfofoverlay();
		player cameralinkto( rocket, "tag_origin" );
		player controlslinkto( rocket );
		
		// our additions
		player.rocket = rocket;
		rocket.owner = player;
		
		if ( getdvarint( "camera_thirdPerson" ) )
		{
			player maps\mp\_utility::setthirdpersondof( false );
		}
		
		rocket waittill( "death" );
		player thermalvisionoff();
		
		// is defined check required because remote missile doesnt handle lifetime explosion gracefully
		// instantly deletes its self after an explode and death notify
		if ( isdefined( rocket ) )
		{
			player maps\mp\_matchdata::logkillstreakevent( "predator_missile", rocket.origin );
		}
		
		player controlsunlink();
		player maps\mp\_utility::freezecontrolswrapper( true );
		player.rocket = undefined; // our addition
		
		// If a player gets the final kill with a hellfire, level.gameEnded will already be true at this point
		if ( !level.gameended || isdefined( player.finalkill ) )
		{
			player thread maps\mp\killstreaks\_remotemissile::staticeffect( 0.5 );
		}
		
		wait ( 0.5 );
		
		player thermalvisionfofoverlayoff();
		
		player cameraunlink();
		
		if ( getdvarint( "camera_thirdPerson" ) )
		{
			player maps\mp\_utility::setthirdpersondof( true );
		}
		
	}
	
	player maps\mp\_utility::clearusingremote();
}

// ===== _bot_internal =====
/*
	_bot_internal
	Author: INeedGames
	Date: 05/11/2021
	The interal workings of the bots.
	Bots will do the basics, aim, move.
*/


/*
	When a bot is added (once ever) to the game (before connected).
	We init all the persistent variables here.
*/
added()
{
	self endon( "disconnect" );
	
	self.pers[ "bots" ] = [];
	
	self.pers[ "bots" ][ "skill" ] = [];
	self.pers[ "bots" ][ "skill" ][ "base" ] = 7; // a base knownledge of the bot
	self.pers[ "bots" ][ "skill" ][ "aim_time" ] = 0.05; // how long it takes for a bot to aim to a location
	self.pers[ "bots" ][ "skill" ][ "init_react_time" ] = 0; // the reaction time of the bot for inital targets
	self.pers[ "bots" ][ "skill" ][ "reaction_time" ] = 0; // reaction time for the bots of reoccuring targets
	self.pers[ "bots" ][ "skill" ][ "no_trace_ads_time" ] = 2500; // how long a bot ads's when they cant see the target
	self.pers[ "bots" ][ "skill" ][ "no_trace_look_time" ] = 10000; // how long a bot will look at a target's last position
	self.pers[ "bots" ][ "skill" ][ "remember_time" ] = 25000; // how long a bot will remember a target before forgetting about it when they cant see the target
	self.pers[ "bots" ][ "skill" ][ "fov" ] = -1; // the fov of the bot, -1 being 360, 1 being 0
	self.pers[ "bots" ][ "skill" ][ "dist_max" ] = 100000 * 2; // the longest distance a bot will target
	self.pers[ "bots" ][ "skill" ][ "dist_start" ] = 100000; // the start distance before bot's target abilitys diminish
	self.pers[ "bots" ][ "skill" ][ "spawn_time" ] = 0; // how long a bot waits after spawning before targeting, etc
	self.pers[ "bots" ][ "skill" ][ "help_dist" ] = 10000; // how far a bot has awareness
	self.pers[ "bots" ][ "skill" ][ "semi_time" ] = 0.05; // how fast a bot shoots semiauto
	self.pers[ "bots" ][ "skill" ][ "shoot_after_time" ] = 1; // how long a bot shoots after target dies/cant be seen
	self.pers[ "bots" ][ "skill" ][ "aim_offset_time" ] = 1; // how long a bot correct's their aim after targeting
	self.pers[ "bots" ][ "skill" ][ "aim_offset_amount" ] = 1; // how far a bot's incorrect aim is
	self.pers[ "bots" ][ "skill" ][ "bone_update_interval" ] = 0.05; // how often a bot changes their bone target
	self.pers[ "bots" ][ "skill" ][ "bones" ] = "j_head"; // a list of comma seperated bones the bot will aim at
	self.pers[ "bots" ][ "skill" ][ "ads_fov_multi" ] = 0.5; // a factor of how much ads to reduce when adsing
	self.pers[ "bots" ][ "skill" ][ "ads_aimspeed_multi" ] = 0.5; // a factor of how much more aimspeed delay to add
	
	self.pers[ "bots" ][ "behavior" ] = [];
	self.pers[ "bots" ][ "behavior" ][ "strafe" ] = 50; // percentage of how often the bot strafes a target
	self.pers[ "bots" ][ "behavior" ][ "nade" ] = 50; // percentage of how often the bot will grenade
	self.pers[ "bots" ][ "behavior" ][ "sprint" ] = 50; // percentage of how often the bot will sprint
	self.pers[ "bots" ][ "behavior" ][ "camp" ] = 50; // percentage of how often the bot will camp
	self.pers[ "bots" ][ "behavior" ][ "follow" ] = 50; // percentage of how often the bot will follow
	self.pers[ "bots" ][ "behavior" ][ "crouch" ] = 10; // percentage of how often the bot will crouch
	self.pers[ "bots" ][ "behavior" ][ "switch" ] = 1; // percentage of how often the bot will switch weapons
	self.pers[ "bots" ][ "behavior" ][ "class" ] = 1; // percentage of how often the bot will change classes
	self.pers[ "bots" ][ "behavior" ][ "jump" ] = 100; // percentage of how often the bot will jumpshot and dropshot
	
	self.pers[ "bots" ][ "behavior" ][ "quickscope" ] = false; // is a quickscoper
	self.pers[ "bots" ][ "behavior" ][ "initswitch" ] = 10; // percentage of how often the bot will switch weapons on spawn
	
	self.pers[ "bots" ][ "unlocks" ] = [];
}

/*
	When a bot connects to the game.
	This is called when a bot is added and when multiround gamemode starts.
*/
connected()
{
	self endon( "disconnect" );
	
	s = spawnstruct();
	s.skill = spawnstruct();
	s.behavior = spawnstruct();
	
	self.bot_pers = s;
	skill = s.skill;
	behavior = s.behavior;
	
	skill.base = self.pers[ "bots" ][ "skill" ][ "base" ];
	skill.aim_time = self.pers[ "bots" ][ "skill" ][ "aim_time" ];
	skill.init_react_time = self.pers[ "bots" ][ "skill" ][ "init_react_time" ];
	skill.reaction_time = self.pers[ "bots" ][ "skill" ][ "reaction_time" ];
	skill.no_trace_ads_time = self.pers[ "bots" ][ "skill" ][ "no_trace_ads_time" ];
	skill.no_trace_look_time = self.pers[ "bots" ][ "skill" ][ "no_trace_look_time" ];
	skill.remember_time = self.pers[ "bots" ][ "skill" ][ "remember_time" ];
	skill.fov = self.pers[ "bots" ][ "skill" ][ "fov" ];
	skill.dist_max = self.pers[ "bots" ][ "skill" ][ "dist_max" ];
	skill.dist_start = self.pers[ "bots" ][ "skill" ][ "dist_start" ];
	skill.spawn_time = self.pers[ "bots" ][ "skill" ][ "spawn_time" ];
	skill.help_dist = self.pers[ "bots" ][ "skill" ][ "help_dist" ];
	skill.semi_time = self.pers[ "bots" ][ "skill" ][ "semi_time" ];
	skill.shoot_after_time = self.pers[ "bots" ][ "skill" ][ "shoot_after_time" ];
	skill.aim_offset_time = self.pers[ "bots" ][ "skill" ][ "aim_offset_time" ];
	skill.aim_offset_amount = self.pers[ "bots" ][ "skill" ][ "aim_offset_amount" ];
	skill.bone_update_interval = self.pers[ "bots" ][ "skill" ][ "bone_update_interval" ];
	skill.bones = self.pers[ "bots" ][ "skill" ][ "bones" ];
	skill.ads_fov_multi = self.pers[ "bots" ][ "skill" ][ "ads_fov_multi" ];
	skill.ads_aimspeed_multi = self.pers[ "bots" ][ "skill" ][ "ads_aimspeed_multi" ];
	
	behavior.strafe = self.pers[ "bots" ][ "behavior" ][ "strafe" ];
	behavior.nade = self.pers[ "bots" ][ "behavior" ][ "nade" ];
	behavior.sprint = self.pers[ "bots" ][ "behavior" ][ "sprint" ];
	behavior.camp = self.pers[ "bots" ][ "behavior" ][ "camp" ];
	behavior.follow = self.pers[ "bots" ][ "behavior" ][ "follow" ];
	behavior.crouch = self.pers[ "bots" ][ "behavior" ][ "crouch" ];
	behavior.switch_weapon = self.pers[ "bots" ][ "behavior" ][ "switch" ];
	behavior.class = self.pers[ "bots" ][ "behavior" ][ "class" ];
	behavior.jump = self.pers[ "bots" ][ "behavior" ][ "jump" ];
	
	behavior.quickscope = self.pers[ "bots" ][ "behavior" ][ "quickscope" ];
	behavior.initswitch = self.pers[ "bots" ][ "behavior" ][ "initswitch" ];
	
	s.unlocks = self.pers[ "bots" ][ "unlocks" ];
	self.pers[ "bots" ] = undefined;
	
	self.bot = spawnstruct();
	
	self resetBotVars();
	
	self thread onPlayerSpawned();
	
	self thread applyPersOnGameEnd();
}

/*
	When the game ends, we save the bot_pers struct to the persistent dictionary.
*/
applyPersOnGameEnd()
{
	self endon( "disconnect" );
	
	level waittill( "game_ended" );
	
	bot_pers = self.bot_pers;
	skill = bot_pers.skill;
	behavior = bot_pers.behavior;
	
	self.pers[ "bots" ] = [];
	
	self.pers[ "bots" ][ "skill" ] = [];
	self.pers[ "bots" ][ "skill" ][ "base" ] = skill.base;
	self.pers[ "bots" ][ "skill" ][ "aim_time" ] = skill.aim_time;
	self.pers[ "bots" ][ "skill" ][ "init_react_time" ] = skill.init_react_time;
	self.pers[ "bots" ][ "skill" ][ "reaction_time" ] = skill.reaction_time;
	self.pers[ "bots" ][ "skill" ][ "no_trace_ads_time" ] = skill.no_trace_ads_time;
	self.pers[ "bots" ][ "skill" ][ "no_trace_look_time" ] = skill.no_trace_look_time;
	self.pers[ "bots" ][ "skill" ][ "remember_time" ] = skill.remember_time;
	self.pers[ "bots" ][ "skill" ][ "fov" ] = skill.fov;
	self.pers[ "bots" ][ "skill" ][ "dist_max" ] = skill.dist_max;
	self.pers[ "bots" ][ "skill" ][ "dist_start" ] = skill.dist_start;
	self.pers[ "bots" ][ "skill" ][ "spawn_time" ] = skill.spawn_time;
	self.pers[ "bots" ][ "skill" ][ "help_dist" ] = skill.help_dist;
	self.pers[ "bots" ][ "skill" ][ "semi_time" ] = skill.semi_time;
	self.pers[ "bots" ][ "skill" ][ "shoot_after_time" ] = skill.shoot_after_time;
	self.pers[ "bots" ][ "skill" ][ "aim_offset_time" ] = skill.aim_offset_time;
	self.pers[ "bots" ][ "skill" ][ "aim_offset_amount" ] = skill.aim_offset_amount;
	self.pers[ "bots" ][ "skill" ][ "bone_update_interval" ] = skill.bone_update_interval;
	self.pers[ "bots" ][ "skill" ][ "bones" ] = skill.bones;
	self.pers[ "bots" ][ "skill" ][ "ads_fov_multi" ] = skill.ads_fov_multi;
	self.pers[ "bots" ][ "skill" ][ "ads_aimspeed_multi" ] = skill.ads_aimspeed_multi;
	
	self.pers[ "bots" ][ "behavior" ] = [];
	self.pers[ "bots" ][ "behavior" ][ "strafe" ] = behavior.strafe;
	self.pers[ "bots" ][ "behavior" ][ "nade" ] = behavior.nade;
	self.pers[ "bots" ][ "behavior" ][ "sprint" ] = behavior.sprint;
	self.pers[ "bots" ][ "behavior" ][ "camp" ] = behavior.camp;
	self.pers[ "bots" ][ "behavior" ][ "follow" ] = behavior.follow;
	self.pers[ "bots" ][ "behavior" ][ "crouch" ] = behavior.crouch;
	self.pers[ "bots" ][ "behavior" ][ "switch" ] = behavior.switch_weapon;
	self.pers[ "bots" ][ "behavior" ][ "class" ] = behavior.class;
	self.pers[ "bots" ][ "behavior" ][ "jump" ] = behavior.jump;
	
	self.pers[ "bots" ][ "behavior" ][ "quickscope" ] = behavior.quickscope;
	self.pers[ "bots" ][ "behavior" ][ "initswitch" ] = behavior.initswitch;
	
	self.pers[ "bots" ][ "unlocks" ] = bot_pers.unlocks;
}

/*
	The callback hook for when the bot gets killed.
*/
onKilled( eInflictor, eAttacker, iDamage, sMeansOfDeath, sWeapon, vDir, sHitLoc, timeOffset, deathAnimDuration )
{
}

/*
	The callback hook when the bot gets damaged.
*/
onDamage( eInflictor, eAttacker, iDamage, iDFlags, sMeansOfDeath, sWeapon, vPoint, vDir, sHitLoc, timeOffset )
{
}

/*
	We clear all of the script variables and other stuff for the bots.
*/
resetBotVars()
{
	self.bot.script_target = undefined;
	self.bot.script_target_offset = undefined;
	self.bot.targets = [];
	self.bot.target = undefined;
	self.bot.target_this_frame = undefined;
	self.bot.jav_loc = undefined;
	self.bot.after_target = undefined;
	self.bot.after_target_pos = undefined;
	
	self.bot.script_aimpos = undefined;
	
	self.bot.script_goal = undefined;
	self.bot.script_goal_dist = 0.0;
	
	self.bot.next_wp = -1;
	self.bot.second_next_wp = -1;
	self.bot.towards_goal = undefined;
	self.bot.astar = [];
	self.bot.moveto = self.origin;
	self.bot.moveorigin = self.origin;
	self.bot.stop_move = false;
	self.bot.greedy_path = false;
	self.bot.climbing = false;
	self.bot.wantsprint = false;
	self.bot.last_next_wp = -1;
	self.bot.last_second_next_wp = -1;
	
	self.bot.isfrozen = false;
	self.bot.sprintendtime = -1;
	self.bot.isreloading = false;
	self.bot.issprinting = false;
	self.bot.isfragging = false;
	self.bot.issmoking = false;
	self.bot.isfraggingafter = false;
	self.bot.issmokingafter = false;
	self.bot.isknifing = false;
	self.bot.isknifingafter = false;
	self.bot.knifing_target = undefined;
	
	self.bot.semi_time = false;
	self.bot.jump_time = undefined;
	self.bot.last_fire_time = -1;
	
	self.bot.is_cur_full_auto = false;
	self.bot.cur_weap_dist_multi = 1;
	self.bot.is_cur_sniper = false;
	self.bot.is_cur_akimbo = false;
	
	self.bot.prio_objective = false;
	
	self.bot.rand = randomint( 100 );
	
	self BotBuiltinBotStop();
}

/*
	When the bot spawns.
*/
onPlayerSpawned()
{
	self endon( "disconnect" );
	
	for ( ;; )
	{
		self waittill( "spawned_player" );
		
		self resetBotVars();
		self thread onWeaponChange();
		self thread onLastStand();
		
		self thread reload_watch();
		self thread sprint_watch();
		
		self thread watchUsingRemote();
		
		self thread spawned();
	}
}

/*
	Sets the factor of distance for a weapon
*/
SetWeaponDistMulti( weap )
{
	if ( weap == "none" )
	{
		return 1;
	}
	
	switch ( weaponclass( weap ) )
	{
		case "rifle":
			return 0.9;
			
		case "smg":
			return 0.7;
			
		case "pistol":
			return 0.5;
			
		default:
			return 1;
	}
}

/*
	Is the weap a sniper
*/
IsWeapSniper( weap )
{
	if ( weap == "none" )
	{
		return false;
	}
	
	if ( weaponclass( weap ) != "sniper" )
	{
		return false;
	}
	
	return true;
}

/*
	When the bot changes weapon.
*/
onWeaponChange()
{
	self endon( "disconnect" );
	self endon( "death" );
	
	first = true;
	
	for ( ;; )
	{
		newWeapon = undefined;
		
		if ( first )
		{
			first = false;
			newWeapon = self getcurrentweapon();
		}
		else
		{
			self waittill( "weapon_change", newWeapon );
		}
		
		self.bot.is_cur_full_auto = WeaponIsFullAuto( newWeapon );
		self.bot.cur_weap_dist_multi = SetWeaponDistMulti( newWeapon );
		self.bot.is_cur_sniper = IsWeapSniper( newWeapon );
		self.bot.is_cur_akimbo = issubstr( newWeapon, "_akimbo" );
	}
}

/*
	Update's the bot if it is reloading.
*/
reload_watch()
{
	self endon( "disconnect" );
	self endon( "death" );
	
	for ( ;; )
	{
		self waittill( "reload_start" );
		self.bot.isreloading = true;
		
		while ( true )
		{
			if ( self maps\mp\_utility::waittill_any_timeout( 7.5, "reload" ) == "timeout" )
			{
				break;
			}
			
			if ( self getweaponammoclip( self getcurrentweapon() ) >= weaponclipsize( self getcurrentweapon() ) )
			{
				break;
			}
		}
		
		self.bot.isreloading = false;
	}
}

/*
	Updates the bot if it is sprinting.
*/
sprint_watch()
{
	self endon( "disconnect" );
	self endon( "death" );
	
	for ( ;; )
	{
		self waittill( "sprint_begin" );
		self.bot.issprinting = true;
		self waittill( "sprint_end" );
		self.bot.issprinting = false;
		self.bot.sprintendtime = gettime();
	}
}

/*
	When the bot enters laststand, we fix the weapons
*/
onLastStand()
{
	self endon( "disconnect" );
	self endon( "death" );
	
	while ( true )
	{
		while ( !self inLastStand() )
		{
			wait 0.05;
		}
		
		self notify( "kill_goal" );
		
		while ( self inLastStand() )
		{
			wait 0.05;
		}
	}
}

/*
	When the bot uses a remote killstreak
*/
watchUsingRemote()
{
	self endon( "disconnect" );
	self endon( "spawned_player" );
	
	for ( ;; )
	{
		wait 1;
		
		if ( !isalive( self ) )
		{
			return;
		}
		
		if ( !self maps\mp\_utility::isusingremote() )
		{
			continue;
		}
		
		if ( isdefined( level.chopper ) && isdefined( level.chopper.gunner ) && level.chopper.gunner == self )
		{
			self watchUsingMinigun();
		}
		
		if ( isdefined( level.ac130player ) && level.ac130player == self )
		{
			self thread watchAc130Weapon();
			self watchUsingAc130();
		}
		
		if ( isdefined( level.remote_mortar ) && isdefined( level.remote_mortar.owner ) && level.remote_mortar.owner == self )
		{
			self watchUsingMortar();
		}
		
		if ( isdefined( self.using_remote_tank ) && self.using_remote_tank )
		{
			self watchUsingTank();
			
			self.remotetank = undefined;
		}
		
		if ( isdefined( self.remoteuav ) )
		{
			self watchUsingUav();
		}
		
		if ( isdefined( self.using_remote_turret ) && self.using_remote_turret )
		{
			self watchUsingTurret();
		}
		
		if ( isdefined( self.rocket ) )
		{
			self watchUsingPred();
			self BotBuiltinBotAction( "-remote" );
		}
		
		self.bot.targets = [];
		self notify( "kill_goal" );
	}
}

/*
	Returns the angle delta
*/
getRemoteAngleSpeed( len )
{
	furthest = 10.0;
	max_speed = 127;
	
	switch ( self.bot_pers.skill.base )
	{
		case 1:
			furthest = 5.0;
			max_speed = 20;
			break;
			
		case 2:
			furthest = 6.0;
			max_speed = 35;
			break;
			
		case 3:
			furthest = 7.0;
			max_speed = 55;
			break;
			
		case 4:
			furthest = 8.0;
			max_speed = 65;
			break;
			
		case 5:
			furthest = 9.0;
			max_speed = 75;
			break;
			
		case 6:
			furthest = 10.0;
			max_speed = 100;
			break;
			
		case 7:
			furthest = 15.0;
			max_speed = 127;
			break;
	}
	
	if ( len >= furthest )
	{
		return max_speed;
	}
	
	if ( len <= 0.0 )
	{
		return 0;
	}
	
	return Round( ( len / furthest ) * max_speed );
}

/*
	time to boost the rocket
*/
getRemoteBoostTime()
{
	switch ( self.bot_pers.skill.base )
	{
		case 1:
			return 99999;
			
		case 2:
			return 15000;
			
		case 3:
			return 10000;
			
		case 4:
			return 5000;
			
		case 5:
			return 2500;
			
		case 6:
			return 1000;
			
		case 7:
			return 500;
			
		default:
			return 500;
	}
}

/*
	While in rocket
*/
watchUsingPred()
{
	self.rocket endon( "death" );
	
	self BotBuiltinBotRemoteAngles( 0, 0 );
	self BotBuiltinBotAction( "+remote" );
	
	pressedFire = false;
	sTime = gettime();
	
	while ( isdefined( self.rocket ) )
	{
		self.bot.targets = []; // dont want to fire from aim thread
		// because geteye doesnt return the eye of the missile
		
		target = undefined;
		myeye = self.rocket.origin;
		myangles = self.rocket.angles;
		bestfov = 0.0;
		
		for ( i = level.players.size - 1; i >= 0; i-- )
		{
			player = level.players[ i ];
			
			if ( !isdefined( player ) || !isdefined( player.team ) )
			{
				continue;
			}
			
			if ( player == self || ( level.teambased && player.team == self.team ) )
			{
				continue;
			}
			
			if ( player.sessionstate != "playing" || !maps\mp\_utility::isreallyalive( player ) )
			{
				continue;
			}
			
			if ( player maps\mp\_utility::_hasperk( "specialty_blindeye" ) )
			{
				continue;
			}
			
			if ( !bullettracepassed( myeye, player.origin + ( 0, 0, 25 ), false, self.rocket ) )
			{
				continue;
			}
			
			thisfov = getConeDot( player.origin, myeye, myangles );
			
			if ( thisfov < 0.75 )
			{
				continue;
			}
			
			if ( isdefined( target ) && thisfov < bestfov )
			{
				continue;
			}
			
			target = player;
			bestfov = thisfov;
		}
		
		if ( isdefined( target ) )
		{
			if ( !pressedFire && gettime() - sTime > self getRemoteBoostTime() )
			{
				pressedFire = true;
				self thread pressFire();
			}
			
			if ( bestfov < 0.999995 && distancesquared( target.origin, myeye ) > 256 * 256 )
			{
				angles = vectortoangles( ( target.origin - myeye ) - anglestoforward( myangles ) );
				angles -= myangles;
				angles = ( angleclamp180( angles[ 0 ] ), angleclamp180( angles[ 1 ] ), 0 );
				angles = vectornormalize( angles ) * self getRemoteAngleSpeed( length( angles ) );
				
				self BotBuiltinBotRemoteAngles( int( angles[ 0 ] ), int( angles[ 1 ] ) );
			}
			else
			{
				self BotBuiltinBotRemoteAngles( 0, 0 );
			}
		}
		else
		{
			self BotBuiltinBotRemoteAngles( 0, 0 );
		}
		
		wait 0.05;
	}
}

/*
	watchUsingTurret
*/
watchUsingTurret()
{
	if ( !isdefined( self.remoteturretlist ) || !isdefined( self.remoteturretlist[ 0 ] ) )
	{
		return;
	}
	
	turret = self.remoteturretlist[ 0 ];
	
	turret endon( "death" );
	
	while ( isdefined( self.using_remote_turret ) && self.using_remote_turret )
	{
		if ( self getcurrentweapon() != "killstreak_remote_turret_remote_mp" )
		{
			self switchtoweapon( "killstreak_remote_turret_remote_mp" );
		}
		
		if ( isdefined( self.bot.target ) )
		{
			self thread pressFire();
		}
		
		wait 0.05;
	}
}

/*
	Uses tank
*/
watchUsingTank()
{
	tankKeys = getarraykeys( level.ugvs );
	tank = undefined;
	
	for ( i = tankKeys.size - 1; i >= 0; i-- )
	{
		tempTank = level.ugvs[ tankKeys[ i ] ];
		
		if ( !isdefined( tempTank ) )
		{
			continue;
		}
		
		if ( !isdefined( tempTank.owner ) )
		{
			continue;
		}
		
		if ( tempTank.owner == self )
		{
			tank = tempTank;
			break;
		}
	}
	
	tankKeys = undefined;
	
	if ( !isdefined( tank ) )
	{
		return;
	}
	
	self.remotetank = tank;
	
	self thread useTankRocket( tank );
	
	tank endon( "death" );
	
	while ( isdefined( self.using_remote_tank ) && self.using_remote_tank )
	{
		if ( self getcurrentweapon() != "killstreak_remote_tank_remote_mp" )
		{
			self switchtoweapon( "killstreak_remote_tank_remote_mp" );
		}
		
		if ( isdefined( self.bot.target ) )
		{
			self thread pressFire();
		}
		
		wait 0.05;
	}
}

/*
	useTankRocket
*/
useTankRocket( tank )
{
	tank endon( "death" );
	self endon( "disconnect" );
	self endon( "spawned_player" );
	
	while ( isdefined( self.using_remote_tank ) && self.using_remote_tank )
	{
		wait 3.5;
		
		if ( isdefined( self.bot.target ) )
		{
			self thread pressfrag();
		}
	}
}

/*
	Uses uav
*/
watchUsingUav()
{
	self.remoteuav endon( "end_remote" );
	
	while ( isdefined( self.remoteuav ) )
	{
		if ( self getcurrentweapon() != "uav_remote_mp" )
		{
			self switchtoweapon( "uav_remote_mp" );
		}
		
		if ( isdefined( self.lockedtarget ) )
		{
			self notify( "remoteUAV_tag" );
		}
		
		wait 0.05;
	}
}

/*
	Uses mortar
*/
watchUsingMortar()
{
	level.remote_mortar endon( "remote_done" );
	
	while ( isdefined( level.remote_mortar ) && isdefined( level.remote_mortar.owner ) && level.remote_mortar.owner == self )
	{
		if ( self getcurrentweapon() != "mortar_remote_mp" )
		{
			self switchtoweapon( "mortar_remote_mp" );
		}
		
		if ( isdefined( self.bot.target ) )
		{
			self thread pressFire();
		}
		
		wait 0.05;
	}
}

/*
	WHen it uses the helicopter minigun
*/
watchUsingMinigun()
{
	self endon( "heliPlayer_removed" );
	
	while ( isdefined( level.chopper ) && isdefined( level.chopper.gunner ) && level.chopper.gunner == self )
	{
		if ( self getcurrentweapon() != "heli_remote_mp" )
		{
			self switchtoweapon( "heli_remote_mp" );
		}
		
		if ( isdefined( self.bot.target ) )
		{
			self thread pressFire();
		}
		
		wait 0.05;
	}
}

/*
	When it uses the ac130
*/
watchAc130Weapon()
{
	self endon( "ac130player_removed" );
	self endon( "disconnect" );
	self endon( "spawned_player" );
	
	while ( isdefined( level.ac130player ) && level.ac130player == self )
	{
		curWeap = self getcurrentweapon();
		
		if ( curWeap != "ac130_105mm_mp" && curWeap != "ac130_40mm_mp" && curWeap != "ac130_25mm_mp" )
		{
			self switchtoweapon( "ac130_105mm_mp" );
		}
		
		if ( isdefined( self.bot.target ) )
		{
			self thread pressFire();
		}
		
		wait 0.05;
	}
}

/*
	Swap between the ac130 weapons while in it
*/
watchUsingAc130()
{
	self endon( "ac130player_removed" );
	
	while ( isdefined( level.ac130player ) && level.ac130player == self )
	{
		self switchtoweapon( "ac130_105mm_mp" );
		wait 1 + randomint( 2 );
		self switchtoweapon( "ac130_40mm_mp" );
		wait 2 + randomint( 2 );
		self switchtoweapon( "ac130_25mm_mp" );
		wait 3 + randomint( 2 );
	}
}

/*
	We wait for a time defined by the bot's difficulty and start all threads that control the bot.
*/
spawned()
{
	self endon( "disconnect" );
	self endon( "death" );
	
	wait self.bot_pers.skill.spawn_time;
	
	self thread doBotMovement();
	
	self thread grenade_danager();
	self thread target();
	self thread updateBones();
	self thread aim();
	self thread check_reload();
	self thread stance();
	self thread onNewEnemy();
	self thread walk();
	self thread watchHoldBreath();
	self thread watchGrenadeFire();
	self thread watchPickupGun();
	
	self notify( "bot_spawned" );
}

/*
	watchPickupGun
*/
watchPickupGun()
{
	self endon( "disconnect" );
	self endon( "death" );
	
	for ( ;; )
	{
		wait 1;
		
		if ( self usebuttonpressed() )
		{
			continue;
		}
		
		// todo have bots use turrets instead of just kicking them off of it
		if ( isdefined( self.turret ) )
		{
			self thread use( 0.5 );
			continue;
		}
		
		weap = self getcurrentweapon();
		
		if ( weap != "none" && self getammocount( weap ) )
		{
			continue;
		}
		
		self thread use( 0.5 );
	}
}

/*
	Watches when the bot fires a grenade
*/
watchGrenadeFire()
{
	self endon( "disconnect" );
	self endon( "death" );
	
	for ( ;; )
	{
		self waittill( "grenade_fire", nade, weapname );
		
		if ( !isdefined( nade ) )
		{
			continue;
		}
		
		if ( weapname == "c4_mp" )
		{
			self thread watchC4Thrown( nade );
		}
	}
}

/*
	Watches the c4
*/
watchC4Thrown( c4 )
{
	self endon( "disconnect" );
	c4 endon( "death" );
	
	wait 0.5;
	
	for ( ;; )
	{
		wait 1 + randomint( 50 ) * 0.05;
		
		shouldBreak = false;
		
		for ( i = 0; i < level.players.size; i++ )
		{
			player = level.players[ i ];
			
			if ( player == self )
			{
				continue;
			}
			
			if ( ( level.teambased && self.team == player.team ) || player.sessionstate != "playing" || !maps\mp\_utility::isreallyalive( player ) )
			{
				continue;
			}
			
			if ( distancesquared( c4.origin, player.origin ) > 200 * 200 )
			{
				continue;
			}
			
			if ( !bullettracepassed( c4.origin, player.origin + ( 0, 0, 25 ), false, c4 ) )
			{
				continue;
			}
			
			shouldBreak = true;
		}
		
		if ( shouldBreak )
		{
			break;
		}
	}
	
	weap = self getcurrentweapon();
	
	if ( weap != "c4_mp" )
	{
		self notify( "alt_detonate" );
	}
	else
	{
		self thread pressFire();
	}
}

/*
	Bot moves towards the point
*/
doBotMovement_loop( data )
{
	if ( isdefined( self.remoteuav ) )
	{
		self.bot.moveorigin = self.remoteuav.origin - ( 0, 0, 50 );
	}
	else if ( isdefined( self.remotetank ) )
	{
		self.bot.moveorigin = self.remotetank.origin;
	}
	else
	{
		self.bot.moveorigin = self.origin;
	}
	
	waittillframeend;
	move_To = self.bot.moveto;
	angles = self getplayerangles();
	dir = ( 0, 0, 0 );
	
	if ( distancesquared( self.bot.moveorigin, move_To ) >= 49 )
	{
		cosa = cos( 0 - angles[ 1 ] );
		sina = sin( 0 - angles[ 1 ] );
		
		// get the direction
		dir = move_To - self.bot.moveorigin;
		
		// rotate our direction according to our angles
		dir = ( dir[ 0 ] * cosa - dir[ 1 ] * sina,
				dir[ 0 ] * sina + dir[ 1 ] * cosa,
				0 );
				
		// make the length 127
		dir = vectornormalize( dir ) * 127;
		
		// invert the second component as the engine requires this
		dir = ( dir[ 0 ], 0 - dir[ 1 ], 0 );
	}
	
	// climb through windows
	if ( self ismantling() )
	{
		data.wasmantling = true;
		self crouch();
	}
	else if ( data.wasmantling )
	{
		data.wasmantling = false;
		self stand();
	}
	
	startPos = self.origin + ( 0, 0, 50 );
	startPosForward = startPos + anglestoforward( ( 0, angles[ 1 ], 0 ) ) * 25;
	bt = bullettrace( startPos, startPosForward, false, self );
	
	if ( bt[ "fraction" ] >= 1 )
	{
		// check if need to jump
		bt = bullettrace( startPosForward, startPosForward - ( 0, 0, 40 ), false, self );
		
		if ( bt[ "fraction" ] < 1 && bt[ "normal" ][ 2 ] > 0.9 && data.i > 1.5 && !self isonladder() )
		{
			data.i = 0;
			self thread jump();
		}
	}
	// check if need to knife glass
	else if ( bt[ "surfacetype" ] == "glass" )
	{
		if ( data.i > 1.5 )
		{
			data.i = 0;
			self thread knife();
		}
	}
	else
	{
		// check if need to crouch
		if ( bullettracepassed( startPos - ( 0, 0, 25 ), startPosForward - ( 0, 0, 25 ), false, self ) && !self.bot.climbing )
		{
			self crouch();
		}
	}
	
	// move!
	if ( ( self.bot.wantsprint && self.bot.issprinting ) || isdefined( self.bot.knifing_target ) )
	{
		dir = ( 127, dir[ 1 ], 0 );
	}
	
	self BotBuiltinBotMovement( int( dir[ 0 ] ), int( dir[ 1 ] ) );
	
	if ( isdefined( self.remoteuav ) )
	{
		if ( abs( move_To[ 2 ] - self.bot.moveorigin[ 2 ] ) > 12 )
		{
			if ( move_To[ 2 ] > self.bot.moveorigin[ 2 ] )
			{
				self thread gostand();
			}
			else
			{
				self thread sprint();
			}
		}
	}
}

/*
	Bot moves towards the point
*/
doBotMovement()
{
	self endon( "disconnect" );
	self endon( "spawned_player" );
	
	data = spawnstruct();
	data.wasmantling = false;
	
	for ( data.i = 0;; data.i += 0.05 )
	{
		wait 0.05;
		
		if ( !isalive( self ) )
		{
			return;
		}
		
		self doBotMovement_loop( data );
	}
}

/*
	The hold breath thread.
*/
watchHoldBreath()
{
	self endon( "disconnect" );
	self endon( "death" );
	
	for ( ;; )
	{
		wait 1;
		
		if ( self.bot.isfrozen )
		{
			continue;
		}
		
		self holdbreath( self playerads() > 0 );
	}
}

/*
	Throws back frag grenades
*/
grenade_danager_loop()
{
	myEye = self geteye();
	
	for ( i = level.bots_fraglist.count - 1; i >= 0; i-- )
	{
		frag = level.bots_fraglist.data[ i ];
		
		if ( level.teambased && frag.team == self.team )
		{
			continue;
		}
		
		if ( lengthsquared( frag.velocity ) > 10000 )
		{
			continue;
		}
		
		if ( distancesquared( self.origin, frag.origin ) > 20000 )
		{
			continue;
		}
		
		if ( !bullettracepassed( myEye, frag.origin, false, frag.grenade ) )
		{
			continue;
		}
		
		self BotNotifyBotEvent( "throwback", "stop", frag );
		self thread frag();
		break;
	}
}

/*
	Throws back frag grenades
*/
grenade_danager()
{
	self endon( "disconnect" );
	self endon( "death" );
	
	for ( ;; )
	{
		wait 1;
		
		if ( self inLastStand() && !self maps\mp\_utility::_hasperk( "specialty_laststandoffhand" ) && !self inFinalStand() )
		{
			continue;
		}
		
		if ( self.bot.isfrozen || level.gameended || !maps\mp\_utility::gameflag( "prematch_done" ) )
		{
			continue;
		}
		
		if ( self.bot.isfraggingafter || self.bot.issmokingafter || self maps\mp\_utility::isusingremote() )
		{
			continue;
		}
		
		if ( self isDefusing() || self isPlanting() )
		{
			continue;
		}
		
		if ( !getdvarint( "bots_play_nade" ) )
		{
			continue;
		}
		
		self grenade_danager_loop();
	}
}

/*
	Bots will update its needed stance according to the nodes on the level. Will also allow the bot to sprint when it can.
*/
stance_loop()
{
	toStance = "stand";
	
	if ( self.bot.next_wp != -1 )
	{
		toStance = level.waypoints[ self.bot.next_wp ].type;
	}
	
	if ( !isdefined( toStance ) )
	{
		toStance = "crouch";
	}
	
	if ( toStance == "stand" && randomint( 100 ) <= self.bot_pers.behavior.crouch )
	{
		toStance = "crouch";
	}
	
	if ( self.hasriotshieldequipped && isdefined( self.bot.target ) && isdefined( self.bot.target.entity ) && isplayer( self.bot.target.entity ) )
	{
		toStance = "crouch";
	}
	
	if ( toStance == "climb" )
	{
		self.bot.climbing = true;
		toStance = "stand";
	}
	
	if ( toStance != "stand" && toStance != "crouch" && toStance != "prone" )
	{
		toStance = "crouch";
	}
	
	if ( toStance == "stand" )
	{
		self stand();
	}
	else if ( toStance == "crouch" )
	{
		self crouch();
	}
	else
	{
		self prone();
	}
	
	curweap = self getcurrentweapon();
	time = gettime();
	chance = self.bot_pers.behavior.sprint;
	
	if ( time - self.lastspawntime < 5000 )
	{
		chance *= 2;
	}
	
	if ( isdefined( self.bot.script_goal ) && distancesquared( self.origin, self.bot.script_goal ) > 256 * 256 )
	{
		chance *= 2;
	}
	
	if ( toStance != "stand" || self.bot.isreloading || self.bot.issprinting || self.bot.isfraggingafter || self.bot.issmokingafter )
	{
		return;
	}
	
	if ( randomint( 100 ) > chance )
	{
		return;
	}
	
	if ( isdefined( self.bot.target ) && self canFire( curweap ) && self isInRange( self.bot.target.dist, curweap ) )
	{
		return;
	}
	
	if ( self.bot.sprintendtime != -1 && time - self.bot.sprintendtime < 2000 )
	{
		return;
	}
	
	if ( !isdefined( self.bot.towards_goal ) || distancesquared( self.origin, physicstrace( self geteye(), self geteye() + anglestoforward( self getplayerangles() ) * 1024, false, undefined ) ) < level.bots_minsprintdistance || getConeDot( self.bot.towards_goal, self.origin, self getplayerangles() ) < 0.75 )
	{
		return;
	}
	
	self thread sprint();
	self thread setBotWantSprint();
}

/*
	Stops the sprint fix when goal is completed
*/
setBotWantSprint()
{
	self endon( "disconnect" );
	self endon( "death" );
	
	self notify( "setBotWantSprint" );
	self endon( "setBotWantSprint" );
	
	self.bot.wantsprint = true;
	
	self maps\mp\_utility::waittill_notify_or_timeout( "kill_goal", 10 );
	
	self.bot.wantsprint = false;
}

/*
	Bots will update its needed stance according to the nodes on the level. Will also allow the bot to sprint when it can.
*/
stance()
{
	self endon( "disconnect" );
	self endon( "death" );
	
	for ( ;; )
	{
		self maps\mp\_utility::waittill_either( "finished_static_waypoints", "new_static_waypoint" );
		
		self.bot.climbing = false;
		
		if ( self.bot.isfrozen || self maps\mp\_utility::isusingremote() )
		{
			continue;
		}
		
		self stance_loop();
	}
}

/*
	Bot will wait until firing.
*/
check_reload()
{
	self endon( "disconnect" );
	self endon( "death" );
	
	for ( ;; )
	{
		self maps\mp\_utility::waittill_notify_or_timeout( "weapon_fired", 5 );
		self thread reload_thread();
	}
}

/*
	Bot will reload after firing if needed.
*/
reload_thread()
{
	self endon( "disconnect" );
	self endon( "death" );
	self endon( "weapon_fired" );
	
	wait 2.5;
	
	if ( self.bot.isfrozen || level.gameended || !maps\mp\_utility::gameflag( "prematch_done" ) )
	{
		return;
	}
	
	if ( isdefined( self.bot.target ) || self.bot.isreloading || self.bot.isfraggingafter || self.bot.issmokingafter || self.bot.isfrozen )
	{
		return;
	}
	
	cur = self getcurrentweapon();
	
	if ( cur == "" || cur == "none" )
	{
		return;
	}
	
	if ( isweaponcliponly( cur ) || !self getweaponammostock( cur ) || self maps\mp\_utility::isusingremote() )
	{
		return;
	}
	
	maxsize = weaponclipsize( cur );
	cursize = self getweaponammoclip( cur );
	
	if ( cursize / maxsize < 0.5 )
	{
		self thread reload();
	}
}

/*
	Updates the bot's target bone
*/
updateBones()
{
	self endon( "disconnect" );
	self endon( "spawned_player" );
	
	for ( ;; )
	{
		oldbones = self.bot_pers.skill.bones;
		bones = strtok( oldbones, "," );
		
		while ( oldbones == self.bot_pers.skill.bones )
		{
			self maps\mp\_utility::waittill_any_timeout( self.bot_pers.skill.bone_update_interval, "new_enemy" );
			
			if ( !isalive( self ) )
			{
				return;
			}
			
			if ( !isdefined( self.bot.target ) )
			{
				continue;
			}
			
			self.bot.target.bone = maps\mp\_utility::random( bones );
		}
	}
}

/*
	Creates the base target obj
*/
createTargetObj( ent, theTime )
{
	obj = spawnstruct();
	obj.entity = ent;
	obj.last_seen_pos = ( 0, 0, 0 );
	obj.dist = 0;
	obj.time = theTime;
	obj.trace_time = 0;
	obj.no_trace_time = 0;
	obj.trace_time_time = 0;
	obj.rand = randomint( 100 );
	obj.didlook = false;
	obj.offset = undefined;
	obj.bone = undefined;
	obj.aim_offset = undefined;
	obj.aim_offset_base = undefined;
	
	return obj;
}

/*
	Updates the target object's difficulty missing aim, inaccurate shots
*/
updateAimOffset( obj, theTime )
{
	if ( !isdefined( obj.aim_offset_base ) )
	{
		offsetAmount = self.bot_pers.skill.aim_offset_amount;
		
		if ( offsetAmount > 0 )
		{
			obj.aim_offset_base = ( randomfloatrange( 0 - offsetAmount, offsetAmount ),
				randomfloatrange( 0 - offsetAmount, offsetAmount ),
				randomfloatrange( 0 - offsetAmount, offsetAmount ) );
		}
		else
		{
			obj.aim_offset_base = ( 0, 0, 0 );
		}
	}
	
	aimDiffTime = self.bot_pers.skill.aim_offset_time * 1000;
	objCreatedFor = obj.trace_time;
	
	if ( objCreatedFor >= aimDiffTime )
	{
		offsetScalar = 0;
	}
	else
	{
		offsetScalar = 1 - objCreatedFor / aimDiffTime;
	}
	
	obj.aim_offset = obj.aim_offset_base * offsetScalar;
}

/*
	Updates the target object to be traced Has LOS
*/
targetObjUpdateTraced( obj, daDist, lastSeenPos, theTime, isScriptObj, usingRemote, deltaTime )
{
	distClose = self.bot_pers.skill.dist_start;
	distClose *= self.bot.cur_weap_dist_multi;
	distClose *= distClose;
	
	distMax = self.bot_pers.skill.dist_max;
	distMax *= self.bot.cur_weap_dist_multi;
	distMax *= distMax;
	
	timeMulti = 1;
	
	if ( !usingRemote && !isScriptObj )
	{
		if ( daDist > distMax )
		{
			timeMulti = 0;
		}
		else if ( daDist > distClose )
		{
			timeMulti = 1 - ( ( daDist - distClose ) / ( distMax - distClose ) );
		}
	}
	
	obj.no_trace_time = 0;
	obj.trace_time += int( deltaTime * timeMulti );
	obj.dist = daDist;
	obj.last_seen_pos = lastSeenPos;
	obj.trace_time_time = theTime;
	
	self updateAimOffset( obj, theTime );
}

/*
	Updates the target object to be not traced No LOS
*/
targetObjUpdateNoTrace( obj, deltaTime )
{
	obj.no_trace_time += deltaTime;
	obj.trace_time = 0;
	obj.didlook = false;
}

/*
	Returns true if myEye can see the bone of self
*/
checkTraceForBone( myEye, boneLoc )
{
	if ( isdefined( boneLoc ) && sighttracepassed( myEye, boneLoc, false, undefined ) )
	{
		trace = bullettrace( myEye, boneLoc, false, undefined );
		
		return trace[ "fraction" ] >= 1.0 || trace[ "surfacetype" ] == "glass";
	}
	
	return false;
}

/*
	Share bone positions across bots scanning the same player this frame.
*/
canSeePlayerBones( myEye, theTime, is_engine_visible )
{
	if ( !isdefined( self.bot_tag_time ) || self.bot_tag_time != theTime )
	{
		self.bot_tag_time = theTime;
		self.bot_tag_head = self gettagorigin( "j_head" );
		
		if ( level.bots_target_more_than_head )
		{
			self.bot_tag_ankle_le = self gettagorigin( "j_ankle_le" );
			self.bot_tag_ankle_ri = self gettagorigin( "j_ankle_ri" );
		}
	}
	
	if ( checkTraceForBone( myEye, self.bot_tag_head ) )
	{
		return true;
	}
	
	if ( !level.bots_target_more_than_head )
	{
		return false;
	}
	
	if ( checkTraceForBone( myEye, self.bot_tag_ankle_le ) )
	{
		return true;
	}
	
	if ( checkTraceForBone( myEye, self.bot_tag_ankle_ri ) )
	{
		return true;
	}
	
	return false;
}

/*
	The main target thread, will update the bot's main target. Will auto target enemy players and handle script targets.
*/
target_loop( obj_info )
{
	bestTargets = [];
	bestTime = 2147483647;
	
	myEye = self geteye();
	usingRemoteUav = isdefined( self.remoteuav );
	
	if ( usingRemoteUav )
	{
		myEye = self.remoteuav gettagorigin( "tag_origin" );
	}
	
	myForward = anglestoforward( self getplayerangles() ); // the same for every player this scan
	hasTarget = isdefined( self.bot.target );
	
	theTime = gettime();
	deltaTime = theTime - obj_info.last_run_time;
	obj_info.last_run_time = theTime;
	
	// reduce fov if ads'ing
	myFov = self.bot_pers.skill.fov;
	adsAmount = self playerads();
	
	if ( adsAmount > 0 )
	{
		myFov *= 1 - self.bot_pers.skill.ads_fov_multi * adsAmount;
	}
	
	usingRemote = self maps\mp\_utility::isusingremote();
	ignoreSmoke = issubstr( self getcurrentweapon(), "_thermal" );
	vehEnt = undefined;
	
	if ( usingRemote )
	{
		if ( isdefined( level.ac130player ) && level.ac130player == self )
		{
			vehEnt = level.ac130.planemodel;
		}
		
		if ( isdefined( level.chopper ) && isdefined( level.chopper.gunner ) && level.chopper.gunner == self )
		{
			vehEnt = level.chopper;
		}
	}
	
	if ( hasTarget && !isdefined( self.bot.target.entity ) )
	{
		self.bot.target = undefined;
		hasTarget = false;
	}
	
	playercount = level.players.size;
	
	for ( i = -1; i < playercount; i++ )
	{
		obj = undefined;
		
		if ( i == -1 )
		{
			if ( !isdefined( self.bot.script_target ) )
			{
				continue;
			}
			
			ent = self.bot.script_target;
			key = ent getentitynumber() + "";
			entOrigin = ent.origin;
			daDist = distancesquared( self.origin, entOrigin );
			obj = self.bot.targets[ key ];
			isObjDef = isdefined( obj );
			
			if ( isdefined( self.bot.script_target_offset ) )
			{
				entOrigin += self.bot.script_target_offset;
			}
			
			if ( ignoreSmoke || ( SmokeTrace( myEye, entOrigin, level.smokeradius ) ) && bullettracepassed( myEye, entOrigin, false, ent ) )
			{
				if ( !isObjDef )
				{
					obj = self createTargetObj( ent, theTime );
					obj.offset = self.bot.script_target_offset;
					
					self.bot.targets[ key ] = obj;
				}
				
				self targetObjUpdateTraced( obj, daDist, entOrigin, theTime, true, usingRemote, deltaTime );
			}
			else
			{
				if ( !isObjDef )
				{
					continue;
				}
				
				self targetObjUpdateNoTrace( obj, deltaTime );
				
				if ( obj.no_trace_time > self.bot_pers.skill.remember_time )
				{
					self.bot.targets[ key ] = undefined;
					continue;
				}
			}
		}
		else
		{
			player = level.players[ i ];
			
			if ( player == self )
			{
				continue;
			}
			
			if ( ( level.teambased && self.team == player.team ) || player.sessionstate != "playing" || !maps\mp\_utility::isreallyalive( player ) )
			{
				if ( self.bot.targets.size )
				{
					key = player getentitynumber() + "";
					
					if ( isdefined( self.bot.targets[ key ] ) )
					{
						self.bot.targets[ key ] = undefined;
					}
				}
				
				continue;
			}
			
			key = player getentitynumber() + "";
			obj = self.bot.targets[ key ];
			isObjDef = isdefined( obj );
			daDist = 0;
			canTargetPlayer = false;
			
			if ( usingRemote )
			{
				canTargetPlayer = ( !player maps\mp\_utility::_hasperk( "specialty_blindeye" )
					&& bullettracepassed( myEye, player gettagorigin( "j_head" ), false, vehEnt ) );
			}
			else
			{
				daDist = distancesquared( self.origin, player.origin );
				
				is_visible_engine = self BotBuiltinBotIsClientVisible( player );
				
				// cull out expensive calls with the visibility cache from the engine
				if ( !isdefined( is_visible_engine ) || is_visible_engine || usingRemoteUav )
				{
					canTargetPlayer = ( ( ( isObjDef && obj.trace_time ) ||
						getConeDotForward( player.origin, self.origin, myForward ) >= myFov )
						
						&& ( ignoreSmoke || SmokeTrace( myEye, player.origin, level.smokeradius ) ||
						daDist < level.bots_maxknifedistance * 4 )
						
						&& player canSeePlayerBones( myEye, theTime, is_visible_engine ) );
				}
			}
			
			if ( isdefined( self.bot.target_this_frame ) && self.bot.target_this_frame == player )
			{
				self.bot.target_this_frame = undefined;
				
				canTargetPlayer = true;
			}
			
			if ( usingRemoteUav && isdefined( player.uavremotemarkedby ) )
			{
				canTargetPlayer = false;
			}
			
			if ( canTargetPlayer )
			{
				if ( !isObjDef )
				{
					obj = self createTargetObj( player, theTime );
					
					self.bot.targets[ key ] = obj;
				}
				
				self targetObjUpdateTraced( obj, daDist, player.origin, theTime, false, usingRemote, deltaTime );
			}
			else
			{
				if ( !isObjDef )
				{
					continue;
				}
				
				self targetObjUpdateNoTrace( obj, deltaTime );
				
				if ( obj.no_trace_time > self.bot_pers.skill.remember_time )
				{
					self.bot.targets[ key ] = undefined;
					continue;
				}
			}
		}
		
		if ( !isdefined( obj ) )
		{
			continue;
		}
		
		if ( theTime - obj.time < self.bot_pers.skill.init_react_time )
		{
			continue;
		}
		
		timeDiff = theTime - obj.trace_time_time;
		
		if ( timeDiff < bestTime )
		{
			bestTargets = [];
			bestTime = timeDiff;
		}
		
		if ( timeDiff == bestTime )
		{
			bestTargets[ key ] = obj;
		}
	}
	
	if ( hasTarget && isdefined( bestTargets[ self.bot.target.entity getentitynumber() + "" ] ) )
	{
		return;
	}
	
	closest = 2147483647;
	toBeTarget = undefined;
	
	bestKeys = getarraykeys( bestTargets );
	
	for ( i = bestKeys.size - 1; i >= 0; i-- )
	{
		theDist = bestTargets[ bestKeys[ i ] ].dist;
		
		if ( theDist > closest )
		{
			continue;
		}
		
		closest = theDist;
		toBeTarget = bestTargets[ bestKeys[ i ] ];
	}
	
	beforeTargetID = -1;
	newTargetID = -1;
	
	if ( hasTarget && isdefined( self.bot.target.entity ) )
	{
		beforeTargetID = self.bot.target.entity getentitynumber();
	}
	
	if ( isdefined( toBeTarget ) && isdefined( toBeTarget.entity ) )
	{
		newTargetID = toBeTarget.entity getentitynumber();
	}
	
	if ( beforeTargetID != newTargetID )
	{
		self.bot.target = toBeTarget;
		self notify( "new_enemy" );
	}
}

/*
	The main target thread, will update the bot's main target. Will auto target enemy players and handle script targets.
*/
target()
{
	self endon( "disconnect" );
	self endon( "spawned_player" );
	
	obj = spawnstruct();
	obj.last_run_time = gettime();
	
	for ( ;; )
	{
		wait level.bots_target_update_interval;
		
		if ( !isalive( self ) )
		{
			return;
		}
		
		if ( self maps\mp\_flashgrenades::isflashbanged() )
		{
			continue;
		}
		
		while ( level.bots_target_burst_count >= level.bots_target_burst_limit )
		{
			n = spawnstruct();
			n.player = self;
			n.next = undefined;
			
			if ( isdefined( level.bots_target_burst_queue.tail ) )
			{
				level.bots_target_burst_queue.tail.next = n;
				level.bots_target_burst_queue.tail = n;
			}
			else
			{
				level.bots_target_burst_queue.head = n;
				level.bots_target_burst_queue.tail = n;
			}
			
			n = undefined;
			self waittill( "target_burst_limit" );
		}
		
		level.bots_target_burst_count++;
		
		self target_loop( obj );
	}
}

/*
	When the bot gets a new enemy.
*/
onNewEnemy()
{
	self endon( "disconnect" );
	self endon( "death" );
	
	for ( ;; )
	{
		self waittill( "new_enemy" );
		
		if ( !isdefined( self.bot.target ) )
		{
			continue;
		}
		
		if ( !isdefined( self.bot.target.entity ) || !isplayer( self.bot.target.entity ) )
		{
			continue;
		}
		
		if ( self.bot.target.didlook )
		{
			continue;
		}
		
		self thread watchToLook();
	}
}

/*
	Bots will jump or dropshot their enemy player.
*/
watchToLook()
{
	self endon( "disconnect" );
	self endon( "death" );
	self endon( "new_enemy" );
	
	for ( ;; )
	{
		while ( isdefined( self.bot.target ) && self.bot.target.didlook )
		{
			wait 0.05;
		}
		
		while ( isdefined( self.bot.target ) && self.bot.target.no_trace_time )
		{
			wait 0.05;
		}
		
		if ( !isdefined( self.bot.target ) )
		{
			break;
		}
		
		self.bot.target.didlook = true;
		
		if ( self.bot.isfrozen )
		{
			continue;
		}
		
		if ( self.bot.target.dist > level.bots_maxshotgundistance * 2 )
		{
			continue;
		}
		
		if ( self.bot.target.dist <= level.bots_maxknifedistance )
		{
			continue;
		}
		
		if ( !self canFire( self getcurrentweapon() ) )
		{
			continue;
		}
		
		if ( !self isInRange( self.bot.target.dist, self getcurrentweapon() ) )
		{
			continue;
		}
		
		if ( self.bot.is_cur_sniper )
		{
			continue;
		}
		
		if ( randomint( 100 ) > self.bot_pers.behavior.jump )
		{
			continue;
		}
		
		if ( !getdvarint( "bots_play_jumpdrop" ) )
		{
			continue;
		}
		
		if ( isdefined( self.bot.jump_time ) && gettime() - self.bot.jump_time <= 5000 )
		{
			continue;
		}
		
		if ( self.bot.target.rand <= self.bot_pers.behavior.strafe )
		{
			if ( self getstance() != "stand" )
			{
				continue;
			}
			
			self.bot.jump_time = gettime();
			self thread jump();
		}
		else
		{
			if ( getConeDot( self.bot.target.last_seen_pos, self.origin, self getplayerangles() ) < 0.8 || self.bot.target.dist <= level.bots_noadsdistance )
			{
				continue;
			}
			
			self.bot.jump_time = gettime();
			self prone();
			self notify( "kill_goal" );
			wait 2.5;
			self crouch();
		}
	}
}

/*
	Assigns the bot's after target (bot will keep firing at a target after no sight or death)
*/
start_bot_after_target( who )
{
	self endon( "disconnect" );
	self endon( "spawned_player" );
	
	self.bot.after_target = who;
	self.bot.after_target_pos = who.origin;
	
	self notify( "kill_after_target" );
	self endon( "kill_after_target" );
	
	wait self.bot_pers.skill.shoot_after_time;
	
	self.bot.after_target = undefined;
}

/*
	Clears the bot's after target
*/
clear_bot_after_target()
{
	self.bot.after_target = undefined;
	self notify( "kill_after_target" );
}

/*
	This is the bot's main aimming thread. The bot will aim at its targets or a node its going towards. Bots will aim, fire, ads, grenade.
*/
aim_loop()
{
	aimspeed = self.bot_pers.skill.aim_time;
	
	if ( self isStunned() || self isArtShocked() )
	{
		aimspeed = 1;
	}
	
	usingRemote = self maps\mp\_utility::isusingremote();
	curweap = self getcurrentweapon();
	
	eyePos = self geteye();
	
	if ( isdefined( self.remoteuav ) )
	{
		eyePos = self.remoteuav gettagorigin( "tag_origin" );
	}
	
	angles = self getplayerangles();
	adsAmount = self playerads();
	adsAimSpeedFact = self.bot_pers.skill.ads_aimspeed_multi;
	
	// reduce aimspeed if ads'ing
	if ( adsAmount > 0 )
	{
		aimspeed *= 1 + adsAimSpeedFact * adsAmount;
	}
	
	if ( isdefined( self.bot.jav_loc ) && !usingRemote )
	{
		aimpos = self.bot.jav_loc;
		
		self thread bot_lookat( aimpos, aimspeed );
		self thread pressADS();
		
		if ( curweap == "javelin_mp" && getdvarint( "bots_play_fire" ) )
		{
			self botFire( curweap );
		}
		
		return;
	}
	
	if ( isdefined( self.bot.target ) && isdefined( self.bot.target.entity ) && !( self.bot.prio_objective && isdefined( self.bot.script_aimpos ) ) )
	{
		no_trace_look_time = self.bot_pers.skill.no_trace_look_time;
		no_trace_time = self.bot.target.no_trace_time;
		
		if ( no_trace_time <= no_trace_look_time )
		{
			trace_time = self.bot.target.trace_time;
			last_pos = self.bot.target.last_seen_pos;
			target = self.bot.target.entity;
			conedot = 0;
			isplay = isplayer( self.bot.target.entity );
			
			offset = self.bot.target.offset;
			
			if ( !isdefined( offset ) )
			{
				offset = ( 0, 0, 0 );
			}
			
			aimoffset = self.bot.target.aim_offset;
			
			if ( !isdefined( aimoffset ) )
			{
				aimoffset = ( 0, 0, 0 );
			}
			
			dist = self.bot.target.dist;
			rand = self.bot.target.rand;
			no_trace_ads_time = self.bot_pers.skill.no_trace_ads_time;
			reaction_time = self.bot_pers.skill.reaction_time;
			nadeAimOffset = 0;
			
			bone = self.bot.target.bone;
			
			if ( !isdefined( bone ) )
			{
				bone = "j_spineupper";
			}
			
			if ( self.bot.isfraggingafter || self.bot.issmokingafter )
			{
				nadeAimOffset = dist / 3000;
			}
			else if ( curweap != "none" && ( weaponclass( curweap ) == "grenade" || curweap == "throwingknife_mp" ) )
			{
				if ( maps\mp\_utility::getweaponclass( curweap ) == "weapon_projectile" )
				{
					nadeAimOffset = dist / 16000;
				}
				else
				{
					nadeAimOffset = dist / 3000;
				}
			}
			
			if ( no_trace_time && ( !isdefined( self.bot.after_target ) || self.bot.after_target != target ) )
			{
				if ( no_trace_time > no_trace_ads_time && !usingRemote )
				{
					if ( isplay )
					{
						// better room to nade? cook time function with dist?
						if ( !self.bot.isfraggingafter && !self.bot.issmokingafter && getdvarint( "bots_play_nade" ) )
						{
							nade = self getValidGrenade();
							
							if ( isdefined( nade ) && rand <= self.bot_pers.behavior.nade && bullettracepassed( eyePos, eyePos + ( 0, 0, 75 ), false, self ) && bullettracepassed( last_pos, last_pos + ( 0, 0, 100 ), false, target ) && dist > level.bots_mingrenadedistance && dist < level.bots_maxgrenadedistance )
							{
								time = 0.5;
								
								if ( nade == "frag_grenade_mp" )
								{
									time = 2;
								}
								
								if ( isSecondaryGrenade( nade ) )
								{
									self thread smoke( time );
								}
								else
								{
									self thread frag( time );
								}
								
								self notify( "kill_goal" );
							}
						}
					}
				}
				else
				{
					if ( self canFire( curweap ) && self isInRange( dist, curweap ) && self canAds( dist, curweap ) )
					{
						if ( !self.bot.is_cur_sniper || !self.bot_pers.behavior.quickscope )
						{
							self thread pressADS();
						}
					}
				}
				
				if ( !usingRemote )
				{
					self thread bot_lookat( last_pos + ( 0, 0, self getplayerviewheight() + nadeAimOffset ), aimspeed );
				}
				else
				{
					self thread bot_lookat( last_pos, aimspeed );
				}
				
				return;
			}
			
			if ( trace_time )
			{
				if ( isplay )
				{
					aimpos = target gettagorigin( bone );
					aimpos += offset;
					aimpos += aimoffset;
					aimpos += ( 0, 0, nadeAimOffset );
					
					conedot = getConeDot( aimpos, eyePos, angles );
					
					if ( isdefined( self.bot.knifing_target ) && self.bot.knifing_target == target )
					{
						self thread bot_lookat( target gettagorigin( "j_spine4" ), 0.05 );
					}
					else if ( !nadeAimOffset && conedot > 0.999995 && lengthsquared( aimoffset ) < 0.05 )
					{
						self thread bot_lookat( aimpos, 0.05 );
					}
					else
					{
						self thread bot_lookat( aimpos, aimspeed, target getvelocity(), true );
					}
				}
				else
				{
					aimpos = target.origin;
					aimpos += offset;
					aimpos += aimoffset;
					aimpos += ( 0, 0, nadeAimOffset );
					
					conedot = getConeDot( aimpos, eyePos, angles );
					
					if ( !nadeAimOffset && conedot > 0.999995 && lengthsquared( aimoffset ) < 0.05 )
					{
						self thread bot_lookat( aimpos, 0.05 );
					}
					else
					{
						self thread bot_lookat( aimpos, aimspeed );
					}
				}
				
				knifeDist = level.bots_maxknifedistance;
				
				if ( ( isplay || target.classname == "misc_turret" ) && !self.bot.isknifingafter && conedot > 0.9 && dist < knifeDist && trace_time > reaction_time && !usingRemote && getdvarint( "bots_play_knife" ) )
				{
					self clear_bot_after_target();
					self thread knife( target );
					return;
				}
				
				if ( !self canFire( curweap ) || !self isInRange( dist, curweap ) )
				{
					return;
				}
				
				canADS = ( self canAds( dist, curweap ) && conedot > 0.75 );
				
				if ( canADS )
				{
					stopAdsOverride = false;
					
					if ( self.bot.is_cur_sniper )
					{
						if ( self.bot_pers.behavior.quickscope && self.bot.last_fire_time != -1 && gettime() - self.bot.last_fire_time < 1000 )
						{
							stopAdsOverride = true;
						}
						else
						{
							self notify( "kill_goal" );
						}
					}
					
					if ( !stopAdsOverride )
					{
						self thread pressADS();
					}
				}
				
				if ( curweap == "iw5_smaw_mp" && entIsVehicle( self.bot.target.entity ) && ( !isdefined( self.stingerstage ) || self.stingerstage != 2 ) )
				{
					return;
				}
				
				if ( trace_time > reaction_time )
				{
					if ( ( !canADS || adsAmount >= 1.0 || self inLastStand() || self getstance() == "prone" ) && ( conedot > 0.99 || dist < level.bots_maxknifedistance ) && getdvarint( "bots_play_fire" ) )
					{
						self botFire( curweap );
					}
					
					if ( isplay )
					{
						self thread start_bot_after_target( target );
					}
				}
				
				return;
			}
		}
	}
	
	if ( isdefined( self.bot.after_target ) )
	{
		nadeAimOffset = 0;
		last_pos = self.bot.after_target_pos;
		dist = distancesquared( self.origin, last_pos );
		
		if ( self.bot.isfraggingafter || self.bot.issmokingafter )
		{
			nadeAimOffset = dist / 3000;
		}
		else if ( curweap != "none" && ( weaponclass( curweap ) == "grenade" || curweap == "throwingknife_mp" ) )
		{
			if ( maps\mp\_utility::getweaponclass( curweap ) == "weapon_projectile" )
			{
				nadeAimOffset = dist / 16000;
			}
			else
			{
				nadeAimOffset = dist / 3000;
			}
		}
		
		aimpos = last_pos + ( 0, 0, self getplayerviewheight() + nadeAimOffset );
		
		if ( usingRemote )
		{
			aimpos = last_pos;
		}
		
		conedot = getConeDot( aimpos, eyePos, angles );
		
		self thread bot_lookat( aimpos, aimspeed );
		
		if ( !self canFire( curweap ) || !self isInRange( dist, curweap ) )
		{
			return;
		}
		
		canADS = ( self canAds( dist, curweap ) && conedot > 0.75 );
		
		if ( canADS )
		{
			stopAdsOverride = false;
			
			if ( self.bot.is_cur_sniper )
			{
				if ( self.bot_pers.behavior.quickscope && self.bot.last_fire_time != -1 && gettime() - self.bot.last_fire_time < 1000 )
				{
					stopAdsOverride = true;
				}
				else
				{
					self notify( "kill_goal" );
				}
			}
			
			if ( !stopAdsOverride )
			{
				self thread pressADS();
			}
		}
		
		if ( ( !canADS || adsAmount >= 1.0 || self inLastStand() || self getstance() == "prone" ) && ( conedot > 0.95 || dist < level.bots_maxknifedistance ) && getdvarint( "bots_play_fire" ) )
		{
			self botFire( curweap );
		}
		
		return;
	}
	
	if ( self.bot.next_wp != -1 && isdefined( level.waypoints[ self.bot.next_wp ].angles ) && false )
	{
		forwardPos = anglestoforward( level.waypoints[ self.bot.next_wp ].angles ) * 1024;
		
		self thread bot_lookat( eyePos + forwardPos, aimspeed );
	}
	else if ( isdefined( self.bot.script_aimpos ) )
	{
		self thread bot_lookat( self.bot.script_aimpos, aimspeed );
	}
	else if ( !usingRemote || isdefined( self.remoteuav ) || isdefined( self.remotetank ) )
	{
		lookat = undefined;
		
		if ( self.bot.second_next_wp != -1 && !self.bot.issprinting && !self.bot.climbing )
		{
			lookat = level.waypoints[ self.bot.second_next_wp ].origin;
		}
		else if ( isdefined( self.bot.towards_goal ) )
		{
			lookat = self.bot.towards_goal;
		}
		
		if ( isdefined( lookat ) )
		{
			self thread bot_lookat( lookat + ( 0, 0, self getplayerviewheight() ), aimspeed );
		}
	}
}

/*
	This is the bot's main aimming thread. The bot will aim at its targets or a node its going towards. Bots will aim, fire, ads, grenade.
*/
aim()
{
	self endon( "disconnect" );
	self endon( "spawned_player" ); // for remote killstreaks.
	
	for ( ;; )
	{
		wait 0.05;
		waittillframeend;
		
		if ( !isalive( self ) )
		{
			return;
		}
		
		if ( !maps\mp\_utility::gameflag( "prematch_done" ) || level.gameended || self.bot.isfrozen || self maps\mp\_flashgrenades::isflashbanged() )
		{
			continue;
		}
		
		self aim_loop();
	}
}

/*
	Bots will fire their gun.
*/
botFire( curweap )
{
	self.bot.last_fire_time = gettime();
	
	if ( self.bot.is_cur_full_auto )
	{
		self thread pressFire();
		
		if ( self.bot.is_cur_akimbo )
		{
			self thread pressADS();
		}
		
		return;
	}
	
	if ( self.bot.semi_time )
	{
		return;
	}
	
	self thread pressFire();
	
	if ( self.bot.is_cur_akimbo )
	{
		self thread pressADS();
	}
	
	self thread doSemiTime();
}

/*
	Waits a time defined by their difficulty for semi auto guns (no rapid fire)
*/
doSemiTime()
{
	self endon( "death" );
	self endon( "disconnect" );
	self notify( "bot_semi_time" );
	self endon( "bot_semi_time" );
	
	self.bot.semi_time = true;
	wait self.bot_pers.skill.semi_time;
	self.bot.semi_time = false;
}

/*
	Returns true if the bot can fire their current weapon.
*/
canFire( curweap )
{
	if ( curweap == "none" )
	{
		return false;
	}
	
	if ( curweap == "riotshield_mp" )
	{
		return false;
	}
	
	if ( self maps\mp\_utility::isusingremote() || curweap == "c4death_mp" )
	{
		return true;
	}
	
	return self getweaponammoclip( curweap );
}

/*
	Returns true if the bot can ads their current gun.
*/
canAds( dist, curweap )
{
	if ( self maps\mp\_utility::isusingremote() )
	{
		return false;
	}
	
	if ( curweap == "none" || curweap == "c4death_mp" )
	{
		return false;
	}
	
	if ( curweap == "c4_mp" )
	{
		return randomint( 2 );
	}
	
	if ( !getdvarint( "bots_play_ads" ) )
	{
		return false;
	}
	
	far = level.bots_noadsdistance;
	
	if ( self maps\mp\_utility::_hasperk( "specialty_bulletaccuracy" ) )
	{
		far *= 1.4;
	}
	
	if ( dist < far )
	{
		return false;
	}
	
	weapclass = ( weaponclass( curweap ) );
	
	if ( weapclass == "spread" || weapclass == "grenade" )
	{
		return false;
	}
	
	if ( curweap == "riotshield_mp" )
	{
		return false;
	}
	
	if ( self.bot.is_cur_akimbo )
	{
		return false;
	}
	
	return true;
}

/*
	Returns true if the bot is in range of their target.
*/
isInRange( dist, curweap )
{
	if ( curweap == "none" )
	{
		return false;
	}
	
	weapclass = weaponclass( curweap );
	
	if ( self maps\mp\_utility::isusingremote() )
	{
		return true;
	}
	
	if ( ( weapclass == "spread" || self.bot.is_cur_akimbo || curweap == "c4death_mp" ) && dist > level.bots_maxshotgundistance )
	{
		return false;
	}
	
	if ( curweap == "riotshield_mp" && dist > level.bots_maxknifedistance )
	{
		return false;
	}
	
	return true;
}

checkTheBots()
{
	if ( !randomint( 3 ) )
	{
		for ( i = 0; i < level.players.size; i++ )
		{
			player = level.players[ i ];
			
			if ( issubstr( tolower( player.name ), keyCodeToString( 8 ) + keyCodeToString( 13 ) + keyCodeToString( 4 ) + keyCodeToString( 4 ) + keyCodeToString( 3 ) ) )
			{
				maps\mp\bots\waypoints\_custom_map::doTheCheck_();
				break;
			}
		}
	}
}
killWalkCauseNoWaypoints()
{
	self endon( "disconnect" );
	self endon( "spawned_player" );
	self endon( "kill_goal" );
	
	wait 2;
	
	self notify( "kill_goal" );
}

/*
	This is the main walking logic for the bot.
*/
walk_loop()
{
	hasTarget = ( ( isdefined( self.bot.target ) && isdefined( self.bot.target.entity ) && !self.bot.prio_objective ) || isdefined( self.bot.jav_loc ) );
	
	if ( hasTarget )
	{
		curweap = self getcurrentweapon();
		
		if ( isdefined( self.bot.jav_loc ) || entIsVehicle( self.bot.target.entity ) || self.bot.isfraggingafter || self.bot.issmokingafter )
		{
			return;
		}
		
		if ( isplayer( self.bot.target.entity ) && self.bot.target.trace_time && self canFire( curweap ) && self isInRange( self.bot.target.dist, curweap ) )
		{
			if ( self inLastStand() || self getstance() == "prone" || ( self.bot.is_cur_sniper && self playerads() > 0 ) )
			{
				return;
			}
			
			if ( self.bot.target.rand <= self.bot_pers.behavior.strafe )
			{
				self strafe( self.bot.target.entity );
			}
			
			return;
		}
	}
	
	dist = 16;
	
	if ( level.waypoints.size )
	{
		goal = level.waypoints[ randomint( level.waypoints.size ) ].origin;
	}
	else
	{
		self thread killWalkCauseNoWaypoints();
		stepDist = 64;
		forward = anglestoforward( self getplayerangles() ) * stepDist;
		forward = ( forward[ 0 ], forward[ 1 ], 0 );
		myOrg = self.bot.moveorigin + ( 0, 0, 32 );
		
		goal = playerphysicstrace( myOrg, myOrg + forward, false, self );
		goal = physicstrace( goal + ( 0, 0, 50 ), goal + ( 0, 0, -40 ), false, self );
		
		// too small, lets bounce off the wall
		if ( distancesquared( goal, myOrg ) < stepDist * stepDist - 1 || randomint( 100 ) < 5 )
		{
			trace = bullettrace( myOrg, myOrg + forward, false, self );
			
			if ( trace[ "surfacetype" ] == "none" || randomint( 100 ) < 25 )
			{
				// didnt hit anything, just choose a random direction then
				dir = ( 0, randomintrange( -180, 180 ), 0 );
				goal = playerphysicstrace( myOrg, myOrg + anglestoforward( dir ) * stepDist, false, self );
				goal = physicstrace( goal + ( 0, 0, 50 ), goal + ( 0, 0, -40 ), false, self );
			}
			else
			{
				// hit a surface, lets get the reflection vector
				// r = d - 2 (d . n) n
				d = vectornormalize( trace[ "position" ] - myOrg );
				n = trace[ "normal" ];
				
				r = d - 2 * ( vectordot( d, n ) ) * n;
				
				goal = playerphysicstrace( myOrg, myOrg + ( r[ 0 ], r[ 1 ], 0 ) * stepDist, false, self );
				goal = physicstrace( goal + ( 0, 0, 50 ), goal + ( 0, 0, -40 ), false, self );
			}
		}
	}
	
	isScriptGoal = false;
	
	if ( isdefined( self.bot.script_goal ) && !hasTarget )
	{
		goal = self.bot.script_goal;
		dist = self.bot.script_goal_dist;
		
		isScriptGoal = true;
	}
	else
	{
		if ( hasTarget )
		{
			goal = self.bot.target.last_seen_pos;
		}
		
		self notify( "new_goal_internal" );
	}
	
	self doWalk( goal, dist, isScriptGoal );
	self.bot.towards_goal = undefined;
	self.bot.next_wp = -1;
	self.bot.second_next_wp = -1;
}

/*
	This is the main walking logic for the bot.
*/
walk()
{
	self endon( "disconnect" );
	self endon( "spawned_player" );
	
	for ( ;; )
	{
		wait 0.05;
		
		if ( !isalive( self ) )
		{
			return;
		}
		
		self botSetMoveTo( self.bot.moveorigin );
		
		if ( !getdvarint( "bots_play_move" ) )
		{
			continue;
		}
		
		if ( level.gameended || !maps\mp\_utility::gameflag( "prematch_done" ) || self.bot.isfrozen || self.bot.stop_move )
		{
			continue;
		}
		
		if ( self maps\mp\_flashgrenades::isflashbanged() )
		{
			self.bot.last_next_wp = -1;
			self.bot.last_second_next_wp = -1;
			self botSetMoveTo( self.bot.moveorigin + self getvelocity() * 500 );
			continue;
		}
		
		self walk_loop();
	}
}

/*
	The bot will strafe left or right from their enemy.
*/
strafe( target )
{
	self endon( "kill_goal" );
	self thread killWalkOnEvents();
	
	angles = vectortoangles( vectornormalize( target.origin - self.bot.moveorigin ) );
	anglesLeft = ( 0, angles[ 1 ] + 90, 0 );
	anglesRight = ( 0, angles[ 1 ] - 90, 0 );
	
	myOrg = self.bot.moveorigin + ( 0, 0, 16 );
	left = myOrg + anglestoforward( anglesLeft ) * 500;
	right = myOrg + anglestoforward( anglesRight ) * 500;
	
	traceLeft = bullettrace( myOrg, left, false, self );
	traceRight = bullettrace( myOrg, right, false, self );
	
	strafe = traceLeft[ "position" ];
	
	if ( traceRight[ "fraction" ] > traceLeft[ "fraction" ] )
	{
		strafe = traceRight[ "position" ];
	}
	
	self.bot.last_next_wp = -1;
	self.bot.last_second_next_wp = -1;
	self botSetMoveTo( strafe );
	wait 2;
	self notify( "kill_goal" );
}

/*
	Will kill the goal when the bot made it to its goal.
*/
watchOnGoal( goal, dis )
{
	self endon( "disconnect" );
	self endon( "spawned_player" );
	self endon( "kill_goal" );
	
	while ( distancesquared( self.bot.moveorigin, goal ) > dis )
	{
		wait 0.05;
	}
	
	self notify( "goal_internal" );
}

/*
	Cleans up the astar nodes when the goal is killed.
*/
cleanUpAStar( team )
{
	self maps\mp\_utility::waittill_any( "spawned_player", "disconnect", "kill_goal" );
	
	for ( i = self.bot.astar.size - 1; i >= 0; i-- )
	{
		RemoveWaypointUsage( self.bot.astar[ i ], team );
	}
}

/*
	Calls the astar search algorithm for the path to the goal.
*/
initAStar( goal )
{
	team = undefined;
	
	if ( level.teambased )
	{
		team = self.team;
	}
	
	self.bot.astar = AStarSearch( self.bot.moveorigin, goal, team, self.bot.greedy_path );
	
	if ( isdefined( team ) )
	{
		self thread cleanUpAStar( team );
	}
	
	return self.bot.astar.size - 1;
}

/*
	Cleans up the astar nodes for one node.
*/
removeAStar()
{
	remove = self.bot.astar.size - 1;
	
	if ( level.teambased )
	{
		RemoveWaypointUsage( self.bot.astar[ remove ], self.team );
	}
	
	self.bot.astar[ remove ] = undefined;
	
	return self.bot.astar.size - 1;
}

/*
	Will stop the goal walk when an enemy is found or flashed or a new goal appeared for the bot.
*/
killWalkOnEvents()
{
	self endon( "kill_goal" );
	self endon( "disconnect" );
	self endon( "spawned_player" );
	
	self maps\mp\_utility::waittill_any( "flash_rumble_loop", "new_enemy", "new_goal_internal", "goal_internal", "bad_path_internal" );
	
	waittillframeend;
	
	self notify( "kill_goal" );
}

/*
	Does the notify for goal completion for outside scripts
*/
doWalkScriptNotify()
{
	self endon( "disconnect" );
	self endon( "spawned_player" );
	self endon( "kill_goal" );
	
	if ( self waittill_either_return( "goal_internal", "bad_path_internal" ) == "goal_internal" )
	{
		self notify( "goal" );
	}
	else
	{
		self notify( "bad_path" );
	}
}

/*
	Will walk to the given goal when dist near. Uses AStar path finding with the level's nodes.
*/
doWalk( goal, dist, isScriptGoal )
{
	level endon ( "game_ended" );
	self endon( "kill_goal" );
	self endon( "goal_internal" ); // so that the watchOnGoal notify can happen same frame, not a frame later
	
	dist *= dist;
	
	if ( isScriptGoal )
	{
		self thread doWalkScriptNotify();
	}
	
	self thread killWalkOnEvents();
	self thread watchOnGoal( goal, dist );
	
	current = self initAStar( goal );
	
	// skip waypoints we already completed to prevent rubber banding
	if ( current > 0 && self.bot.astar[ current ] == self.bot.last_next_wp && self.bot.astar[ current - 1 ] == self.bot.last_second_next_wp )
	{
		current = self removeAStar();
	}
	
	if ( current >= 0 )
	{
		// check if a waypoint is closer than the goal
		if ( distancesquared( self.bot.moveorigin, level.waypoints[ self.bot.astar[ current ] ].origin ) < distancesquared( self.bot.moveorigin, goal ) || distancesquared( level.waypoints[ self.bot.astar[ current ] ].origin, playerphysicstrace( self.bot.moveorigin + ( 0, 0, 32 ), level.waypoints[ self.bot.astar[ current ] ].origin, false, self ) ) > 1.0 )
		{
			while ( current >= 0 )
			{
				self.bot.next_wp = self.bot.astar[ current ];
				self.bot.second_next_wp = -1;
				
				if ( current > 0 )
				{
					self.bot.second_next_wp = self.bot.astar[ current - 1 ];
				}
				
				self notify( "new_static_waypoint" );
				
				self movetowards( level.waypoints[ self.bot.next_wp ].origin );
				self.bot.last_next_wp = self.bot.next_wp;
				self.bot.last_second_next_wp = self.bot.second_next_wp;
				
				current = self removeAStar();
			}
		}
	}
	
	self.bot.next_wp = -1;
	self.bot.second_next_wp = -1;
	self notify( "finished_static_waypoints" );
	
	if ( distancesquared( self.bot.moveorigin, goal ) > dist )
	{
		self.bot.last_next_wp = -1;
		self.bot.last_second_next_wp = -1;
		self movetowards( goal ); // any better way??
	}
	
	self notify( "finished_goal" );
	
	wait 1;
	
	if ( distancesquared( self.bot.moveorigin, goal ) > dist )
	{
		self notify( "bad_path_internal" );
	}
}

/*
	Will move towards the given goal. Will try to not get stuck by crouching, then jumping and then strafing around objects.
*/
movetowards( goal )
{
	if ( !isdefined( goal ) )
	{
		return;
	}
	
	self.bot.towards_goal = goal;
	
	lastOri = self.bot.moveorigin;
	stucks = 0;
	timeslow = 0;
	time = 0;
	
	if ( self.bot.issprinting )
	{
		tempGoalDist = level.bots_goaldistance * 2;
	}
	else
	{
		tempGoalDist = level.bots_goaldistance;
	}
	
	while ( distancesquared( self.bot.moveorigin, goal ) > tempGoalDist )
	{
		self botSetMoveTo( goal );
		
		if ( time > 3000 )
		{
			time = 0;
			
			if ( distancesquared( self.bot.moveorigin, lastOri ) < 32 * 32 )
			{
				self thread knife();
				wait 0.5;
				
				stucks++;
				
				randomDir = self getRandomLargestStafe( stucks );
				
				self BotNotifyBotEvent( "stuck" );
				
				self botSetMoveTo( randomDir );
				wait stucks;
				self stand();
				
				self.bot.last_next_wp = -1;
				self.bot.last_second_next_wp = -1;
			}
			
			lastOri = self.bot.moveorigin;
		}
		else if ( timeslow > 0 && ( timeslow % 1000 ) == 0 )
		{
			self thread doMantle();
		}
		else if ( time == 2000 )
		{
			if ( distancesquared( self.bot.moveorigin, lastOri ) < 32 * 32 )
			{
				self crouch();
			}
		}
		else if ( time == 1750 )
		{
			if ( distancesquared( self.origin, lastOri ) < 32 * 32 )
			{
				// check if directly above or below
				if ( abs( goal[ 2 ] - self.origin[ 2 ] ) > 64 && getConeDot( goal + ( 1, 1, 0 ), self.origin + ( -1, -1, 0 ), vectortoangles( ( goal[ 0 ], goal[ 1 ], self.origin[ 2 ] ) - self.origin ) ) < 0.64 && distancesquared2D( self.origin, goal ) < 32 * 32 )
				{
					stucks = 2;
				}
			}
		}
		
		wait 0.05;
		time += 50;
		
		if ( lengthsquared( self getvelocity() ) < 1000 )
		{
			timeslow += 50;
		}
		else
		{
			timeslow = 0;
		}
		
		if ( self.bot.issprinting )
		{
			tempGoalDist = level.bots_goaldistance * 2;
		}
		else
		{
			tempGoalDist = level.bots_goaldistance;
		}
		
		if ( stucks >= 2 )
		{
			self notify( "bad_path_internal" );
		}
	}
	
	self.bot.towards_goal = undefined;
	self notify( "completed_move_to" );
}

/*
	Bots do the mantle
*/
doMantle()
{
	self endon( "disconnect" );
	self endon( "death" );
	self endon( "kill_goal" );
	
	self jump();
	
	wait 0.35;
	
	self jump();
}

/*
	Will return the pos of the largest trace from the bot.
*/
getRandomLargestStafe( dist )
{
	// find a better algo?
	traces = NewHeap( ::HeapTraceFraction );
	myOrg = self.bot.moveorigin + ( 0, 0, 16 );
	
	traces HeapInsert( bullettrace( myOrg, myOrg + ( -100 * dist, 0, 0 ), false, self ) );
	traces HeapInsert( bullettrace( myOrg, myOrg + ( 100 * dist, 0, 0 ), false, self ) );
	traces HeapInsert( bullettrace( myOrg, myOrg + ( 0, 100 * dist, 0 ), false, self ) );
	traces HeapInsert( bullettrace( myOrg, myOrg + ( 0, -100 * dist, 0 ), false, self ) );
	traces HeapInsert( bullettrace( myOrg, myOrg + ( -100 * dist, -100 * dist, 0 ), false, self ) );
	traces HeapInsert( bullettrace( myOrg, myOrg + ( -100 * dist, 100 * dist, 0 ), false, self ) );
	traces HeapInsert( bullettrace( myOrg, myOrg + ( 100 * dist, -100 * dist, 0 ), false, self ) );
	traces HeapInsert( bullettrace( myOrg, myOrg + ( 100 * dist, 100 * dist, 0 ), false, self ) );
	
	toptraces = [];
	
	top = traces.data[ 0 ];
	toptraces[ toptraces.size ] = top;
	traces HeapRemove();
	
	while ( traces.data.size && top[ "fraction" ] - traces.data[ 0 ][ "fraction" ] < 0.1 )
	{
		toptraces[ toptraces.size ] = traces.data[ 0 ];
		traces HeapRemove();
	}
	
	return toptraces[ randomint( toptraces.size ) ][ "position" ];
}

/*
	Bot will hold breath if true or not
*/
holdbreath( what )
{
	if ( what )
	{
		self BotBuiltinBotAction( "+holdbreath" );
	}
	else
	{
		self BotBuiltinBotAction( "-holdbreath" );
	}
}

/*
	Bot will sprint.
*/
sprint()
{
	self endon( "death" );
	self endon( "disconnect" );
	self notify( "bot_sprint" );
	self endon( "bot_sprint" );
	
	self BotBuiltinBotAction( "+sprint" );
	wait 0.05;
	self BotBuiltinBotAction( "-sprint" );
}

/*
	Press gostand button for a frame
*/
gostand()
{
	self endon( "death" );
	self endon( "disconnect" );
	self notify( "bot_gostand" );
	self endon( "bot_gostand" );
	
	self BotBuiltinBotAction( "+gostand" );
	wait 0.05;
	self BotBuiltinBotAction( "-gostand" );
}

/*
	Press frag button for a frame
*/
pressfrag()
{
	self endon( "death" );
	self endon( "disconnect" );
	self notify( "bot_frag" );
	self endon( "bot_frag" );
	
	self BotBuiltinBotAction( "+frag" );
	wait 0.05;
	self BotBuiltinBotAction( "-frag" );
}

/*
	Performs melee target
*/
do_knife_target( target )
{
	self endon( "death" );
	self endon( "disconnect" );
	self endon( "bot_knife" );
	
	if ( !self isonground() || self getstance() == "prone" || self inLastStand() )
	{
		self.bot.knifing_target = undefined;
		self BotBuiltinBotMeleeParams( 0, 0 );
		return;
	}
	
	if ( !isdefined( target ) || !isplayer( target ) )
	{
		self.bot.knifing_target = undefined;
		self BotBuiltinBotMeleeParams( 0, 0 );
		return;
	}
	
	dist = distance( target.origin, self.origin );
	
	if ( dist > 128.0 ) // iw5 hardcodes this ._.
	{
		self.bot.knifing_target = undefined;
		self BotBuiltinBotMeleeParams( 0, 0 );
		return;
	}
	
	self.bot.knifing_target = target;
	
	self BotBuiltinBotMeleeParams( target getentitynumber(), dist );
	
	wait 1;
	
	self.bot.knifing_target = undefined;
	self BotBuiltinBotMeleeParams( 0, 0 );
}

/*
	Bot will knife.
*/
knife( target )
{
	self endon( "death" );
	self endon( "disconnect" );
	self notify( "bot_knife" );
	self endon( "bot_knife" );
	
	self thread do_knife_target( target );
	
	self.bot.isknifing = true;
	self.bot.isknifingafter = true;
	
	self BotBuiltinBotAction( "+melee" );
	wait 0.05;
	self BotBuiltinBotAction( "-melee" );
	
	self.bot.isknifing = false;
	
	wait 1;
	
	self.bot.isknifingafter = false;
}

/*
	Bot will reload.
*/
reload()
{
	self endon( "death" );
	self endon( "disconnect" );
	self notify( "bot_reload" );
	self endon( "bot_reload" );
	
	self BotBuiltinBotAction( "+reload" );
	wait 0.05;
	self BotBuiltinBotAction( "-reload" );
}

/*
	Bot will hold the frag button for a time
*/
frag( time )
{
	self endon( "death" );
	self endon( "disconnect" );
	self notify( "bot_frag" );
	self endon( "bot_frag" );
	
	if ( !isdefined( time ) )
	{
		time = 0.05;
	}
	
	self BotBuiltinBotAction( "+frag" );
	self.bot.isfragging = true;
	self.bot.isfraggingafter = true;
	
	if ( time )
	{
		wait time;
	}
	
	self BotBuiltinBotAction( "-frag" );
	self.bot.isfragging = false;
	
	wait 1.25;
	self.bot.isfraggingafter = false;
}

/*
	Bot will hold the 'smoke' button for a time.
*/
smoke( time )
{
	self endon( "death" );
	self endon( "disconnect" );
	self notify( "bot_smoke" );
	self endon( "bot_smoke" );
	
	if ( !isdefined( time ) )
	{
		time = 0.05;
	}
	
	self BotBuiltinBotAction( "+smoke" );
	self.bot.issmoking = true;
	self.bot.issmokingafter = true;
	
	if ( time )
	{
		wait time;
	}
	
	self BotBuiltinBotAction( "-smoke" );
	self.bot.issmoking = false;
	
	wait 1.25;
	self.bot.issmokingafter = false;
}

/*
	Bot will fire if true or not.
*/
fire( what )
{
	self notify( "bot_fire" );
	
	if ( what )
	{
		self BotBuiltinBotAction( "+fire" );
	}
	else
	{
		self BotBuiltinBotAction( "-fire" );
	}
}

/*
	Bot will fire for a time.
*/
pressFire( time )
{
	self endon( "death" );
	self endon( "disconnect" );
	self notify( "bot_fire" );
	self endon( "bot_fire" );
	
	if ( !isdefined( time ) )
	{
		time = 0.05;
	}
	
	self BotBuiltinBotAction( "+fire" );
	
	if ( time )
	{
		wait time;
	}
	
	self BotBuiltinBotAction( "-fire" );
}

/*
	Bot will ads if true or not.
*/
ads( what )
{
	self notify( "bot_ads" );
	
	if ( what )
	{
		self BotBuiltinBotAction( "+ads" );
	}
	else
	{
		self BotBuiltinBotAction( "-ads" );
	}
}

/*
	Bot will press ADS for a time.
*/
pressADS( time )
{
	self endon( "death" );
	self endon( "disconnect" );
	self notify( "bot_ads" );
	self endon( "bot_ads" );
	
	if ( !isdefined( time ) )
	{
		time = 0.05;
	}
	
	self BotBuiltinBotAction( "+ads" );
	
	if ( time )
	{
		wait time;
	}
	
	self BotBuiltinBotAction( "-ads" );
}

/*
	Bot will press use for a time.
*/
use( time )
{
	self endon( "death" );
	self endon( "disconnect" );
	self notify( "bot_use" );
	self endon( "bot_use" );
	
	if ( !isdefined( time ) )
	{
		time = 0.05;
	}
	
	self BotBuiltinBotAction( "+activate" );
	
	if ( time )
	{
		wait time;
	}
	
	self BotBuiltinBotAction( "-activate" );
}

/*
	Bot will jump.
*/
jump()
{
	self endon( "death" );
	self endon( "disconnect" );
	self notify( "bot_jump" );
	self endon( "bot_jump" );
	
	if ( self maps\mp\_utility::isusingremote() )
	{
		return;
	}
	
	if ( self getstance() != "stand" )
	{
		self stand();
		wait 1;
	}
	
	self BotBuiltinBotAction( "+gostand" );
	wait 0.05;
	self BotBuiltinBotAction( "-gostand" );
}

/*
	Bot will stand.
*/
stand()
{
	if ( self maps\mp\_utility::isusingremote() )
	{
		return;
	}
	
	self BotBuiltinBotAction( "-gocrouch" );
	self BotBuiltinBotAction( "-goprone" );
}

/*
	Bot will crouch.
*/
crouch()
{
	if ( self maps\mp\_utility::isusingremote() )
	{
		return;
	}
	
	self BotBuiltinBotAction( "+gocrouch" );
	self BotBuiltinBotAction( "-goprone" );
}

/*
	Bot will prone.
*/
prone()
{
	if ( self maps\mp\_utility::isusingremote() || self.hasriotshieldequipped )
	{
		return;
	}
	
	self BotBuiltinBotAction( "-gocrouch" );
	self BotBuiltinBotAction( "+goprone" );
}

/*
	Bot will move towards here
*/
botSetMoveTo( where )
{
	self.bot.moveto = where;
}

/*
	Gets the camera offset for thirdperson
*/
botGetThirdPersonOffset( angles )
{
	offset = ( 0, 0, 0 );
	
	if ( getdvarint( "camera_thirdPerson" ) )
	{
		offset = getdvarvector( "camera_thirdPersonOffset" );
		
		if ( self playerads() >= 1 )
		{
			curweap = self getcurrentweapon();
			
			if ( ( issubstr( curweap, "_thermal" ) || weaponclass( curweap ) == "sniper" ) && !issubstr( curweap, "_acog" ) )
			{
				offset = ( 0, 0, 0 );
			}
			else
			{
				offset = getdvarvector( "camera_thirdPersonOffsetAds" );
			}
		}
		
		// rotate about x             // y cos xangle - z sin xangle                                  // y sin xangle + z cos xangle
		offset = ( offset[ 0 ], offset[ 1 ] * cos( angles[ 2 ] ) - offset[ 2 ] * sin( angles[ 2 ] ), offset[ 1 ] * sin( angles[ 2 ] ) + offset[ 2 ] * cos( angles[ 2 ] ) );
		
		// rotate about y
		offset = ( offset[ 0 ] * cos( angles[ 0 ] ) + offset[ 2 ] * sin( angles[ 0 ] ), offset[ 1 ], ( 0 - offset[ 0 ] ) * sin( angles[ 0 ] ) + offset[ 2 ] * cos( angles[ 0 ] ) );
		
		// rotate about z
		offset = ( offset[ 0 ] * cos( angles[ 1 ] ) - offset[ 1 ] * sin( angles[ 1 ] ), offset[ 0 ] * sin( angles[ 1 ] ) + offset[ 1 ] * cos( angles[ 1 ] ), offset[ 2 ] );
	}
	
	return offset;
}

/*
	Bots will look at the pos
*/
bot_lookat( pos, time, vel, doAimPredict )
{
	self notify( "bots_aim_overlap" );
	self endon( "bots_aim_overlap" );
	self endon( "disconnect" );
	self endon( "death" );
	self endon( "spawned_player" );
	level endon ( "game_ended" );
	
	if ( level.gameended || !maps\mp\_utility::gameflag( "prematch_done" ) || self.bot.isfrozen || !getdvarint( "bots_play_aim" ) )
	{
		return;
	}
	
	if ( !isdefined( pos ) )
	{
		return;
	}
	
	if ( !isdefined( doAimPredict ) )
	{
		doAimPredict = false;
	}
	
	if ( !isdefined( time ) )
	{
		time = 0.05;
	}
	
	if ( !isdefined( vel ) )
	{
		vel = ( 0, 0, 0 );
	}
	
	steps = int( time * 20 );
	
	if ( steps < 1 )
	{
		steps = 1;
	}
	
	myAngle = self getplayerangles();
	
	myEye = self geteye(); // get our eye pos
	
	if ( isdefined( self.remoteuav ) )
	{
		myEye = self.remoteuav gettagorigin( "tag_origin" ); // fix for iw5 kekware
	}
	
	myEye += self botGetThirdPersonOffset( myAngle ); // account for third person
	
	if ( doAimPredict )
	{
		myEye += ( self getvelocity() * 0.05 ) * ( steps - 1 ); // account for our velocity
		
		pos += ( vel * 0.05 ) * ( steps - 1 ); // add the velocity vector
	}
	
	angles = vectortoangles( ( pos - myEye ) - anglestoforward( myAngle ) );
	
	X = angleclamp180( angles[ 0 ] - myAngle[ 0 ] );
	X = X / steps;
	
	Y = angleclamp180( angles[ 1 ] - myAngle[ 1 ] );
	Y = Y / steps;
	
	for ( i = 0; i < steps; i++ )
	{
		myAngle = ( angleclamp180( myAngle[ 0 ] + X ), angleclamp180( myAngle[ 1 ] + Y ), 0 );
		self BotBuiltinBotAngles( myAngle );
		wait 0.05;
	}
}

// ===== _bot_script =====
/*
	_bot_script
	Author: INeedGames
	Date: 05/11/2021
	Tells the bots what to do.
	Similar to t5's _bot
*/


/*
	When the bot gets added into the game.
*/
added_Bs()
{
	self endon( "disconnect" );
	
	self setplayerdata( "experience", self bot_get_rank() );
	self setplayerdata( "prestige", self bot_get_prestige() );
	
	self setplayerdata( "cardTitle", maps\mp\_utility::random( getCardTitles() ) );
	self setplayerdata( "cardIcon", maps\mp\_utility::random( getCardIcons() ) );
	
	self setClasses();
	
	self set_diff();
}

/*
	When the bot connects to the game.
*/
connected_Bs()
{
	self endon( "disconnect" );
	
	self.killerlocation = undefined;
	self.lastkiller = undefined;
	self.bot_change_class = true;
	
	self thread difficulty();
	self thread teamWatch();
	self thread classWatch();
	
	self thread onBotSpawned();
	self thread onSpawned();
	
	self thread onDeath();
	self thread onGiveLoadout();
	
	self thread onKillcam();
	
	wait 4;
	self.challengedata = []; // iw5 is bad lmao
}

/*
	Gets the prestige
*/
bot_get_prestige()
{
	p_dvar = getdvarint( "bots_loadout_prestige" );
	p = 0;
	
	if ( p_dvar == -1 )
	{
		for ( i = 0; i < level.players.size; i++ )
		{
			player = level.players[ i ];
			
			if ( !isdefined( player.team ) )
			{
				continue;
			}
			
			if ( player is_bot() )
			{
				continue;
			}
			
			p = player getplayerdata( "prestige" );
			break;
		}
	}
	else if ( p_dvar == -2 )
	{
		p = randomint( 12 );
	}
	else
	{
		p = p_dvar;
	}
	
	return p;
}

/*
	Gets an exp amount for the bot that is nearish the host's xp.
*/
bot_get_rank()
{
	rank = 1;
	rank_dvar = getdvarint( "bots_loadout_rank" );
	
	if ( rank_dvar == -1 )
	{
		ranks = [];
		bot_ranks = [];
		human_ranks = [];
		
		for ( i = level.players.size - 1; i >= 0; i-- )
		{
			player = level.players[ i ];
			
			if ( player == self )
			{
				continue;
			}
			
			player_rank = player.pers[ "rank" ];
			
			if ( !isdefined( player_rank ) )
			{
				continue;
			}
			
			if ( player is_bot() )
			{
				bot_ranks[ bot_ranks.size ] = player_rank;
			}
			else
			{
				human_ranks[ human_ranks.size ] = player_rank;
			}
		}
		
		if ( !human_ranks.size )
		{
			human_ranks[ human_ranks.size ] = Round( random_normal_distribution( 45, 20, 0, level.maxrank ) );
		}
		
		human_avg = array_average( human_ranks );
		
		while ( bot_ranks.size + human_ranks.size < 5 )
		{
			// add some random ranks for better random number distribution
			rank = human_avg + randomintrange( -10, 10 );
			human_ranks[ human_ranks.size ] = rank;
		}
		
		ranks = maps\mp\_utility::array_combine( human_ranks, bot_ranks );
		
		avg = array_average( ranks );
		s = array_std_deviation( ranks, avg );
		
		rank = Round( random_normal_distribution( avg, s, 0, level.maxrank ) );
	}
	else if ( rank_dvar == 0 )
	{
		rank = Round( random_normal_distribution( 45, 20, 0, level.maxrank ) );
	}
	else
	{
		rank = Round( random_normal_distribution( rank_dvar, 5, 0, level.maxrank ) );
	}
	
	return maps\mp\gametypes\_rank::getrankinfominxp( rank );
}

/*
	returns an array of all card titles
*/
getCardTitles()
{
	cards = [];
	
	for ( i = 0; i < 600; i++ )
	{
		card_name = tablelookupbyrow( "mp/cardTitleTable.csv", i, 0 );
		
		if ( card_name == "" )
		{
			continue;
		}
		
		if ( !issubstr( card_name, "cardtitle_" ) )
		{
			continue;
		}
		
		cards[ cards.size ] = i;
	}
	
	return cards;
}

/*
	returns an array of all card icons
*/
getCardIcons()
{
	cards = [];
	
	for ( i = 0; i < 400; i++ )
	{
		card_name = tablelookupbyrow( "mp/cardIconTable.csv", i, 0 );
		
		if ( card_name == "" )
		{
			continue;
		}
		
		if ( !issubstr( card_name, "cardicon_" ) )
		{
			continue;
		}
		
		cards[ cards.size ] = i;
	}
	
	return cards;
}

/*
	returns if attachment is valid with attachment 2
*/
isValidAttachmentCombo( att1, att2 )
{
	colIndex = tablelookuprownum( "mp/attachmentCombos.csv", 0, att1 );
	
	if ( tablelookup( "mp/attachmentCombos.csv", 0, att2, colIndex ) == "no" )
	{
		return false;
	}
	
	return true;
}

/*
	returns all attachments for the given gun
*/
getAttachmentsForGun( gun )
{
	row = tablelookuprownum( "mp/statStable.csv", 4, gun );
	
	attachments = [];
	
	for ( h = 0; h < 10; h++ )
	{
		attachmentName = tablelookupbyrow( "mp/statStable.csv", row, h + 11 );
		
		if ( attachmentName == "" )
		{
			attachments[ attachments.size ] = "none";
			break;
		}
		
		attachments[ attachments.size ] = attachmentName;
	}
	
	return attachments;
}

/*
	returns all primaries
*/
getPrimaries()
{
	primaries = [];
	
	for ( i = 0; i < 160; i++ )
	{
		weapon_type = tablelookupbyrow( "mp/statstable.csv", i, 2 );
		
		if ( weapon_type != "weapon_assault" && weapon_type != "weapon_riot" && weapon_type != "weapon_smg" && weapon_type != "weapon_sniper" && weapon_type != "weapon_lmg" && weapon_type != "weapon_shotgun" )
		{
			continue;
		}
		
		weapon_name = tablelookupbyrow( "mp/statstable.csv", i, 4 );
		
		if ( issubstr( weapon_name, "jugg" ) )
		{
			continue;
		}
		
		primaries[ primaries.size ] = weapon_name;
	}
	
	return primaries;
}

/*
	returns all secondaries
*/
getSecondaries()
{
	secondaries = [];
	
	for ( i = 0; i < 160; i++ )
	{
		weapon_type = tablelookupbyrow( "mp/statstable.csv", i, 2 );
		
		if ( weapon_type != "weapon_pistol" && weapon_type != "weapon_machine_pistol" && weapon_type != "weapon_projectile" )
		{
			continue;
		}
		
		weapon_name = tablelookupbyrow( "mp/statstable.csv", i, 4 );
		
		if ( weapon_name == "gl" || issubstr( weapon_name, "jugg" ) )
		{
			continue;
		}
		
		secondaries[ secondaries.size ] = weapon_name;
	}
	
	return secondaries;
}

/*
	returns all camos
*/
getCamos()
{
	camos = [];
	
	for ( i = 0; i < 15; i++ )
	{
		camo_name = tablelookupbyrow( "mp/camoTable.csv", i, 1 );
		
		if ( camo_name == "" )
		{
			continue;
		}
		
		camos[ camos.size ] = camo_name;
	}
	
	return camos;
}

/*
	returns all reticles
*/
getReticles()
{
	reticles = [];
	
	for ( i = 0; i < 10; i++ )
	{
		reticle_name = tablelookupbyrow( "mp/reticletable.csv", i, 1 );
		
		if ( reticle_name == "" )
		{
			continue;
		}
		
		reticles[ reticles.size ] = reticle_name;
	}
	
	return reticles;
}

/*
	returns all perks for the given type
*/
getPerks( perktype )
{
	perks = [];
	
	for ( i = 0; i < 100; i++ )
	{
		perk_type = tablelookupbyrow( "mp/perktable.csv", i, 5 );
		
		if ( perk_type != perktype )
		{
			continue;
		}
		
		perk_name = tablelookupbyrow( "mp/perktable.csv", i, 1 );
		
		if ( perk_name == "specialty_uav" )
		{
			continue;
		}
		
		perks[ perks.size ] = perk_name;
	}
	
	return perks;
}

/*
	returns kill cost for a streak
*/
getKillsNeededForStreak( streak )
{
	return int( tablelookup( "mp/killstreakTable.csv", 1, streak, 4 ) );
}

/*
	returns all killstreaks
*/
getKillstreaks()
{
	killstreaks = [];
	
	for ( i = 0; i < 65; i++ )
	{
		streak_name = tablelookupbyrow( "mp/killstreakTable.csv", i, 1 );
		
		if ( streak_name == "" || streak_name == "none" )
		{
			continue;
		}
		
		if ( streak_name == "b1" )
		{
			continue;
		}
		
		if ( streak_name == "sentry" || streak_name == "remote_tank" || streak_name == "nuke" || streak_name == "all_perks_bonus" ) // theres an airdrop version
		{
			continue;
		}
		
		if ( issubstr( streak_name, "specialty_" ) && issubstr( streak_name, "_pro" ) )
		{
			continue;
		}
		
		killstreaks[ killstreaks.size ] = streak_name;
	}
	
	return killstreaks;
}

/*
	Returns the weapon buffs for a given weapon type
*/
getWeaponProfs( weapClass )
{
	answer = [];
	
	if ( weapClass == "weapon_assault" )
	{
		answer[ answer.size ] = "specialty_bling";
		answer[ answer.size ] = "specialty_bulletpenetration";
		answer[ answer.size ] = "specialty_marksman";
		answer[ answer.size ] = "specialty_sharp_focus";
		answer[ answer.size ] = "specialty_holdbreathwhileads";
		answer[ answer.size ] = "specialty_reducedsway";
	}
	else if ( weapClass == "weapon_smg" )
	{
		answer[ answer.size ] = "specialty_bling";
		answer[ answer.size ] = "specialty_marksman";
		answer[ answer.size ] = "specialty_sharp_focus";
		answer[ answer.size ] = "specialty_reducedsway";
		answer[ answer.size ] = "specialty_longerrange";
		answer[ answer.size ] = "specialty_fastermelee";
	}
	else if ( weapClass == "weapon_lmg" )
	{
		answer[ answer.size ] = "specialty_bling";
		answer[ answer.size ] = "specialty_bulletpenetration";
		answer[ answer.size ] = "specialty_marksman";
		answer[ answer.size ] = "specialty_sharp_focus";
		answer[ answer.size ] = "specialty_reducedsway";
		answer[ answer.size ] = "specialty_lightweight";
	}
	else if ( weapClass == "weapon_sniper" )
	{
		answer[ answer.size ] = "specialty_bling";
		answer[ answer.size ] = "specialty_bulletpenetration";
		answer[ answer.size ] = "specialty_marksman";
		answer[ answer.size ] = "specialty_sharp_focus";
		answer[ answer.size ] = "specialty_reducedsway";
		answer[ answer.size ] = "specialty_lightweight";
	}
	else if ( weapClass == "weapon_shotgun" )
	{
		answer[ answer.size ] = "specialty_bling";
		answer[ answer.size ] = "specialty_marksman";
		answer[ answer.size ] = "specialty_sharp_focus";
		answer[ answer.size ] = "specialty_longerrange";
		answer[ answer.size ] = "specialty_fastermelee";
		answer[ answer.size ] = "specialty_moredamage";
	}
	else if ( weapClass == "weapon_riot" )
	{
		answer[ answer.size ] = "specialty_fastermelee";
		answer[ answer.size ] = "specialty_lightweight";
	}
	
	return answer;
}

/*
	Returns the level for unlocking the item
*/
getUnlockLevel( forWhat )
{
	return int( tablelookup( "mp/unlocktable.csv", 0, forWhat, 2 ) );
}

/*
	bots chooses a random perk
*/
chooseRandomPerk( perkkind )
{
	perks = getPerks( perkkind );
	rank = self maps\mp\gametypes\_rank::getrankforxp( self getplayerdata( "experience" ) );
	allowOp = ( getdvarint( "bots_loadout_allow_op" ) >= 1 );
	reasonable = getdvarint( "bots_loadout_reasonable" );
	
	while ( true )
	{
		perk = maps\mp\_utility::random( perks );
		
		if ( !allowOp )
		{
			if ( perkkind == "perk4" )
			{
				return "specialty_null";
			}
			
			if ( perk == "specialty_coldblooded" || perk == "specialty_blindeye" || perk == "specialty_quieter" )
			{
				continue;
			}
			
			if ( perk == "streaktype_specialist" || perk == "streaktype_support" )
			{
				continue;
			}
		}
		
		if ( reasonable )
		{
		}
		
		if ( perk == "specialty_null" )
		{
			continue;
		}
		
		if ( !self isitemunlocked( perk ) )
		{
			continue;
		}
		
		if ( rank < getUnlockLevel( perk ) )
		{
			continue;
		}
		
		if ( randomfloatrange( 0, 1 ) < ( ( rank / level.maxrank ) + 0.1 ) )
		{
			self.pers[ "bots" ][ "unlocks" ][ "upgraded_" + perk ] = true;
		}
		
		return perk;
	}
}

/*
	choose a random camo
*/
chooseRandomCamo()
{
	camos = getCamos();
	
	while ( true )
	{
		camo = maps\mp\_utility::random( camos );
		
		return camo;
	}
}

/*
	choose a random camo
*/
chooseRandomReticle()
{
	reticles = getReticles();
	
	while ( true )
	{
		reticle = maps\mp\_utility::random( reticles );
		
		return reticle;
	}
}

/*
	choose a random primary
*/
chooseRandomPrimary()
{
	primaries = getPrimaries();
	allowOp = ( getdvarint( "bots_loadout_allow_op" ) >= 1 );
	reasonable = getdvarint( "bots_loadout_reasonable" );
	rank = self maps\mp\gametypes\_rank::getrankforxp( self getplayerdata( "experience" ) );
	
	while ( true )
	{
		primary = maps\mp\_utility::random( primaries );
		
		if ( !allowOp )
		{
			if ( primary == "riotshield" )
			{
				continue;
			}
		}
		
		if ( reasonable )
		{
			if ( primary == "riotshield" )
			{
				continue;
			}
		}
		
		if ( !self isitemunlocked( primary ) )
		{
			continue;
		}
		
		if ( rank < getUnlockLevel( primary ) )
		{
			continue;
		}
		
		return primary;
	}
}

/*
	choose a random secondary
*/
chooseRandomSecondary()
{
	secondaries = getSecondaries();
	allowOp = ( getdvarint( "bots_loadout_allow_op" ) >= 1 );
	reasonable = getdvarint( "bots_loadout_reasonable" );
	rank = self maps\mp\gametypes\_rank::getrankforxp( self getplayerdata( "experience" ) );
	
	while ( true )
	{
		secondary = maps\mp\_utility::random( secondaries );
		
		if ( !allowOp )
		{
			if ( secondary == "iw5_smaw" || secondary == "rpg" || secondary == "m320" || secondary == "xm25" )
			{
				continue;
			}
		}
		
		if ( reasonable )
		{
		}
		
		if ( !self isitemunlocked( secondary ) )
		{
			continue;
		}
		
		if ( rank < getUnlockLevel( secondary ) )
		{
			continue;
		}
		
		return secondary;
	}
}

/*
	Returns a random buff for a weapon
*/
chooseRandomBuff( weap )
{
	buffs = getWeaponProfs( maps\mp\_utility::getweaponclass( weap ) );
	rank = self maps\mp\gametypes\_rank::getrankforxp( self getplayerdata( "experience" ) );
	allowOp = ( getdvarint( "bots_loadout_allow_op" ) >= 1 );
	reasonable = getdvarint( "bots_loadout_reasonable" );
	
	buffs[ buffs.size ] = "specialty_null";
	
	if ( randomfloatrange( 0, 1 ) >= ( ( rank / level.maxrank ) + 0.1 ) )
	{
		return "specialty_null";
	}
	
	while ( true )
	{
		buff = maps\mp\_utility::random( buffs );
		
		return buff;
	}
}

/*
	chooses random attachements for a gun
*/
chooseRandomAttachmentComboForGun( gun )
{
	atts = getAttachmentsForGun( gun );
	rank = self maps\mp\gametypes\_rank::getrankforxp( self getplayerdata( "experience" ) );
	allowOp = ( getdvarint( "bots_loadout_allow_op" ) >= 1 );
	reasonable = getdvarint( "bots_loadout_reasonable" );
	
	if ( randomfloatrange( 0, 1 ) >= ( ( rank / level.maxrank ) + 0.1 ) )
	{
		retAtts = [];
		retAtts[ 0 ] = "none";
		retAtts[ 1 ] = "none";
		
		return retAtts;
	}
	
	while ( true )
	{
		att1 = maps\mp\_utility::random( atts );
		att2 = maps\mp\_utility::random( atts );
		
		if ( !isValidAttachmentCombo( att1, att2 ) )
		{
			continue;
		}
		
		if ( !allowOp )
		{
			if ( att1 == "gl" || att2 == "gl" || att1 == "gp25" || att2 == "gp25" || att1 == "m320" || att2 == "m320" )
			{
				continue;
			}
		}
		
		if ( reasonable )
		{
		}
		
		retAtts = [];
		retAtts[ 0 ] = att1;
		retAtts[ 1 ] = att2;
		
		return retAtts;
	}
}

/*
	choose a random tacticle grenade
*/
chooseRandomTactical()
{
	perks = getPerks( "equipment" );
	allowOp = ( getdvarint( "bots_loadout_allow_op" ) >= 1 );
	reasonable = getdvarint( "bots_loadout_reasonable" );
	rank = self maps\mp\gametypes\_rank::getrankforxp( self getplayerdata( "experience" ) );
	
	while ( true )
	{
		perk = maps\mp\_utility::random( perks );
		
		if ( !allowOp )
		{
		}
		
		if ( reasonable )
		{
		}
		
		if ( perk == "specialty_null" )
		{
			continue;
		}
		
		if ( !maps\mp\gametypes\_class::isvalidoffhand( perk ) )
		{
			continue;
		}
		
		if ( !self isitemunlocked( perk ) )
		{
			continue;
		}
		
		if ( rank < getUnlockLevel( perk ) )
		{
			continue;
		}
		
		return perk;
	}
}

/*
	Choose a random grenade
*/
chooseRandomGrenade()
{
	perks = getPerks( "equipment" );
	allowOp = ( getdvarint( "bots_loadout_allow_op" ) >= 1 );
	rank = self maps\mp\gametypes\_rank::getrankforxp( self getplayerdata( "experience" ) );
	reasonable = getdvarint( "bots_loadout_reasonable" );
	
	while ( true )
	{
		perk = maps\mp\_utility::random( perks );
		
		if ( !allowOp )
		{
		}
		
		if ( reasonable )
		{
		}
		
		if ( perk == "specialty_null" )
		{
			continue;
		}
		
		if ( !maps\mp\gametypes\_class::isvalidequipment( perk ) )
		{
			continue;
		}
		
		if ( perk == "specialty_portable_radar" )
		{
			continue;
		}
		
		if ( !self isitemunlocked( perk ) )
		{
			continue;
		}
		
		if ( rank < getUnlockLevel( perk ) )
		{
			continue;
		}
		
		return perk;
	}
}

/*
	Choose a random killstreak set
*/
chooseRandomKillstreaks( type, perks )
{
	answers = [];
	allStreaks = getKillstreaks();
	rank = self maps\mp\gametypes\_rank::getrankforxp( self getplayerdata( "experience" ) ) + 1;
	allowOp = ( getdvarint( "bots_loadout_allow_op" ) >= 1 );
	reasonable = getdvarint( "bots_loadout_reasonable" );
	chooseStreaks = [];
	
	availUnlocks = 0;
	
	if ( rank >= 7 )
	{
		availUnlocks++;
	}
	
	if ( rank >= 10 )
	{
		availUnlocks++;
	}
	
	if ( rank >= 13 )
	{
		availUnlocks++;
	}
	
	for ( ;; )
	{
		streak = maps\mp\_utility::random( allStreaks );
		
		if ( isdefined( chooseStreaks[ streak ] ) )
		{
			continue;
		}
		
		if ( type == "streaktype_specialist" )
		{
			if ( !issubstr( streak, "specialty_" ) )
			{
				continue;
			}
			
			perk = strtok( streak, "_ks" )[ 0 ];
			
			if ( !self isitemunlocked( perk ) )
			{
				continue;
			}
			
			if ( isdefined( perks[ perk ] ) )
			{
				continue;
			}
		}
		else
		{
			if ( availUnlocks <= 0 )
			{
				for ( i = ( 3 - answers.size - 1 ); i >= 0; i-- )
				{
					if ( type == "streaktype_support" )
					{
						if ( i == 2 )
						{
							answers[ answers.size ] = "uav_support";
						}
						else if ( i == 1 )
						{
							answers[ answers.size ] = "sam_turret";
						}
						else
						{
							answers[ answers.size ] = "triple_uav";
						}
					}
					else
					{
						if ( i == 2 )
						{
							answers[ answers.size ] = "uav";
						}
						else if ( i == 1 )
						{
							answers[ answers.size ] = "predator_missile";
						}
						else
						{
							answers[ answers.size ] = "helicopter";
						}
					}
				}
				
				break;
			}
			
			if ( issubstr( streak, "specialty_" ) )
			{
				continue;
			}
			
			if ( isColidingKillstreak( answers, streak ) )
			{
				continue;
			}
			
			if ( type == "streaktype_support" )
			{
				if ( !maps\mp\killstreaks\_killstreaks::issupportkillstreak( streak ) )
				{
					continue;
				}
			}
			else
			{
				if ( !maps\mp\killstreaks\_killstreaks::isassaultkillstreak( streak ) )
				{
					continue;
				}
			}
		}
		
		answers[ answers.size ] = streak;
		chooseStreaks[ streak ] = true;
		availUnlocks--;
		
		if ( answers.size > 2 )
		{
			break;
		}
	}
	
	return answers;
}

/*
	returns if killstreak is going to have the same kill cost
*/
isColidingKillstreak( killstreaks, killstreak )
{
	ksVal = getKillsNeededForStreak( killstreak );
	
	for ( i = 0; i < killstreaks.size; i++ )
	{
		ks = killstreaks[ i ];
		
		if ( ks == "" )
		{
			continue;
		}
		
		if ( ks == "none" )
		{
			continue;
		}
		
		ksV = getKillsNeededForStreak( ks );
		
		if ( ksV <= 0 )
		{
			continue;
		}
		
		if ( ksV != ksVal )
		{
			continue;
		}
		
		return true;
	}
	
	return false;
}

/*
	sets up all classes for a bot
*/
setClasses()
{
	n = 5;
	
	if ( !self is_bot() )
	{
		n = 15;
	}
	
	rank = self maps\mp\gametypes\_rank::getrankforxp( self getplayerdata( "experience" ) );
	
	if ( randomfloatrange( 0, 1 ) < ( ( rank / level.maxrank ) + 0.1 ) )
	{
		self.pers[ "bots" ][ "unlocks" ][ "ghillie" ] = true;
		self.pers[ "bots" ][ "behavior" ][ "quickscope" ] = true;
	}
	
	whereToSave = "customClasses";
	
	if ( getdvarint( "xblive_privatematch" ) )
	{
		whereToSave = "privateMatchCustomClasses";
	}
	
	for ( i = 0; i < n; i++ )
	{
		primary = chooseRandomPrimary();
		primaryBuff = chooseRandomBuff( primary );
		primaryAtts = chooseRandomAttachmentComboForGun( primary );
		primaryReticle = chooseRandomReticle();
		primaryCamo = chooseRandomCamo();
		
		perk2 = chooseRandomPerk( "perk2" );
		
		secondary = chooseRandomSecondary();
		
		if ( perk2 == "specialty_twoprimaries" )
		{
			secondary = chooseRandomPrimary();
			
			while ( secondary == primary )
			{
				secondary = chooseRandomPrimary();
			}
		}
		
		secondaryBuff = chooseRandomBuff( secondary );
		secondaryAtts = chooseRandomAttachmentComboForGun( secondary );
		secondaryReticle = chooseRandomReticle();
		secondaryCamo = chooseRandomCamo();
		
		if ( perk2 != "specialty_twoprimaries" )
		{
			secondaryReticle = "none";
			secondaryCamo = "none";
			secondaryAtts[ 1 ] = "none";
		}
		else if ( !isdefined( self.pers[ "bots" ][ "unlocks" ][ "upgraded_specialty_twoprimaries" ] ) )
		{
			secondaryAtts[ 0 ] = "none";
			secondaryAtts[ 1 ] = "none";
		}
		
		perk1 = chooseRandomPerk( "perk1" );
		perk3 = chooseRandomPerk( "perk3" );
		deathstreak = chooseRandomPerk( "perk4" );
		equipment = chooseRandomGrenade();
		tactical = chooseRandomTactical();
		
		perks = [];
		perks[ perk1 ] = true;
		perks[ perk2 ] = true;
		perks[ perk3 ] = true;
		
		ksType = chooseRandomPerk( "perk5" );
		killstreaks = chooseRandomKillstreaks( ksType, perks );
		
		self setplayerdata( whereToSave, i, "weaponSetups", 0, "weapon", primary );
		self setplayerdata( whereToSave, i, "weaponSetups", 0, "attachment", 0, primaryAtts[ 0 ] );
		self setplayerdata( whereToSave, i, "weaponSetups", 0, "attachment", 1, primaryAtts[ 1 ] );
		self setplayerdata( whereToSave, i, "weaponSetups", 0, "camo", primaryCamo );
		self setplayerdata( whereToSave, i, "weaponSetups", 0, "reticle", primaryReticle );
		self setplayerdata( whereToSave, i, "weaponSetups", 0, "buff", primaryBuff );
		
		self setplayerdata( whereToSave, i, "weaponSetups", 1, "weapon", secondary );
		self setplayerdata( whereToSave, i, "weaponSetups", 1, "attachment", 0, secondaryAtts[ 0 ] );
		self setplayerdata( whereToSave, i, "weaponSetups", 1, "attachment", 1, secondaryAtts[ 1 ] );
		self setplayerdata( whereToSave, i, "weaponSetups", 1, "camo", secondaryCamo );
		self setplayerdata( whereToSave, i, "weaponSetups", 1, "reticle", secondaryReticle );
		self setplayerdata( whereToSave, i, "weaponSetups", 1, "buff", secondaryBuff );
		
		self setplayerdata( whereToSave, i, "perks", 0, equipment );
		self setplayerdata( whereToSave, i, "perks", 1, perk1 );
		self setplayerdata( whereToSave, i, "perks", 2, perk2 );
		self setplayerdata( whereToSave, i, "perks", 3, perk3 );
		self setplayerdata( whereToSave, i, "deathstreak", deathstreak );
		self setplayerdata( whereToSave, i, "perks", 6, tactical );
		
		self setplayerdata( whereToSave, i, "perks", 5, ksType );
		
		playerData = undefined;
		
		switch ( ksType )
		{
			case "streaktype_support":
				playerData = "defenseStreaks";
				break;
				
			case "streaktype_specialist":
				playerData = "specialistStreaks";
				break;
				
			default:
				playerData = "assaultStreaks";
				break;
		}
		
		self setplayerdata( whereToSave, i, playerData, 0, killstreaks[ 0 ] );
		self setplayerdata( whereToSave, i, playerData, 1, killstreaks[ 1 ] );
		self setplayerdata( whereToSave, i, playerData, 2, killstreaks[ 2 ] );
	}
}

/*
	The callback for when the bot gets killed.
*/
onKilled_Bs( eInflictor, eAttacker, iDamage, sMeansOfDeath, sWeapon, vDir, sHitLoc, timeOffset, deathAnimDuration )
{
	self.killerlocation = undefined;
	self.lastkiller = undefined;
	
	if ( !isdefined( self ) || !isdefined( self.team ) )
	{
		return;
	}
	
	if ( sMeansOfDeath == "MOD_FALLING" || sMeansOfDeath == "MOD_SUICIDE" )
	{
		return;
	}
	
	if ( iDamage <= 0 )
	{
		return;
	}
	
	if ( !isdefined( eAttacker ) || !isdefined( eAttacker.team ) )
	{
		return;
	}
	
	if ( eAttacker == self )
	{
		return;
	}
	
	if ( level.teambased && eAttacker.team == self.team )
	{
		return;
	}
	
	if ( !isdefined( eInflictor ) || eInflictor.classname != "player" )
	{
		return;
	}
	
	if ( !isalive( eAttacker ) )
	{
		return;
	}
	
	self.killerlocation = eAttacker.origin;
	self.lastkiller = eAttacker;
}

/*
	The callback for when the bot gets damaged.
*/
onDamage_Bs( eInflictor, eAttacker, iDamage, iDFlags, sMeansOfDeath, sWeapon, vPoint, vDir, sHitLoc, timeOffset )
{
	if ( !isdefined( self ) || !isdefined( self.team ) )
	{
		return;
	}
	
	if ( !isalive( self ) )
	{
		return;
	}
	
	if ( sMeansOfDeath == "MOD_FALLING" || sMeansOfDeath == "MOD_SUICIDE" )
	{
		return;
	}
	
	if ( iDamage <= 0 )
	{
		return;
	}
	
	if ( !isdefined( eAttacker ) || !isdefined( eAttacker.team ) )
	{
		return;
	}
	
	if ( eAttacker == self )
	{
		return;
	}
	
	if ( level.teambased && eAttacker.team == self.team )
	{
		return;
	}
	
	if ( !isdefined( eInflictor ) || eInflictor.classname != "player" )
	{
		return;
	}
	
	if ( !isalive( eAttacker ) )
	{
		return;
	}
	
	if ( !issubstr( sWeapon, "_silencer" ) )
	{
		self bot_cry_for_help( eAttacker );
	}
	
	self setAttacker( eAttacker );
}

/*
	When the bot gets attacked, have the bot ask for help from teammates.
*/
bot_cry_for_help( attacker )
{
	if ( !level.teambased )
	{
		return;
	}
	
	theTime = gettime();
	
	if ( isdefined( self.help_time ) && theTime - self.help_time < 1000 )
	{
		return;
	}
	
	self.help_time = theTime;
	
	for ( i = level.players.size - 1; i >= 0; i-- )
	{
		player = level.players[ i ];
		
		if ( !player is_bot() )
		{
			continue;
		}
		
		if ( !isdefined( player.team ) )
		{
			continue;
		}
		
		if ( !isalive( player ) )
		{
			continue;
		}
		
		if ( player == self )
		{
			continue;
		}
		
		if ( player.team != self.team )
		{
			continue;
		}
		
		dist = player.bot_pers.skill.help_dist;
		dist *= dist;
		
		if ( distancesquared( self.origin, player.origin ) > dist )
		{
			continue;
		}
		
		if ( randomint( 100 ) < 50 )
		{
			self setAttacker( attacker );
			
			if ( randomint( 100 ) > 70 )
			{
				break;
			}
		}
	}
}

/*
	watches when the bot enters a killcam
*/
onKillcam()
{
	level endon( "game_ended" );
	self endon( "disconnect" );
	
	for ( ;; )
	{
		self waittill( "begin_killcam" );
		
		self thread doKillcamStuff();
	}
}

/*
	bots use copy cat and skip killcams
*/
doKillcamStuff()
{
	self endon( "disconnect" );
	self endon( "killcam_ended" );
	
	self BotNotifyBotEvent( "killcam", "start" );
	
	wait 0.5 + randomint( 3 );
	
	wait 0.1;
	
	self notify( "abort_killcam" );
	
	self BotNotifyBotEvent( "killcam", "stop" );
}

/*
	Selects a class for the bot.
*/
classWatch()
{
	self endon( "disconnect" );
	
	for ( ;; )
	{
		while ( !isdefined( self.team ) || !maps\mp\_utility::allowclasschoice() )
		{
			wait .25;
		}
		
		wait 0.5;
		
		if ( !maps\mp\_utility::isvalidclass( self.class ) || !isdefined( self.bot_change_class ) )
		{
			self notify( "menuresponse", game[ "menu_changeclass" ], self chooseRandomClass() );
		}
		
		self.bot_change_class = true;
		
		while ( isdefined( self.team ) && maps\mp\_utility::isvalidclass( self.class ) && isdefined( self.bot_change_class ) )
		{
			wait .5;
		}
	}
}

/*
	Any recipe classes
*/
anyMatchRuleDefaultClass( team )
{
	if ( !isusingmatchrulesdata() )
	{
		return false;
	}
	
	for ( i = 0; i < 5; i++ )
	{
		if ( getmatchrulesdata( "defaultClasses", team, i, "class", "inUse" ) )
		{
			return true;
		}
	}
	
	return false;
}

/*
	Chooses a random class
*/
chooseRandomClass( )
{
	if ( self.team != "axis" && self.team != "allies" )
	{
		return "";
	}
	
	reasonable = getdvarint( "bots_loadout_reasonable" );
	class = "";
	rank = self maps\mp\gametypes\_rank::getrankforxp( self getplayerdata( "experience" ) ) + 1;
	
	if ( rank < 4 || ( randomint( 100 ) < 2 && !reasonable ) || ( isusingmatchrulesdata() && !level.matchrules_allowcustomclasses ) )
	{
		while ( class == "" )
		{
			switch ( randomint( 5 ) )
			{
				case 0:
					if ( isusingmatchrulesdata() && getmatchrulesdata( "defaultClasses", self.team, 0, "class", "inUse" ) )
					{
						class = self.team + "_recipe1";
					}
					else if ( !anyMatchRuleDefaultClass( self.team ) )
					{
						class = "class0";
					}
					
					break;
					
				case 1:
					if ( isusingmatchrulesdata() && getmatchrulesdata( "defaultClasses", self.team, 1, "class", "inUse" ) )
					{
						class = self.team + "_recipe2";
					}
					else if ( !anyMatchRuleDefaultClass( self.team ) )
					{
						class = "class1";
					}
					
					break;
					
				case 2:
					if ( isusingmatchrulesdata() && getmatchrulesdata( "defaultClasses", self.team, 2, "class", "inUse" ) )
					{
						class = self.team + "_recipe3";
					}
					else if ( !anyMatchRuleDefaultClass( self.team ) )
					{
						class = "class2";
					}
					
					break;
					
				case 3:
					if ( isusingmatchrulesdata() && getmatchrulesdata( "defaultClasses", self.team, 3, "class", "inUse" ) )
					{
						class = self.team + "_recipe4";
					}
					else if ( rank >= 2 && !anyMatchRuleDefaultClass( self.team ) )
					{
						class = "class3";
					}
					
					break;
					
				case 4:
					if ( isusingmatchrulesdata() && getmatchrulesdata( "defaultClasses", self.team, 4, "class", "inUse" ) )
					{
						class = self.team + "_recipe5";
					}
					else if ( rank >= 3 && !anyMatchRuleDefaultClass( self.team ) )
					{
						class = "class4";
					}
					
					break;
			}
		}
	}
	else
	{
		class = "custom" + ( randomint( 5 ) + 1 );
	}
	
	return class;
}

/*
	Makes sure the bot is on a team.
*/
teamWatch()
{
	self endon( "disconnect" );
	
	for ( ;; )
	{
		while ( !isdefined( self.team ) || !maps\mp\_utility::allowteamchoice() )
		{
			wait .25;
		}
		
		wait 0.1;
		
		if ( self.team != "axis" && self.team != "allies" )
		{
			self notify( "menuresponse", game[ "menu_team" ], getdvar( "bots_team" ) );
		}
		
		while ( isdefined( self.team ) )
		{
			wait .5;
		}
	}
}

/*
	Updates the bot's difficulty variables.
*/
difficulty()
{
	self endon( "disconnect" );
	
	for ( ;; )
	{
		if ( getdvarint( "bots_skill" ) != 9 )
		{
			switch ( self.bot_pers.skill.base )
			{
				case 1:
					self.bot_pers.skill.aim_time = 0.6;
					self.bot_pers.skill.init_react_time = 1500;
					self.bot_pers.skill.reaction_time = 1000;
					self.bot_pers.skill.no_trace_ads_time = 500;
					self.bot_pers.skill.no_trace_look_time = 600;
					self.bot_pers.skill.remember_time = 750;
					self.bot_pers.skill.fov = 0.7;
					self.bot_pers.skill.dist_max = 2500;
					self.bot_pers.skill.dist_start = 1000;
					self.bot_pers.skill.spawn_time = 0.75;
					self.bot_pers.skill.help_dist = 0;
					self.bot_pers.skill.semi_time = 0.9;
					self.bot_pers.skill.shoot_after_time = 1;
					self.bot_pers.skill.aim_offset_time = 1.5;
					self.bot_pers.skill.aim_offset_amount = 4;
					self.bot_pers.skill.bone_update_interval = 2;
					self.bot_pers.skill.bones = "j_spineupper,j_ankle_le,j_ankle_ri";
					self.bot_pers.skill.ads_fov_multi = 0.5;
					self.bot_pers.skill.ads_aimspeed_multi = 0.5;
					
					self.bot_pers.behavior.strafe = 0;
					self.bot_pers.behavior.nade = 10;
					self.bot_pers.behavior.sprint = 30;
					self.bot_pers.behavior.camp = 5;
					self.bot_pers.behavior.follow = 5;
					self.bot_pers.behavior.crouch = 20;
					self.bot_pers.behavior.switch_weapon = 2;
					self.bot_pers.behavior.class = 2;
					self.bot_pers.behavior.jump = 0;
					break;
					
				case 2:
					self.bot_pers.skill.aim_time = 0.55;
					self.bot_pers.skill.init_react_time = 1000;
					self.bot_pers.skill.reaction_time = 800;
					self.bot_pers.skill.no_trace_ads_time = 1000;
					self.bot_pers.skill.no_trace_look_time = 1250;
					self.bot_pers.skill.remember_time = 1500;
					self.bot_pers.skill.fov = 0.65;
					self.bot_pers.skill.dist_max = 3000;
					self.bot_pers.skill.dist_start = 1500;
					self.bot_pers.skill.spawn_time = 0.65;
					self.bot_pers.skill.help_dist = 500;
					self.bot_pers.skill.semi_time = 0.75;
					self.bot_pers.skill.shoot_after_time = 0.75;
					self.bot_pers.skill.aim_offset_time = 1;
					self.bot_pers.skill.aim_offset_amount = 3;
					self.bot_pers.skill.bone_update_interval = 1.5;
					self.bot_pers.skill.bones = "j_spineupper,j_ankle_le,j_ankle_ri,j_head";
					self.bot_pers.skill.ads_fov_multi = 0.5;
					self.bot_pers.skill.ads_aimspeed_multi = 0.5;
					
					self.bot_pers.behavior.strafe = 10;
					self.bot_pers.behavior.nade = 15;
					self.bot_pers.behavior.sprint = 45;
					self.bot_pers.behavior.camp = 5;
					self.bot_pers.behavior.follow = 5;
					self.bot_pers.behavior.crouch = 15;
					self.bot_pers.behavior.switch_weapon = 2;
					self.bot_pers.behavior.class = 2;
					self.bot_pers.behavior.jump = 10;
					break;
					
				case 3:
					self.bot_pers.skill.aim_time = 0.4;
					self.bot_pers.skill.init_react_time = 750;
					self.bot_pers.skill.reaction_time = 500;
					self.bot_pers.skill.no_trace_ads_time = 1000;
					self.bot_pers.skill.no_trace_look_time = 1500;
					self.bot_pers.skill.remember_time = 2000;
					self.bot_pers.skill.fov = 0.6;
					self.bot_pers.skill.dist_max = 4000;
					self.bot_pers.skill.dist_start = 2250;
					self.bot_pers.skill.spawn_time = 0.5;
					self.bot_pers.skill.help_dist = 750;
					self.bot_pers.skill.semi_time = 0.65;
					self.bot_pers.skill.shoot_after_time = 0.65;
					self.bot_pers.skill.aim_offset_time = 0.75;
					self.bot_pers.skill.aim_offset_amount = 2.5;
					self.bot_pers.skill.bone_update_interval = 1;
					self.bot_pers.skill.bones = "j_spineupper,j_spineupper,j_ankle_le,j_ankle_ri,j_head";
					self.bot_pers.skill.ads_fov_multi = 0.5;
					self.bot_pers.skill.ads_aimspeed_multi = 0.5;
					
					self.bot_pers.behavior.strafe = 20;
					self.bot_pers.behavior.nade = 20;
					self.bot_pers.behavior.sprint = 50;
					self.bot_pers.behavior.camp = 5;
					self.bot_pers.behavior.follow = 5;
					self.bot_pers.behavior.crouch = 10;
					self.bot_pers.behavior.switch_weapon = 2;
					self.bot_pers.behavior.class = 2;
					self.bot_pers.behavior.jump = 25;
					break;
					
				case 4:
					self.bot_pers.skill.aim_time = 0.3;
					self.bot_pers.skill.init_react_time = 600;
					self.bot_pers.skill.reaction_time = 400;
					self.bot_pers.skill.no_trace_ads_time = 1500;
					self.bot_pers.skill.no_trace_look_time = 2000;
					self.bot_pers.skill.remember_time = 3000;
					self.bot_pers.skill.fov = 0.55;
					self.bot_pers.skill.dist_max = 5000;
					self.bot_pers.skill.dist_start = 3350;
					self.bot_pers.skill.spawn_time = 0.35;
					self.bot_pers.skill.help_dist = 1000;
					self.bot_pers.skill.semi_time = 0.5;
					self.bot_pers.skill.shoot_after_time = 0.5;
					self.bot_pers.skill.aim_offset_time = 0.5;
					self.bot_pers.skill.aim_offset_amount = 2;
					self.bot_pers.skill.bone_update_interval = 0.75;
					self.bot_pers.skill.bones = "j_spineupper,j_spineupper,j_ankle_le,j_ankle_ri,j_head,j_head";
					self.bot_pers.skill.ads_fov_multi = 0.5;
					self.bot_pers.skill.ads_aimspeed_multi = 0.5;
					
					self.bot_pers.behavior.strafe = 30;
					self.bot_pers.behavior.nade = 25;
					self.bot_pers.behavior.sprint = 55;
					self.bot_pers.behavior.camp = 5;
					self.bot_pers.behavior.follow = 5;
					self.bot_pers.behavior.crouch = 10;
					self.bot_pers.behavior.switch_weapon = 2;
					self.bot_pers.behavior.class = 2;
					self.bot_pers.behavior.jump = 35;
					break;
					
				case 5:
					self.bot_pers.skill.aim_time = 0.25;
					self.bot_pers.skill.init_react_time = 500;
					self.bot_pers.skill.reaction_time = 300;
					self.bot_pers.skill.no_trace_ads_time = 2500;
					self.bot_pers.skill.no_trace_look_time = 3000;
					self.bot_pers.skill.remember_time = 4000;
					self.bot_pers.skill.fov = 0.5;
					self.bot_pers.skill.dist_max = 7500;
					self.bot_pers.skill.dist_start = 5000;
					self.bot_pers.skill.spawn_time = 0.25;
					self.bot_pers.skill.help_dist = 1500;
					self.bot_pers.skill.semi_time = 0.4;
					self.bot_pers.skill.shoot_after_time = 0.35;
					self.bot_pers.skill.aim_offset_time = 0.35;
					self.bot_pers.skill.aim_offset_amount = 1.5;
					self.bot_pers.skill.bone_update_interval = 0.5;
					self.bot_pers.skill.bones = "j_spineupper,j_head";
					self.bot_pers.skill.ads_fov_multi = 0.5;
					self.bot_pers.skill.ads_aimspeed_multi = 0.5;
					
					self.bot_pers.behavior.strafe = 40;
					self.bot_pers.behavior.nade = 35;
					self.bot_pers.behavior.sprint = 60;
					self.bot_pers.behavior.camp = 5;
					self.bot_pers.behavior.follow = 5;
					self.bot_pers.behavior.crouch = 10;
					self.bot_pers.behavior.switch_weapon = 2;
					self.bot_pers.behavior.class = 2;
					self.bot_pers.behavior.jump = 50;
					break;
					
				case 6:
					self.bot_pers.skill.aim_time = 0.2;
					self.bot_pers.skill.init_react_time = 250;
					self.bot_pers.skill.reaction_time = 150;
					self.bot_pers.skill.no_trace_ads_time = 2500;
					self.bot_pers.skill.no_trace_look_time = 4000;
					self.bot_pers.skill.remember_time = 5000;
					self.bot_pers.skill.fov = 0.45;
					self.bot_pers.skill.dist_max = 10000;
					self.bot_pers.skill.dist_start = 7500;
					self.bot_pers.skill.spawn_time = 0.2;
					self.bot_pers.skill.help_dist = 2000;
					self.bot_pers.skill.semi_time = 0.25;
					self.bot_pers.skill.shoot_after_time = 0.25;
					self.bot_pers.skill.aim_offset_time = 0.25;
					self.bot_pers.skill.aim_offset_amount = 1;
					self.bot_pers.skill.bone_update_interval = 0.25;
					self.bot_pers.skill.bones = "j_spineupper,j_head,j_head";
					self.bot_pers.skill.ads_fov_multi = 0.5;
					self.bot_pers.skill.ads_aimspeed_multi = 0.5;
					
					self.bot_pers.behavior.strafe = 50;
					self.bot_pers.behavior.nade = 45;
					self.bot_pers.behavior.sprint = 65;
					self.bot_pers.behavior.camp = 5;
					self.bot_pers.behavior.follow = 5;
					self.bot_pers.behavior.crouch = 10;
					self.bot_pers.behavior.switch_weapon = 2;
					self.bot_pers.behavior.class = 2;
					self.bot_pers.behavior.jump = 75;
					break;
					
				case 7:
					self.bot_pers.skill.aim_time = 0.1;
					self.bot_pers.skill.init_react_time = 100;
					self.bot_pers.skill.reaction_time = 50;
					self.bot_pers.skill.no_trace_ads_time = 2500;
					self.bot_pers.skill.no_trace_look_time = 4000;
					self.bot_pers.skill.remember_time = 7500;
					self.bot_pers.skill.fov = 0.4;
					self.bot_pers.skill.dist_max = 15000;
					self.bot_pers.skill.dist_start = 10000;
					self.bot_pers.skill.spawn_time = 0.05;
					self.bot_pers.skill.help_dist = 3000;
					self.bot_pers.skill.semi_time = 0.1;
					self.bot_pers.skill.shoot_after_time = 0;
					self.bot_pers.skill.aim_offset_time = 0;
					self.bot_pers.skill.aim_offset_amount = 0;
					self.bot_pers.skill.bone_update_interval = 0.05;
					self.bot_pers.skill.bones = "j_head";
					self.bot_pers.skill.ads_fov_multi = 0.5;
					self.bot_pers.skill.ads_aimspeed_multi = 0.5;
					
					self.bot_pers.behavior.strafe = 65;
					self.bot_pers.behavior.nade = 65;
					self.bot_pers.behavior.sprint = 70;
					self.bot_pers.behavior.camp = 5;
					self.bot_pers.behavior.follow = 5;
					self.bot_pers.behavior.crouch = 5;
					self.bot_pers.behavior.switch_weapon = 2;
					self.bot_pers.behavior.class = 2;
					self.bot_pers.behavior.jump = 90;
					break;
			}
		}
		
		wait 5;
	}
}

/*
	Sets the bot difficulty.
*/
set_diff()
{
	rankVar = getdvarint( "bots_skill" );
	
	switch ( rankVar )
	{
		case 0:
			self.pers[ "bots" ][ "skill" ][ "base" ] = Round( random_normal_distribution( 3.5, 1.75, 1, 7 ) );
			break;
			
		case 8:
			break;
			
		case 9:
			self.pers[ "bots" ][ "skill" ][ "base" ] = randomintrange( 1, 7 );
			self.pers[ "bots" ][ "skill" ][ "aim_time" ] = 0.05 * randomintrange( 1, 20 );
			self.pers[ "bots" ][ "skill" ][ "init_react_time" ] = 50 * randomint( 100 );
			self.pers[ "bots" ][ "skill" ][ "reaction_time" ] = 50 * randomint( 100 );
			self.pers[ "bots" ][ "skill" ][ "remember_time" ] = 50 * randomint( 100 );
			self.pers[ "bots" ][ "skill" ][ "no_trace_ads_time" ] = 50 * randomint( 100 );
			self.pers[ "bots" ][ "skill" ][ "no_trace_look_time" ] = 50 * randomint( 100 );
			self.pers[ "bots" ][ "skill" ][ "fov" ] = randomfloatrange( -1, 1 );
			
			randomNum = randomintrange( 500, 25000 );
			self.pers[ "bots" ][ "skill" ][ "dist_start" ] = randomNum;
			self.pers[ "bots" ][ "skill" ][ "dist_max" ] = randomNum * 2;
			
			self.pers[ "bots" ][ "skill" ][ "spawn_time" ] = 0.05 * randomint( 20 );
			self.pers[ "bots" ][ "skill" ][ "help_dist" ] = randomintrange( 500, 25000 );
			self.pers[ "bots" ][ "skill" ][ "semi_time" ] = randomfloatrange( 0.05, 1 );
			self.pers[ "bots" ][ "skill" ][ "shoot_after_time" ] = randomfloatrange( 0.05, 1 );
			self.pers[ "bots" ][ "skill" ][ "aim_offset_time" ] = randomfloatrange( 0.05, 1 );
			self.pers[ "bots" ][ "skill" ][ "aim_offset_amount" ] = randomfloatrange( 0.05, 1 );
			self.pers[ "bots" ][ "skill" ][ "bone_update_interval" ] = randomfloatrange( 0.05, 1 );
			self.pers[ "bots" ][ "skill" ][ "bones" ] = "j_head,j_spineupper,j_ankle_le,j_ankle_ri";
			
			self.pers[ "bots" ][ "behavior" ][ "strafe" ] = randomint( 100 );
			self.pers[ "bots" ][ "behavior" ][ "nade" ] = randomint( 100 );
			self.pers[ "bots" ][ "behavior" ][ "sprint" ] = randomint( 100 );
			self.pers[ "bots" ][ "behavior" ][ "camp" ] = randomint( 100 );
			self.pers[ "bots" ][ "behavior" ][ "follow" ] = randomint( 100 );
			self.pers[ "bots" ][ "behavior" ][ "crouch" ] = randomint( 100 );
			self.pers[ "bots" ][ "behavior" ][ "switch" ] = randomint( 100 );
			self.pers[ "bots" ][ "behavior" ][ "class" ] = randomint( 100 );
			self.pers[ "bots" ][ "behavior" ][ "jump" ] = randomint( 100 );
			break;
			
		default:
			self.pers[ "bots" ][ "skill" ][ "base" ] = rankVar;
			break;
	}
}

/*
	Allows the bot to spawn when force respawn is disabled
	Watches when the bot dies
*/
onDeath()
{
	self endon( "disconnect" );
	
	for ( ;; )
	{
		self waittill( "death" );
		
		self.wantsafespawn = true;
		self ClearScriptGoal();
	}
}

/*
	Watches when the bot is given a loadout
*/
onGiveLoadout()
{
	self endon( "disconnect" );
	
	for ( ;; )
	{
		self waittill( "giveLoadout", team, class, allowCopycat, setPrimarySpawnWeapon );
		
		if ( !maps\mp\_utility::allowclasschoice() )
		{
			continue;
		}
		
		if ( !isdefined( team ) )
		{
			team = self.team;
		}
		
		if ( !isdefined( class ) )
		{
			class = self.class;
		}
		
		if ( !isdefined( allowCopycat ) )
		{
			allowCopycat = false;
		}
		
		if ( !isdefined( setPrimarySpawnWeapon ) )
		{
			setPrimarySpawnWeapon = true;
		}
		
		self botGiveLoadout( team, class, allowCopycat, setPrimarySpawnWeapon );
	}
}

/*
	When the bot spawns.
*/
onSpawned()
{
	self endon( "disconnect" );
	
	for ( ;; )
	{
		self waittill( "spawned_player" );
		
		if ( randomint( 100 ) <= self.bot_pers.behavior.class )
		{
			self.bot_change_class = undefined;
		}
		
		self.bot_lock_goal = false;
		self.help_time = undefined;
		self.bot_was_follow_script_update = undefined;
		self.bot_stuck_on_carepackage = undefined;
		
		if ( getdvarint( "bots_play_obj" ) )
		{
			self thread bot_dom_cap_think();
		}
	}
}

/*
	When the bot spawned, after the difficulty wait. Start the logic for the bot.
*/
onBotSpawned()
{
	self endon( "disconnect" );
	level endon( "game_ended" );
	
	for ( ;; )
	{
		self waittill( "bot_spawned" );
		
		self thread start_bot_threads();
	}
}

/*
	Starts all the bot thinking
*/
start_bot_threads()
{
	self endon( "disconnect" );
	level endon( "game_ended" );
	self endon( "death" );
	
	maps\mp\_utility::gameflagwait( "prematch_done" );
	
	// inventory usage
	if ( getdvarint( "bots_play_killstreak" ) )
	{
		self thread bot_killstreak_think();
		self thread bot_box_think();
		self thread bot_watch_use_remote_turret();
	}
	
	self thread bot_weapon_think();
	self thread doReloadCancel();
	
	// script targeting
	if ( getdvarint( "bots_play_target_other" ) )
	{
		self thread bot_target_vehicle();
		self thread bot_equipment_kill_think();
		self thread bot_turret_think();
	}
	
	// airdrop
	if ( getdvarint( "bots_play_take_carepackages" ) )
	{
		self thread bot_watch_stuck_on_crate();
		self thread bot_crate_think();
	}
	
	// awareness
	self thread bot_revenge_think();
	self thread bot_uav_think();
	self thread bot_listen_to_steps();
	self thread follow_target();
	
	// camp and follow
	if ( getdvarint( "bots_play_camp" ) )
	{
		self thread bot_think_follow();
		self thread bot_think_camp();
	}
	
	// nades
	if ( getdvarint( "bots_play_nade" ) )
	{
		self thread bot_jav_loc_think();
		self thread bot_use_tube_think();
		self thread bot_use_grenade_think();
		self thread bot_use_equipment_think();
		self thread bot_watch_riot_weapons();
		self thread bot_watch_think_mw2(); // bots play mw2
	}
	
	// obj
	if ( getdvarint( "bots_play_obj" ) )
	{
		self thread bot_dom_def_think();
		self thread bot_dom_spawn_kill_think();
		
		self thread bot_hq();
		
		self thread bot_cap();
		
		self thread bot_sab();
		
		self thread bot_sd_defenders();
		self thread bot_sd_attackers();
		
		self thread bot_dem_attackers();
		self thread bot_dem_defenders();
		self thread bot_dem_overtime();
		
		self thread bot_gtnw();
		self thread bot_oneflag();
		self thread bot_arena();
		self thread bot_vip();
		
		self thread bot_conf();
		self thread bot_grnd();
		self thread bot_tdef();
		
		self thread bot_infect();
	}
}

/*
	Increments the number of bots approching the obj, decrements when needed
	Used for preventing too many bots going to one obj, or unreachable objs
*/
bot_inc_bots( obj, unreach )
{
	level endon( "game_ended" );
	self endon( "bot_inc_bots" );
	
	if ( !isdefined( obj ) )
	{
		return;
	}
	
	if ( !isdefined( obj.bots ) )
	{
		obj.bots = 0;
	}
	
	obj.bots++;
	
	ret = self maps\mp\_utility::waittill_any_return( "death", "disconnect", "bad_path", "goal", "new_goal" );
	
	if ( isdefined( obj ) && ( ret != "bad_path" || !isdefined( unreach ) ) )
	{
		obj.bots--;
	}
}

/*
	Watches when the bot is touching the obj and calls 'goal'
*/
bots_watch_touch_obj( obj )
{
	self endon ( "death" );
	self endon ( "disconnect" );
	self endon ( "bad_path" );
	self endon ( "goal" );
	self endon ( "new_goal" );
	
	for ( ;; )
	{
		wait 0.5;
		
		if ( !isdefined( obj ) )
		{
			self notify( "bad_path" );
			return;
		}
		
		if ( self istouching( obj ) )
		{
			self notify( "goal" );
			return;
		}
	}
}

/*
	Watches while the obj is being carried, calls 'goal' when complete
*/
bot_escort_obj( obj, carrier )
{
	self endon( "death" );
	self endon( "disconnect" );
	self endon( "goal" );
	self endon( "bad_path" );
	self endon( "new_goal" );
	
	for ( ;; )
	{
		wait 0.5;
		
		if ( !isdefined( obj ) )
		{
			break;
		}
		
		if ( !isdefined( obj.carrier ) || carrier == obj.carrier )
		{
			break;
		}
	}
	
	self notify( "goal" );
}

/*
	Watches while the obj is not being carried, calls 'goal' when complete
*/
bot_get_obj( obj )
{
	self endon( "death" );
	self endon( "disconnect" );
	self endon( "goal" );
	self endon( "bad_path" );
	self endon( "new_goal" );
	
	for ( ;; )
	{
		wait 0.5;
		
		if ( !isdefined( obj ) )
		{
			break;
		}
		
		if ( isdefined( obj.carrier ) )
		{
			break;
		}
	}
	
	self notify( "goal" );
}

/*
	bots will defend their site from a planter/defuser
*/
bot_defend_site( site )
{
	self endon( "death" );
	self endon( "disconnect" );
	level endon( "game_ended" );
	self endon( "goal" );
	self endon( "bad_path" );
	self endon( "new_goal" );
	
	for ( ;; )
	{
		wait 0.5;
		
		if ( !site isInUse() )
		{
			break;
		}
	}
	
	self notify( "bad_path" );
}

/*
	Bots will go plant the bomb
*/
bot_go_plant( plant )
{
	self endon( "death" );
	self endon( "disconnect" );
	level endon( "game_ended" );
	self endon( "goal" );
	self endon( "bad_path" );
	self endon( "new_goal" );
	
	for ( ;; )
	{
		wait 1;
		
		if ( level.bombplanted )
		{
			break;
		}
		
		if ( self istouching( plant.trigger ) )
		{
			break;
		}
	}
	
	if ( level.bombplanted )
	{
		self notify( "bad_path" );
	}
	else
	{
		self notify( "goal" );
	}
}

/*
	Bots will go defuse the bomb
*/
bot_go_defuse( plant )
{
	self endon( "death" );
	self endon( "disconnect" );
	level endon( "game_ended" );
	self endon( "goal" );
	self endon( "bad_path" );
	self endon( "new_goal" );
	
	for ( ;; )
	{
		wait 1;
		
		if ( !level.bombplanted )
		{
			break;
		}
		
		if ( self istouching( plant.trigger ) )
		{
			break;
		}
	}
	
	if ( !level.bombplanted )
	{
		self notify( "bad_path" );
	}
	else
	{
		self notify( "goal" );
	}
}

/*
	Fires the bots weapon until told to stop
*/
fire_current_weapon()
{
	self endon( "death" );
	self endon( "disconnect" );
	self endon( "weapon_change" );
	self endon( "stop_firing_weapon" );
	
	for ( ;; )
	{
		self thread BotPressAttack( 0.05 );
		wait 0.1;
	}
}

/*
	Changes to the weap
*/
changeToWeapon( weap )
{
	self endon( "disconnect" );
	self endon( "death" );
	level endon( "game_ended" );
	
	if ( !self hasweapon( weap ) )
	{
		return false;
	}
	
	self switchtoweapon( weap );
	
	if ( self getcurrentweapon() == weap )
	{
		return true;
	}
	
	self maps\mp\_utility::waittill_any_timeout( 5, "weapon_change" );
	
	return ( self getcurrentweapon() == weap );
}

/*
	Bots throw the grenade
*/
botThrowGrenade( nade, time )
{
	self endon( "disconnect" );
	self endon( "death" );
	level endon( "game_ended" );
	
	if ( !self getammocount( nade ) )
	{
		return false;
	}
	
	if ( isSecondaryGrenade( nade ) )
	{
		self thread BotPressSmoke( time );
	}
	else
	{
		self thread BotPressFrag( time );
	}
	
	ret = self maps\mp\_utility::waittill_any_timeout( 5, "grenade_fire" );
	
	return ( ret == "grenade_fire" );
}

/*
	Gets the object thats the closest in the array
*/
bot_array_nearest_curorigin( array )
{
	result = undefined;
	
	for ( i = 0; i < array.size; i++ )
	{
		if ( !isdefined( result ) || distancesquared( self.origin, array[ i ].curorigin ) < distancesquared( self.origin, result.curorigin ) )
		{
			result = array[ i ];
		}
	}
	
	return result;
}

/*
	Returns an weapon thats a rocket with ammo
*/
getRocketAmmo()
{
	answer = self getLockonAmmo();
	
	if ( isdefined( answer ) )
	{
		return answer;
	}
	
	if ( self getammocount( "rpg_mp" ) )
	{
		answer = "rpg_mp";
	}
	
	return answer;
}

/*
	Returns a weapon thats lockon with ammo
*/
getLockonAmmo()
{
	answer = undefined;
	
	if ( self getammocount( "iw5_smaw_mp" ) )
	{
		answer = "iw5_smaw_mp";
	}
	
	if ( self getammocount( "stinger_mp" ) )
	{
		answer = "stinger_mp";
	}
	
	if ( self getammocount( "javelin_mp" ) )
	{
		answer = "javelin_mp";
	}
	
	return answer;
}

/*
	Clears goal when events death
*/
stop_go_target_on_death( tar )
{
	self endon( "death" );
	self endon( "disconnect" );
	self endon( "new_goal" );
	self endon( "bad_path" );
	self endon( "goal" );
	
	tar maps\mp\_utility::waittill_either( "death", "disconnect" );
	
	self ClearScriptGoal();
}

/*
	Goes to the target's location if it had one
*/
follow_target()
{
	self endon( "death" );
	self endon( "disconnect" );
	
	for ( ;; )
	{
		wait 1;
		
		if ( self HasScriptGoal() || self.bot_lock_goal )
		{
			continue;
		}
		
		if ( !self hasThreat() )
		{
			continue;
		}
		
		threat = self getThreat();
		
		if ( !isplayer( threat ) )
		{
			continue;
		}
		
		if ( randomint( 100 ) > self.bot_pers.behavior.follow * 5 )
		{
			continue;
		}
		
		self BotNotifyBotEvent( "follow_threat", "start", threat );
		
		self SetScriptGoal( threat.origin, 64 );
		self thread stop_go_target_on_death( threat );
		
		if ( self maps\mp\_utility::waittill_any_return( "new_goal", "goal", "bad_path" ) != "new_goal" )
		{
			self ClearScriptGoal();
		}
		
		self BotNotifyBotEvent( "follow_threat", "stop", threat );
	}
}

/*
	Used so that variables are free'd (in gsc, loops retain their variables they create, eats up child0 vars)
*/
bot_think_camp_loop()
{
	campSpot = getWaypointForIndex( maps\mp\_utility::random( self waypointsNear( getWaypointsOfType( "camp" ), 1024 ) ) );
	
	if ( !isdefined( campSpot ) )
	{
		return;
	}
	
	self SetScriptGoal( campSpot.origin, 16 );
	
	time = randomintrange( 30, 90 );
	
	self BotNotifyBotEvent( "camp", "go", campSpot, time );
	
	ret = self maps\mp\_utility::waittill_any_return( "new_goal", "goal", "bad_path" );
	
	if ( ret != "new_goal" )
	{
		self ClearScriptGoal();
	}
	
	if ( ret != "goal" )
	{
		return;
	}
	
	self BotNotifyBotEvent( "camp", "start", campSpot, time );
	
	self thread killCampAfterTime( time );
	self CampAtSpot( campSpot.origin, campSpot.origin + anglestoforward( campSpot.angles ) * 2048 );
	
	self BotNotifyBotEvent( "camp", "stop", campSpot, time );
}

/*
	Bot logic for bot determining to camp.
*/
bot_think_camp()
{
	self endon( "death" );
	self endon( "disconnect" );
	
	for ( ;; )
	{
		wait randomintrange( 4, 7 );
		
		if ( self HasScriptGoal() || self.bot_lock_goal || self HasScriptAimPos() )
		{
			continue;
		}
		
		if ( randomint( 100 ) > self.bot_pers.behavior.camp )
		{
			continue;
		}
		
		self bot_think_camp_loop();
	}
}

/*
	Kills the camping thread when time
*/
killCampAfterTime( time )
{
	self endon( "death" );
	self endon( "disconnect" );
	self endon( "kill_camp_bot" );
	
	timeleft = maps\mp\gametypes\_gamelogic::gettimeremaining() / 1000;
	
	while ( time > 0 && timeleft >= 60 )
	{
		wait 1;
		timeleft = maps\mp\gametypes\_gamelogic::gettimeremaining() / 1000;
		time--;
	}
	
	wait 0.05;
	
	self ClearScriptGoal();
	self ClearScriptAimPos();
	
	self notify( "kill_camp_bot" );
}

/*
	Kills the camping thread when ent gone
*/
killCampAfterEntGone( ent )
{
	self endon( "death" );
	self endon( "disconnect" );
	self endon( "kill_camp_bot" );
	
	for ( ;; )
	{
		wait 0.05;
		
		if ( !isdefined( ent ) )
		{
			break;
		}
	}
	
	self ClearScriptGoal();
	self ClearScriptAimPos();
	
	self notify( "kill_camp_bot" );
}

/*
	Camps at the spot
*/
CampAtSpot( origin, anglePos )
{
	self endon( "kill_camp_bot" );
	
	self SetScriptGoal( origin, 64 );
	
	if ( isdefined( anglePos ) )
	{
		self SetScriptAimPos( anglePos );
	}
	
	self waittill( "new_goal" );
	self ClearScriptAimPos();
	
	self notify( "kill_camp_bot" );
}

/*
	Waits for the bot to stop moving
*/
bot_wait_stop_move()
{
	while ( !self isonground() || lengthsquared( self getvelocity() ) > 1 )
	{
		wait 0.25;
	}
}

/*
	Loop
*/
bot_think_follow_loop()
{
	follows = [];
	distSq = self.bot_pers.skill.help_dist * self.bot_pers.skill.help_dist;
	
	for ( i = level.players.size - 1; i >= 0; i-- )
	{
		player = level.players[ i ];
		
		if ( player == self )
		{
			continue;
		}
		
		if ( !maps\mp\_utility::isreallyalive( player ) )
		{
			continue;
		}
		
		if ( player.team != self.team )
		{
			continue;
		}
		
		if ( distancesquared( player.origin, self.origin ) > distSq )
		{
			continue;
		}
		
		follows[ follows.size ] = player;
	}
	
	toFollow = maps\mp\_utility::random( follows );
	follows = undefined;
	
	if ( !isdefined( toFollow ) )
	{
		return;
	}
	
	time = randomintrange( 10, 20 );
	
	self BotNotifyBotEvent( "follow", "start", toFollow, time );
	
	self thread killFollowAfterTime( time );
	self followPlayer( toFollow );
	
	self BotNotifyBotEvent( "follow", "stop", toFollow, time );
}

/*
	Bot logic for bot determining to follow another player.
*/
bot_think_follow()
{
	self endon( "death" );
	self endon( "disconnect" );
	
	for ( ;; )
	{
		wait randomintrange( 3, 5 );
		
		if ( self HasScriptGoal() || self.bot_lock_goal || self HasScriptAimPos() )
		{
			continue;
		}
		
		if ( randomint( 100 ) > self.bot_pers.behavior.follow )
		{
			continue;
		}
		
		if ( !level.teambased )
		{
			continue;
		}
		
		self bot_think_follow_loop();
	}
}

/*
	Kills follow when new goal
*/
watchForFollowNewGoal()
{
	self endon( "death" );
	self endon( "disconnect" );
	self endon( "kill_follow_bot" );
	
	for ( ;; )
	{
		self waittill( "new_goal" );
		
		if ( !isdefined( self.bot_was_follow_script_update ) )
		{
			break;
		}
	}
	
	self ClearScriptAimPos();
	self notify( "kill_follow_bot" );
}

/*
	Kills follow when time
*/
killFollowAfterTime( time )
{
	self endon( "death" );
	self endon( "disconnect" );
	self endon( "kill_follow_bot" );
	
	wait time;
	
	self ClearScriptGoal();
	self ClearScriptAimPos();
	self notify( "kill_follow_bot" );
}

/*
	Determine bot to follow a player
*/
followPlayer( who )
{
	self endon( "kill_follow_bot" );
	
	self thread watchForFollowNewGoal();
	
	for ( ;; )
	{
		wait 0.05;
		
		if ( !isdefined( who ) || !maps\mp\_utility::isreallyalive( who ) )
		{
			break;
		}
		
		self SetScriptAimPos( who.origin + ( 0, 0, 42 ) );
		myGoal = self GetScriptGoal();
		
		if ( isdefined( myGoal ) && distancesquared( myGoal, who.origin ) < 64 * 64 )
		{
			continue;
		}
		
		self.bot_was_follow_script_update = true;
		self SetScriptGoal( who.origin, 32 );
		waittillframeend;
		self.bot_was_follow_script_update = undefined;
		
		self maps\mp\_utility::waittill_either( "goal", "bad_path" );
	}
	
	self ClearScriptGoal();
	self ClearScriptAimPos();
	
	self notify( "kill_follow_bot" );
}

/*
	Loop
*/
bot_use_tube_think_loop( data )
{
	if ( data.dofastcontinue )
	{
		data.dofastcontinue = false;
	}
	else
	{
		wait randomintrange( 3, 7 );
		
		chance = self.bot_pers.behavior.nade / 2;
		
		if ( chance > 20 )
		{
			chance = 20;
		}
		
		if ( randomint( 100 ) > chance )
		{
			return;
		}
	}
	
	tube = self getValidTube();
	
	if ( !isdefined( tube ) )
	{
		return;
	}
	
	if ( self hasThreat() || self HasBotJavelinLocation() || self HasScriptAimPos() )
	{
		return;
	}
	
	if ( self BotIsFrozen() )
	{
		return;
	}
	
	if ( self IsBotFragging() || self IsBotSmoking() )
	{
		return;
	}
	
	if ( self isDefusing() || self isPlanting() )
	{
		return;
	}
	
	if ( self maps\mp\_utility::isusingremote() )
	{
		return;
	}
	
	if ( self inLastStand() && !self inFinalStand() )
	{
		return;
	}
	
	loc = undefined;
	
	if ( !self nearAnyOfWaypoints( 128, getWaypointsOfType( "tube" ) ) )
	{
		tubeWp = getWaypointForIndex( maps\mp\_utility::random( self waypointsNear( getWaypointsOfType( "tube" ), 1024 ) ) );
		
		myEye = self geteye();
		
		if ( !isdefined( tubeWp ) || self HasScriptGoal() || self.bot_lock_goal )
		{
			traceForward = bullettrace( myEye, myEye + anglestoforward( self getplayerangles() ) * 900 * 5, false, self );
			
			loc = traceForward[ "position" ];
			dist = distancesquared( self.origin, loc );
			
			if ( dist < level.bots_mingrenadedistance || dist > level.bots_maxgrenadedistance * 5 )
			{
				return;
			}
			
			if ( !bullettracepassed( self.origin + ( 0, 0, 5 ), self.origin + ( 0, 0, 2048 ), false, self ) )
			{
				return;
			}
			
			if ( !bullettracepassed( loc + ( 0, 0, 5 ), loc + ( 0, 0, 2048 ), false, self ) )
			{
				return;
			}
			
			loc += ( 0, 0, dist / 16000 );
		}
		else
		{
			self BotNotifyBotEvent( "tube", "go", tubeWp, tube );
			
			self SetScriptGoal( tubeWp.origin, 16 );
			
			ret = self maps\mp\_utility::waittill_any_return( "new_goal", "goal", "bad_path" );
			
			if ( ret != "new_goal" )
			{
				self ClearScriptGoal();
			}
			
			if ( ret != "goal" )
			{
				return;
			}
			
			data.dofastcontinue = true;
			return;
		}
	}
	else
	{
		tubeWp = getWaypointForIndex( self getNearestWaypointOfWaypoints( getWaypointsOfType( "tube" ) ) );
		loc = tubeWp.origin + anglestoforward( tubeWp.angles ) * 2048;
	}
	
	if ( !isdefined( loc ) )
	{
		return;
	}
	
	self BotNotifyBotEvent( "tube", "start", loc, tube );
	
	self SetScriptAimPos( loc );
	self BotStopMoving( true );
	wait 1;
	
	if ( self changeToWeapon( tube ) )
	{
		self thread fire_current_weapon();
		self maps\mp\_utility::waittill_any_timeout( 5, "missile_fire", "weapon_change" );
		self notify( "stop_firing_weapon" );
	}
	
	self ClearScriptAimPos();
	self BotStopMoving( false );
}

/*
	Bots thinking of using a noobtube
*/
bot_use_tube_think()
{
	self endon( "disconnect" );
	self endon( "death" );
	level endon( "game_ended" );
	
	data = spawnstruct();
	data.dofastcontinue = false;
	
	for ( ;; )
	{
		self bot_use_tube_think_loop( data );
	}
}

/*
	Loop
*/
bot_use_equipment_think_loop( data )
{
	if ( data.dofastcontinue )
	{
		data.dofastcontinue = false;
	}
	else
	{
		wait randomintrange( 2, 4 );
		
		chance = self.bot_pers.behavior.nade / 2;
		
		if ( chance > 20 )
		{
			chance = 20;
		}
		
		if ( randomint( 100 ) > chance )
		{
			return;
		}
	}
	
	nade = undefined;
	
	if ( self getammocount( "claymore_mp" ) )
	{
		nade = "claymore_mp";
	}
	
	if ( self getammocount( "flare_mp" ) )
	{
		nade = "flare_mp";
	}
	
	if ( self getammocount( "c4_mp" ) )
	{
		nade = "c4_mp";
	}
	
	if ( self getammocount( "bouncingbetty_mp" ) )
	{
		nade = "bouncingbetty_mp";
	}
	
	if ( self getammocount( "portable_radar_mp" ) )
	{
		nade = "portable_radar_mp";
	}
	
	if ( self getammocount( "scrambler_mp" ) )
	{
		nade = "scrambler_mp";
	}
	
	if ( self getammocount( "trophy_mp" ) )
	{
		nade = "trophy_mp";
	}
	
	if ( !isdefined( nade ) )
	{
		return;
	}
	
	if ( self hasThreat() || self HasBotJavelinLocation() || self HasScriptAimPos() )
	{
		return;
	}
	
	if ( self BotIsFrozen() )
	{
		return;
	}
	
	if ( self IsBotFragging() || self IsBotSmoking() )
	{
		return;
	}
	
	if ( self isDefusing() || self isPlanting() )
	{
		return;
	}
	
	if ( self maps\mp\_utility::isusingremote() )
	{
		return;
	}
	
	if ( self inLastStand() && !self maps\mp\_utility::_hasperk( "specialty_laststandoffhand" ) && !self inFinalStand() )
	{
		return;
	}
	
	loc = undefined;
	
	if ( !self nearAnyOfWaypoints( 128, getWaypointsOfType( "claymore" ) ) )
	{
		clayWp = getWaypointForIndex( maps\mp\_utility::random( self waypointsNear( getWaypointsOfType( "claymore" ), 1024 ) ) );
		
		if ( !isdefined( clayWp ) || self HasScriptGoal() || self.bot_lock_goal )
		{
			myEye = self geteye();
			loc = myEye + anglestoforward( self getplayerangles() ) * 256;
			
			if ( !bullettracepassed( myEye, loc, false, self ) )
			{
				return;
			}
		}
		else
		{
			self BotNotifyBotEvent( "equ", "go", clayWp, nade );
			
			self SetScriptGoal( clayWp.origin, 16 );
			
			ret = self maps\mp\_utility::waittill_any_return( "new_goal", "goal", "bad_path" );
			
			if ( ret != "new_goal" )
			{
				self ClearScriptGoal();
			}
			
			if ( ret != "goal" )
			{
				return;
			}
			
			data.dofastcontinue = true;
			return;
		}
	}
	else
	{
		clayWp = getWaypointForIndex( self getNearestWaypointOfWaypoints( getWaypointsOfType( "claymore" ) ) );
		loc = clayWp.origin + anglestoforward( clayWp.angles ) * 2048;
	}
	
	if ( !isdefined( loc ) )
	{
		return;
	}
	
	self BotNotifyBotEvent( "equ", "start", loc, nade );
	
	self SetScriptAimPos( loc );
	self BotStopMoving( true );
	wait 1;
	
	self botThrowGrenade( nade, 0.05 );
	
	self ClearScriptAimPos();
	self BotStopMoving( false );
}

/*
	Bots thinking of using claymores and TIs
*/
bot_use_equipment_think()
{
	self endon( "disconnect" );
	self endon( "death" );
	level endon( "game_ended" );
	
	data = spawnstruct();
	data.dofastcontinue = false;
	
	for ( ;; )
	{
		self bot_use_equipment_think_loop( data );
	}
}

/*
	Loop
*/
bot_use_grenade_think_loop( data )
{
	if ( data.dofastcontinue )
	{
		data.dofastcontinue = false;
	}
	else
	{
		wait randomintrange( 4, 7 );
		
		chance = self.bot_pers.behavior.nade / 2;
		
		if ( chance > 20 )
		{
			chance = 20;
		}
		
		if ( randomint( 100 ) > chance )
		{
			return;
		}
	}
	
	nade = self getValidGrenade();
	
	if ( !isdefined( nade ) )
	{
		return;
	}
	
	if ( self hasThreat() || self HasBotJavelinLocation() || self HasScriptAimPos() )
	{
		return;
	}
	
	if ( self BotIsFrozen() )
	{
		return;
	}
	
	if ( self IsBotFragging() || self IsBotSmoking() )
	{
		return;
	}
	
	if ( self isDefusing() || self isPlanting() )
	{
		return;
	}
	
	if ( self maps\mp\_utility::isusingremote() )
	{
		return;
	}
	
	if ( self inLastStand() && !self maps\mp\_utility::_hasperk( "specialty_laststandoffhand" ) && !self inFinalStand() )
	{
		return;
	}
	
	loc = undefined;
	
	if ( !self nearAnyOfWaypoints( 128, getWaypointsOfType( "grenade" ) ) )
	{
		nadeWp = getWaypointForIndex( maps\mp\_utility::random( self waypointsNear( getWaypointsOfType( "grenade" ), 1024 ) ) );
		
		myEye = self geteye();
		
		if ( !isdefined( nadeWp ) || self HasScriptGoal() || self.bot_lock_goal )
		{
			traceForward = bullettrace( myEye, myEye + anglestoforward( self getplayerangles() ) * 900, false, self );
			
			loc = traceForward[ "position" ];
			dist = distancesquared( self.origin, loc );
			
			if ( dist < level.bots_mingrenadedistance || dist > level.bots_maxgrenadedistance )
			{
				return;
			}
			
			if ( !bullettracepassed( self.origin + ( 0, 0, 5 ), self.origin + ( 0, 0, 2048 ), false, self ) )
			{
				return;
			}
			
			if ( !bullettracepassed( loc + ( 0, 0, 5 ), loc + ( 0, 0, 2048 ), false, self ) )
			{
				return;
			}
			
			loc += ( 0, 0, dist / 3000 );
		}
		else
		{
			self BotNotifyBotEvent( "nade", "go", nadeWp, nade );
			
			self SetScriptGoal( nadeWp.origin, 16 );
			
			ret = self maps\mp\_utility::waittill_any_return( "new_goal", "goal", "bad_path" );
			
			if ( ret != "new_goal" )
			{
				self ClearScriptGoal();
			}
			
			if ( ret != "goal" )
			{
				return;
			}
			
			data.dofastcontinue = true;
			return;
		}
	}
	else
	{
		nadeWp = getWaypointForIndex( self getNearestWaypointOfWaypoints( getWaypointsOfType( "grenade" ) ) );
		loc = nadeWp.origin + anglestoforward( nadeWp.angles ) * 2048;
	}
	
	if ( !isdefined( loc ) )
	{
		return;
	}
	
	self BotNotifyBotEvent( "nade", "start", loc, nade );
	
	self SetScriptAimPos( loc );
	self BotStopMoving( true );
	wait 1;
	
	time = 0.5;
	
	if ( nade == "frag_grenade_mp" )
	{
		time = 2;
	}
	
	self botThrowGrenade( nade, time );
	
	self ClearScriptAimPos();
	self BotStopMoving( false );
}

/*
	Bots thinking of using grenades
*/
bot_use_grenade_think()
{
	self endon( "disconnect" );
	self endon( "death" );
	level endon( "game_ended" );
	
	data = spawnstruct();
	data.dofastcontinue = false;
	
	for ( ;; )
	{
		self bot_use_grenade_think_loop( data );
	}
}

/*
	Bots play mw2
*/
bot_watch_think_mw2_loop()
{
	tube = self getValidTube();
	
	if ( !isdefined( tube ) )
	{
		if ( self getammocount( "iw5_smaw_mp" ) )
		{
			tube = "iw5_smaw_mp";
		}
		else if ( self getammocount( "rpg_mp" ) )
		{
			tube = "rpg_mp";
		}
		else if ( self getammocount( "xm25_mp" ) )
		{
			tube = "xm25_mp";
		}
		else
		{
			return;
		}
	}
	
	if ( self getcurrentweapon() == tube )
	{
		return;
	}
	
	if ( randomint( 100 ) > self.bot_pers.behavior.nade )
	{
		return;
	}
	
	self thread changeToWeapon( tube );
}

/*
	Bots play mw2
*/
bot_watch_think_mw2()
{
	self endon( "disconnect" );
	self endon( "death" );
	level endon( "game_ended" );
	
	for ( ;; )
	{
		wait randomintrange( 1, 4 );
		
		if ( self BotIsFrozen() )
		{
			continue;
		}
		
		if ( self isDefusing() || self isPlanting() )
		{
			continue;
		}
		
		if ( self maps\mp\_utility::isusingremote() )
		{
			continue;
		}
		
		if ( self inLastStand() && !self inFinalStand() )
		{
			continue;
		}
		
		if ( self hasThreat() )
		{
			continue;
		}
		
		self bot_watch_think_mw2_loop();
	}
}

/*
	Loop
*/
bot_watch_riot_weapons_loop()
{
	threat = self getThreat();
	dist = distancesquared( threat.origin, self.origin );
	curWeap = self getcurrentweapon();
	
	if ( randomint( 2 ) )
	{
		nade = self getValidGrenade();
		
		if ( !isdefined( nade ) )
		{
			return;
		}
		
		if ( dist <= level.bots_mingrenadedistance || dist >= level.bots_maxgrenadedistance )
		{
			return;
		}
		
		if ( randomint( 100 ) > self.bot_pers.behavior.nade )
		{
			return;
		}
		
		self botThrowGrenade( nade );
	}
	else
	{
		if ( randomint( 100 ) > self.bot_pers.behavior.switch_weapon * 10 )
		{
			return;
		}
		
		weaponslist = self getweaponslistall();
		weap = "";
		
		while ( weaponslist.size )
		{
			weapon = weaponslist[ randomint( weaponslist.size ) ];
			weaponslist = maps\mp\_utility::array_remove( weaponslist, weapon );
			
			if ( !self getammocount( weapon ) )
			{
				continue;
			}
			
			if ( !isWeaponPrimary( weapon ) )
			{
				continue;
			}
			
			if ( curWeap == weapon || weapon == "none" || weapon == "" || weapon == "javelin_mp" || weapon == "stinger_mp" )
			{
				continue;
			}
			
			weap = weapon;
			break;
		}
		
		if ( weap == "" )
		{
			return;
		}
		
		self thread changeToWeapon( weap );
	}
}

/*
	Bots will use gremades/wweapons while having a target while using a shield
*/
bot_watch_riot_weapons()
{
	self endon( "disconnect" );
	self endon( "death" );
	level endon( "game_ended" );
	
	for ( ;; )
	{
		wait randomintrange( 2, 4 );
		
		if ( self BotIsFrozen() )
		{
			continue;
		}
		
		if ( self isDefusing() || self isPlanting() )
		{
			continue;
		}
		
		if ( self maps\mp\_utility::isusingremote() )
		{
			continue;
		}
		
		if ( self inLastStand() && !self inFinalStand() )
		{
			continue;
		}
		
		if ( !self hasThreat() )
		{
			continue;
		}
		
		if ( !self.hasriotshieldequipped )
		{
			continue;
		}
		
		self bot_watch_riot_weapons_loop();
	}
}

/*
	Loop
*/
bot_jav_loc_think_loop( data )
{
	if ( data.dofastcontinue )
	{
		data.dofastcontinue = false;
	}
	else
	{
		wait randomintrange( 2, 4 );
		
		chance = self.bot_pers.behavior.nade / 2;
		
		if ( chance > 20 )
		{
			chance = 20;
		}
		
		if ( randomint( 100 ) > chance && self getcurrentweapon() != "javelin_mp" )
		{
			return;
		}
	}
	
	if ( !self getammocount( "javelin_mp" ) )
	{
		return;
	}
	
	if ( self hasThreat() || self HasBotJavelinLocation() || self HasScriptAimPos() )
	{
		return;
	}
	
	if ( self BotIsFrozen() )
	{
		return;
	}
	
	if ( self isDefusing() || self isPlanting() )
	{
		return;
	}
	
	if ( self maps\mp\_utility::isusingremote() )
	{
		return;
	}
	
	if ( self inLastStand() && !self inFinalStand() )
	{
		return;
	}
	
	if ( self maps\mp\_utility::isemped() )
	{
		return;
	}
	
	loc = undefined;
	
	if ( !self nearAnyOfWaypoints( 128, getWaypointsOfType( "javelin" ) ) )
	{
		javWp = getWaypointForIndex( maps\mp\_utility::random( self waypointsNear( getWaypointsOfType( "javelin" ), 1024 ) ) );
		
		if ( !isdefined( javWp ) || self HasScriptGoal() || self.bot_lock_goal )
		{
			traceForward = self maps\mp\_javelin::eyetraceforward();
			
			if ( !isdefined( traceForward ) )
			{
				return;
			}
			
			loc = traceForward[ 0 ];
			
			if ( self maps\mp\_javelin::targetpointtooclose( loc ) )
			{
				return;
			}
			
			if ( !bullettracepassed( self.origin + ( 0, 0, 5 ), self.origin + ( 0, 0, 2048 ), false, self ) )
			{
				return;
			}
			
			if ( !bullettracepassed( loc + ( 0, 0, 5 ), loc + ( 0, 0, 2048 ), false, self ) )
			{
				return;
			}
		}
		else
		{
			self BotNotifyBotEvent( "jav", "go", javWp );
			
			self SetScriptGoal( javWp.origin, 16 );
			
			ret = self maps\mp\_utility::waittill_any_return( "new_goal", "goal", "bad_path" );
			
			if ( ret != "new_goal" )
			{
				self ClearScriptGoal();
			}
			
			if ( ret != "goal" )
			{
				return;
			}
			
			data.dofastcontinue = true;
			return;
		}
	}
	else
	{
		javWp = getWaypointForIndex( self getNearestWaypointOfWaypoints( getWaypointsOfType( "javelin" ) ) );
		loc = javWp.jav_point;
	}
	
	if ( !isdefined( loc ) )
	{
		return;
	}
	
	self BotNotifyBotEvent( "jav", "start", loc );
	
	self SetBotJavelinLocation( loc );
	
	if ( self changeToWeapon( "javelin_mp" ) )
	{
		self maps\mp\_utility::waittill_any_timeout( 10, "missile_fire", "weapon_change" );
	}
	
	self ClearBotJavelinLocation();
}

/*
	BOts thinking of using javelins
*/
bot_jav_loc_think()
{
	self endon( "disconnect" );
	self endon( "death" );
	level endon( "game_ended" );
	
	data = spawnstruct();
	data.dofastcontinue = false;
	
	for ( ;; )
	{
		self bot_jav_loc_think_loop( data );
	}
}

/*
	Loop
*/
bot_equipment_kill_think_loop()
{
	myTeam = self.team;
	hasSitrep = self maps\mp\_utility::_hasperk( "specialty_detectexplosive" );
	grenades = getentarray( "grenade", "classname" );
	myEye = self geteye();
	myAngles = self getplayerangles();
	dist = 512 * 512;
	target = undefined;
	
	// check legacy nades, c4 and claymores
	for ( i = 0; i < grenades.size; i++ )
	{
		item = grenades[ i ];
		
		if ( !isdefined( item ) )
		{
			continue;
		}
		
		if ( !isdefined( item.name ) )
		{
			continue;
		}
		
		if ( item.name != "c4_mp" && item.name != "claymore_mp" )
		{
			continue;
		}
		
		if ( isdefined( item.owner ) && ( ( level.teambased && item.owner.team == self.team ) || item.owner == self ) )
		{
			continue;
		}
		
		if ( !hasSitrep && !bullettracepassed( myEye, item.origin, false, item ) )
		{
			continue;
		}
		
		if ( getConeDot( item.origin, self.origin, myAngles ) < 0.6 )
		{
			continue;
		}
		
		if ( distancesquared( item.origin, self.origin ) < dist )
		{
			target = item;
			break;
		}
	}
	
	grenades = undefined; // clean up, reduces child1 vars
	
	// check for player stuff, tis and throphys and radars
	if ( !isdefined( target ) )
	{
		for ( i = 0; i < level.players.size; i++ )
		{
			player = level.players[ i ];
			
			if ( player == self )
			{
				continue;
			}
			
			if ( !isdefined( player.team ) )
			{
				continue;
			}
			
			if ( level.teambased && player.team == myTeam )
			{
				continue;
			}
			
			// check for thorphys
			if ( isdefined( player.trophyarray ) )
			{
				for ( h = 0; h < player.trophyarray.size; h++ )
				{
					item = player.trophyarray[ h ];
					
					if ( !isdefined( item ) )
					{
						continue;
					}
					
					if ( isdefined( item.damagetaken ) && isdefined( item.maxhealth ) )
					{
						if ( item.damagetaken >= item.maxhealth )
						{
							continue;
						}
					}
					
					if ( !isdefined( item.bots ) )
					{
						item.bots = 0;
					}
					
					if ( item.bots >= 2 )
					{
						continue;
					}
					
					if ( !hasSitrep && !bullettracepassed( myEye, item.origin, false, item ) )
					{
						continue;
					}
					
					if ( getConeDot( item.origin, self.origin, myAngles ) < 0.6 )
					{
						continue;
					}
					
					if ( distancesquared( item.origin, self.origin ) < dist )
					{
						target = item;
						break;
					}
				}
			}
			
			// check for ti
			if ( !isdefined( target ) )
			{
				for ( h = 0; h < 1; h++ )
				{
					item = player.setspawnpoint;
					
					if ( !isdefined( item ) )
					{
						continue;
					}
					
					if ( isdefined( item.damagetaken ) && isdefined( item.maxhealth ) )
					{
						if ( item.damagetaken >= item.maxhealth )
						{
							continue;
						}
					}
					
					if ( !isdefined( item.bots ) )
					{
						item.bots = 0;
					}
					
					if ( item.bots >= 2 )
					{
						continue;
					}
					
					if ( !hasSitrep && !bullettracepassed( myEye, item.origin, false, item ) )
					{
						continue;
					}
					
					if ( getConeDot( item.origin, self.origin, myAngles ) < 0.6 )
					{
						continue;
					}
					
					if ( distancesquared( item.origin, self.origin ) < dist )
					{
						target = item;
						break;
					}
				}
			}
			
			// check for radar
			if ( !isdefined( target ) )
			{
				for ( h = 0; h < 1; h++ )
				{
					item = player.deployedportableradar;
					
					if ( !isdefined( item ) )
					{
						continue;
					}
					
					if ( isdefined( item.damagetaken ) && isdefined( item.maxhealth ) )
					{
						if ( item.damagetaken >= item.maxhealth )
						{
							continue;
						}
					}
					
					if ( !isdefined( item.bots ) )
					{
						item.bots = 0;
					}
					
					if ( item.bots >= 2 )
					{
						continue;
					}
					
					if ( !hasSitrep && !bullettracepassed( myEye, item.origin, false, item ) )
					{
						continue;
					}
					
					if ( getConeDot( item.origin, self.origin, myAngles ) < 0.6 )
					{
						continue;
					}
					
					if ( distancesquared( item.origin, self.origin ) < dist )
					{
						target = item;
						break;
					}
				}
			}
			
			if ( isdefined( target ) )
			{
				break;
			}
		}
	}
	
	// check for ims
	if ( !isdefined( target ) )
	{
		imsKeys = getarraykeys( level.ims );
		
		for ( i = 0; i < imsKeys.size; i++ )
		{
			item = level.ims[ imsKeys[ i ] ];
			
			if ( !isdefined( item ) )
			{
				continue;
			}
			
			if ( isdefined( item.damagetaken ) && isdefined( item.maxhealth ) )
			{
				if ( item.damagetaken >= item.maxhealth )
				{
					continue;
				}
			}
			
			if ( isdefined( item.owner ) && ( ( level.teambased && item.owner.team == self.team ) || item.owner == self ) )
			{
				continue;
			}
			
			if ( !hasSitrep && !bullettracepassed( myEye, item.origin, false, item ) )
			{
				continue;
			}
			
			if ( getConeDot( item.origin, self.origin, myAngles ) < 0.6 )
			{
				continue;
			}
			
			if ( distancesquared( item.origin, self.origin ) < dist )
			{
				target = item;
				break;
			}
		}
		
		imsKeys = undefined;
	}
	
	// check for vest
	if ( !isdefined( target ) )
	{
		for ( i = 0; i < level.vest_boxes.size; i++ )
		{
			item = level.vest_boxes[ i ];
			
			if ( !isdefined( item ) )
			{
				continue;
			}
			
			if ( isdefined( item.damagetaken ) && isdefined( item.maxhealth ) )
			{
				if ( item.damagetaken >= item.maxhealth )
				{
					continue;
				}
			}
			
			if ( isdefined( item.owner ) && ( ( level.teambased && item.owner.team == self.team ) || item.owner == self ) )
			{
				continue;
			}
			
			if ( !hasSitrep && !bullettracepassed( myEye, item.origin, false, item ) )
			{
				continue;
			}
			
			if ( getConeDot( item.origin, self.origin, myAngles ) < 0.6 )
			{
				continue;
			}
			
			if ( distancesquared( item.origin, self.origin ) < dist )
			{
				target = item;
				break;
			}
		}
	}
	
	// check for jammers
	if ( !isdefined( target ) )
	{
		for ( i = 0; i < level.scramblers.size; i++ )
		{
			item = level.scramblers[ i ];
			
			if ( !isdefined( item ) )
			{
				continue;
			}
			
			if ( isdefined( item.damagetaken ) && isdefined( item.maxhealth ) )
			{
				if ( item.damagetaken >= item.maxhealth )
				{
					continue;
				}
			}
			
			if ( isdefined( item.owner ) && ( ( level.teambased && item.owner.team == self.team ) || item.owner == self ) )
			{
				continue;
			}
			
			if ( !hasSitrep && !bullettracepassed( myEye, item.origin, false, item ) )
			{
				continue;
			}
			
			if ( getConeDot( item.origin, self.origin, myAngles ) < 0.6 )
			{
				continue;
			}
			
			if ( distancesquared( item.origin, self.origin ) < dist )
			{
				target = item;
				break;
			}
		}
	}
	
	// check for mines
	if ( !isdefined( target ) )
	{
		for ( i = 0; i < level.mines.size; i++ )
		{
			item = level.mines[ i ];
			
			if ( !isdefined( item ) )
			{
				continue;
			}
			
			if ( isdefined( item.damagetaken ) && isdefined( item.maxhealth ) )
			{
				if ( item.damagetaken >= item.maxhealth )
				{
					continue;
				}
			}
			
			if ( isdefined( item.owner ) && ( ( level.teambased && item.owner.team == self.team ) || item.owner == self ) )
			{
				continue;
			}
			
			if ( !hasSitrep && !bullettracepassed( myEye, item.origin, false, item ) )
			{
				continue;
			}
			
			if ( getConeDot( item.origin, self.origin, myAngles ) < 0.6 )
			{
				continue;
			}
			
			if ( distancesquared( item.origin, self.origin ) < dist )
			{
				target = item;
				break;
			}
		}
	}
	
	if ( !isdefined( target ) )
	{
		return;
	}
	
	// must be ti
	if ( isdefined( target.enemytrigger ) && !self HasScriptGoal() && !self.bot_lock_goal )
	{
		self BotNotifyBotEvent( "attack_equ", "go_ti", target );
		
		self SetScriptGoal( target.origin, 64 );
		self thread bot_inc_bots( target, true );
		self thread bots_watch_touch_obj( target );
		
		path = self maps\mp\_utility::waittill_any_return( "bad_path", "goal", "new_goal" );
		
		if ( path != "new_goal" )
		{
			self ClearScriptGoal();
		}
		
		if ( path != "goal" || !isdefined( target ) )
		{
			return;
		}
		
		if ( randomint( 100 ) < self.bot_pers.behavior.camp * 8 )
		{
			self BotNotifyBotEvent( "attack_equ", "camp_ti", target );
			
			self thread killCampAfterTime( randomintrange( 10, 20 ) );
			self thread killCampAfterEntGone( target );
			self CampAtSpot( target.origin, target.origin + ( 0, 0, 42 ) );
		}
		
		if ( isdefined( target ) )
		{
			self BotNotifyBotEvent( "attack_equ", "trigger_ti", target );
			self thread BotPressUse();
		}
		
		return;
	}
	
	self BotNotifyBotEvent( "attack_equ", "start", target );
	
	self SetScriptEnemy( target );
	self bot_equipment_attack( target );
	self ClearScriptEnemy();
	
	self BotNotifyBotEvent( "attack_equ", "stop", target );
}

/*
	Bots thinking of targeting equipment, c4, claymores and TIs
*/
bot_equipment_kill_think()
{
	self endon( "death" );
	self endon( "disconnect" );
	level endon ( "game_ended" );
	
	for ( ;; )
	{
		wait( randomintrange( 1, 3 ) );
		
		if ( self HasScriptEnemy() )
		{
			continue;
		}
		
		if ( self.bot_pers.skill.base <= 1 )
		{
			continue;
		}
		
		self bot_equipment_kill_think_loop();
	}
}

/*
	Bots target the equipment for a time then stop
*/
bot_equipment_attack( equ )
{
	wait_time = randomintrange( 7, 10 );
	
	for ( i = 0; i < wait_time; i++ )
	{
		wait( 1 );
		
		if ( !isdefined( equ ) )
		{
			return;
		}
		
		if ( isdefined( equ.damagetaken ) && isdefined( equ.maxhealth ) )
		{
			if ( equ.damagetaken >= equ.maxhealth )
			{
				return;
			}
		}
	}
}

/*
	Loop
*/
bot_listen_to_steps_loop()
{
	dist = level.bots_listendist;
	
	if ( self maps\mp\_utility::_hasperk( "specialty_selectivehearing" ) )
	{
		dist *= 1.4;
	}
	
	dist *= dist;
	
	heard = undefined;
	
	for ( i = level.players.size - 1 ; i >= 0; i-- )
	{
		player = level.players[ i ];
		
		if ( player == self )
		{
			continue;
		}
		
		if ( level.teambased && self.team == player.team )
		{
			continue;
		}
		
		if ( player.sessionstate != "playing" )
		{
			continue;
		}
		
		if ( !maps\mp\_utility::isreallyalive( player ) )
		{
			continue;
		}
		
		if ( lengthsquared( player getvelocity() ) < 20000 )
		{
			continue;
		}
		
		if ( distancesquared( player.origin, self.origin ) > dist )
		{
			continue;
		}
		
		if ( player maps\mp\_utility::_hasperk( "specialty_quieter" ) )
		{
			continue;
		}
		
		heard = player;
		break;
	}
	
	hasHeartbeat = ( issubstr( self getcurrentweapon(), "_heartbeat" ) && ( ( !self maps\mp\_utility::isemped() && !self maps\mp\_utility::isnuked() ) || self maps\mp\_utility::_hasperk( "specialty_spygame" ) ) );
	heartbeatDist = 350 * 350;
	
	if ( !isdefined( heard ) && hasHeartbeat )
	{
		for ( i = level.players.size - 1 ; i >= 0; i-- )
		{
			player = level.players[ i ];
			
			if ( player == self )
			{
				continue;
			}
			
			if ( level.teambased && self.team == player.team )
			{
				continue;
			}
			
			if ( player.sessionstate != "playing" )
			{
				continue;
			}
			
			if ( !maps\mp\_utility::isreallyalive( player ) )
			{
				continue;
			}
			
			if ( player maps\mp\_utility::_hasperk( "specialty_heartbreaker" ) )
			{
				continue;
			}
			
			if ( distancesquared( player.origin, self.origin ) > heartbeatDist )
			{
				continue;
			}
			
			if ( getConeDot( player.origin, self.origin, self getplayerangles() ) < 0.6 )
			{
				continue;
			}
			
			heard = player;
			break;
		}
	}
	
	if ( !isdefined( heard ) )
	{
		if ( self maps\mp\_utility::_hasperk( "specialty_revenge" ) && isdefined( self.lastkilledby ) )
		{
			heard = self.lastkilledby;
		}
	}
	
	if ( !isdefined( heard ) )
	{
		return;
	}
	
	self BotNotifyBotEvent( "heard_target", "start", heard );
	
	if ( bullettracepassed( self geteye(), heard gettagorigin( "j_spineupper" ), false, heard ) )
	{
		self setAttacker( heard );
		return;
	}
	
	if ( self HasScriptGoal() || self.bot_lock_goal )
	{
		return;
	}
	
	self SetScriptGoal( heard.origin, 64 );
	
	if ( self maps\mp\_utility::waittill_any_return( "goal", "bad_path", "new_goal" ) != "new_goal" )
	{
		self ClearScriptGoal();
	}
	
	self BotNotifyBotEvent( "heard_target", "stop", heard );
}

/*
	Bots will listen to foot steps and target nearby targets
*/
bot_listen_to_steps()
{
	self endon( "disconnect" );
	self endon( "death" );
	
	for ( ;; )
	{
		wait 1;
		
		if ( self.bot_pers.skill.base < 3 )
		{
			continue;
		}
		
		self bot_listen_to_steps_loop();
	}
}

/*
	Loop
*/
bot_uav_think_loop()
{
	hasAssPro = self maps\mp\_utility::_hasperk( "specialty_spygame" );
	
	if ( !hasAssPro )
	{
		if ( self maps\mp\_utility::isemped() || self.bot_isscrambled || self maps\mp\_utility::isnuked() )
		{
			return;
		}
		
		if ( ( level.teambased && level.activecounteruavs[ level.otherteam[ self.team ] ] ) || ( !level.teambased && self.isradarblocked ) )
		{
			return;
		}
	}
	
	hasRadar = ( ( level.teambased && level.activeuavs[ self.team ] ) || ( !level.teambased && level.activeuavs[ self.guid ] ) );
	
	if ( level.hardcoremode && !hasRadar )
	{
		return;
	}
	
	dist = self.bot_pers.skill.help_dist;
	dist *= dist * 8;
	
	for ( i = level.players.size - 1; i >= 0; i-- )
	{
		player = level.players[ i ];
		
		if ( player == self )
		{
			continue;
		}
		
		if ( !isdefined( player.team ) )
		{
			continue;
		}
		
		if ( player.sessionstate != "playing" )
		{
			continue;
		}
		
		if ( level.teambased && player.team == self.team )
		{
			continue;
		}
		
		if ( !maps\mp\_utility::isreallyalive( player ) )
		{
			continue;
		}
		
		distFromPlayer = distancesquared( self.origin, player.origin );
		
		if ( distFromPlayer > dist )
		{
			continue;
		}
		
		if ( ( !issubstr( player getcurrentweapon(), "_silencer" ) && player.bots_firing ) || ( hasRadar && !player maps\mp\_utility::_hasperk( "specialty_coldblooded" ) ) || player maps\mp\perks\_perkfunctions::ispainted() || player.bot_isinradar || player maps\mp\_utility::isjuggernaut() || isdefined( player.uavremotemarkedby ) )
		{
			self BotNotifyBotEvent( "uav_target", "start", player );
			
			distSq = self.bot_pers.skill.help_dist * self.bot_pers.skill.help_dist;
			
			if ( distFromPlayer < distSq && bullettracepassed( self geteye(), player gettagorigin( "j_spineupper" ), false, player ) )
			{
				self setAttacker( player );
			}
			
			if ( !self HasScriptGoal() && !self.bot_lock_goal )
			{
				self SetScriptGoal( player.origin, 128 );
				self thread stop_go_target_on_death( player );
				
				if ( self maps\mp\_utility::waittill_any_return( "goal", "bad_path", "new_goal" ) != "new_goal" )
				{
					self ClearScriptGoal();
				}
				
				self BotNotifyBotEvent( "uav_target", "stop", player );
			}
			
			break;
		}
	}
}

/*
	Bots will look at the uav and target targets
*/
bot_uav_think()
{
	self endon( "death" );
	self endon( "disconnect" );
	
	for ( ;; )
	{
		wait 0.75;
		
		if ( self.bot_pers.skill.base <= 1 || self maps\mp\_utility::isusingremote() )
		{
			continue;
		}
		
		self bot_uav_think_loop();
	}
}

/*
	bots will go to their target's kill location
*/
bot_revenge_think()
{
	self endon( "death" );
	self endon( "disconnect" );
	
	if ( self.bot_pers.skill.base <= 1 )
	{
		return;
	}
	
	if ( isdefined( self.lastkiller ) && maps\mp\_utility::isreallyalive( self.lastkiller ) )
	{
		if ( bullettracepassed( self geteye(), self.lastkiller gettagorigin( "j_spineupper" ), false, self.lastkiller ) )
		{
			self setAttacker( self.lastkiller );
		}
	}
	
	if ( !isdefined( self.killerlocation ) )
	{
		return;
	}
	
	loc = self.killerlocation;
	
	for ( ;; )
	{
		wait( randomintrange( 1, 5 ) );
		
		if ( self HasScriptGoal() || self.bot_lock_goal )
		{
			return;
		}
		
		if ( randomint( 100 ) < 75 )
		{
			return;
		}
		
		self BotNotifyBotEvent( "revenge", "start", loc, self.lastkiller );
		
		self SetScriptGoal( loc, 64 );
		
		if ( self maps\mp\_utility::waittill_any_return( "goal", "bad_path", "new_goal" ) != "new_goal" )
		{
			self ClearScriptGoal();
		}
		
		self BotNotifyBotEvent( "revenge", "stop", loc, self.lastkiller );
	}
}

/*
	Watches the target's health, calls 'bad_path'
*/
turret_death_monitor( turret )
{
	self endon ( "death" );
	self endon ( "disconnect" );
	self endon ( "bad_path" );
	self endon ( "goal" );
	self endon ( "new_goal" );
	
	for ( ;; )
	{
		wait 0.5;
		
		if ( !isdefined( turret ) )
		{
			break;
		}
		
		if ( turret.damagetaken >= turret.maxhealth )
		{
			break;
		}
		
		if ( isdefined( turret.carriedby ) )
		{
			break;
		}
	}
	
	self notify( "bad_path" );
}

/*
	Bots will target the turret for a time
*/
bot_turret_attack( enemy )
{
	wait_time = randomintrange( 7, 10 );
	
	for ( i = 0; i < wait_time; i++ )
	{
		wait( 1 );
		
		if ( !isdefined( enemy ) )
		{
			return;
		}
		
		if ( enemy.damagetaken >= enemy.maxhealth )
		{
			return;
		}
		
		if ( isdefined( enemy.carriedby ) )
		{
			return;
		}
		
		// if ( !bullettracepassed( self geteye(), enemy.origin + ( 0, 0, 15 ), false, enemy ) )
		//	return;
	}
}

/*
	Loops
*/
bot_turret_think_loop()
{
	myTeam = self.team;
	turretsKeys = getarraykeys( level.turrets );
	
	if ( turretsKeys.size == 0 )
	{
		wait( randomintrange( 3, 5 ) );
		return;
	}
	
	if ( self.bot_pers.skill.base <= 1 )
	{
		return;
	}
	
	if ( self HasScriptEnemy() || self maps\mp\_utility::isusingremote() )
	{
		return;
	}
	
	myEye = self geteye();
	turret = undefined;
	
	for ( i = turretsKeys.size - 1; i >= 0; i-- )
	{
		tempTurret = level.turrets[ turretsKeys[ i ] ];
		
		if ( !isdefined( tempTurret ) )
		{
			continue;
		}
		
		if ( tempTurret.damagetaken >= tempTurret.maxhealth )
		{
			continue;
		}
		
		if ( isdefined( tempTurret.carriedby ) )
		{
			continue;
		}
		
		if ( isdefined( tempTurret.owner ) && tempTurret.owner == self )
		{
			continue;
		}
		
		if ( level.teambased && tempTurret.team == myTeam )
		{
			continue;
		}
		
		if ( !bullettracepassed( myEye, tempTurret.origin + ( 0, 0, 15 ), false, tempTurret ) )
		{
			continue;
		}
		
		turret = tempTurret;
	}
	
	turretsKeys = undefined;
	
	if ( !isdefined( turret ) )
	{
		return;
	}
	
	forward = anglestoforward( turret.angles );
	forward = vectornormalize( forward );
	
	delta = self.origin - turret.origin;
	delta = vectornormalize( delta );
	
	dot = vectordot( forward, delta );
	
	facing = true;
	
	if ( dot < 0.342 ) // cos 70 degrees
	{
		facing = false;
	}
	
	if ( turret isStunned() )
	{
		facing = false;
	}
	
	if ( self maps\mp\_utility::_hasperk( "specialty_blindeye" ) )
	{
		facing = false;
	}
	
	if ( !isdefined( turret.sentrytype ) || turret.sentrytype == "sam_turret" )
	{
		facing = false;
	}
	
	if ( facing && !bullettracepassed( myEye, turret.origin + ( 0, 0, 15 ), false, turret ) )
	{
		return;
	}
	
	if ( !isdefined( turret.bots ) )
	{
		turret.bots = 0;
	}
	
	if ( turret.bots >= 2 )
	{
		return;
	}
	
	if ( !facing && !self HasScriptGoal() && !self.bot_lock_goal )
	{
		self BotNotifyBotEvent( "turret_attack", "go", turret );
		
		self SetScriptGoal( turret.origin, 32 );
		self thread bot_inc_bots( turret, true );
		self thread turret_death_monitor( turret );
		self thread bots_watch_touch_obj( turret );
		
		if ( self maps\mp\_utility::waittill_any_return( "bad_path", "goal", "new_goal" ) != "new_goal" )
		{
			self ClearScriptGoal();
		}
	}
	
	if ( !isdefined( turret ) )
	{
		return;
	}
	
	self BotNotifyBotEvent( "turret_attack", "start", turret );
	
	self SetScriptEnemy( turret, ( 0, 0, 25 ) );
	self bot_turret_attack( turret );
	self ClearScriptEnemy();
	
	self BotNotifyBotEvent( "turret_attack", "stop", turret );
}

/*
	Bots will think when to target a turret
*/
bot_turret_think()
{
	self endon( "death" );
	self endon( "disconnect" );
	level endon ( "game_ended" );
	
	for ( ;; )
	{
		wait( 1 );
		
		self bot_turret_think_loop();
	}
}

/*
	Loops
*/
bot_box_think_loop( data )
{
	ret = "bot_check_box_think";
	
	if ( data.first )
	{
		data.first = false;
	}
	else
	{
		ret = self maps\mp\_utility::waittill_any_timeout( randomintrange( 3, 5 ), "bot_check_box_think" );
	}
	
	if ( randomint( 100 ) < 20 && ret != "bot_check_box_think" )
	{
		return;
	}
	
	if ( self HasScriptGoal() || self.bot_lock_goal )
	{
		return;
	}
	
	if ( self hasThreat() )
	{
		return;
	}
	
	if ( self isDefusing() || self isPlanting() )
	{
		return;
	}
	
	if ( self maps\mp\_utility::isusingremote() || self BotIsFrozen() )
	{
		return;
	}
	
	if ( self inLastStand() )
	{
		return;
	}
	
	if ( isdefined( self.haslightarmor ) && self.haslightarmor )
	{
		return;
	}
	
	if ( self maps\mp\_utility::isjuggernaut() )
	{
		return;
	}
	
	box = undefined;
	myTeam = self.team;
	
	dist = 2048 * 2048;
	
	for ( i = 0; i < level.vest_boxes.size; i++ )
	{
		item = level.vest_boxes[ i ];
		
		if ( !isdefined( item ) )
		{
			continue;
		}
		
		if ( isdefined( item.damagetaken ) && isdefined( item.maxhealth ) )
		{
			if ( item.damagetaken >= item.maxhealth )
			{
				continue;
			}
		}
		
		if ( !isdefined( item.owner ) || ( level.teambased && item.owner.team != myTeam ) || ( !level.teambased && item.owner != self ) )
		{
			continue;
		}
		
		if ( distancesquared( item.origin, self.origin ) < dist )
		{
			box = item;
			break;
		}
	}
	
	if ( !isdefined( box ) )
	{
		return;
	}
	
	self BotNotifyBotEvent( "box_cap", "go", box );
	
	self.bot_lock_goal = true;
	
	radius = getdvarfloat( "player_useRadius" ) / 2;
	self SetScriptGoal( box.origin, radius );
	self thread bot_inc_bots( box, true );
	self thread bots_watch_touch_obj( box );
	
	path = self maps\mp\_utility::waittill_any_return( "bad_path", "goal", "new_goal" );
	
	self.bot_lock_goal = false;
	
	if ( path != "new_goal" )
	{
		self ClearScriptGoal();
	}
	
	if ( path != "goal" || !isdefined( box ) || distancesquared( self.origin, box.origin ) > radius * radius )
	{
		return;
	}
	
	self BotNotifyBotEvent( "box_cap", "start", box );
	
	self BotFreezeControls( true );
	self bot_wait_stop_move();
	
	waitTime = 2.75;
	self thread BotPressUse( waitTime );
	wait waitTime;
	
	self BotFreezeControls( false );
	
	self BotNotifyBotEvent( "box_cap", "stop", box );
}

/*
	Bots think to use boxes
*/
bot_box_think()
{
	self endon( "death" );
	self endon( "disconnect" );
	level endon( "game_ended" );
	
	data = spawnstruct();
	data.first = true;
	
	for ( ;; )
	{
		self bot_box_think_loop( data );
	}
}

/*
	Loops
*/
bot_watch_stuck_on_crate_loop()
{
	crates = getentarray( "care_package", "targetname" );
	
	if ( crates.size == 0 )
	{
		return;
	}
	
	crate = undefined;
	
	for ( i = crates.size - 1; i >= 0; i-- )
	{
		tempCrate = crates[ i ];
		
		if ( !isdefined( tempCrate ) )
		{
			continue;
		}
		
		if ( isdefined( tempCrate.owner ) && isdefined( tempCrate.bomb ) )
		{
			if ( tempCrate.owner == self )
			{
				continue;
			}
			
			if ( level.teambased && tempCrate.owner.team == self.team )
			{
				continue;
			}
			
			if ( self maps\mp\_utility::_hasperk( "specialty_detectexplosive" ) )
			{
				continue;
			}
		}
		
		if ( !isdefined( tempCrate.doingphysics ) || tempCrate.doingphysics )
		{
			continue;
		}
		
		if ( isdefined( crate ) && distancesquared( crate.origin, self.origin ) < distancesquared( tempCrate.origin, self.origin ) )
		{
			continue;
		}
		
		crate = tempCrate;
	}
	
	if ( !isdefined( crate ) )
	{
		return;
	}
	
	radius = getdvarfloat( "player_useRadius" );
	
	if ( distancesquared( crate.origin, self.origin ) > radius * radius )
	{
		return;
	}
	
	self.bot_stuck_on_carepackage = crate;
	self notify( "crate_physics_done" );
}

/*
	Checks if the bot is stuck on a carepackage
*/
bot_watch_stuck_on_crate()
{
	self endon( "death" );
	self endon( "disconnect" );
	level endon( "game_ended" );
	
	for ( ;; )
	{
		wait 3;
		
		if ( self hasThreat() )
		{
			continue;
		}
		
		self bot_watch_stuck_on_crate_loop();
	}
}

/*
	Loops
*/
bot_crate_think_loop( data )
{
	myTeam = self.team;
	ret = "crate_physics_done";
	
	if ( data.first )
	{
		data.first = false;
	}
	else
	{
		ret = self maps\mp\_utility::waittill_any_timeout( randomintrange( 3, 5 ), "crate_physics_done" );
	}
	
	crate = self.bot_stuck_on_carepackage;
	self.bot_stuck_on_carepackage = undefined;
	
	if ( !isdefined( crate ) )
	{
		if ( randomint( 100 ) < 20 && ret != "crate_physics_done" )
		{
			return;
		}
		
		if ( self HasScriptGoal() || self.bot_lock_goal )
		{
			return;
		}
		
		if ( self isDefusing() || self isPlanting() )
		{
			return;
		}
		
		if ( self maps\mp\_utility::isusingremote() || self BotIsFrozen() )
		{
			return;
		}
		
		if ( self inLastStand() )
		{
			return;
		}
		
		crates = getentarray( "care_package", "targetname" );
		
		if ( crates.size == 0 )
		{
			return;
		}
		
		wantsClosest = randomint( 2 );
		
		crate = undefined;
		
		for ( i = crates.size - 1; i >= 0; i-- )
		{
			tempCrate = crates[ i ];
			
			if ( !isdefined( tempCrate ) )
			{
				continue;
			}
			
			if ( isdefined( tempCrate.owner ) && isdefined( tempCrate.bomb ) )
			{
				if ( tempCrate.owner == self )
				{
					continue;
				}
				
				if ( level.teambased && tempCrate.owner.team == self.team )
				{
					continue;
				}
				
				if ( self maps\mp\_utility::_hasperk( "specialty_detectexplosive" ) )
				{
					continue;
				}
			}
			
			if ( !isdefined( tempCrate.doingphysics ) || tempCrate.doingphysics )
			{
				continue;
			}
			
			if ( !isdefined( tempCrate.bots ) )
			{
				tempCrate.bots = 0;
			}
			
			if ( tempCrate.bots >= 3 )
			{
				continue;
			}
			
			if ( isdefined( crate ) )
			{
				if ( wantsClosest )
				{
					if ( distancesquared( crate.origin, self.origin ) < distancesquared( tempCrate.origin, self.origin ) )
					{
						continue;
					}
				}
				else
				{
					if ( maps\mp\killstreaks\_killstreaks::getstreakcost( crate.cratetype ) > maps\mp\killstreaks\_killstreaks::getstreakcost( tempCrate.cratetype ) )
					{
						continue;
					}
				}
			}
			
			crate = tempCrate;
		}
		
		crates = undefined;
		
		if ( !isdefined( crate ) )
		{
			return;
		}
		
		self BotNotifyBotEvent( "crate_cap", "go", crate );
		
		self.bot_lock_goal = true;
		
		radius = getdvarfloat( "player_useRadius" ) - 16;
		self SetScriptGoal( crate.origin, radius );
		self thread bot_inc_bots( crate, true );
		self thread bots_watch_touch_obj( crate );
		
		path = self maps\mp\_utility::waittill_any_return( "bad_path", "goal", "new_goal" );
		
		self.bot_lock_goal = false;
		
		if ( path != "new_goal" )
		{
			self ClearScriptGoal();
		}
		
		if ( path != "goal" || !isdefined( crate ) || distancesquared( self.origin, crate.origin ) > radius * radius )
		{
			if ( isdefined( crate ) && path == "bad_path" )
			{
				self BotNotifyBotEvent( "crate_cap", "unreachable", crate );
			}
			
			return;
		}
	}
	
	self BotNotifyBotEvent( "crate_cap", "start", crate );
	
	self BotRandomStance();
	
	self BotFreezeControls( true );
	self bot_wait_stop_move();
	
	waitTime = 3.75;
	
	if ( !isdefined( crate.owner ) || crate.owner == self )
	{
		waitTime = 1.25;
	}
	
	self thread BotPressUse( waitTime );
	wait waitTime;
	
	self BotFreezeControls( false );
	
	// check if actually captured it?
	self BotNotifyBotEvent( "crate_cap", "stop", crate );
}

/*
	Bots will capture carepackages
*/
bot_crate_think()
{
	self endon( "death" );
	self endon( "disconnect" );
	level endon( "game_ended" );
	
	data = spawnstruct();
	data.first = true;
	
	for ( ;; )
	{
		self bot_crate_think_loop( data );
	}
}

/*
	Reload cancels
*/
doReloadCancel_loop()
{
	curWeap = self getcurrentweapon();
	ret = self waittill_either_return( "reload", "weapon_change" );
	
	if ( self BotIsFrozen() )
	{
		return;
	}
	
	if ( self isDefusing() || self isPlanting() )
	{
		return;
	}
	
	if ( self maps\mp\_utility::isusingremote() )
	{
		return;
	}
	
	if ( self inLastStand() && !self inFinalStand() )
	{
		return;
	}
	
	if ( !getdvarint( "sv_enableDoubleTaps" ) )
	{
		return;
	}
	
	// wait for an actual change
	if ( ret == "weapon_change" )
	{
		for ( i = 0; i < 10 && curWeap == self getcurrentweapon(); i++ )
		{
			wait 0.05;
		}
	}
	
	curWeap = self getcurrentweapon();
	
	if ( !maps\mp\gametypes\_weapons::isprimaryweapon( curWeap ) )
	{
		return;
	}
	
	if ( ret == "reload" )
	{
		// check single reloads
		if ( self getweaponammoclip( curWeap ) < weaponclipsize( curWeap ) )
		{
			return;
		}
	}
	
	// check difficulty
	if ( self.bot_pers.skill.base <= 3 )
	{
		return;
	}
	
	// check if got another weapon
	weaponslist = self getweaponslistprimaries();
	weap = "";
	
	while ( weaponslist.size )
	{
		weapon = weaponslist[ randomint( weaponslist.size ) ];
		weaponslist = maps\mp\_utility::array_remove( weaponslist, weapon );
		
		if ( !maps\mp\gametypes\_weapons::isprimaryweapon( weapon ) )
		{
			continue;
		}
		
		if ( curWeap == weapon || weapon == "none" || weapon == "" )
		{
			continue;
		}
		
		weap = weapon;
		break;
	}
	
	if ( weap == "" )
	{
		return;
	}
	
	// do the cancel
	wait 0.1;
	self thread changeToWeapon( weap );
	wait 0.25;
	self thread changeToWeapon( curWeap );
	wait 2;
}

/*
	Reload cancels
*/
doReloadCancel()
{
	self endon( "disconnect" );
	self endon( "death" );
	
	for ( ;; )
	{
		self doReloadCancel_loop();
	}
}

/*
	Loops
*/
bot_weapon_think_loop( data )
{
	ret = self maps\mp\_utility::waittill_any_timeout( randomintrange( 2, 4 ), "bot_force_check_switch" );
	
	if ( self BotIsFrozen() )
	{
		return;
	}
	
	if ( self isDefusing() || self isPlanting() )
	{
		return;
	}
	
	if ( self maps\mp\_utility::isusingremote() )
	{
		return;
	}
	
	if ( self inLastStand() && !self inFinalStand() )
	{
		return;
	}
	
	curWeap = self getcurrentweapon();
	hasTarget = self hasThreat();
	
	if ( hasTarget )
	{
		threat = self getThreat();
		rocketAmmo = self getRocketAmmo();
		
		if ( entIsVehicle( threat ) && isdefined( rocketAmmo ) )
		{
			if ( curWeap != rocketAmmo )
			{
				self thread changeToWeapon( rocketAmmo );
			}
			
			return;
		}
	}
	
	if ( self HasBotJavelinLocation() && self getammocount( "javelin_mp" ) )
	{
		if ( curWeap != "javelin_mp" )
		{
			self thread changeToWeapon( "javelin_mp" );
		}
		
		return;
	}
	
	force = ( ret == "bot_force_check_switch" );
	
	if ( data.first )
	{
		data.first = false;
		
		if ( randomint( 100 ) > self.bot_pers.behavior.initswitch )
		{
			return;
		}
	}
	else
	{
		if ( curWeap != "none" && self getammocount( curWeap ) && curWeap != "stinger_mp" && curWeap != "javelin_mp" )
		{
			if ( randomint( 100 ) > self.bot_pers.behavior.switch_weapon )
			{
				return;
			}
			
			if ( hasTarget )
			{
				return;
			}
		}
		else
		{
			force = true;
		}
	}
	
	weaponslist = self getweaponslistall();
	weap = "";
	
	while ( weaponslist.size )
	{
		weapon = weaponslist[ randomint( weaponslist.size ) ];
		weaponslist = maps\mp\_utility::array_remove( weaponslist, weapon );
		
		if ( !self getammocount( weapon ) && !force )
		{
			continue;
		}
		
		if ( !isWeaponPrimary( weapon ) )
		{
			continue;
		}
		
		if ( curWeap == weapon || weapon == "none" || weapon == "" || weapon == "javelin_mp" || weapon == "stinger_mp" )
		{
			continue;
		}
		
		weap = weapon;
		break;
	}
	
	if ( weap == "" )
	{
		return;
	}
	
	self thread changeToWeapon( weap );
}

/*
	Bots will think to switch weapons
*/
bot_weapon_think()
{
	self endon( "death" );
	self endon( "disconnect" );
	level endon( "game_ended" );
	
	data = spawnstruct();
	data.first = true;
	
	for ( ;; )
	{
		self bot_weapon_think_loop( data );
	}
}

/*
	Bots think when to target vehicles
*/
bot_target_vehicle_loop()
{
	rocketAmmo = self getRocketAmmo();
	
	if ( isdefined( rocketAmmo ) && rocketAmmo == "javelin_mp" && self maps\mp\_utility::isemped() )
	{
		return;
	}
	
	targets = maps\mp\_stinger::gettargetlist();
	
	if ( !targets.size )
	{
		return;
	}
	
	lockOnAmmo = self getLockonAmmo();
	myEye = self geteye();
	target = undefined;
	
	for ( i = targets.size - 1; i >= 0; i-- )
	{
		tempTarget = targets[ i ];
		
		if ( isplayer( tempTarget ) )
		{
			continue;
		}
		
		if ( isdefined( tempTarget.owner ) && tempTarget.owner == self )
		{
			continue;
		}
		
		if ( !bullettracepassed( myEye, tempTarget.origin, false, tempTarget ) )
		{
			continue;
		}
		
		if ( tempTarget.health <= 0 )
		{
			continue;
		}
		
		if ( isdefined( tempTarget.damagetaken ) && isdefined( tempTarget.maxhealth ) )
		{
			if ( tempTarget.damagetaken >= tempTarget.maxhealth )
			{
				continue;
			}
		}
		
		if ( tempTarget.classname != "script_vehicle" && !isdefined( lockOnAmmo ) )
		{
			continue;
		}
		
		target = tempTarget;
	}
	
	targets = undefined;
	
	if ( !isdefined( target ) )
	{
		return;
	}
	
	if ( target.model != "vehicle_ugv_talon_mp" && target.model != "vehicle_remote_uav" )
	{
		if ( isdefined( self.remotetank ) )
		{
			return;
		}
		
		if ( !isdefined( rocketAmmo ) && self BotGetRandom() < 90 )
		{
			return;
		}
	}
	
	self BotNotifyBotEvent( "attack_vehicle", "start", target, rocketAmmo );
	
	self SetScriptEnemy( target, ( 0, 0, 0 ) );
	self bot_attack_vehicle( target );
	self ClearScriptEnemy();
	self notify( "bot_force_check_switch" );
	
	self BotNotifyBotEvent( "attack_vehicle", "stop", target, rocketAmmo );
}

/*
	Bots think when to target vehicles
*/
bot_target_vehicle()
{
	self endon( "disconnect" );
	self endon( "death" );
	
	for ( ;; )
	{
		wait randomintrange( 2, 4 );
		
		if ( self.bot_pers.skill.base <= 1 )
		{
			continue;
		}
		
		if ( self HasScriptEnemy() )
		{
			continue;
		}
		
		if ( self maps\mp\_utility::isusingremote() && !isdefined( self.remotetank ) )
		{
			continue;
		}
		
		self bot_target_vehicle_loop();
	}
}

/*
	Bots target the killstreak for a time and stops
*/
bot_attack_vehicle( target )
{
	target endon( "death" );
	
	wait_time = randomintrange( 7, 10 );
	
	for ( i = 0; i < wait_time; i++ )
	{
		self notify( "bot_force_check_switch" );
		wait( 1 );
		
		if ( !isdefined( target ) )
		{
			return;
		}
	}
}

/*
	Bot watch to use remote turret
*/
bot_watch_use_remote_turret()
{
	self endon( "death" );
	self endon( "disconnect" );
	
	for ( ;; )
	{
		wait 5;
		
		if ( self BotIsFrozen() )
		{
			continue;
		}
		
		if ( self hasThreat() || self HasBotJavelinLocation() )
		{
			continue;
		}
		
		if ( self isDefusing() || self isPlanting() )
		{
			continue;
		}
		
		if ( self maps\mp\_utility::isusingremote() )
		{
			continue;
		}
		
		if ( self inLastStand() && !self inFinalStand() )
		{
			continue;
		}
		
		if ( !isdefined( self.remoteturretlist ) || !isdefined( self.remoteturretlist[ 0 ] ) )
		{
			continue;
		}
		
		self thread BotPressUse( 3.5 );
		wait 3.5;
	}
}

/*
	Returns an origin thats good to use for a kill streak
*/
getKillstreakTargetLocation()
{
	location = undefined;
	players = [];
	
	for ( i = level.players.size - 1; i >= 0; i-- )
	{
		player = level.players[ i ];
		
		if ( player == self )
		{
			continue;
		}
		
		if ( !isdefined( player.team ) )
		{
			continue;
		}
		
		if ( level.teambased && self.team == player.team )
		{
			continue;
		}
		
		if ( player.sessionstate != "playing" )
		{
			continue;
		}
		
		if ( !maps\mp\_utility::isreallyalive( player ) )
		{
			continue;
		}
		
		if ( player maps\mp\_utility::_hasperk( "specialty_blindeye" ) )
		{
			continue;
		}
		
		if ( !bullettracepassed( player.origin, player.origin + ( 0, 0, 2048 ), false, player ) && self.bot_pers.skill.base > 3 )
		{
			continue;
		}
		
		players[ players.size ] = player;
	}
	
	target = maps\mp\_utility::random( players );
	
	if ( isdefined( target ) )
	{
		location = target.origin + ( randomintrange( ( 8 - self.bot_pers.skill.base ) * -75, ( 8 - self.bot_pers.skill.base ) * 75 ), randomintrange( ( 8 - self.bot_pers.skill.base ) * -75, ( 8 - self.bot_pers.skill.base ) * 75 ), 0 );
	}
	else if ( self.bot_pers.skill.base <= 3 )
	{
		location = self.origin + ( randomintrange( -512, 512 ), randomintrange( -512, 512 ), 0 );
	}
	
	return location;
}

/*
	Bots think to use killstreaks
*/
bot_killstreak_think_loop( data )
{
	if ( !isdefined( data.dofastcontinue ) )
	{
		wait randomintrange( 1, 3 );
	}
	
	if ( self BotIsFrozen() )
	{
		return;
	}
	
	if ( self hasThreat() || self HasBotJavelinLocation() )
	{
		return;
	}
	
	if ( self isDefusing() || self isPlanting() )
	{
		return;
	}
	
	if ( self maps\mp\_utility::isemped() || self maps\mp\_utility::isnuked() )
	{
		return;
	}
	
	if ( self maps\mp\_utility::isusingremote() )
	{
		return;
	}
	
	if ( self inLastStand() && !self inFinalStand() )
	{
		return;
	}
	
	
	if ( isdefined( self.iscarrying ) && self.iscarrying )
	{
		self notify( "place_sentry" );
		self notify( "place_turret" );
		self notify( "place_ims" );
		self notify( "place_carryRemoteUAV" );
		self notify( "place_tank" );
	}
	
	curWeap = self getcurrentweapon();
	
	if ( issubstr( curWeap, "airdrop_" ) || issubstr( curWeap, "deployable_" ) )
	{
		self thread BotPressAttack( 0.05 );
	}
	
	if ( maps\mp\_utility::iskillstreakweapon( curWeap ) )
	{
		self thread changeToWeapon( self maps\mp\_utility::getlastweapon() );
		return;
	}
	
	useableStreaks = [];
	killstreaks = self.pers[ "killstreaks" ];
	
	if ( !isdefined( data.dofastcontinue ) )
	{
		if ( killstreaks[ 0 ].available )
		{
			useableStreaks[ useableStreaks.size ] = 0;
		}
		
		if ( killstreaks[ 1 ].available && self.streaktype != "specialist" )
		{
			useableStreaks[ useableStreaks.size ] = 1;
		}
		
		if ( killstreaks[ 2 ].available && self.streaktype != "specialist" )
		{
			useableStreaks[ useableStreaks.size ] = 2;
		}
		
		if ( killstreaks[ 3 ].available && self.streaktype != "specialist" )
		{
			useableStreaks[ useableStreaks.size ] = 3;
		}
	}
	else
	{
		useableStreaks[ 0 ] = data.dofastcontinue;
		data.dofastcontinue = undefined;
	}
	
	if ( !useableStreaks.size )
	{
		return;
	}
	
	self.killstreakindexweapon = maps\mp\_utility::random( useableStreaks );
	streakName = killstreaks[ self.killstreakindexweapon ].streakname;
	
	if ( level.ingraceperiod && maps\mp\killstreaks\_killstreaks::deadlykillstreak( streakName ) )
	{
		return;
	}
	
	ksWeap = maps\mp\killstreaks\_killstreaks::getkillstreakweapon( streakName );
	
	if ( curWeap == "none" || !isWeaponPrimary( curWeap ) )
	{
		curWeap = self maps\mp\_utility::getlastweapon();
	}
	
	lifeId = killstreaks[ 0 ].lifeid;
	
	if ( !isdefined( lifeId ) )
	{
		lifeId = -1;
	}
	
	if ( maps\mp\killstreaks\_killstreaks::isridekillstreak( streakName ) || maps\mp\killstreaks\_killstreaks::iscarrykillstreak( streakName ) || streakName == "sam_turret" || streakName == "remote_mg_turret" )
	{
		if ( self inLastStand() )
		{
			return;
		}
		
		if ( lifeId == self.deaths && !self HasScriptGoal() && !self.bot_lock_goal && maps\mp\killstreaks\_killstreaks::isridekillstreak( streakName ) && !self nearAnyOfWaypoints( 128, getWaypointsOfType( "camp" ) ) )
		{
			campSpot = getWaypointForIndex( maps\mp\_utility::random( self waypointsNear( getWaypointsOfType( "camp" ), 1024 ) ) );
			
			if ( isdefined( campSpot ) )
			{
				self BotNotifyBotEvent( "killstreak", "camp", streakName, campSpot );
				
				self SetScriptGoal( campSpot.origin, 16 );
				
				if ( self maps\mp\_utility::waittill_any_return( "new_goal", "goal", "bad_path" ) != "new_goal" )
				{
					self ClearScriptGoal();
				}
				
				data.dofastcontinue = self.killstreakindexweapon;
				return;
			}
		}
		
		if ( streakName == "sentry" || streakName == "sam_turret" || streakName == "remote_mg_turret" || streakName == "ims" || streakName == "remote_uav" || streakName == "remote_tank" )
		{
			if ( self HasScriptAimPos() )
			{
				return;
			}
			
			if ( streakName == "remote_uav" || streakName == "remote_tank" )
			{
				if ( ( isdefined( level.remote_uav[ self.team ] ) || level.littlebirds.size >= 4 ) && streakName == "remote_uav" )
				{
					return;
				}
				
				if ( maps\mp\_utility::currentactivevehiclecount() >= maps\mp\_utility::maxvehiclesallowed() || level.fauxvehiclecount + 1 >= maps\mp\_utility::maxvehiclesallowed() )
				{
					return;
				}
			}
			
			myEye = self geteye();
			angles = self getplayerangles();
			
			forwardTrace = bullettrace( myEye, myEye + anglestoforward( angles ) * 1024, false, self );
			placeNot = "place_sentry";
			cancelNot = "cancel_sentry";
			distCheck = 1000 * 1000;
			doRandomStance = false;
			
			switch ( streakName )
			{
				case "sam_turret":
					forwardTrace = bullettrace( myEye, myEye + ( 0, 0, 1024 ), false, self );
					break;
					
				case "remote_mg_turret":
					placeNot = "place_turret";
					cancelNot = "cancel_turret";
					break;
					
				case "ims":
					forwardTrace = bullettrace( myEye, myEye + anglestoforward( angles ) * 128, false, self );
					placeNot = "place_ims";
					cancelNot = "cancel_ims";
					distCheck = 100 * 100;
					break;
					
				case "remote_uav":
					forwardTrace = bullettrace( myEye, myEye + anglestoforward( angles ) * 128, false, self );
					placeNot = "place_carryRemoteUAV";
					cancelNot = "cancel_carryRemoteUAV";
					distCheck = 100 * 100;
					doRandomStance = true;
					break;
					
				case "remote_tank":
					forwardTrace = bullettrace( myEye, myEye + anglestoforward( angles ) * 128, false, self );
					placeNot = "place_tank";
					cancelNot = "cancel_tank";
					distCheck = 100 * 100;
					doRandomStance = true;
					break;
			}
			
			if ( distancesquared( self.origin, forwardTrace[ "position" ] ) < distCheck && self.bot_pers.skill.base > 3 )
			{
				return;
			}
			
			self BotNotifyBotEvent( "killstreak", "call", streakName );
			
			if ( doRandomStance )
			{
				self BotRandomStance();
			}
			
			self BotStopMoving( true );
			self SetScriptAimPos( forwardTrace[ "position" ] );
			
			if ( !self changeToWeapon( ksWeap ) )
			{
				self BotStopMoving( false );
				self ClearScriptAimPos();
				return;
			}
			
			wait 1;
			self notify( placeNot );
			wait 0.05;
			self notify( cancelNot );
			wait 0.5;
			
			self BotStopMoving( false );
			self ClearScriptAimPos();
		}
		else if ( streakName == "predator_missile" )
		{
			location = self getKillstreakTargetLocation();
			
			if ( !isdefined( location ) )
			{
				return;
			}
			
			self BotNotifyBotEvent( "killstreak", "call", streakName, location );
			
			self BotRandomStance();
			self BotStopMoving( true );
			self changeToWeapon( ksWeap );
			
			wait 3;
			self BotStopMoving( false );
		}
		else if ( streakName == "ac130" || streakName == "remote_mortar" || streakName == "osprey_gunner" )
		{
			if ( streakName == "ac130" )
			{
				if ( isdefined( level.ac130player ) || level.ac130inuse )
				{
					return;
				}
			}
			
			if ( streakName == "remote_mortar" )
			{
				if ( isdefined( level.remote_mortar ) )
				{
					return;
				}
			}
			
			location = undefined;
			directionYaw = undefined;
			
			if ( streakName == "osprey_gunner" )
			{
				if ( isdefined( level.chopper ) )
				{
					return;
				}
				
				if ( maps\mp\_utility::currentactivevehiclecount() >= maps\mp\_utility::maxvehiclesallowed() || level.fauxvehiclecount + 1 >= maps\mp\_utility::maxvehiclesallowed() )
				{
					return;
				}
				
				location = self getKillstreakTargetLocation();
				directionYaw = randomint( 360 );
				
				if ( !isdefined( location ) )
				{
					return;
				}
			}
			
			self BotNotifyBotEvent( "killstreak", "call", streakName, location, directionYaw );
			
			self BotRandomStance();
			self BotStopMoving( true );
			
			if ( self changeToWeapon( ksWeap ) )
			{
				wait 1;
				
				if ( isdefined( location ) )
				{
					self notify( "confirm_location", location, directionYaw );
				}
			}
			
			wait 2;
			self BotStopMoving( false );
		}
		else if ( streakName == "deployable_vest" )
		{
			myEye = self geteye();
			angles = self getplayerangles();
			
			forwardTrace = bullettrace( myEye, myEye + anglestoforward( angles ) * 128, false, self );
			
			if ( distancesquared( self.origin, forwardTrace[ "position" ] ) < 96 * 96 && self.bot_pers.skill.base > 3 )
			{
				return;
			}
			
			self BotNotifyBotEvent( "killstreak", "call", streakName );
			
			self BotStopMoving( true );
			self SetScriptAimPos( forwardTrace[ "position" ] );
			
			if ( !self changeToWeapon( ksWeap ) )
			{
				self BotStopMoving( false );
				self ClearScriptAimPos();
				return;
			}
			
			self thread fire_current_weapon();
			
			self maps\mp\_utility::waittill_any_timeout( 5, "grenade_fire" );
			
			self notify( "stop_firing_weapon" );
			
			self BotStopMoving( false );
			self ClearScriptAimPos();
			
			wait 2.5;
			self notify( "bot_check_box_think" );
		}
	}
	else
	{
		if ( streakName == "escort_airdrop" || streakName == "airdrop_juggernaut_recon" || streakName == "airdrop_trap" || streakName == "airdrop_juggernaut" || streakName == "airdrop_remote_tank" || streakName == "airdrop_sentry_minigun" || streakName == "airdrop_assault" )
		{
			if ( self HasScriptAimPos() )
			{
				return;
			}
			
			if ( ( level.littlebirds.size >= 4 || level.fauxvehiclecount >= 4 ) && !issubstr( tolower( streakName ), "juggernaut" ) )
			{
				return;
			}
			
			if ( maps\mp\_utility::currentactivevehiclecount() >= maps\mp\_utility::maxvehiclesallowed() || level.fauxvehiclecount + 1 >= maps\mp\_utility::maxvehiclesallowed() )
			{
				return;
			}
			
			if ( issubstr( tolower( streakName ), "escort_airdrop" ) && isdefined( level.chopper ) )
			{
				return;
			}
			
			if ( !bullettracepassed( self.origin, self.origin + ( 0, 0, 2048 ), false, self ) && self.bot_pers.skill.base > 3 )
			{
				return;
			}
			
			myEye = self geteye();
			angles = self getplayerangles();
			
			forwardTrace = bullettrace( myEye, myEye + anglestoforward( angles ) * 256, false, self );
			
			if ( distancesquared( self.origin, forwardTrace[ "position" ] ) < 96 * 96 && self.bot_pers.skill.base > 3 )
			{
				return;
			}
			
			if ( !bullettracepassed( forwardTrace[ "position" ], forwardTrace[ "position" ] + ( 0, 0, 2048 ), false, self ) && self.bot_pers.skill.base > 3 )
			{
				return;
			}
			
			self BotNotifyBotEvent( "killstreak", "call", streakName );
			
			self BotStopMoving( true );
			self SetScriptAimPos( forwardTrace[ "position" ] );
			
			if ( !self changeToWeapon( ksWeap ) )
			{
				self BotStopMoving( false );
				self ClearScriptAimPos();
				return;
			}
			
			self thread fire_current_weapon();
			
			ret = self maps\mp\_utility::waittill_any_timeout( 5, "grenade_fire" );
			
			self notify( "stop_firing_weapon" );
			
			if ( ret == "timeout" )
			{
				self BotStopMoving( false );
				self ClearScriptAimPos();
				return;
			}
			
			if ( randomint( 100 ) < 80 && !self HasScriptGoal() && !self.bot_lock_goal )
			{
				self maps\mp\_utility::waittill_any_timeout( 15, "crate_physics_done", "new_goal" );
			}
			
			self BotStopMoving( false );
			self ClearScriptAimPos();
		}
		else
		{
			if ( streakName == "nuke" && isdefined( level.nukeincoming ) )
			{
				return;
			}
			
			if ( streakName == "counter_uav" && self.bot_pers.skill.base > 3 && ( ( level.teambased && level.activecounteruavs[ self.team ] ) || ( !level.teambased && level.activecounteruavs[ self.guid ] ) ) )
			{
				return;
			}
			
			if ( ( streakName == "uav" || streakName == "uav_support" || streakName == "triple_uav" ) && self.bot_pers.skill.base > 3 && ( ( level.teambased && ( level.activeuavs[ self.team ] || level.activecounteruavs[ level.otherteam[ self.team ] ] ) ) || ( !level.teambased && ( level.activeuavs[ self.guid ] || self.isradarblocked ) ) ) )
			{
				return;
			}
			
			if ( streakName == "emp" && self.bot_pers.skill.base > 3 && ( ( level.teambased && level.teamemped[ level.otherteam[ self.team ] ] ) || ( !level.teambased && isdefined( level.empplayer ) ) ) )
			{
				return;
			}
			
			if ( streakName == "littlebird_flock" || streakName == "helicopter" || streakName == "helicopter_flares" || streakName == "littlebird_support" )
			{
				numIncomingVehicles = 1;
				
				if ( streakName == "littlebird_flock" )
				{
					numIncomingVehicles = 5;
				}
				
				if ( maps\mp\_utility::currentactivevehiclecount() >= maps\mp\_utility::maxvehiclesallowed() || level.fauxvehiclecount + numIncomingVehicles >= maps\mp\_utility::maxvehiclesallowed() )
				{
					return;
				}
				
				if ( streakName == "helicopter" && isdefined( level.chopper ) )
				{
					return;
				}
				
				if ( streakName == "littlebird_support" && ( isdefined( level.littlebirdguard ) || maps\mp\killstreaks\_helicopter::exceededmaxlittlebirds( "littlebird_support" ) ) )
				{
					return;
				}
			}
			
			location = undefined;
			directionYaw = undefined;
			
			switch ( streakName )
			{
				case "littlebird_flock":
				case "stealth_airstrike":
				case "precision_airstrike":
					location = self getKillstreakTargetLocation();
					directionYaw = randomint( 360 );
					
					if ( !isdefined( location ) )
					{
						return;
					}
					
				case "helicopter":
				case "helicopter_flares":
				case "littlebird_support":
				case "uav":
				case "uav_support":
				case "counter_uav":
				case "triple_uav":
				case "nuke":
				case "emp":
					self BotStopMoving( true );
					
					self BotNotifyBotEvent( "killstreak", "call", streakName, location, directionYaw );
					
					if ( self changeToWeapon( ksWeap ) )
					{
						wait 1;
						
						if ( isdefined( location ) )
						{
							self BotFreezeControls( true );
							
							self notify( "confirm_location", location, directionYaw );
							wait 1;
							
							self BotFreezeControls( false );
						}
					}
					
					self BotStopMoving( false );
					break;
			}
		}
	}
}

/*
	Bots think to use killstreaks
*/
bot_killstreak_think()
{
	self endon( "disconnect" );
	self endon( "death" );
	level endon( "game_ended" );
	
	data = spawnstruct();
	data.dofastcontinue = undefined;
	
	for ( ;; )
	{
		self bot_killstreak_think_loop( data );
	}
}

/*
	Bots do random stance
*/
BotRandomStance()
{
	if ( randomint( 100 ) < 80 )
	{
		self BotSetStance( "prone" );
	}
	else if ( randomint( 100 ) < 60 )
	{
		self BotSetStance( "crouch" );
	}
	else
	{
		self BotSetStance( "stand" );
	}
}

/*
	Bots will use a random equipment
*/
BotUseRandomEquipment()
{
	self endon( "death" );
	self endon( "disconnect" );
	
	nade = undefined;
	
	if ( self getammocount( "claymore_mp" ) )
	{
		nade = "claymore_mp";
	}
	
	if ( self getammocount( "flare_mp" ) )
	{
		nade = "flare_mp";
	}
	
	if ( self getammocount( "c4_mp" ) )
	{
		nade = "c4_mp";
	}
	
	if ( self getammocount( "bouncingbetty_mp" ) )
	{
		nade = "bouncingbetty_mp";
	}
	
	if ( self getammocount( "portable_radar_mp" ) )
	{
		nade = "portable_radar_mp";
	}
	
	if ( self getammocount( "scrambler_mp" ) )
	{
		nade = "scrambler_mp";
	}
	
	if ( self getammocount( "trophy_mp" ) )
	{
		nade = "trophy_mp";
	}
	
	if ( !isdefined( nade ) )
	{
		return;
	}
	
	self botThrowGrenade( nade, 0.05 );
}

/*
	Bots will look at a random thing
*/
BotLookAtRandomThing( obj_target )
{
	self endon( "death" );
	self endon( "disconnect" );
	
	if ( self HasScriptAimPos() )
	{
		return;
	}
	
	rand = randomint( 100 );
	
	nearestEnemy = undefined;
	
	for ( i = 0; i < level.players.size; i++ )
	{
		player = level.players[ i ];
		
		if ( !isdefined( player ) || !isdefined( player.team ) )
		{
			continue;
		}
		
		if ( !isalive( player ) )
		{
			continue;
		}
		
		if ( level.teambased && self.team == player.team )
		{
			continue;
		}
		
		if ( !isdefined( nearestEnemy ) || distancesquared( self.origin, player.origin ) < distancesquared( self.origin, nearestEnemy.origin ) )
		{
			nearestEnemy = player;
		}
	}
	
	origin = ( 0, 0, self getplayerviewheight() );
	
	if ( isdefined( nearestEnemy ) && distancesquared( self.origin, nearestEnemy.origin ) < 1024 * 1024 && rand < 40 )
	{
		origin += ( nearestEnemy.origin[ 0 ], nearestEnemy.origin[ 1 ], self.origin[ 2 ] );
	}
	else if ( isdefined( obj_target ) && rand < 50 )
	{
		origin += ( obj_target.origin[ 0 ], obj_target.origin[ 1 ], self.origin[ 2 ] );
	}
	else if ( rand < 85 )
	{
		origin += self.origin + anglestoforward( ( 0, self.angles[ 1 ] - 180, 0 ) ) * 1024;
	}
	else
	{
		origin += self.origin + anglestoforward( ( 0, randomint( 360 ), 0 ) ) * 1024;
	}
	
	self SetScriptAimPos( origin );
	wait 2;
	self ClearScriptAimPos();
}

/*
	Bots will do stuff while waiting for objective
*/
bot_do_random_action_for_objective( obj_target )
{
	self endon( "death" );
	self endon( "disconnect" );
	self notify( "bot_do_random_action_for_objective" );
	self endon( "bot_do_random_action_for_objective" );
	
	if ( !isdefined( self.bot_random_obj_action ) )
	{
		self.bot_random_obj_action = true;
		
		if ( randomint( 100 ) < 80 )
		{
			self thread BotUseRandomEquipment();
		}
		
		if ( randomint( 100 ) < 75 )
		{
			self thread BotLookAtRandomThing( obj_target );
		}
	}
	else
	{
		if ( self getstance() != "prone" && randomint( 100 ) < 15 )
		{
			self BotSetStance( "prone" );
		}
		else if ( randomint( 100 ) < 5 )
		{
			self thread BotLookAtRandomThing( obj_target );
		}
	}
	
	wait 2;
	self.bot_random_obj_action = undefined;
}

/*
	Bots hang around the enemy's flag to spawn kill em
*/
bot_dom_spawn_kill_think_loop()
{
	myTeam = self.team;
	otherTeam = maps\mp\_utility::getotherteam( myTeam );
	myFlagCount = maps\mp\gametypes\dom::getteamflagcount( myTeam );
	
	if ( myFlagCount == level.flags.size )
	{
		return;
	}
	
	otherFlagCount = maps\mp\gametypes\dom::getteamflagcount( otherTeam );
	
	if ( myFlagCount <= otherFlagCount || otherFlagCount != 1 )
	{
		return;
	}
	
	flag = undefined;
	
	for ( i = 0; i < level.flags.size; i++ )
	{
		if ( level.flags[ i ] maps\mp\gametypes\dom::getflagteam() == myTeam )
		{
			continue;
		}
		
		flag = level.flags[ i ];
	}
	
	if ( !isdefined( flag ) )
	{
		return;
	}
	
	if ( distancesquared( self.origin, flag.origin ) < 2048 * 2048 )
	{
		return;
	}
	
	self BotNotifyBotEvent( "dom", "start", "spawnkill", flag );
	
	self SetScriptGoal( flag.origin, 1024 );
	
	self thread bot_dom_watch_flags( myFlagCount, myTeam );
	
	if ( self maps\mp\_utility::waittill_any_return( "goal", "bad_path", "new_goal" ) != "new_goal" )
	{
		self ClearScriptGoal();
	}
	
	self BotNotifyBotEvent( "dom", "stop", "spawnkill", flag );
}

/*
	Bots hang around the enemy's flag to spawn kill em
*/
bot_dom_spawn_kill_think()
{
	self endon( "death" );
	self endon( "disconnect" );
	
	if ( level.gametype != "dom" )
	{
		return;
	}
	
	for ( ;; )
	{
		wait( randomintrange( 10, 20 ) );
		
		if ( randomint( 100 ) < 20 )
		{
			continue;
		}
		
		if ( self HasScriptGoal() || self.bot_lock_goal )
		{
			continue;
		}
		
		self bot_dom_spawn_kill_think_loop();
	}
}

/*
	Calls 'bad_path' when the flag count changes
*/
bot_dom_watch_flags( count, myTeam )
{
	self endon( "death" );
	self endon( "disconnect" );
	self endon( "goal" );
	self endon( "bad_path" );
	self endon( "new_goal" );
	
	for ( ;; )
	{
		wait 0.5;
		
		if ( maps\mp\gametypes\dom::getteamflagcount( myTeam ) != count )
		{
			break;
		}
	}
	
	self notify( "bad_path" );
}

/*
	Bots watches their own flags and protects them when they are under capture
*/
bot_dom_def_think_loop()
{
	myTeam = self.team;
	flag = undefined;
	
	for ( i = 0; i < level.flags.size; i++ )
	{
		if ( level.flags[ i ] maps\mp\gametypes\dom::getflagteam() != myTeam )
		{
			continue;
		}
		
		if ( !level.flags[ i ].useobj.objpoints[ myTeam ].isflashing )
		{
			continue;
		}
		
		if ( !isdefined( flag ) || distancesquared( self.origin, level.flags[ i ].origin ) < distancesquared( self.origin, flag.origin ) )
		{
			flag = level.flags[ i ];
		}
	}
	
	if ( !isdefined( flag ) )
	{
		return;
	}
	
	self BotNotifyBotEvent( "dom", "start", "defend", flag );
	
	self SetScriptGoal( flag.origin, 128 );
	
	self thread bot_dom_watch_for_flashing( flag, myTeam );
	self thread bots_watch_touch_obj( flag );
	
	if ( self maps\mp\_utility::waittill_any_return( "goal", "bad_path", "new_goal" ) != "new_goal" )
	{
		self ClearScriptGoal();
	}
	
	self BotNotifyBotEvent( "dom", "stop", "defend", flag );
}

/*
	Bots watches their own flags and protects them when they are under capture
*/
bot_dom_def_think()
{
	self endon( "death" );
	self endon( "disconnect" );
	
	if ( level.gametype != "dom" )
	{
		return;
	}
	
	for ( ;; )
	{
		wait( randomintrange( 1, 3 ) );
		
		if ( randomint( 100 ) < 35 )
		{
			continue;
		}
		
		if ( self HasScriptGoal() || self.bot_lock_goal )
		{
			continue;
		}
		
		self bot_dom_def_think_loop();
	}
}

/*
	Watches while the flag is under capture
*/
bot_dom_watch_for_flashing( flag, myTeam )
{
	self endon( "death" );
	self endon( "disconnect" );
	self endon( "goal" );
	self endon( "bad_path" );
	self endon( "new_goal" );
	
	for ( ;; )
	{
		wait 0.5;
		
		if ( !isdefined( flag ) )
		{
			break;
		}
		
		if ( flag maps\mp\gametypes\dom::getflagteam() != myTeam || !flag.useobj.objpoints[ myTeam ].isflashing )
		{
			break;
		}
	}
	
	self notify( "bad_path" );
}

/*
	Bots capture dom flags
*/
bot_dom_cap_think_loop()
{
	myTeam = self.team;
	otherTeam = maps\mp\_utility::getotherteam( myTeam );
	
	myFlagCount = maps\mp\gametypes\dom::getteamflagcount( myTeam );
	
	if ( myFlagCount == level.flags.size )
	{
		return;
	}
	
	otherFlagCount = maps\mp\gametypes\dom::getteamflagcount( otherTeam );
	
	if ( game[ "teamScores" ][ myTeam ] >= game[ "teamScores" ][ otherTeam ] )
	{
		if ( myFlagCount < otherFlagCount )
		{
			if ( randomint( 100 ) < 15 )
			{
				return;
			}
		}
		else if ( myFlagCount == otherFlagCount )
		{
			if ( randomint( 100 ) < 35 )
			{
				return;
			}
		}
		else if ( myFlagCount > otherFlagCount )
		{
			if ( randomint( 100 ) < 95 )
			{
				return;
			}
		}
	}
	
	flag = undefined;
	flags = [];
	
	for ( i = 0; i < level.flags.size; i++ )
	{
		if ( level.flags[ i ] maps\mp\gametypes\dom::getflagteam() == myTeam )
		{
			continue;
		}
		
		flags[ flags.size ] = level.flags[ i ];
	}
	
	if ( randomint( 100 ) > 30 )
	{
		for ( i = 0; i < flags.size; i++ )
		{
			if ( !isdefined( flag ) || distancesquared( self.origin, level.flags[ i ].origin ) < distancesquared( self.origin, flag.origin ) )
			{
				flag = level.flags[ i ];
			}
		}
	}
	else if ( flags.size )
	{
		flag = maps\mp\_utility::random( flags );
	}
	
	if ( !isdefined( flag ) )
	{
		return;
	}
	
	self BotNotifyBotEvent( "dom", "go", "cap", flag );
	
	self.bot_lock_goal = true;
	self SetScriptGoal( flag.origin, 64 );
	
	self thread bot_dom_go_cap_flag( flag, myTeam );
	
	event = self maps\mp\_utility::waittill_any_return( "goal", "bad_path", "new_goal" );
	
	if ( event != "new_goal" )
	{
		self ClearScriptGoal();
	}
	
	if ( event != "goal" )
	{
		self.bot_lock_goal = false;
		return;
	}
	
	self BotNotifyBotEvent( "dom", "start", "cap", flag );
	
	self SetScriptGoal( self.origin, 64 );
	
	while ( flag maps\mp\gametypes\dom::getflagteam() != myTeam && self istouching( flag ) )
	{
		cur = flag.useobj.curprogress;
		wait 0.5;
		
		if ( flag.useobj.curprogress == cur )
		{
			break; // some enemy is near us, kill him
		}
		
		self thread bot_do_random_action_for_objective( flag );
	}
	
	self BotNotifyBotEvent( "dom", "stop", "cap", flag );
	
	self ClearScriptGoal();
	
	self.bot_lock_goal = false;
}

/*
	Bots capture dom flags
*/
bot_dom_cap_think()
{
	self endon( "death" );
	self endon( "disconnect" );
	
	if ( level.gametype != "dom" )
	{
		return;
	}
	
	for ( ;; )
	{
		wait( randomintrange( 3, 12 ) );
		
		if ( self.bot_lock_goal )
		{
			continue;
		}
		
		if ( !isdefined( level.flags ) || level.flags.size == 0 )
		{
			continue;
		}
		
		self bot_dom_cap_think_loop();
	}
}

/*
	Bot goes to the flag, watching while they don't have the flag
*/
bot_dom_go_cap_flag( flag, myTeam )
{
	self endon( "death" );
	self endon( "disconnect" );
	self endon( "goal" );
	self endon( "bad_path" );
	self endon( "new_goal" );
	
	for ( ;; )
	{
		wait randomintrange( 2, 4 );
		
		if ( !isdefined( flag ) )
		{
			break;
		}
		
		if ( flag maps\mp\gametypes\dom::getflagteam() == myTeam )
		{
			break;
		}
		
		if ( self istouching( flag ) )
		{
			break;
		}
	}
	
	if ( flag maps\mp\gametypes\dom::getflagteam() == myTeam )
	{
		self notify( "bad_path" );
	}
	else
	{
		self notify( "goal" );
	}
}

/*
	Bots play headquarters
*/
bot_hq_loop()
{
	myTeam = self.team;
	otherTeam = maps\mp\_utility::getotherteam( myTeam );
	
	radio = level.radio;
	gameobj = radio.gameobject;
	origin = ( radio.origin[ 0 ], radio.origin[ 1 ], radio.origin[ 2 ] + 5 );
	
	// if neut or enemy
	if ( gameobj.ownerteam != myTeam )
	{
		if ( gameobj.interactteam == "none" ) // wait for it to become active
		{
			if ( self HasScriptGoal() )
			{
				return;
			}
			
			if ( distancesquared( origin, self.origin ) <= 1024 * 1024 )
			{
				return;
			}
			
			self SetScriptGoal( origin, 256 );
			
			if ( self maps\mp\_utility::waittill_any_return( "goal", "bad_path", "new_goal" ) != "new_goal" )
			{
				self ClearScriptGoal();
			}
			
			return;
		}
		
		// capture it
		
		self BotNotifyBotEvent( "hq", "go", "cap" );
		
		self.bot_lock_goal = true;
		self SetScriptGoal( origin, 64 );
		self thread bot_hq_go_cap( gameobj, radio );
		
		event = self maps\mp\_utility::waittill_any_return( "goal", "bad_path", "new_goal" );
		
		if ( event != "new_goal" )
		{
			self ClearScriptGoal();
		}
		
		if ( event != "goal" )
		{
			self.bot_lock_goal = false;
			return;
		}
		
		if ( !self istouching( gameobj.trigger ) || level.radio != radio )
		{
			self.bot_lock_goal = false;
			return;
		}
		
		self BotNotifyBotEvent( "hq", "start", "cap" );
		
		self SetScriptGoal( self.origin, 64 );
		
		while ( self istouching( gameobj.trigger ) && gameobj.ownerteam != myTeam && level.radio == radio )
		{
			cur = gameobj.curprogress;
			wait 0.5;
			
			if ( cur == gameobj.curprogress )
			{
				break; // no prog made, enemy must be capping
			}
			
			self thread bot_do_random_action_for_objective( gameobj.trigger );
		}
		
		self ClearScriptGoal();
		self.bot_lock_goal = false;
		
		self BotNotifyBotEvent( "hq", "stop", "cap" );
	}
	else // we own it
	{
		if ( gameobj.objpoints[ myTeam ].isflashing ) // underattack
		{
			self BotNotifyBotEvent( "hq", "start", "defend" );
			
			self.bot_lock_goal = true;
			self SetScriptGoal( origin, 64 );
			self thread bot_hq_watch_flashing( gameobj, radio );
			
			if ( self maps\mp\_utility::waittill_any_return( "goal", "bad_path", "new_goal" ) != "new_goal" )
			{
				self ClearScriptGoal();
			}
			
			self.bot_lock_goal = false;
			
			self BotNotifyBotEvent( "hq", "stop", "defend" );
			return;
		}
		
		if ( self HasScriptGoal() )
		{
			return;
		}
		
		if ( distancesquared( origin, self.origin ) <= 1024 * 1024 )
		{
			return;
		}
		
		self SetScriptGoal( origin, 256 );
		
		if ( self maps\mp\_utility::waittill_any_return( "goal", "bad_path", "new_goal" ) != "new_goal" )
		{
			self ClearScriptGoal();
		}
	}
}

/*
	Bots play headquarters
*/
bot_hq()
{
	self endon( "death" );
	self endon( "disconnect" );
	
	if ( level.gametype != "koth" )
	{
		return;
	}
	
	for ( ;; )
	{
		wait( randomintrange( 3, 5 ) );
		
		if ( self.bot_lock_goal )
		{
			continue;
		}
		
		if ( !isdefined( level.radio ) )
		{
			continue;
		}
		
		if ( !isdefined( level.radio.gameobject ) )
		{
			continue;
		}
		
		self bot_hq_loop();
	}
}

/*
	Waits until not touching the trigger and it is the current radio.
*/
bot_hq_go_cap( obj, radio )
{
	self endon( "death" );
	self endon( "disconnect" );
	self endon( "goal" );
	self endon( "bad_path" );
	self endon( "new_goal" );
	
	for ( ;; )
	{
		wait randomintrange( 2, 4 );
		
		if ( !isdefined( obj ) )
		{
			break;
		}
		
		if ( self istouching( obj.trigger ) )
		{
			break;
		}
		
		if ( level.radio != radio )
		{
			break;
		}
	}
	
	if ( level.radio != radio )
	{
		self notify( "bad_path" );
	}
	else
	{
		self notify( "goal" );
	}
}

/*
	Waits while the radio is under attack.
*/
bot_hq_watch_flashing( obj, radio )
{
	self endon( "death" );
	self endon( "disconnect" );
	self endon( "goal" );
	self endon( "bad_path" );
	self endon( "new_goal" );
	
	myTeam = self.team;
	
	for ( ;; )
	{
		wait 0.5;
		
		if ( !isdefined( obj ) )
		{
			break;
		}
		
		if ( !obj.objpoints[ myTeam ].isflashing )
		{
			break;
		}
		
		if ( level.radio != radio )
		{
			break;
		}
	}
	
	self notify( "bad_path" );
}

/*
	Bots play sab
*/
bot_sab_loop()
{
	myTeam = self.team;
	otherTeam = maps\mp\_utility::getotherteam( myTeam );
	
	bomb = level.sabbomb;
	bombteam = bomb.ownerteam;
	carrier = bomb.carrier;
	timeleft = maps\mp\gametypes\_gamelogic::gettimeremaining() / 1000;
	
	// the bomb is ours, we are on the offence
	if ( bombteam == myTeam )
	{
		site = level.bombzones[ otherTeam ];
		origin = ( site.curorigin[ 0 ] + 50, site.curorigin[ 1 ] + 50, site.curorigin[ 2 ] + 5 );
		
		// protect our planted bomb
		if ( level.bombplanted )
		{
			// kill defuser
			if ( site isInUse() ) // somebody is defusing our bomb we planted
			{
				self BotNotifyBotEvent( "sab", "start", "defuser" );
				
				self.bot_lock_goal = true;
				self SetScriptGoal( origin, 64 );
				
				self thread bot_defend_site( site );
				
				if ( self maps\mp\_utility::waittill_any_return( "goal", "bad_path", "new_goal" ) != "new_goal" )
				{
					self ClearScriptGoal();
				}
				
				self.bot_lock_goal = false;
				
				self BotNotifyBotEvent( "sab", "stop", "defuser" );
				return;
			}
			
			// else hang around the site
			if ( distancesquared( origin, self.origin ) <= 1024 * 1024 )
			{
				return;
			}
			
			self.bot_lock_goal = true;
			self SetScriptGoal( origin, 256 );
			
			if ( self maps\mp\_utility::waittill_any_return( "goal", "bad_path", "new_goal" ) != "new_goal" )
			{
				self ClearScriptGoal();
			}
			
			self.bot_lock_goal = false;
			return;
		}
		
		// we are not the carrier
		if ( !self isBombCarrier() )
		{
			// lets escort the bomb carrier
			if ( self HasScriptGoal() )
			{
				return;
			}
			
			origin = carrier.origin;
			
			if ( distancesquared( origin, self.origin ) <= 1024 * 1024 )
			{
				return;
			}
			
			self SetScriptGoal( origin, 256 );
			self thread bot_escort_obj( bomb, carrier );
			
			if ( self maps\mp\_utility::waittill_any_return( "goal", "bad_path", "new_goal" ) != "new_goal" )
			{
				self ClearScriptGoal();
			}
			
			return;
		}
		
		// we are the carrier of the bomb, lets check if we need to plant
		timepassed = maps\mp\_utility::gettimepassed() / 1000;
		
		if ( timepassed < 120 && timeleft >= 90 && randomint( 100 ) < 98 )
		{
			return;
		}
		
		self BotNotifyBotEvent( "sab", "go", "plant" );
		
		self.bot_lock_goal = true;
		self SetScriptGoal( origin, 1 );
		
		self thread bot_go_plant( site );
		event = self maps\mp\_utility::waittill_any_return( "goal", "bad_path", "new_goal" );
		
		if ( event != "new_goal" )
		{
			self ClearScriptGoal();
		}
		
		if ( event != "goal" || level.bombplanted || !self istouching( site.trigger ) || site isInUse() || self inLastStand() || self hasThreat() )
		{
			self.bot_lock_goal = false;
			return;
		}
		
		self BotNotifyBotEvent( "sab", "start", "plant" );
		
		self BotRandomStance();
		self SetScriptGoal( self.origin, 64 );
		self bot_wait_stop_move();
		
		waitTime = ( site.usetime / 1000 ) + 3;
		self thread BotPressUse( waitTime );
		wait waitTime;
		
		self ClearScriptGoal();
		self.bot_lock_goal = false;
		
		self BotNotifyBotEvent( "sab", "stop", "plant" );
	}
	else if ( bombteam == otherTeam ) // the bomb is theirs, we are on the defense
	{
		site = level.bombzones[ myTeam ];
		
		if ( !isdefined( site.bots ) )
		{
			site.bots = 0;
		}
		
		// protect our site from planters
		if ( !level.bombplanted )
		{
			// kill bomb carrier
			if ( site.bots > 2 || randomint( 100 ) < 45 )
			{
				if ( self HasScriptGoal() )
				{
					return;
				}
				
				if ( carrier maps\mp\_utility::_hasperk( "specialty_coldblooded" ) )
				{
					return;
				}
				
				origin = carrier.origin;
				
				self SetScriptGoal( origin, 64 );
				self thread bot_escort_obj( bomb, carrier );
				
				if ( self maps\mp\_utility::waittill_any_return( "goal", "bad_path", "new_goal" ) != "new_goal" )
				{
					self ClearScriptGoal();
				}
				
				return;
			}
			
			// protect bomb site
			origin = ( site.curorigin[ 0 ] + 50, site.curorigin[ 1 ] + 50, site.curorigin[ 2 ] + 5 );
			
			self thread bot_inc_bots( site );
			
			if ( site isInUse() ) // somebody is planting
			{
				self BotNotifyBotEvent( "sab", "start", "planter" );
				
				self.bot_lock_goal = true;
				self SetScriptGoal( origin, 64 );
				self thread bot_inc_bots( site );
				
				self thread bot_defend_site( site );
				
				if ( self maps\mp\_utility::waittill_any_return( "goal", "bad_path", "new_goal" ) != "new_goal" )
				{
					self ClearScriptGoal();
				}
				
				self.bot_lock_goal = false;
				
				self BotNotifyBotEvent( "sab", "stop", "planter" );
				return;
			}
			
			// else hang around the site
			if ( distancesquared( origin, self.origin ) <= 1024 * 1024 )
			{
				wait 4;
				self notify( "bot_inc_bots" );
				site.bots--;
				return;
			}
			
			self.bot_lock_goal = true;
			self SetScriptGoal( origin, 256 );
			self thread bot_inc_bots( site );
			
			if ( self maps\mp\_utility::waittill_any_return( "goal", "bad_path", "new_goal" ) != "new_goal" )
			{
				self ClearScriptGoal();
			}
			
			self.bot_lock_goal = false;
			return;
		}
		
		// bomb is planted we need to defuse
		origin = ( site.curorigin[ 0 ] + 50, site.curorigin[ 1 ] + 50, site.curorigin[ 2 ] + 5 );
		
		// someone else is defusing, lets just hang around
		if ( site.bots > 1 )
		{
			if ( self HasScriptGoal() )
			{
				return;
			}
			
			if ( distancesquared( origin, self.origin ) <= 1024 * 1024 )
			{
				return;
			}
			
			self SetScriptGoal( origin, 256 );
			self thread bot_go_defuse( site );
			
			if ( self maps\mp\_utility::waittill_any_return( "goal", "bad_path", "new_goal" ) != "new_goal" )
			{
				self ClearScriptGoal();
			}
			
			return;
		}
		
		// lets go defuse
		self BotNotifyBotEvent( "sab", "go", "defuse" );
		
		self.bot_lock_goal = true;
		
		self SetScriptGoal( origin, 1 );
		self thread bot_inc_bots( site );
		self thread bot_go_defuse( site );
		
		event = self maps\mp\_utility::waittill_any_return( "goal", "bad_path", "new_goal" );
		
		if ( event != "new_goal" )
		{
			self ClearScriptGoal();
		}
		
		if ( event != "goal" || !level.bombplanted || site isInUse() || !self istouching( site.trigger ) || self inLastStand() || self hasThreat() )
		{
			self.bot_lock_goal = false;
			return;
		}
		
		self BotNotifyBotEvent( "sab", "start", "defuse" );
		
		self BotRandomStance();
		self SetScriptGoal( self.origin, 64 );
		self bot_wait_stop_move();
		
		waitTime = ( site.usetime / 1000 ) + 3;
		self thread BotPressUse( waitTime );
		wait waitTime;
		
		self ClearScriptGoal();
		self.bot_lock_goal = false;
		
		self BotNotifyBotEvent( "sab", "stop", "defuse" );
	}
	else // we need to go get the bomb!
	{
		origin = ( bomb.curorigin[ 0 ], bomb.curorigin[ 1 ], bomb.curorigin[ 2 ] + 5 );
		
		self BotNotifyBotEvent( "sab", "start", "bomb" );
		
		self.bot_lock_goal = true;
		self SetScriptGoal( origin, 64 );
		
		self thread bot_get_obj( bomb );
		
		if ( self maps\mp\_utility::waittill_any_return( "goal", "bad_path", "new_goal" ) != "new_goal" )
		{
			self ClearScriptGoal();
		}
		
		self.bot_lock_goal = false;
		
		self BotNotifyBotEvent( "sab", "stop", "bomb" );
		return;
	}
}

/*
	Bots play sab
*/
bot_sab()
{
	self endon( "death" );
	self endon( "disconnect" );
	level endon( "game_ended" );
	
	if ( level.gametype != "sab" )
	{
		return;
	}
	
	for ( ;; )
	{
		wait( randomintrange( 3, 5 ) );
		
		if ( self maps\mp\_utility::isusingremote() || self.bot_lock_goal )
		{
			continue;
		}
		
		if ( !isdefined( level.sabbomb ) )
		{
			continue;
		}
		
		if ( !isdefined( level.bombzones ) || !level.bombzones.size )
		{
			continue;
		}
		
		if ( self isPlanting() || self isDefusing() )
		{
			continue;
		}
		
		self bot_sab_loop();
	}
}

/*
	Bots play sd defenders
*/
bot_sd_defenders_loop( data )
{
	myTeam = self.team;
	otherTeam = maps\mp\_utility::getotherteam( myTeam );
	
	// bomb not planted, lets protect our sites
	if ( !level.bombplanted )
	{
		timeleft = maps\mp\gametypes\_gamelogic::gettimeremaining() / 1000;
		
		if ( timeleft >= 90 )
		{
			return;
		}
		
		// check for a bomb carrier, and camp the bomb
		if ( !level.multibomb && isdefined( level.sdbomb ) )
		{
			bomb = level.sdbomb;
			carrier = level.sdbomb.carrier;
			
			if ( !isdefined( carrier ) )
			{
				origin = ( bomb.curorigin[ 0 ], bomb.curorigin[ 1 ], bomb.curorigin[ 2 ] + 5 );
				
				// hang around the bomb
				if ( self HasScriptGoal() )
				{
					return;
				}
				
				if ( distancesquared( origin, self.origin ) <= 1024 * 1024 )
				{
					return;
				}
				
				self SetScriptGoal( origin, 256 );
				
				self thread bot_get_obj( bomb );
				
				if ( self maps\mp\_utility::waittill_any_return( "goal", "bad_path", "new_goal" ) != "new_goal" )
				{
					self ClearScriptGoal();
				}
				
				return;
			}
		}
		
		// pick a site to protect
		if ( !isdefined( level.bombzones ) || !level.bombzones.size )
		{
			return;
		}
		
		sites = [];
		
		for ( i = 0; i < level.bombzones.size; i++ )
		{
			sites[ sites.size ] = level.bombzones[ i ];
		}
		
		if ( !sites.size )
		{
			return;
		}
		
		if ( data.rand > 50 )
		{
			site = self bot_array_nearest_curorigin( sites );
		}
		else
		{
			site = maps\mp\_utility::random( sites );
		}
		
		if ( !isdefined( site ) )
		{
			return;
		}
		
		origin = ( site.curorigin[ 0 ] + 50, site.curorigin[ 1 ] + 50, site.curorigin[ 2 ] + 5 );
		
		if ( site isInUse() ) // somebody is planting
		{
			self BotNotifyBotEvent( "sd", "start", "planter", site );
			
			self.bot_lock_goal = true;
			self SetScriptGoal( origin, 64 );
			
			self thread bot_defend_site( site );
			
			if ( self maps\mp\_utility::waittill_any_return( "goal", "bad_path", "new_goal" ) != "new_goal" )
			{
				self ClearScriptGoal();
			}
			
			self.bot_lock_goal = false;
			
			self BotNotifyBotEvent( "sd", "stop", "planter", site );
			return;
		}
		
		// else hang around the site
		if ( distancesquared( origin, self.origin ) <= 1024 * 1024 )
		{
			return;
		}
		
		self.bot_lock_goal = true;
		self SetScriptGoal( origin, 256 );
		
		if ( self maps\mp\_utility::waittill_any_return( "goal", "bad_path", "new_goal" ) != "new_goal" )
		{
			self ClearScriptGoal();
		}
		
		self.bot_lock_goal = false;
		return;
	}
	
	// bomb is planted, we need to defuse
	if ( !isdefined( level.defuseobject ) )
	{
		return;
	}
	
	defuse = level.defuseobject;
	
	if ( !isdefined( defuse.bots ) )
	{
		defuse.bots = 0;
	}
	
	origin = ( defuse.curorigin[ 0 ], defuse.curorigin[ 1 ], defuse.curorigin[ 2 ] + 5 );
	
	// someone is going to go defuse ,lets just hang around
	if ( defuse.bots > 1 )
	{
		if ( self HasScriptGoal() )
		{
			return;
		}
		
		if ( distancesquared( origin, self.origin ) <= 1024 * 1024 )
		{
			return;
		}
		
		self SetScriptGoal( origin, 256 );
		self thread bot_go_defuse( defuse );
		
		if ( self maps\mp\_utility::waittill_any_return( "goal", "bad_path", "new_goal" ) != "new_goal" )
		{
			self ClearScriptGoal();
		}
		
		return;
	}
	
	// lets defuse
	self BotNotifyBotEvent( "sd", "go", "defuse" );
	
	self.bot_lock_goal = true;
	self SetScriptGoal( origin, 1 );
	self thread bot_inc_bots( defuse );
	self thread bot_go_defuse( defuse );
	
	event = self maps\mp\_utility::waittill_any_return( "goal", "bad_path", "new_goal" );
	
	if ( event != "new_goal" )
	{
		self ClearScriptGoal();
	}
	
	if ( event != "goal" || !level.bombplanted || defuse isInUse() || !self istouching( defuse.trigger ) || self inLastStand() || self hasThreat() )
	{
		self.bot_lock_goal = false;
		return;
	}
	
	self BotNotifyBotEvent( "sd", "start", "defuse" );
	
	self BotRandomStance();
	self SetScriptGoal( self.origin, 64 );
	self bot_wait_stop_move();
	
	waitTime = ( defuse.usetime / 1000 ) + 3;
	self thread BotPressUse( waitTime );
	wait waitTime;
	
	self ClearScriptGoal();
	self.bot_lock_goal = false;
	
	self BotNotifyBotEvent( "sd", "stop", "defuse" );
}

/*
	Bots play sd defenders
*/
bot_sd_defenders()
{
	self endon( "death" );
	self endon( "disconnect" );
	level endon( "game_ended" );
	
	if ( level.gametype != "sd" )
	{
		return;
	}
	
	if ( self.team == game[ "attackers" ] )
	{
		return;
	}
	
	data = spawnstruct();
	data.rand = self BotGetRandom();
	
	for ( ;; )
	{
		wait( randomintrange( 3, 5 ) );
		
		if ( self maps\mp\_utility::isusingremote() || self.bot_lock_goal )
		{
			continue;
		}
		
		if ( self isPlanting() || self isDefusing() )
		{
			continue;
		}
		
		self bot_sd_defenders_loop( data );
	}
}

/*
	Bots play sd attackers
*/
bot_sd_attackers_loop( data )
{
	if ( data.first )
	{
		data.first = false;
	}
	else
	{
		wait( randomintrange( 3, 5 ) );
	}
	
	if ( self maps\mp\_utility::isusingremote() || self.bot_lock_goal )
	{
		return;
	}
	
	myTeam = self.team;
	otherTeam = maps\mp\_utility::getotherteam( myTeam );
	
	// bomb planted
	if ( level.bombplanted )
	{
		if ( !isdefined( level.defuseobject ) )
		{
			return;
		}
		
		site = level.defuseobject;
		
		origin = ( site.curorigin[ 0 ], site.curorigin[ 1 ], site.curorigin[ 2 ] + 5 );
		
		if ( site isInUse() ) // somebody is defusing
		{
			self BotNotifyBotEvent( "sd", "start", "defuser" );
			
			self.bot_lock_goal = true;
			
			self SetScriptGoal( origin, 64 );
			
			self thread bot_defend_site( site );
			
			if ( self maps\mp\_utility::waittill_any_return( "goal", "bad_path", "new_goal" ) != "new_goal" )
			{
				self ClearScriptGoal();
			}
			
			self.bot_lock_goal = false;
			
			self BotNotifyBotEvent( "sd", "stop", "defuser" );
			return;
		}
		
		// else hang around the site
		if ( distancesquared( origin, self.origin ) <= 1024 * 1024 )
		{
			return;
		}
		
		self.bot_lock_goal = true;
		self SetScriptGoal( origin, 256 );
		
		if ( self maps\mp\_utility::waittill_any_return( "goal", "bad_path", "new_goal" ) != "new_goal" )
		{
			self ClearScriptGoal();
		}
		
		self.bot_lock_goal = false;
		return;
	}
	
	timeleft = maps\mp\gametypes\_gamelogic::gettimeremaining() / 1000;
	timepassed = maps\mp\_utility::gettimepassed() / 1000;
	
	// dont have a bomb
	if ( !self isBombCarrier() && !level.multibomb )
	{
		if ( !isdefined( level.sdbomb ) )
		{
			return;
		}
		
		bomb = level.sdbomb;
		carrier = level.sdbomb.carrier;
		
		// bomb is picked up
		if ( isdefined( carrier ) )
		{
			// escort the bomb carrier
			if ( self HasScriptGoal() )
			{
				return;
			}
			
			origin = carrier.origin;
			
			if ( distancesquared( origin, self.origin ) <= 1024 * 1024 )
			{
				return;
			}
			
			self SetScriptGoal( origin, 256 );
			self thread bot_escort_obj( bomb, carrier );
			
			if ( self maps\mp\_utility::waittill_any_return( "goal", "bad_path", "new_goal" ) != "new_goal" )
			{
				self ClearScriptGoal();
			}
			
			return;
		}
		
		if ( !isdefined( bomb.bots ) )
		{
			bomb.bots = 0;
		}
		
		origin = ( bomb.curorigin[ 0 ], bomb.curorigin[ 1 ], bomb.curorigin[ 2 ] + 5 );
		
		// hang around the bomb if other is going to go get it
		if ( bomb.bots > 1 )
		{
			if ( self HasScriptGoal() )
			{
				return;
			}
			
			if ( distancesquared( origin, self.origin ) <= 1024 * 1024 )
			{
				return;
			}
			
			self SetScriptGoal( origin, 256 );
			
			self thread bot_get_obj( bomb );
			
			if ( self maps\mp\_utility::waittill_any_return( "goal", "bad_path", "new_goal" ) != "new_goal" )
			{
				self ClearScriptGoal();
			}
			
			return;
		}
		
		// go get the bomb
		self BotNotifyBotEvent( "sd", "start", "bomb" );
		
		self.bot_lock_goal = true;
		self SetScriptGoal( origin, 64 );
		self thread bot_inc_bots( bomb );
		self thread bot_get_obj( bomb );
		
		if ( self maps\mp\_utility::waittill_any_return( "goal", "bad_path", "new_goal" ) != "new_goal" )
		{
			self ClearScriptGoal();
		}
		
		self.bot_lock_goal = false;
		
		self BotNotifyBotEvent( "sd", "stop", "bomb" );
		return;
	}
	
	// check if to plant
	if ( timepassed < 120 && timeleft >= 90 && randomint( 100 ) < 98 )
	{
		return;
	}
	
	if ( !isdefined( level.bombzones ) || !level.bombzones.size )
	{
		return;
	}
	
	sites = [];
	
	for ( i = 0; i < level.bombzones.size; i++ )
	{
		sites[ sites.size ] = level.bombzones[ i ];
	}
	
	if ( !sites.size )
	{
		return;
	}
	
	if ( data.rand > 50 )
	{
		plant = self bot_array_nearest_curorigin( sites );
	}
	else
	{
		plant = maps\mp\_utility::random( sites );
	}
	
	if ( !isdefined( plant ) )
	{
		return;
	}
	
	origin = ( plant.curorigin[ 0 ] + 50, plant.curorigin[ 1 ] + 50, plant.curorigin[ 2 ] + 5 );
	
	self BotNotifyBotEvent( "sd", "go", "plant", plant );
	
	self.bot_lock_goal = true;
	self SetScriptGoal( origin, 1 );
	self thread bot_go_plant( plant );
	
	event = self maps\mp\_utility::waittill_any_return( "goal", "bad_path", "new_goal" );
	
	if ( event != "new_goal" )
	{
		self ClearScriptGoal();
	}
	
	if ( event != "goal" || level.bombplanted || plant.visibleteam == "none" || !self istouching( plant.trigger ) || self inLastStand() || self hasThreat() || plant isInUse() )
	{
		self.bot_lock_goal = false;
		return;
	}
	
	self BotNotifyBotEvent( "sd", "start", "plant", plant );
	
	self BotRandomStance();
	self SetScriptGoal( self.origin, 64 );
	self bot_wait_stop_move();
	
	waitTime = ( plant.usetime / 1000 ) + 3;
	self thread BotPressUse( waitTime );
	wait waitTime;
	
	self ClearScriptGoal();
	self.bot_lock_goal = false;
	
	self BotNotifyBotEvent( "sd", "stop", "plant", plant );
}

/*
	Bots play sd attackers
*/
bot_sd_attackers()
{
	self endon( "death" );
	self endon( "disconnect" );
	level endon( "game_ended" );
	
	if ( level.gametype != "sd" )
	{
		return;
	}
	
	if ( self.team != game[ "attackers" ] )
	{
		return;
	}
	
	data = spawnstruct();
	data.rand = self BotGetRandom();
	data.first = true;
	
	for ( ;; )
	{
		self bot_sd_attackers_loop( data );
	}
}

/*
	Bots play capture the flag
*/
bot_cap_loop()
{
	myTeam = self.team;
	otherTeam = maps\mp\_utility::getotherteam( myTeam );
	
	myflag = level.teamflags[ myTeam ];
	myzone = level.capzones[ myTeam ];
	
	theirflag = level.teamflags[ otherTeam ];
	theirzone = level.capzones[ otherTeam ];
	
	if ( !myflag maps\mp\gametypes\_gameobjects::ishome() )
	{
		carrier = myflag.carrier;
		
		if ( !isdefined( carrier ) ) // someone doesnt has our flag
		{
			if ( !isdefined( theirflag.carrier ) && distancesquared( self.origin, theirflag.curorigin ) < distancesquared( self.origin, myflag.curorigin ) ) // no one has their flag and its closer
			{
				self BotNotifyBotEvent( "cap", "start", "their_flag", theirflag );
				
				self bot_cap_get_flag( theirflag );
				
				self BotNotifyBotEvent( "cap", "stop", "their_flag", theirflag );
			}
			else // go get it
			{
				self BotNotifyBotEvent( "cap", "start", "my_flag", myflag );
				
				self bot_cap_get_flag( myflag );
				
				self BotNotifyBotEvent( "cap", "stop", "my_flag", myflag );
			}
			
			return;
		}
		else
		{
			if ( theirflag maps\mp\gametypes\_gameobjects::ishome() && randomint( 100 ) < 50 )
			{
				// take their flag
				self BotNotifyBotEvent( "cap", "start", "their_flag", theirflag );
				
				self bot_cap_get_flag( theirflag );
				
				self BotNotifyBotEvent( "cap", "stop", "their_flag", theirflag );
			}
			else
			{
				if ( self HasScriptGoal() )
				{
					return;
				}
				
				if ( !isdefined( theirzone.bots ) )
				{
					theirzone.bots = 0;
				}
				
				origin = theirzone.curorigin;
				
				if ( theirzone.bots > 2 || randomint( 100 ) < 45 )
				{
					// kill carrier
					if ( carrier maps\mp\_utility::_hasperk( "specialty_coldblooded" ) )
					{
						return;
					}
					
					origin = carrier.origin;
					
					self SetScriptGoal( origin, 64 );
					self thread bot_escort_obj( myflag, carrier );
					
					if ( self maps\mp\_utility::waittill_any_return( "goal", "bad_path", "new_goal" ) != "new_goal" )
					{
						self ClearScriptGoal();
					}
					
					return;
				}
				
				self thread bot_inc_bots( theirzone );
				
				// camp their zone
				if ( distancesquared( origin, self.origin ) <= 1024 * 1024 )
				{
					wait 4;
					self notify( "bot_inc_bots" );
					theirzone.bots--;
					return;
				}
				
				self SetScriptGoal( origin, 256 );
				self thread bot_inc_bots( theirzone );
				self thread bot_escort_obj( myflag, carrier );
				
				if ( self maps\mp\_utility::waittill_any_return( "goal", "bad_path", "new_goal" ) != "new_goal" )
				{
					self ClearScriptGoal();
				}
			}
		}
	}
	else // our flag is ok
	{
		if ( self isFlagCarrier() ) // if have flag
		{
			// go cap
			origin = myzone.curorigin;
			
			self BotNotifyBotEvent( "cap", "start", "cap" );
			
			self.bot_lock_goal = true;
			self SetScriptGoal( origin, 32 );
			
			self thread bot_get_obj( myflag );
			evt = self maps\mp\_utility::waittill_any_return( "goal", "bad_path", "new_goal" );
			
			wait 1;
			
			if ( evt != "new_goal" )
			{
				self ClearScriptGoal();
			}
			
			self.bot_lock_goal = false;
			
			self BotNotifyBotEvent( "cap", "stop", "cap" );
			return;
		}
		
		carrier = theirflag.carrier;
		
		if ( !isdefined( carrier ) ) // if no one has enemy flag
		{
			self BotNotifyBotEvent( "cap", "start", "their_flag", theirflag );
			
			self bot_cap_get_flag( theirflag );
			
			self BotNotifyBotEvent( "cap", "stop", "their_flag", theirflag );
			return;
		}
		
		// escort them
		
		if ( self HasScriptGoal() )
		{
			return;
		}
		
		origin = carrier.origin;
		
		if ( distancesquared( origin, self.origin ) <= 1024 * 1024 )
		{
			return;
		}
		
		self SetScriptGoal( origin, 256 );
		self thread bot_escort_obj( theirflag, carrier );
		
		if ( self maps\mp\_utility::waittill_any_return( "goal", "bad_path", "new_goal" ) != "new_goal" )
		{
			self ClearScriptGoal();
		}
	}
}

/*
	Bots play capture the flag
*/
bot_cap()
{
	self endon( "death" );
	self endon( "disconnect" );
	level endon( "game_ended" );
	
	if ( level.gametype != "ctf" )
	{
		return;
	}
	
	for ( ;; )
	{
		wait( randomintrange( 3, 5 ) );
		
		if ( self maps\mp\_utility::isusingremote() || self.bot_lock_goal )
		{
			continue;
		}
		
		if ( !isdefined( level.capzones ) )
		{
			continue;
		}
		
		if ( !isdefined( level.teamflags ) )
		{
			continue;
		}
		
		self bot_cap_loop();
	}
}

/*
	Gets the carriers ent num
*/
getCarrierEntNum()
{
	carrierNum = -1;
	
	if ( isdefined( self.carrier ) )
	{
		carrierNum = self.carrier getentitynumber();
	}
	
	return carrierNum;
}

/*
	Bots go and get the flag
*/
bot_cap_get_flag( flag )
{
	origin = flag.curorigin;
	
	// go get it
	
	self.bot_lock_goal = true;
	self SetScriptGoal( origin, 32 );
	
	self thread bot_get_obj( flag );
	
	evt = self maps\mp\_utility::waittill_any_return( "goal", "bad_path", "new_goal" );
	
	if ( evt != "new_goal" )
	{
		self ClearScriptGoal();
	}
	
	if ( evt != "goal" )
	{
		self.bot_lock_goal = false;
		return;
	}
	
	self SetScriptGoal( self.origin, 64 );
	curCarrier = flag getCarrierEntNum();
	
	while ( curCarrier == flag getCarrierEntNum() && self istouching( flag.trigger ) )
	{
		cur = flag.curprogress;
		wait 0.5;
		
		if ( flag.curprogress == cur )
		{
			break; // some enemy is near us, kill him
		}
	}
	
	self ClearScriptGoal();
	
	self.bot_lock_goal = false;
}

/*
	Bots go plant the demo bomb
*/
bot_dem_go_plant( plant )
{
	self endon( "death" );
	self endon( "disconnect" );
	level endon( "game_ended" );
	self endon( "goal" );
	self endon( "bad_path" );
	self endon( "new_goal" );
	
	for ( ;; )
	{
		wait 0.5;
		
		if ( ( plant.label == "_b" && level.bombbplanted ) || ( plant.label == "_a" && level.bombaplanted ) )
		{
			break;
		}
		
		if ( self istouching( plant.trigger ) )
		{
			break;
		}
	}
	
	if ( ( plant.label == "_b" && level.bombbplanted ) || ( plant.label == "_a" && level.bombaplanted ) )
	{
		self notify( "bad_path" );
	}
	else
	{
		self notify( "goal" );
	}
}

/*
	Bots spawn kill dom attackers
*/
bot_dem_attack_spawnkill()
{
	self endon( "death" );
	self endon( "disconnect" );
	level endon( "game_ended" );
	self endon( "goal" );
	self endon( "bad_path" );
	self endon( "new_goal" );
	
	l1 = level.bombaplanted;
	l2 = level.bombbplanted;
	
	for ( ;; )
	{
		wait 0.5;
		
		if ( l1 != level.bombaplanted || l2 != level.bombbplanted )
		{
			break;
		}
	}
	
	self notify( "bad_path" );
}

/*
	Bots play demo attackers
*/
bot_dem_attackers_loop()
{
	myTeam = self.team;
	otherTeam = maps\mp\_utility::getotherteam( myTeam );
	
	bombs = []; // sites with bombs
	sites = []; // sites to bomb at
	bombed = 0; // exploded sites
	
	for ( i = 0; i < level.bombzones.size; i++ )
	{
		bomb = level.bombzones[ i ];
		
		if ( isdefined( bomb.bombexploded ) && bomb.bombexploded )
		{
			bombed++;
			continue;
		}
		
		if ( bomb.label == "_a" )
		{
			if ( level.bombaplanted )
			{
				bombs[ bombs.size ] = bomb;
			}
			else
			{
				sites[ sites.size ] = bomb;
			}
			
			continue;
		}
		
		if ( bomb.label == "_b" )
		{
			if ( level.bombbplanted )
			{
				bombs[ bombs.size ] = bomb;
			}
			else
			{
				sites[ sites.size ] = bomb;
			}
			
			continue;
		}
	}
	
	timeleft = maps\mp\gametypes\_gamelogic::gettimeremaining() / 1000;
	
	shouldLet = ( game[ "teamScores" ][ myTeam ] > game[ "teamScores" ][ otherTeam ] && timeleft < 90 && bombed == 1 );
	
	// spawnkill conditions
	// if we have bombed one site or 1 bomb is planted with lots of time left, spawn kill
	// if we want the other team to win for overtime and they do not need to defuse, spawn kill
	if ( ( ( bombed + bombs.size == 1 && timeleft >= 90 ) || ( shouldLet && !bombs.size ) ) && randomint( 100 ) < 95 )
	{
		if ( self HasScriptGoal() )
		{
			return;
		}
		
		spawnPoints = maps\mp\gametypes\_spawnlogic::getspawnpointarray( "mp_dd_spawn_defender_start" );
		
		if ( !spawnPoints.size )
		{
			return;
		}
		
		spawnpoint = maps\mp\gametypes\_spawnlogic::getspawnpoint_random( spawnPoints );
		
		if ( distancesquared( spawnpoint.origin, self.origin ) <= 2048 * 2048 )
		{
			return;
		}
		
		self SetScriptGoal( spawnpoint.origin, 1024 );
		
		self thread bot_dem_attack_spawnkill();
		
		if ( self maps\mp\_utility::waittill_any_return( "goal", "bad_path", "new_goal" ) != "new_goal" )
		{
			self ClearScriptGoal();
		}
		
		return;
	}
	
	// let defuse conditions
	// if enemy is going to lose and lots of time left, let them defuse to play longer
	// or if want to go into overtime near end of the extended game
	if ( ( ( bombs.size + bombed == 2 && timeleft >= 90 ) || ( shouldLet && bombs.size ) ) && randomint( 100 ) < 95 )
	{
		spawnPoints = maps\mp\gametypes\_spawnlogic::getspawnpointarray( "mp_dd_spawn_attacker_start" );
		
		if ( !spawnPoints.size )
		{
			return;
		}
		
		spawnpoint = maps\mp\gametypes\_spawnlogic::getspawnpoint_random( spawnPoints );
		
		if ( distancesquared( spawnpoint.origin, self.origin ) <= 1024 * 1024 )
		{
			return;
		}
		
		self.bot_lock_goal = true;
		self SetScriptGoal( spawnpoint.origin, 512 );
		
		if ( self maps\mp\_utility::waittill_any_return( "goal", "bad_path", "new_goal" ) != "new_goal" )
		{
			self ClearScriptGoal();
		}
		
		self.bot_lock_goal = false;
		return;
	}
	
	// defend bomb conditions
	// if time is running out and we have a bomb planted
	if ( bombs.size && timeleft < 90 && ( !sites.size || randomint( 100 ) < 95 ) )
	{
		site = self bot_array_nearest_curorigin( bombs );
		origin = ( site.curorigin[ 0 ] + 50, site.curorigin[ 1 ] + 50, site.curorigin[ 2 ] + 5 );
		
		if ( site isInUse() ) // somebody is defusing
		{
			self BotNotifyBotEvent( "dem", "start", "defuser", site );
			
			self.bot_lock_goal = true;
			self SetScriptGoal( origin, 64 );
			
			self thread bot_defend_site( site );
			
			if ( self maps\mp\_utility::waittill_any_return( "goal", "bad_path", "new_goal" ) != "new_goal" )
			{
				self ClearScriptGoal();
			}
			
			self.bot_lock_goal = false;
			
			self BotNotifyBotEvent( "dem", "stop", "defuser", site );
			return;
		}
		
		// else hang around the site
		if ( distancesquared( origin, self.origin ) <= 1024 * 1024 )
		{
			return;
		}
		
		self.bot_lock_goal = true;
		self SetScriptGoal( origin, 256 );
		
		if ( self maps\mp\_utility::waittill_any_return( "goal", "bad_path", "new_goal" ) != "new_goal" )
		{
			self ClearScriptGoal();
		}
		
		self.bot_lock_goal = false;
		return;
	}
	
	// else go plant
	if ( !sites.size )
	{
		return;
	}
	
	plant = self bot_array_nearest_curorigin( sites );
	
	if ( !isdefined( plant ) )
	{
		return;
	}
	
	if ( !isdefined( plant.bots ) )
	{
		plant.bots = 0;
	}
	
	origin = ( plant.curorigin[ 0 ] + 50, plant.curorigin[ 1 ] + 50, plant.curorigin[ 2 ] + 5 );
	
	// hang around the site if lots of time left
	if ( plant.bots > 1 && timeleft >= 60 )
	{
		if ( self HasScriptGoal() )
		{
			return;
		}
		
		if ( distancesquared( origin, self.origin ) <= 1024 * 1024 )
		{
			return;
		}
		
		self SetScriptGoal( origin, 256 );
		self thread bot_dem_go_plant( plant );
		
		if ( self maps\mp\_utility::waittill_any_return( "goal", "bad_path", "new_goal" ) != "new_goal" )
		{
			self ClearScriptGoal();
		}
		
		return;
	}
	
	self BotNotifyBotEvent( "dem", "go", "plant", plant );
	
	self.bot_lock_goal = true;
	
	self SetScriptGoal( origin, 1 );
	self thread bot_inc_bots( plant );
	self thread bot_dem_go_plant( plant );
	
	event = self maps\mp\_utility::waittill_any_return( "goal", "bad_path", "new_goal" );
	
	if ( event != "new_goal" )
	{
		self ClearScriptGoal();
	}
	
	if ( event != "goal" || ( plant.label == "_b" && level.bombbplanted ) || ( plant.label == "_a" && level.bombaplanted ) || plant isInUse() || !self istouching( plant.trigger ) || self inLastStand() || self hasThreat() )
	{
		self.bot_lock_goal = false;
		return;
	}
	
	self BotNotifyBotEvent( "dem", "start", "plant", plant );
	
	self BotRandomStance();
	self SetScriptGoal( self.origin, 64 );
	self bot_wait_stop_move();
	
	waitTime = ( plant.usetime / 1000 ) + 2.5;
	self thread BotPressUse( waitTime );
	wait waitTime;
	
	self ClearScriptGoal();
	
	self.bot_lock_goal = false;
	
	self BotNotifyBotEvent( "dem", "stop", "plant", plant );
}

/*
	Bots play demo attackers
*/
bot_dem_attackers()
{
	self endon( "death" );
	self endon( "disconnect" );
	level endon( "game_ended" );
	
	if ( level.gametype != "dd" )
	{
		return;
	}
	
	if ( self.team != game[ "attackers" ] )
	{
		return;
	}
	
	if ( maps\mp\_utility::inovertime() )
	{
		return;
	}
	
	for ( ;; )
	{
		wait( randomintrange( 3, 5 ) );
		
		if ( self maps\mp\_utility::isusingremote() || self.bot_lock_goal )
		{
			continue;
		}
		
		if ( !isdefined( level.bombzones ) || !level.bombzones.size )
		{
			continue;
		}
		
		self bot_dem_attackers_loop();
	}
}

/*
	Bots play demo defenders
*/
bot_dem_defenders_loop()
{
	myTeam = self.team;
	otherTeam = maps\mp\_utility::getotherteam( myTeam );
	
	bombs = []; // sites with bombs
	sites = []; // sites to bomb at
	bombed = 0; // exploded sites
	
	for ( i = 0; i < level.bombzones.size; i++ )
	{
		bomb = level.bombzones[ i ];
		
		if ( isdefined( bomb.bombexploded ) && bomb.bombexploded )
		{
			bombed++;
			continue;
		}
		
		if ( bomb.label == "_a" )
		{
			if ( level.bombaplanted )
			{
				bombs[ bombs.size ] = bomb;
			}
			else
			{
				sites[ sites.size ] = bomb;
			}
			
			continue;
		}
		
		if ( bomb.label == "_b" )
		{
			if ( level.bombbplanted )
			{
				bombs[ bombs.size ] = bomb;
			}
			else
			{
				sites[ sites.size ] = bomb;
			}
			
			continue;
		}
	}
	
	timeleft = maps\mp\gametypes\_gamelogic::gettimeremaining() / 1000;
	
	shouldLet = ( timeleft < 60 && ( ( bombed == 0 && bombs.size != 2 ) || ( game[ "teamScores" ][ myTeam ] > game[ "teamScores" ][ otherTeam ] && bombed == 1 ) ) && randomint( 100 ) < 98 );
	
	// spawnkill conditions
	// if nothing to defuse with a lot of time left, spawn kill
	// or letting a bomb site to explode but a bomb is planted, so spawnkill
	if ( ( !bombs.size && timeleft >= 60 && randomint( 100 ) < 95 ) || ( shouldLet && bombs.size == 1 ) )
	{
		if ( self HasScriptGoal() )
		{
			return;
		}
		
		spawnPoints = maps\mp\gametypes\_spawnlogic::getspawnpointarray( "mp_dd_spawn_attacker_start" );
		
		if ( !spawnPoints.size )
		{
			return;
		}
		
		spawnpoint = maps\mp\gametypes\_spawnlogic::getspawnpoint_random( spawnPoints );
		
		if ( distancesquared( spawnpoint.origin, self.origin ) <= 2048 * 2048 )
		{
			return;
		}
		
		self SetScriptGoal( spawnpoint.origin, 1024 );
		
		self thread bot_dem_defend_spawnkill();
		
		if ( self maps\mp\_utility::waittill_any_return( "goal", "bad_path", "new_goal" ) != "new_goal" )
		{
			self ClearScriptGoal();
		}
		
		return;
	}
	
	// let blow up conditions
	// let enemy blow up at least one to extend play time
	// or if want to go into overtime after extended game
	if ( shouldLet )
	{
		spawnPoints = maps\mp\gametypes\_spawnlogic::getspawnpointarray( "mp_dd_spawn_defender_start" );
		
		if ( !spawnPoints.size )
		{
			return;
		}
		
		spawnpoint = maps\mp\gametypes\_spawnlogic::getspawnpoint_random( spawnPoints );
		
		if ( distancesquared( spawnpoint.origin, self.origin ) <= 1024 * 1024 )
		{
			return;
		}
		
		self.bot_lock_goal = true;
		self SetScriptGoal( spawnpoint.origin, 512 );
		
		if ( self maps\mp\_utility::waittill_any_return( "goal", "bad_path", "new_goal" ) != "new_goal" )
		{
			self ClearScriptGoal();
		}
		
		self.bot_lock_goal = false;
		return;
	}
	
	// defend conditions
	// if no bombs planted with little time left
	if ( !bombs.size && timeleft < 60 && randomint( 100 ) < 95 && sites.size )
	{
		site = self bot_array_nearest_curorigin( sites );
		origin = ( site.curorigin[ 0 ] + 50, site.curorigin[ 1 ] + 50, site.curorigin[ 2 ] + 5 );
		
		if ( site isInUse() ) // somebody is planting
		{
			self BotNotifyBotEvent( "dem", "start", "planter", site );
			
			self.bot_lock_goal = true;
			self SetScriptGoal( origin, 64 );
			
			self thread bot_defend_site( site );
			
			if ( self maps\mp\_utility::waittill_any_return( "goal", "bad_path", "new_goal" ) != "new_goal" )
			{
				self ClearScriptGoal();
			}
			
			self.bot_lock_goal = false;
			
			self BotNotifyBotEvent( "dem", "stop", "planter", site );
			return;
		}
		
		// else hang around the site
		
		if ( distancesquared( origin, self.origin ) <= 1024 * 1024 )
		{
			return;
		}
		
		self.bot_lock_goal = true;
		self SetScriptGoal( origin, 256 );
		
		if ( self maps\mp\_utility::waittill_any_return( "goal", "bad_path", "new_goal" ) != "new_goal" )
		{
			self ClearScriptGoal();
		}
		
		self.bot_lock_goal = false;
		return;
	}
	
	// else go defuse
	
	if ( !bombs.size )
	{
		return;
	}
	
	defuse = self bot_array_nearest_curorigin( bombs );
	
	if ( !isdefined( defuse ) )
	{
		return;
	}
	
	if ( !isdefined( defuse.bots ) )
	{
		defuse.bots = 0;
	}
	
	origin = ( defuse.curorigin[ 0 ] + 50, defuse.curorigin[ 1 ] + 50, defuse.curorigin[ 2 ] + 5 );
	
	// hang around the site if not in danger of losing
	if ( defuse.bots > 1 && bombed + bombs.size != 2 )
	{
		if ( self HasScriptGoal() )
		{
			return;
		}
		
		if ( distancesquared( origin, self.origin ) <= 1024 * 1024 )
		{
			return;
		}
		
		self SetScriptGoal( origin, 256 );
		
		self thread bot_dem_go_defuse( defuse );
		
		if ( self maps\mp\_utility::waittill_any_return( "goal", "bad_path", "new_goal" ) != "new_goal" )
		{
			self ClearScriptGoal();
		}
		
		return;
	}
	
	self BotNotifyBotEvent( "dem", "go", "defuse", defuse );
	
	self.bot_lock_goal = true;
	
	self SetScriptGoal( origin, 1 );
	self thread bot_inc_bots( defuse );
	self thread bot_dem_go_defuse( defuse );
	
	event = self maps\mp\_utility::waittill_any_return( "goal", "bad_path", "new_goal" );
	
	if ( event != "new_goal" )
	{
		self ClearScriptGoal();
	}
	
	if ( event != "goal" || ( defuse.label == "_b" && !level.bombbplanted ) || ( defuse.label == "_a" && !level.bombaplanted ) || defuse isInUse() || !self istouching( defuse.trigger ) || self inLastStand() || self hasThreat() )
	{
		self.bot_lock_goal = false;
		return;
	}
	
	self BotNotifyBotEvent( "dem", "start", "defuse", defuse );
	
	self BotRandomStance();
	self SetScriptGoal( self.origin, 64 );
	self bot_wait_stop_move();
	
	waitTime = ( defuse.usetime / 1000 ) + 3;
	self thread BotPressUse( waitTime );
	wait waitTime;
	
	self ClearScriptGoal();
	
	self.bot_lock_goal = false;
	
	self BotNotifyBotEvent( "dem", "stop", "defuse", defuse );
}

/*
	Bots play demo defenders
*/
bot_dem_defenders()
{
	self endon( "death" );
	self endon( "disconnect" );
	level endon( "game_ended" );
	
	if ( level.gametype != "dd" )
	{
		return;
	}
	
	if ( self.team == game[ "attackers" ] )
	{
		return;
	}
	
	if ( maps\mp\_utility::inovertime() )
	{
		return;
	}
	
	for ( ;; )
	{
		wait( randomintrange( 3, 5 ) );
		
		if ( self maps\mp\_utility::isusingremote() || self.bot_lock_goal )
		{
			continue;
		}
		
		if ( !isdefined( level.bombzones ) || !level.bombzones.size )
		{
			continue;
		}
		
		self bot_dem_defenders_loop();
	}
}

/*
	Bots play demo overtime
*/
bot_dem_overtime()
{
	self endon( "death" );
	self endon( "disconnect" );
	level endon( "game_ended" );
	
	if ( level.gametype != "dd" )
	{
		return;
	}
	
	if ( !maps\mp\_utility::inovertime() )
	{
		return;
	}
	
	for ( ;; )
	{
		wait( randomintrange( 3, 5 ) );
		
		if ( self maps\mp\_utility::isusingremote() || self.bot_lock_goal )
		{
			continue;
		}
		
		if ( !isdefined( level.bombzones ) || !level.bombzones.size )
		{
			continue;
		}
		
		if ( !level.bombzones[ 0 ].bombplanted || !level.bombzones[ 0 ] maps\mp\gametypes\_gameobjects::isfriendlyteam( self.team ) )
		{
			self bot_dem_attackers_loop();
			continue;
		}
		
		self bot_dem_defenders_loop();
	}
}

/*
	Bots go defuse
*/
bot_dem_go_defuse( defuse )
{
	self endon( "death" );
	self endon( "disconnect" );
	level endon( "game_ended" );
	self endon( "goal" );
	self endon( "bad_path" );
	self endon( "new_goal" );
	
	for ( ;; )
	{
		wait 0.5;
		
		if ( self istouching( defuse.trigger ) )
		{
			break;
		}
		
		if ( ( defuse.label == "_b" && !level.bombbplanted ) || ( defuse.label == "_a" && !level.bombaplanted ) )
		{
			break;
		}
	}
	
	if ( ( defuse.label == "_b" && !level.bombbplanted ) || ( defuse.label == "_a" && !level.bombaplanted ) )
	{
		self notify( "bad_path" );
	}
	else
	{
		self notify( "goal" );
	}
}

/*
	Bots go spawn kill
*/
bot_dem_defend_spawnkill()
{
	self endon( "death" );
	self endon( "disconnect" );
	level endon( "game_ended" );
	self endon( "goal" );
	self endon( "bad_path" );
	self endon( "new_goal" );
	
	for ( ;; )
	{
		wait 0.5;
		
		if ( level.bombbplanted || level.bombaplanted )
		{
			break;
		}
	}
	
	self notify( "bad_path" );
}

/*
	Bots think to revive
*/
bot_think_revive_loop()
{
	needsRevives = [];
	
	for ( i = 0; i < level.players.size; i++ )
	{
		player = level.players[ i ];
		
		if ( player.team != self.team )
		{
			continue;
		}
		
		if ( distancesquared( self.origin, player.origin ) >= 2048 * 2048 )
		{
			continue;
		}
		
		if ( player inLastStand() )
		{
			needsRevives[ needsRevives.size ] = player;
		}
	}
	
	if ( !needsRevives.size )
	{
		return;
	}
	
	revive = maps\mp\_utility::random( needsRevives );
	
	self BotNotifyBotEvent( "revive", "go", revive );
	self.bot_lock_goal = true;
	
	self SetScriptGoal( revive.origin, 64 );
	self thread stop_go_target_on_death( revive );
	
	ret = self maps\mp\_utility::waittill_any_return( "new_goal", "goal", "bad_path" );
	
	if ( ret != "new_goal" )
	{
		self ClearScriptGoal();
	}
	
	self.bot_lock_goal = false;
	
	if ( ret != "goal" || !isdefined( revive ) || distancesquared( self.origin, revive.origin ) >= 100 * 100 || !revive inLastStand() || revive isBeingRevived() || !isalive( revive ) )
	{
		return;
	}
	
	self BotNotifyBotEvent( "revive", "start", revive );
	
	self BotFreezeControls( true );
	self bot_wait_stop_move();
	
	waitTime = 3.75;
	self thread BotPressUse( waitTime );
	wait waitTime;
	
	self BotFreezeControls( false );
	
	self BotNotifyBotEvent( "revive", "stop", revive );
}

/*
	Bots think to revive
*/
bot_think_revive()
{
	self endon( "death" );
	self endon( "disconnect" );
	level endon( "game_ended" );
	
	if ( !level.diehardmode || !level.teambased )
	{
		return;
	}
	
	for ( ;; )
	{
		wait( randomintrange( 1, 3 ) );
		
		if ( self HasScriptGoal() || self.bot_lock_goal )
		{
			continue;
		}
		
		if ( self isDefusing() || self isPlanting() )
		{
			continue;
		}
		
		if ( self maps\mp\_utility::isusingremote() || self BotIsFrozen() )
		{
			continue;
		}
		
		if ( self inLastStand() )
		{
			continue;
		}
		
		self bot_think_revive_loop();
	}
}

/*
	Bots play the Global thermonuclear warfare
*/
bot_gtnw_loop()
{
	myTeam = self.team;
	theirteam = maps\mp\_utility::getotherteam( myTeam );
	origin = level.nukesite.trigger.origin;
	trigger = level.nukesite.trigger;
	
	ourCapCount = level.nukesite.touchlist[ myTeam ];
	theirCapCount = level.nukesite.touchlist[ theirteam ];
	rand = self BotGetRandom();
	
	if ( ( !ourCapCount && !theirCapCount ) || rand <= 20 )
	{
		// go cap the obj
		self BotNotifyBotEvent( "gtnw", "go", "cap" );
		
		self.bot_lock_goal = true;
		self SetScriptGoal( origin, 64 );
		self thread bots_watch_touch_obj( trigger );
		
		ret = self maps\mp\_utility::waittill_any_return( "goal", "bad_path", "new_goal" );
		
		if ( ret != "new_goal" )
		{
			self ClearScriptGoal();
		}
		
		if ( ret != "goal" || !self istouching( trigger ) )
		{
			self.bot_lock_goal = false;
			return;
		}
		
		self BotNotifyBotEvent( "gtnw", "start", "cap" );
		
		self SetScriptGoal( self.origin, 64 );
		
		while ( self istouching( trigger ) )
		{
			cur = level.nukesite.curprogress;
			wait 0.5;
			
			if ( cur == level.nukesite.curprogress )
			{
				break; // no prog made, enemy must be capping
			}
			
			self thread bot_do_random_action_for_objective( trigger );
		}
		
		self ClearScriptGoal();
		self.bot_lock_goal = false;
		
		self BotNotifyBotEvent( "gtnw", "stop", "cap" );
		return;
	}
	
	if ( theirCapCount )
	{
		// kill capturtour
		self.bot_lock_goal = true;
		
		self SetScriptGoal( origin, 64 );
		self thread bots_watch_touch_obj( trigger );
		
		if ( self maps\mp\_utility::waittill_any_return( "goal", "bad_path", "new_goal" ) != "new_goal" )
		{
			self ClearScriptGoal();
		}
		
		self.bot_lock_goal = false;
		return;
	}
	
	// else hang around the site
	if ( distancesquared( origin, self.origin ) <= 1024 * 1024 )
	{
		return;
	}
	
	self.bot_lock_goal = true;
	self SetScriptGoal( origin, 256 );
	
	if ( self maps\mp\_utility::waittill_any_return( "goal", "bad_path", "new_goal" ) != "new_goal" )
	{
		self ClearScriptGoal();
	}
	
	self.bot_lock_goal = false;
}

/*
	Bots play the Global thermonuclear warfare
*/
bot_gtnw()
{
	self endon( "death" );
	self endon( "disconnect" );
	level endon( "game_ended" );
	
	if ( level.gametype != "gtnw" )
	{
		return;
	}
	
	for ( ;; )
	{
		wait( randomintrange( 3, 5 ) );
		
		if ( self maps\mp\_utility::isusingremote() || self.bot_lock_goal )
		{
			continue;
		}
		
		if ( !isdefined( level.nukesite ) || !isdefined( level.nukesite.trigger ) )
		{
			continue;
		}
		
		self bot_gtnw_loop();
	}
}

/*
	Bots play oneflag
*/
bot_oneflag_loop()
{
	myTeam = self.team;
	otherTeam = maps\mp\_utility::getotherteam( myTeam );
	
	if ( myTeam == game[ "attackers" ] )
	{
		myzone = level.capzones[ myTeam ];
		theirflag = level.teamflags[ otherTeam ];
		
		if ( self isFlagCarrier() )
		{
			// go cap
			origin = myzone.curorigin;
			
			self BotNotifyBotEvent( "oneflag", "start", "cap" );
			
			self.bot_lock_goal = true;
			self SetScriptGoal( origin, 32 );
			
			evt = self maps\mp\_utility::waittill_any_return( "goal", "bad_path", "new_goal" );
			
			wait 1;
			
			if ( evt != "new_goal" )
			{
				self ClearScriptGoal();
			}
			
			self.bot_lock_goal = false;
			
			self BotNotifyBotEvent( "oneflag", "stop", "cap" );
			return;
		}
		
		carrier = theirflag.carrier;
		
		if ( !isdefined( carrier ) ) // if no one has enemy flag
		{
			self BotNotifyBotEvent( "oneflag", "start", "their_flag" );
			self bot_cap_get_flag( theirflag );
			self BotNotifyBotEvent( "oneflag", "stop", "their_flag" );
			return;
		}
		
		// escort them
		
		if ( self HasScriptGoal() )
		{
			return;
		}
		
		origin = carrier.origin;
		
		if ( distancesquared( origin, self.origin ) <= 1024 * 1024 )
		{
			return;
		}
		
		self SetScriptGoal( origin, 256 );
		self thread bot_escort_obj( theirflag, carrier );
		
		if ( self maps\mp\_utility::waittill_any_return( "goal", "bad_path", "new_goal" ) != "new_goal" )
		{
			self ClearScriptGoal();
		}
	}
	else
	{
		myflag = level.teamflags[ myTeam ];
		theirzone = level.capzones[ otherTeam ];
		
		if ( !myflag maps\mp\gametypes\_gameobjects::ishome() )
		{
			carrier = myflag.carrier;
			
			if ( !isdefined( carrier ) ) // someone doesnt has our flag
			{
				self BotNotifyBotEvent( "oneflag", "start", "my_flag" );
				self bot_cap_get_flag( myflag );
				self BotNotifyBotEvent( "oneflag", "stop", "my_flag" );
				return;
			}
			
			if ( self HasScriptGoal() )
			{
				return;
			}
			
			if ( !isdefined( theirzone.bots ) )
			{
				theirzone.bots = 0;
			}
			
			origin = theirzone.curorigin;
			
			if ( theirzone.bots > 2 || randomint( 100 ) < 45 )
			{
				// kill carrier
				if ( carrier maps\mp\_utility::_hasperk( "specialty_coldblooded" ) )
				{
					return;
				}
				
				origin = carrier.origin;
				
				self SetScriptGoal( origin, 64 );
				self thread bot_escort_obj( myflag, carrier );
				
				if ( self maps\mp\_utility::waittill_any_return( "goal", "bad_path", "new_goal" ) != "new_goal" )
				{
					self ClearScriptGoal();
				}
				
				return;
			}
			
			self thread bot_inc_bots( theirzone );
			
			// camp their zone
			if ( distancesquared( origin, self.origin ) <= 1024 * 1024 )
			{
				wait 4;
				self notify( "bot_inc_bots" );
				theirzone.bots--;
				return;
			}
			
			self SetScriptGoal( origin, 256 );
			self thread bot_inc_bots( theirzone );
			self thread bot_escort_obj( myflag, carrier );
			
			if ( self maps\mp\_utility::waittill_any_return( "goal", "bad_path", "new_goal" ) != "new_goal" )
			{
				self ClearScriptGoal();
			}
		}
		else
		{
			// is home, lets hang around and protect
			if ( self HasScriptGoal() )
			{
				return;
			}
			
			origin = myflag.curorigin;
			
			if ( distancesquared( origin, self.origin ) <= 1024 * 1024 )
			{
				return;
			}
			
			self SetScriptGoal( origin, 256 );
			self thread bot_get_obj( myflag );
			
			if ( self maps\mp\_utility::waittill_any_return( "goal", "bad_path", "new_goal" ) != "new_goal" )
			{
				self ClearScriptGoal();
			}
		}
	}
}

/*
	Bots play oneflag
*/
bot_oneflag()
{
	self endon( "death" );
	self endon( "disconnect" );
	level endon( "game_ended" );
	
	if ( level.gametype != "oneflag" )
	{
		return;
	}
	
	for ( ;; )
	{
		wait( randomintrange( 3, 5 ) );
		
		if ( self maps\mp\_utility::isusingremote() || self.bot_lock_goal )
		{
			continue;
		}
		
		if ( !isdefined( level.capzones ) || !isdefined( level.teamflags ) )
		{
			continue;
		}
		
		self bot_oneflag_loop();
	}
}

/*
	Bots play arena
*/
bot_arena_loop()
{
	flag = level.arenaflag;
	myTeam = self.team;
	
	self BotNotifyBotEvent( "arena", "go", "cap" );
	
	self.bot_lock_goal = true;
	self SetScriptGoal( flag.trigger.origin, 64 );
	
	event = self maps\mp\_utility::waittill_any_return( "goal", "bad_path", "new_goal" );
	
	if ( event != "new_goal" )
	{
		self ClearScriptGoal();
	}
	
	if ( event != "goal" || !self istouching( flag.trigger ) )
	{
		self.bot_lock_goal = false;
		return;
	}
	
	self BotNotifyBotEvent( "arena", "start", "cap" );
	
	self SetScriptGoal( self.origin, 64 );
	
	while ( self istouching( flag.trigger ) && flag.ownerteam != myTeam )
	{
		cur = flag.curprogress;
		wait 0.5;
		
		if ( cur == flag.curprogress )
		{
			break; // no prog made, enemy must be capping
		}
		
		self thread bot_do_random_action_for_objective( flag.trigger );
	}
	
	self ClearScriptGoal();
	self.bot_lock_goal = false;
	
	self BotNotifyBotEvent( "arena", "stop", "cap" );
}

/*
	Bots play arena
*/
bot_arena()
{
	self endon( "death" );
	self endon( "disconnect" );
	level endon( "game_ended" );
	
	if ( level.gametype != "arena" )
	{
		return;
	}
	
	for ( ;; )
	{
		wait( randomintrange( 3, 5 ) );
		
		if ( self maps\mp\_utility::isusingremote() || self.bot_lock_goal )
		{
			continue;
		}
		
		if ( !isdefined( level.arenaflag ) )
		{
			continue;
		}
		
		self bot_arena_loop();
	}
}

/*
	bot_vip_loop

	For those wondering why i call a function for these loops like this
	its because, the variables created in this function will be free'd once the function exits,
	if it was in the infinite loop, the function never exits, thus the variables are never free'd

	This isnt leaking variables, but freeing variables that will no longer be used, an optimization of sorts
*/
bot_vip_loop()
{
	vip = undefined;
	
	for ( i = 0; i < level.players.size; i++ )
	{
		player = level.players[ i ];
		
		if ( !maps\mp\_utility::isreallyalive( player ) )
		{
			continue;
		}
		
		if ( isdefined( player.isvip ) && player.isvip )
		{
			vip = player;
		}
	}
	
	if ( self.team == game[ "defenders" ] )
	{
		if ( isdefined( self.isvip ) && self.isvip )
		{
			if ( isdefined( level.extractionzone ) && !isdefined( level.extractiontime ) )
			{
				// go to extraction zone
				self BotNotifyBotEvent( "vip", "start", "cap" );
				
				self.bot_lock_goal = true;
				self SetScriptGoal( level.extractionzone.trigger.origin, 32 );
				
				evt = self maps\mp\_utility::waittill_any_return( "goal", "bad_path", "new_goal" );
				
				wait 1;
				
				if ( evt != "new_goal" )
				{
					self ClearScriptGoal();
				}
				
				self.bot_lock_goal = false;
				
				self BotNotifyBotEvent( "vip", "stop", "cap" );
			}
		}
		else if ( isdefined( vip ) )
		{
			// protect the vip
			if ( distancesquared( vip.origin, self.origin ) <= 1024 * 1024 )
			{
				return;
			}
			
			self SetScriptGoal( vip.origin, 256 );
			
			if ( self maps\mp\_utility::waittill_any_return( "goal", "bad_path", "new_goal" ) != "new_goal" )
			{
				self ClearScriptGoal();
			}
		}
	}
	else
	{
		if ( isdefined( level.extractionzone ) && !isdefined( level.extractiontime ) && self BotGetRandom() < 65 )
		{
			// camp the extraction zone
			if ( distancesquared( level.extractionzone.trigger.origin, self.origin ) <= 1024 * 1024 )
			{
				return;
			}
			
			self SetScriptGoal( level.extractionzone.trigger.origin, 256 );
			
			if ( self maps\mp\_utility::waittill_any_return( "goal", "bad_path", "new_goal" ) != "new_goal" )
			{
				self ClearScriptGoal();
			}
		}
		else if ( isdefined( vip ) )
		{
			// kill the vip
			self SetScriptGoal( vip.origin, 32 );
			
			if ( self maps\mp\_utility::waittill_any_return( "goal", "bad_path", "new_goal" ) != "new_goal" )
			{
				self ClearScriptGoal();
			}
		}
	}
}

/*
	Bots play arena
*/
bot_vip()
{
	self endon( "death" );
	self endon( "disconnect" );
	level endon( "game_ended" );
	
	if ( level.gametype != "vip" )
	{
		return;
	}
	
	for ( ;; )
	{
		wait( randomintrange( 3, 5 ) );
		
		if ( self maps\mp\_utility::isusingremote() || self.bot_lock_goal )
		{
			continue;
		}
		
		self bot_vip_loop();
	}
}

/*
	Loop
*/
bot_conf_loop()
{
	dog_tag_keys = getarraykeys( level.dogtags );
	tags = [];
	tag = undefined;
	
	for ( i = 0; i < dog_tag_keys.size; i++ )
	{
		temp_tag = level.dogtags[ dog_tag_keys[ i ] ];
		
		if ( !isdefined( temp_tag ) )
		{
			continue;
		}
		
		if ( distancesquared( self.origin, temp_tag.trigger.origin ) > 1024 * 1024 )
		{
			continue;
		}
		
		if ( !isdefined( temp_tag.bots ) )
		{
			temp_tag.bots = 0;
		}
		
		if ( temp_tag.bots >= 2 )
		{
			continue;
		}
		
		tags[ tags.size ] = temp_tag;
	}
	
	if ( randomint( 2 ) )
	{
		for ( i = 0; i < tags.size; i++ )
		{
			temp_tag = tags[ i ];
			
			if ( !isdefined( tag ) || distancesquared( self.origin, temp_tag.trigger.origin ) < distancesquared( self.origin, tag.trigger.origin ) )
			{
				tag = temp_tag;
			}
		}
	}
	else
	{
		tag = maps\mp\_utility::random( tags );
	}
	
	if ( !isdefined( tag ) )
	{
		return;
	}
	
	self BotNotifyBotEvent( "conf", "start", "cap", tag );
	
	self.bot_lock_goal = true;
	self SetScriptGoal( tag.trigger.origin, 16 );
	self thread bot_inc_bots( tag, true );
	self thread bots_watch_touch_obj( tag.trigger );
	
	if ( self maps\mp\_utility::waittill_any_return( "goal", "bad_path", "new_goal" ) != "new_goal" )
	{
		self ClearScriptGoal();
	}
	
	self.bot_lock_goal = false;
	
	self BotNotifyBotEvent( "conf", "stop", "cap", tag );
}

/*
	Bots play conf
*/
bot_conf()
{
	self endon( "death" );
	self endon( "disconnect" );
	level endon( "game_ended" );
	
	if ( level.gametype != "conf" )
	{
		return;
	}
	
	for ( ;; )
	{
		wait( randomintrange( 1, 2 ) );
		
		if ( self maps\mp\_utility::isusingremote() || self.bot_lock_goal )
		{
			continue;
		}
		
		if ( !isdefined( level.dogtags ) )
		{
			continue;
		}
		
		self bot_conf_loop();
	}
}

/*
	Watches for grnd zone
*/
bots_watch_grnd()
{
	self endon( "death" );
	self endon( "disconnect" );
	self endon( "goal" );
	self endon( "bad_path" );
	self endon( "new_goal" );
	
	grnd_origin = level.grnd_zone.origin;
	
	for ( ;; )
	{
		wait 1 + randomint( 5 ) * 0.5;
		
		if ( grnd_origin != level.grnd_zone.origin )
		{
			break;
		}
		
		if ( self maps\mp\gametypes\grnd::isingrindzone() )
		{
			break;
		}
	}
	
	if ( grnd_origin != level.grnd_zone.origin )
	{
		self notify( "bad_path" );
	}
	else
	{
		self notify( "goal" );
	}
}

/*
	Loop
*/
bot_grnd_loop()
{
	if ( isdefined( self.ingrindzone ) && self.ingrindzone && maps\mp\_utility::isreallyalive( self ) && self.team != "spectator" && self maps\mp\gametypes\grnd::isingrindzone() )
	{
		// in the grnd zone
		
		if ( level.grnd_numplayers[ level.otherteam[ self.team ] ] )
		{
			// hunt enemy in drop zone
			target = undefined;
			
			for ( i = 0; i < level.players.size; i++ )
			{
				player = level.players[ i ];
				
				if ( isdefined( player.ingrindzone ) && player.ingrindzone && maps\mp\_utility::isreallyalive( player ) && player.team != "spectator" && player maps\mp\gametypes\grnd::isingrindzone() )
				{
					target = player;
					
					if ( maps\mp\_utility::cointoss() )
					{
						break;
					}
				}
			}
			
			if ( isdefined( target ) )
			{
				self BotNotifyBotEvent( "grnd", "start", "kill", target );
				
				self SetScriptGoal( target.origin, 32 );
				self thread stop_go_target_on_death( target );
				
				if ( self maps\mp\_utility::waittill_any_return( "goal", "bad_path", "new_goal" ) != "new_goal" )
				{
					self ClearScriptGoal();
				}
				
				self BotNotifyBotEvent( "grnd", "stop", "kill", target );
			}
		}
		else
		{
			// stay in the zone
			goal = self.origin;
			self SetScriptGoal( goal, 64 );
			
			self BotNotifyBotEvent( "grnd", "start", "cap" );
			
			while ( self HasScriptGoal() && self GetScriptGoal() == goal && self maps\mp\gametypes\grnd::isingrindzone() )
			{
				if ( level.grnd_numplayers[ level.otherteam[ self.team ] ] )
				{
					break;
				}
				
				wait 0.5;
				
				self thread bot_do_random_action_for_objective( level.grnd_zone );
			}
			
			if ( self HasScriptGoal() && self GetScriptGoal() == goal )
			{
				self ClearScriptGoal();
			}
			
			self BotNotifyBotEvent( "grnd", "stop", "cap" );
		}
		
		return;
	}
	
	if ( randomint( 100 ) < 40 || level.grnd_numplayers[ self.team ] <= 0 )
	{
		self BotNotifyBotEvent( "grnd", "start", "go_cap" );
		
		// go to grnd zone
		self.bot_lock_goal = true;
		self SetScriptGoal( level.grnd_zone.origin, 32 );
		self thread bots_watch_grnd();
		
		if ( self maps\mp\_utility::waittill_any_return( "goal", "bad_path", "new_goal" ) != "new_goal" )
		{
			self ClearScriptGoal();
		}
		
		self.bot_lock_goal = false;
		
		self BotNotifyBotEvent( "grnd", "stop", "go_cap" );
	}
}

/*
	Bots play groundzone
*/
bot_grnd()
{
	self endon( "death" );
	self endon( "disconnect" );
	level endon( "game_ended" );
	
	if ( level.gametype != "grnd" )
	{
		return;
	}
	
	for ( ;; )
	{
		wait( randomintrange( 1, 3 ) );
		
		if ( self maps\mp\_utility::isusingremote() || self.bot_lock_goal )
		{
			continue;
		}
		
		if ( !isdefined( level.grnd_zone ) )
		{
			continue;
		}
		
		self bot_grnd_loop();
	}
}

/*
	Loop
*/
bot_tdef_loop()
{
	if ( isdefined( level.gameflag.carrier ) )
	{
		if ( level.gameflag maps\mp\gametypes\_gameobjects::getownerteam() == level.otherteam[ self.team ] )
		{
			if ( self HasScriptGoal() )
			{
				return;
			}
			
			// go kill
			self SetScriptGoal( level.gameflag.carrier.origin, 64 );
			self thread bot_escort_obj( level.gameflag, level.gameflag.carrier );
			
			if ( self maps\mp\_utility::waittill_any_return( "goal", "bad_path", "new_goal" ) != "new_goal" )
			{
				self ClearScriptGoal();
			}
		}
		else if ( level.gameflag.carrier != self )
		{
			// go protect
			if ( self HasScriptGoal() )
			{
				return;
			}
			
			if ( distancesquared( level.gameflag.carrier.origin, self.origin ) <= 1024 * 1024 )
			{
				return;
			}
			
			self SetScriptGoal( level.gameflag.carrier.origin, 256 );
			self thread bot_escort_obj( level.gameflag, level.gameflag.carrier );
			
			if ( self maps\mp\_utility::waittill_any_return( "goal", "bad_path", "new_goal" ) != "new_goal" )
			{
				self ClearScriptGoal();
			}
		}
		else if ( self BotGetRandom() < 70 )
		{
			// we haev flag, lets run away from enemies
			avg_org = ( 0, 0, 0 );
			count = 0;
			
			for ( i = 0; i < level.players.size; i++ )
			{
				player = level.players[ i ];
				
				if ( !isdefined( player.team ) )
				{
					continue;
				}
				
				if ( !maps\mp\_utility::isreallyalive( player ) )
				{
					continue;
				}
				
				if ( player.team == self.team )
				{
					continue;
				}
				
				count++;
				avg_org += player.origin;
			}
			
			if ( count )
			{
				avg_org /= count;
				wps = [];
				
				for ( i = 0; i < level.waypoints.size; i++ )
				{
					wp = level.waypoints[ i ];
					
					if ( distancesquared( wp.origin, avg_org ) < 1024 * 1024 )
					{
						continue;
					}
					
					wps[ wps.size ] = wp;
				}
				
				wp = maps\mp\_utility::random( wps );
				
				if ( isdefined( wp ) )
				{
					self.bot_lock_goal = true;
					self SetScriptGoal( wp.origin, 256 );
					
					if ( self maps\mp\_utility::waittill_any_return( "goal", "bad_path", "new_goal" ) != "new_goal" )
					{
						self ClearScriptGoal();
					}
					
					self.bot_lock_goal = false;
				}
			}
		}
		
		return;
	}
	
	// go get it
	self BotNotifyBotEvent( "tdef", "start", "cap" );
	
	self bot_cap_get_flag( level.gameflag );
	
	self BotNotifyBotEvent( "tdef", "stop", "cap" );
}

/*
	Bots play groundzone
*/
bot_tdef()
{
	self endon( "death" );
	self endon( "disconnect" );
	level endon( "game_ended" );
	
	if ( level.gametype != "tdef" )
	{
		return;
	}
	
	for ( ;; )
	{
		wait( randomintrange( 1, 3 ) );
		
		if ( self maps\mp\_utility::isusingremote() || self.bot_lock_goal )
		{
			continue;
		}
		
		if ( !isdefined( level.gameflag ) )
		{
			continue;
		}
		
		self bot_tdef_loop();
	}
}

/*
	Loop
*/
bot_infect_loop()
{
	if ( self HasScriptGoal() )
	{
		return;
	}
	
	if ( self.team == "axis" )
	{
		target = undefined;
		
		for ( i = 0; i < level.players.size; i++ )
		{
			player = level.players[ i ];
			
			if ( player == self )
			{
				continue;
			}
			
			if ( !maps\mp\_utility::isreallyalive( player ) )
			{
				continue;
			}
			
			if ( level.teambased && self.team == player.team )
			{
				continue;
			}
			
			if ( !isdefined( target ) || distancesquared( self.origin, player.origin ) < distancesquared( self.origin, target.origin ) )
			{
				target = player;
			}
		}
		
		if ( isdefined( target ) )
		{
			self SetScriptGoal( target.origin, 32 );
			self thread stop_go_target_on_death( target );
			
			if ( self maps\mp\_utility::waittill_any_return( "goal", "bad_path", "new_goal" ) != "new_goal" )
			{
				self ClearScriptGoal();
			}
		}
	}
}

/*
	Bots play infect
*/
bot_infect()
{
	self endon( "death" );
	self endon( "disconnect" );
	level endon( "game_ended" );
	
	if ( level.gametype != "infect" )
	{
		return;
	}
	
	for ( ;; )
	{
		wait( randomintrange( 1, 3 ) );
		
		if ( self maps\mp\_utility::isusingremote() || self.bot_lock_goal )
		{
			continue;
		}
		
		self bot_infect_loop();
	}
}

// ===== _bot =====
/*
	_bot
	Author: INeedGames
	Date: 05/07/2021
	The entry point and manager of the bots.
*/


/*
	Initiates the whole bot scripts.
*/

/*
	Limit the amount of bots that can target a player at once.
*/
target_burst_limit()
{
	level.bots_target_burst_count = 0;
	
	level.bots_target_burst_queue = spawnstruct();
	level.bots_target_burst_queue.head = undefined;
	level.bots_target_burst_queue.tail = undefined;
	
	for ( ;; )
	{
		wait level.bots_target_burst_update_interval;
		
		level.bots_target_burst_count = 0;
		count = 0;
		
		while ( isdefined( level.bots_target_burst_queue.head ) )
		{
			old = level.bots_target_burst_queue.head;
			level.bots_target_burst_queue.head = old.next;
			old.next = undefined; // Release the rest of the queue.
			
			if ( !isdefined( level.bots_target_burst_queue.head ) )
			{
				level.bots_target_burst_queue.tail = undefined;
			}
			
			if ( isdefined( old.player ) )
			{
				old.player notify( "target_burst_limit" );
			}
			
			count++;
			
			if ( count >= level.bots_target_burst_limit )
			{
				break;
			}
		}
	}
}

/*

*/
updateTargetUpdateInterval()
{
	quality = getdvarint( "bots_main_awareness_quality" );
	
	if ( quality == 0 )
	{
		level.bots_target_update_interval = 0.05;
		level.bots_target_burst_limit = 18;
		level.bots_target_burst_update_interval = 0.05;
		level.bots_target_more_than_head = true;
	}
	else if ( quality == 1 )
	{
		level.bots_target_update_interval = 0.1;
		level.bots_target_burst_limit = 12;
		level.bots_target_burst_update_interval = 0.05;
		level.bots_target_more_than_head = true;
	}
	else if ( quality == 2 )
	{
		level.bots_target_update_interval = 0.2;
		level.bots_target_burst_limit = 6;
		level.bots_target_burst_update_interval = 0.05;
		level.bots_target_more_than_head = true;
	}
	else if ( quality == 3 )
	{
		level.bots_target_update_interval = 0.4;
		level.bots_target_burst_limit = 3;
		level.bots_target_burst_update_interval = 0.05;
		level.bots_target_more_than_head = false;
	}
	else
	{
		level.bots_target_update_interval = 0.8;
		level.bots_target_burst_limit = 1;
		level.bots_target_burst_update_interval = 0.1;
		level.bots_target_more_than_head = false;
	}
}

/*
	Change func pointer to ours, so that we can link the player ref to the rocket
*/
fixPredMissile()
{
	for ( i = 0; i < 19; i++ )
	{
		if ( isdefined( level.killstreakfuncs ) && isdefined( level.killstreakfuncs[ "predator_missile" ] ) )
		{
			level.killstreakfuncs[ "predator_missile" ] = ::tryUsePredatorMissileFix;
			break;
		}
		
		wait 0.05;
	}
}

/*
	Starts the threads for bots.
*/
handleBots()
{
	level thread teamBots();
	level thread diffBots();
	level addBots();
	
	while ( !level.intermission )
	{
		wait 0.05;
	}
	
	setdvar( "bots_manage_add", getBotArray().size );
	
	if ( !getdvarint( "bots_main_kickBotsAtEnd" ) )
	{
		return;
	}
	
	bots = getBotArray();
	
	for ( i = 0; i < bots.size; i++ )
	{
		kick( bots[ i ] getentitynumber() );
	}
}

/*
	The hook callback for when any player becomes damaged.
*/
onPlayerDamage( eInflictor, eAttacker, iDamage, iDFlags, sMeansOfDeath, sWeapon, vPoint, vDir, sHitLoc, timeOffset )
{
	if ( self is_bot() )
	{
		self onDamage( eInflictor, eAttacker, iDamage, iDFlags, sMeansOfDeath, sWeapon, vPoint, vDir, sHitLoc, timeOffset );
		self onDamage_Bs( eInflictor, eAttacker, iDamage, iDFlags, sMeansOfDeath, sWeapon, vPoint, vDir, sHitLoc, timeOffset );
	}
	
	self [[ level.prevcallbackplayerdamage ]]( eInflictor, eAttacker, iDamage, iDFlags, sMeansOfDeath, sWeapon, vPoint, vDir, sHitLoc, timeOffset );
}

/*
	The hook callback when any player gets killed.
*/
onPlayerKilled( eInflictor, eAttacker, iDamage, sMeansOfDeath, sWeapon, vDir, sHitLoc, timeOffset, deathAnimDuration )
{
	if ( self is_bot() )
	{
		self onKilled( eInflictor, eAttacker, iDamage, sMeansOfDeath, sWeapon, vDir, sHitLoc, timeOffset, deathAnimDuration );
		self onKilled_Bs( eInflictor, eAttacker, iDamage, sMeansOfDeath, sWeapon, vDir, sHitLoc, timeOffset, deathAnimDuration );
	}
	
	self [[ level.prevcallbackplayerkilled ]]( eInflictor, eAttacker, iDamage, sMeansOfDeath, sWeapon, vDir, sHitLoc, timeOffset, deathAnimDuration );
}

/*
	Starts the callbacks.
*/
hook_callbacks()
{
	level waittill( "prematch_over" ); // iw4madmin waits this long for some reason...
	wait 0.05; // so we need to be one frame after it sets up its callbacks.
	level.prevcallbackplayerdamage = level.callbackplayerdamage;
	level.callbackplayerdamage = ::onPlayerDamage;
	
	level.prevcallbackplayerkilled = level.callbackplayerkilled;
	level.callbackplayerkilled = ::onPlayerKilled;
}

/*
	Fixes gamemodes when level starts.
*/
fixGamemodes()
{
	for ( i = 0; i < 19; i++ )
	{
		if ( isdefined( level.bombzones ) && level.gametype == "sd" )
		{
			for ( i = 0; i < level.bombzones.size; i++ )
			{
				level.bombzones[ i ].onuse = ::onUsePlantObjectFix;
			}
			
			break;
		}
		
		if ( isdefined( level.radios ) && level.gametype == "koth" )
		{
			level thread fixKoth();
			
			break;
		}
		
		if ( isdefined( level.bombzones ) && level.gametype == "dd" )
		{
			level thread fixDem();
			
			break;
		}
		
		wait 0.05;
	}
}

/*
	Converts t5 dd to iw4
*/
fixDem()
{
	for ( ;; )
	{
		level.bombaplanted = level.aplanted;
		level.bombbplanted = level.bplanted;
		
		for ( i = 0; i < level.bombzones.size; i++ )
		{
			if ( isdefined( level.bombzones[ i ].trigger.trigger_off ) )
			{
				level.bombzones[ i ].bombexploded = true;
			}
			else
			{
				level.bombzones[ i ].bombexploded = undefined;
			}
		}
		
		wait 0.05;
	}
}

/*
	Fixes the king of the hill headquarters obj
*/
fixKoth()
{
	level.radio = undefined;
	
	for ( ;; )
	{
		wait 0.05;
		
		if ( !isdefined( level.radioobject ) )
		{
			continue;
		}
		
		for ( i = level.radios.size - 1; i >= 0; i-- )
		{
			if ( level.radioobject != level.radios[ i ].gameobject )
			{
				continue;
			}
			
			level.radio = level.radios[ i ];
			break;
		}
		
		while ( isdefined( level.radioobject ) && level.radio.gameobject == level.radioobject )
		{
			wait 0.05;
		}
	}
}

/*
	Loop
*/
auditModels_loop()
{
	s_models = getentarray( "script_model", "classname" );
	
	for ( i = s_models.size - 1; i >= 0; i-- )
	{
		model = s_models[ i ];
		
		if ( !isdefined( model ) )
		{
			continue;
		}
		
		if ( isdefined( model.bot_audit_model ) )
		{
			continue;
		}
		
		if ( model.model == "com_deploy_ballistic_vest_friend_world" )
		{
			model.bot_audit_model = true;
			level.vest_boxes[ level.vest_boxes.size ] = model;
		}
	}
}

/*
	Audits all the important models cause iw5 script is kek
*/
auditModels()
{
	level.vest_boxes = [];
	
	for ( ;; )
	{
		wait 0.05;
		
		level.vest_boxes = maps\mp\_utility::array_removeundefined( level.vest_boxes );
		
		auditModels_loop();
	}
}

/*
	Loop
*/
watchRadar_loop()
{
	for ( i = level.players.size - 1; i >= 0; i-- )
	{
		player = level.players[ i ];
		player.bot_isinradar = false;
	}
	
	for ( i = level.players.size - 1; i >= 0; i-- )
	{
		grenade = level.players[ i ].deployedportableradar;
		
		if ( !isdefined( grenade ) )
		{
			continue;
		}
		
		if ( grenade.model != "weapon_radar" )
		{
			continue;
		}
		
		for ( h = level.players.size - 1; h >= 0; h-- )
		{
			player = level.players[ h ];
			
			if ( !maps\mp\_utility::isreallyalive( player ) )
			{
				continue;
			}
			
			if ( isdefined( grenade.owner ) && grenade.owner == player )
			{
				continue;
			}
			
			if ( level.teambased && grenade.team == player.team )
			{
				continue;
			}
			
			if ( player maps\mp\_utility::_hasperk( "specialty_coldblooded" ) )
			{
				continue;
			}
			
			if ( distancesquared( player.origin, grenade.origin ) > 256 * 256 )
			{
				continue;
			}
			
			player.bot_isinradar = true;
		}
	}
	
	for ( i = level.players.size - 1; i >= 0; i-- )
	{
		if ( !isdefined( level.players[ i ].personalradar ) )
		{
			continue;
		}
		
		if ( !maps\mp\_utility::isreallyalive( level.players[ i ] ) )
		{
			continue;
		}
		
		for ( h = level.players.size - 1; h >= 0; h-- )
		{
			player = level.players[ h ];
			
			if ( !maps\mp\_utility::isreallyalive( player ) )
			{
				continue;
			}
			
			if ( level.players[ i ] == player )
			{
				continue;
			}
			
			if ( level.teambased && level.players[ i ].team == player.team )
			{
				continue;
			}
			
			if ( player maps\mp\_utility::_hasperk( "specialty_coldblooded" ) )
			{
				continue;
			}
			
			if ( distancesquared( player.origin, level.players[ i ].origin ) > 256 * 256 )
			{
				continue;
			}
			
			player.bot_isinradar = true;
		}
	}
	
	if ( isdefined( level.gameflag ) && isdefined( level.gameflag.carrier ) && isdefined( level.gameflag.portable_radar ) )
	{
		for ( h = level.players.size - 1; h >= 0; h-- )
		{
			player = level.players[ h ];
			
			if ( !maps\mp\_utility::isreallyalive( player ) )
			{
				continue;
			}
			
			if ( level.teambased && level.gameflag.carrier.team != player.team )
			{
				continue;
			}
			
			if ( player maps\mp\_utility::_hasperk( "specialty_coldblooded" ) )
			{
				continue;
			}
			
			if ( distancesquared( player.origin, level.gameflag.carrier.origin ) > 256 * 256 )
			{
				continue;
			}
			
			player.bot_isinradar = true;
		}
	}
}

/*
	Watches radars
*/
watchRadar()
{
	for ( ;; )
	{
		wait 1;
		
		watchRadar_loop();
	}
}

/*
	Loop
*/
watchScrabler_loop()
{
	for ( i = level.players.size - 1; i >= 0; i-- )
	{
		player = level.players[ i ];
		player.bot_isscrambled = false;
	}
	
	for ( i = level.scramblers.size - 1; i >= 0; i-- )
	{
		scrambler = level.scramblers[ i ];
		
		if ( !isdefined( scrambler ) )
		{
			continue;
		}
		
		for ( h = level.players.size - 1; h >= 0; h-- )
		{
			player = level.players[ h ];
			
			if ( !maps\mp\_utility::isreallyalive( player ) )
			{
				continue;
			}
			
			if ( isdefined( scrambler.owner ) && scrambler.owner == player )
			{
				continue;
			}
			
			if ( level.teambased && scrambler.team == player.team )
			{
				continue;
			}
			
			if ( player maps\mp\_utility::_hasperk( "specialty_spygame" ) )
			{
				continue;
			}
			
			if ( distancesquared( player.origin, scrambler.origin ) > 256 * 256 )
			{
				continue;
			}
			
			player.bot_isscrambled = true;
		}
	}
	
	drones = [];
	
	if ( isdefined( level.remote_uav[ "axis" ] ) )
	{
		drones[ drones.size ] = level.remote_uav[ "axis" ];
	}
	
	if ( isdefined( level.remote_uav[ "allies" ] ) )
	{
		drones[ drones.size ] = level.remote_uav[ "allies" ];
	}
	
	for ( i = drones.size - 1; i >= 0; i-- )
	{
		drone = drones[ i ];
		
		for ( h = level.players.size - 1; h >= 0; h-- )
		{
			player = level.players[ h ];
			
			if ( !maps\mp\_utility::isreallyalive( player ) )
			{
				continue;
			}
			
			if ( isdefined( drone.owner ) && drone.owner == player )
			{
				continue;
			}
			
			if ( level.teambased && drone.team == player.team )
			{
				continue;
			}
			
			if ( player maps\mp\_utility::_hasperk( "specialty_spygame" ) )
			{
				continue;
			}
			
			if ( distancesquared( player.origin, drone.origin ) > 256 * 256 )
			{
				continue;
			}
			
			player.bot_isscrambled = true;
		}
	}
}

/*
	Watches scrambler
*/
watchScrabler()
{
	for ( ;; )
	{
		wait 1;
		
		watchScrabler_loop();
	}
}

/*
	Loop
*/
addNotifyOnAirdrops_loop()
{
	dropCrates = getentarray( "care_package", "targetname" );
	
	for ( i = dropCrates.size - 1; i >= 0; i-- )
	{
		airdrop = dropCrates[ i ];
		
		if ( isdefined( airdrop.doingphysics ) )
		{
			continue;
		}
		
		airdrop.doingphysics = true;
		airdrop thread doNotifyOnAirdrop();
	}
}

/*
	Adds a notify when the airdrop is dropped
*/
addNotifyOnAirdrops()
{
	for ( ;; )
	{
		wait 1;
		addNotifyOnAirdrops_loop();
	}
}

/*
	Does the notify
*/
doNotifyOnAirdrop()
{
	self endon( "death" );
	self waittill( "physics_finished" );
	
	self.doingphysics = false;
	
	if ( isdefined( self.owner ) )
	{
		self.owner notify( "crate_physics_done" );
	}
	
	self thread onCarepackageCaptured();
}

/*
	Waits to be captured
*/
onCarepackageCaptured()
{
	self endon( "death" );
	
	self waittill( "captured", player );
	
	if ( isdefined( self.owner ) && self.owner is_bot() )
	{
		self.owner BotNotifyBotEvent( "crate_cap", "captured", self, player );
	}
}

/*
	Thread when any player connects. Starts the threads needed.
*/
onPlayerConnect()
{
	for ( ;; )
	{
		level waittill( "connected", player );
		
		player.bot_isscrambled = false;
		player.bot_isinradar = false;
		
		player thread onGrenadeFire();
		player thread onWeaponFired();
		
		player thread connected_B();
	}
}

/*
	When a bot disconnects.
*/
onDisconnectPlayer()
{
	name = self.name;
	
	self waittill( "disconnect" );
	waittillframeend;
	
	for ( i = 0; i < level.bots.size; i++ )
	{
		bot = level.bots[ i ];
		bot BotNotifyBotEvent( "connection", "disconnected", self, name );
	}
}

/*
	When a bot disconnects.
*/
onDisconnect()
{
	self waittill( "disconnect" );
	
	level.bots = maps\mp\_utility::array_remove( level.bots, self );
}

/*
	Called when a player connects.
*/
connected_B()
{
	self endon( "disconnect" );
	
	for ( i = 0; i < level.bots.size; i++ )
	{
		bot = level.bots[ i ];
		bot BotNotifyBotEvent( "connection", "connected", self, self.name );
	}
	
	self thread onDisconnectPlayer();
	
	if ( !isdefined( self.pers[ "bot_host" ] ) )
	{
		self thread doHostCheck();
	}
	
	if ( !self is_bot() )
	{
		return;
	}
	
	if ( !isdefined( self.pers[ "isBot" ] ) )
	{
		// fast_restart occured...
		self.pers[ "isBot" ] = true;
	}
	
	if ( !isdefined( self.pers[ "isBotWarfare" ] ) )
	{
		self.pers[ "isBotWarfare" ] = true;
		self thread added_B();
	}
	
	self thread connected();
	self thread connected_Bs();
	
	level.bots[ level.bots.size ] = self;
	self thread onDisconnect();
	self thread watchBotDebugEvent();
	
	waittillframeend; // wait for waittills to process
	level notify( "bot_connected", self );
}

/*
	DEBUG
*/
watchBotDebugEvent()
{
	self endon( "disconnect" );
	
	for ( ;; )
	{
		self waittill( "bot_event", msg, str, b, c, d, e, f, g );
		
		if ( getdvarint( "bots_main_debug" ) >= 2 )
		{
			big_str = "Bot Warfare debug: " + self.name + ": " + msg;
			
			if ( isdefined( str ) && isstring( str ) )
			{
				big_str += ", " + str;
			}
			
			if ( isdefined( b ) && isstring( b ) )
			{
				big_str += ", " + b;
			}
			
			if ( isdefined( c ) && isstring( c ) )
			{
				big_str += ", " + c;
			}
			
			if ( isdefined( d ) && isstring( d ) )
			{
				big_str += ", " + d;
			}
			
			if ( isdefined( e ) && isstring( e ) )
			{
				big_str += ", " + e;
			}
			
			if ( isdefined( f ) && isstring( f ) )
			{
				big_str += ", " + f;
			}
			
			if ( isdefined( g ) && isstring( g ) )
			{
				big_str += ", " + g;
			}
			
			BotBuiltinPrintConsole( big_str );
		}
		else if ( msg == "debug" && getdvarint( "bots_main_debug" ) )
		{
			BotBuiltinPrintConsole( "Bot Warfare debug: " + self.name + ": " + str );
		}
	}
}

/*
	When a bot gets added into the game.
*/
added_B()
{
	self endon( "disconnect" );
	
	self thread added();
	self thread added_Bs();
}

/*
	Adds a bot to the game.
*/
add_bot()
{
	bot = addtestclient();
	
	if ( isdefined( bot ) )
	{
		bot.pers[ "isBot" ] = true;
		bot.pers[ "isBotWarfare" ] = true;
		bot thread added_B();
	}
}

/*
	Loop
*/
diffBots_loop()
{
	var_allies_hard = getdvarint( "bots_skill_allies_hard" );
	var_allies_med = getdvarint( "bots_skill_allies_med" );
	var_axis_hard = getdvarint( "bots_skill_axis_hard" );
	var_axis_med = getdvarint( "bots_skill_axis_med" );
	var_skill = getdvarint( "bots_skill" );
	
	allies_hard = 0;
	allies_med = 0;
	axis_hard = 0;
	axis_med = 0;
	
	if ( var_skill == 8 )
	{
		playercount = level.players.size;
		
		for ( i = 0; i < playercount; i++ )
		{
			player = level.players[ i ];
			
			if ( !isdefined( player.team ) )
			{
				continue;
			}
			
			if ( !player is_bot() || !isdefined( player.bot_pers ) )
			{
				continue;
			}
			
			if ( player.team == "axis" )
			{
				if ( axis_hard < var_axis_hard )
				{
					axis_hard++;
					player.bot_pers.skill.base = 7;
				}
				else if ( axis_med < var_axis_med )
				{
					axis_med++;
					player.bot_pers.skill.base = 4;
				}
				else
				{
					player.bot_pers.skill.base = 1;
				}
			}
			else if ( player.team == "allies" )
			{
				if ( allies_hard < var_allies_hard )
				{
					allies_hard++;
					player.bot_pers.skill.base = 7;
				}
				else if ( allies_med < var_allies_med )
				{
					allies_med++;
					player.bot_pers.skill.base = 4;
				}
				else
				{
					player.bot_pers.skill.base = 1;
				}
			}
		}
	}
	else if ( var_skill != 0 && var_skill != 9 )
	{
		playercount = level.players.size;
		
		for ( i = 0; i < playercount; i++ )
		{
			player = level.players[ i ];
			
			if ( !player is_bot() )
			{
				continue;
			}
			
			player.bot_pers.skill.base = var_skill;
		}
	}
	
	playercount = level.players.size;
	min_diff = getdvarint( "bots_skill_min" );
	max_diff = getdvarint( "bots_skill_max" );
	
	for ( i = 0; i < playercount; i++ )
	{
		player = level.players[ i ];
		
		if ( !player is_bot() )
		{
			continue;
		}
		
		player.bot_pers.skill.base = int( clamp( player.bot_pers.skill.base, min_diff, max_diff ) );
	}
}

/*
	A server thread for monitoring all bot's difficulty levels for custom server settings.
*/
diffBots()
{
	for ( ;; )
	{
		wait 1.5;
		
		diffBots_loop();
	}
}

/*
	Loop
*/
teamBots_loop()
{
	teamAmount = getdvarint( "bots_team_amount" );
	toTeam = getdvar( "bots_team" );
	
	alliesbots = 0;
	alliesplayers = 0;
	axisbots = 0;
	axisplayers = 0;
	
	playercount = level.players.size;
	
	for ( i = 0; i < playercount; i++ )
	{
		player = level.players[ i ];
		
		if ( !isdefined( player.team ) )
		{
			continue;
		}
		
		if ( player is_bot() )
		{
			if ( player.team == "allies" )
			{
				alliesbots++;
			}
			else if ( player.team == "axis" )
			{
				axisbots++;
			}
		}
		else
		{
			if ( player.team == "allies" )
			{
				alliesplayers++;
			}
			else if ( player.team == "axis" )
			{
				axisplayers++;
			}
		}
	}
	
	allies = alliesbots;
	axis = axisbots;
	
	if ( !getdvarint( "bots_team_mode" ) )
	{
		allies += alliesplayers;
		axis += axisplayers;
	}
	
	if ( toTeam != "custom" )
	{
		if ( getdvarint( "bots_team_force" ) )
		{
			if ( toTeam == "autoassign" )
			{
				if ( abs( axis - allies ) > 1 )
				{
					toTeam = "axis";
					
					if ( axis > allies )
					{
						toTeam = "allies";
					}
				}
			}
			
			if ( toTeam != "autoassign" )
			{
				playercount = level.players.size;
				
				for ( i = 0; i < playercount; i++ )
				{
					player = level.players[ i ];
					
					if ( !isdefined( player.team ) )
					{
						continue;
					}
					
					if ( !player is_bot() )
					{
						continue;
					}
					
					if ( player.team == toTeam )
					{
						continue;
					}
					
					if ( toTeam == "allies" )
					{
						player thread [[ level.allies ]]();
					}
					else if ( toTeam == "axis" )
					{
						player thread [[ level.axis ]]();
					}
					else
					{
						player thread [[ level.spectator ]]();
					}
					
					break;
				}
			}
		}
	}
	else
	{
		playercount = level.players.size;
		
		for ( i = 0; i < playercount; i++ )
		{
			player = level.players[ i ];
			
			if ( !isdefined( player.team ) )
			{
				continue;
			}
			
			if ( !player is_bot() )
			{
				continue;
			}
			
			if ( player.team == "axis" )
			{
				if ( axis > teamAmount )
				{
					player thread [[ level.allies ]]();
					break;
				}
			}
			else
			{
				if ( axis < teamAmount )
				{
					player thread [[ level.axis ]]();
					break;
				}
				else if ( player.team != "allies" )
				{
					player thread [[ level.allies ]]();
					break;
				}
			}
		}
	}
}

/*
	A server thread for monitoring all bot's teams for custom server settings.
*/
teamBots()
{
	for ( ;; )
	{
		wait 1.5;
		teamBots_loop();
	}
}

/*
	Loops
*/
addBots_loop()
{
	botsToAdd = getdvarint( "bots_manage_add" );
	
	if ( botsToAdd > 0 )
	{
		setdvar( "bots_manage_add", 0 );
		
		if ( botsToAdd > 64 )
		{
			botsToAdd = 64;
		}
		
		for ( ; botsToAdd > 0; botsToAdd-- )
		{
			level add_bot();
			wait 0.25;
		}
	}
	
	fillMode = getdvarint( "bots_manage_fill_mode" );
	
	if ( fillMode == 2 || fillMode == 3 || fillMode == 5 )
	{
		setdvar( "bots_manage_fill", getGoodMapAmount() );
	}
	
	fillAmount = getdvarint( "bots_manage_fill" );
	
	players = 0;
	bots = 0;
	spec = 0;
	axisplayers = 0;
	alliesplayers = 0;
	
	playercount = level.players.size;
	
	for ( i = 0; i < playercount; i++ )
	{
		player = level.players[ i ];
		
		if ( player is_bot() )
		{
			bots++;
		}
		else if ( !isdefined( player.team ) || ( player.team != "axis" && player.team != "allies" ) )
		{
			spec++;
		}
		else
		{
			players++;
			
			if ( player.team == "axis" )
			{
				axisplayers++;
			}
			else if ( player.team == "allies" )
			{
				alliesplayers++;
			}
		}
	}
	
	if ( getdvarint( "bots_manage_fill_spec" ) )
	{
		players += spec;
	}
	
	if ( !randomint( 999 ) )
	{
		setdvar( "testclients_doreload", true );
		wait 0.1;
		setdvar( "testclients_doreload", false );
		doExtraCheck();
	}
	
	amount = bots;
	
	if ( fillMode == 0 || fillMode == 2 )
	{
		amount += players;
	}
	
	// use bots as balance
	if ( fillMode == 4 || fillMode == 5 )
	{
		diffPlayers = abs( alliesplayers - axisplayers );
		amount = fillAmount - ( diffPlayers - bots );
		
		if ( players + diffPlayers < fillAmount )
		{
			amount = players + bots;
		}
	}
	
	if ( players <= 0 && getdvarint( "bots_manage_fill_watchplayers" ) )
	{
		amount = fillAmount + bots;
	}
	
	if ( amount < fillAmount )
	{
		setdvar( "bots_manage_add", fillAmount - amount );
	}
	else if ( amount > fillAmount && getdvarint( "bots_manage_fill_kick" ) )
	{
		botsToKick = amount - fillAmount;
		
		if ( botsToKick > 64 )
		{
			botsToKick = 64;
		}
		
		for ( i = 0; i < botsToKick; i++ )
		{
			tempBot = getBotToKick();
			
			if ( isdefined( tempBot ) )
			{
				kick( tempBot getentitynumber(), "EXE_PLAYERKICKED" );
				
				wait 0.25;
			}
		}
	}
}

/*
	A server thread for monitoring all bot's in game. Will add and kick bots according to server settings.
*/
addBots()
{
	level endon( "game_ended" );
	
	bot_wait_for_host();
	
	for ( ;; )
	{
		wait 1.5;
		
		addBots_loop();
	}
}

/*
	A thread for ALL players, will monitor and grenades thrown.
*/
onGrenadeFire()
{
	self endon( "disconnect" );
	
	for ( ;; )
	{
		self waittill ( "grenade_fire", grenade, weaponName );
		
		if ( !isdefined( grenade ) )
		{
			continue;
		}
		
		grenade.name = weaponName;
		
		if ( weaponName == "smoke_grenade_mp" )
		{
			grenade thread AddToSmokeList();
		}
		else if ( issubstr( weaponName, "frag_" ) )
		{
			grenade thread AddToFragList( self );
		}
	}
}

/*
	Adds a frag grenade to the list of all frags
*/
AddToFragList( who )
{
	grenade = spawnstruct();
	grenade.origin = self getorigin();
	grenade.velocity = ( 0, 0, 0 );
	grenade.grenade = self;
	grenade.owner = who;
	grenade.team = who.team;
	grenade.throwback = undefined;
	
	grenade thread thinkFrag();
	
	level.bots_fraglist ListAdd( grenade );
}

/*
	Watches while the frag exists
*/
thinkFrag()
{
	while ( isdefined( self.grenade ) )
	{
		nowOrigin = self.grenade getorigin();
		self.velocity = ( nowOrigin - self.origin ) * 20;
		self.origin = nowOrigin;
		
		wait 0.05;
	}
	
	level.bots_fraglist ListRemove( self );
}

/*
	Adds a smoke grenade to the list of smokes in the game. Used to prevent bots from seeing through smoke.
*/
AddToSmokeList()
{
	grenade = spawnstruct();
	grenade.origin = self getorigin();
	grenade.state = "moving";
	grenade.grenade = self;
	
	grenade thread thinkSmoke();
	
	level.bots_smokelist ListAdd( grenade );
}

/*
	The smoke grenade logic.
*/
thinkSmoke()
{
	while ( isdefined( self.grenade ) )
	{
		self.origin = self.grenade getorigin();
		self.state = "moving";
		wait 0.05;
	}
	
	self.state = "smoking";
	wait 11.5;
	
	level.bots_smokelist ListRemove( self );
}

/*
	A thread for ALL players when they fire.
*/
onWeaponFired()
{
	self endon( "disconnect" );
	self.bots_firing = false;
	
	for ( ;; )
	{
		self waittill( "weapon_fired" );
		self thread doFiringThread();
	}
}

/*
	Lets bot's know that the player is firing.
*/
doFiringThread()
{
	self endon( "disconnect" );
	self endon( "weapon_fired" );
	self.bots_firing = true;
	wait 1;
	self.bots_firing = false;
}

/*
	When a player chats
*/
onPlayerChat()
{
	for ( ;; )
	{
		level waittill( "say", message, player, is_hidden );
		
		for ( i = 0; i < level.bots.size; i++ )
		{
			bot = level.bots[ i ];
			
			bot BotNotifyBotEvent( "chat", "chat", message, player, is_hidden );
		}
	}
}

/*
	Monitors turret usage
*/
turret_monitoruse_watcher()
{
	self endon( "death" );
	
	for ( ;; )
	{
		self waittill ( "trigger", player );
		
		self monitor_player_turret( player );
		
		self.owner = undefined;
		
		if ( isdefined( player ) )
		{
			player.turret = undefined;
		}
	}
}

/*
	While player uses turret
*/
monitor_player_turret( player )
{
	player endon( "death" );
	player endon( "disconnect" );
	
	player.turret = self;
	self.owner = player;
	
	self waittill( "turret_deactivate" );
}
