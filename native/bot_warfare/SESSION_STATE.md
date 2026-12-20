# Session handoff (end of session)

## Shipped
* **TeknoGSC** public repo + release v0.1.0: https://github.com/S3VDITO/TeknoGSC (loader d3d9.dll, examples: advanced predator, killstreaks on spawn; docs/GSC_MODDING.md).
* Advanced predator killstreak (GSC, examples/advanced_predator): drone ride (playerlinkweaponviewtodelta, thermal, ac130 overlay) -> +attack -> magicbullet predator from the drone -> stock missileeyes (player control) -> clean exit. Entry via maps/mp/bots/mb.gsc::init (called from the dm override). Hook installed on prematch_over.
* Last fix: enableweapons()/enableweaponswitch() before missileeyes (weapons were locked after the ride). Deployed and server started; needs one in-game confirmation.

## Bots (paused by the user)
* Bot Warfare links, Server started, bots reach state 5 and connected() runs. Open: AV 0xDECA6 (VM fetch, ESI garbage) after the 2nd bot's add_bot. Facts + loop are in git history (commits 39792db..eca4298). Key fixes already in: deferred ClientBegin/EnterWorld via SV_BotUsercmd (naked gate, client in EDI), state-aware addtestclient, SV_CheckTimeouts skip, Scr_AddUndefined=0x4DE300, type codes int=6/float=5/string=2, Log() serialised.
* To resume: cdb catch of the AV showed thread start pos at an OP_End in _bot_utility's bw_waittill_any_timeout with depth=0 and empty VM stack; next step is a DLL-side per-thread-start log (FUN_004e1480 *param_2) to find the bad start pos.

## Loop
build_d3d9.bat -> taskkill iw5mp_server.exe + TeknoMW3_Server_Launcher.exe -> sleep 3 -> copy d3d9.dll -> del gsc_hook.log -> run_server.cmd -> sleep 25 -> grep gsc_hook.log. Sources: %TEMP%\adv (predator), %TEMP%\bw6 (bots), %TEMP%\bw5\dm_build (dm). Compile with -w <dir> that holds the stock .gscbin includes (plut_iw5\compiled\iw5).

## Update (later session): TeknoGSC v0.2.0 - drop-in .gsc
* Loader now embeds xensik gsc-tool (xsk-gsc, IW5 PC) and compiles custom_scripts/<name>.gsc itself; sources of truth: github.com/S3VDITO/TeknoGSC (loader/, third_party/gsc-tool/, dist/). tools/gsc_hook here is synced from it.
* Build: loader\build.bat in the TeknoGSC repo (premake5 + msbuild, x86 release). In-process output is byte-identical to gsc-tool.exe.
* Tried and REVERTED: a compiler flag emitting inline function names instead of stock token slots. It broke dm -> maps\mp\bots\mb::init (the caller is compiled to a slot lookup for `init`), so the killstreak overrides silently never installed. Entry points must still be renamed.
* Include lookup order: custom_scripts/<name>.gsc, then custom_scripts/stock/<tokenid>.gscbin, then custom_scripts/stock/<name>.gscbin. dist ships 11 stock .gscbin for that.
* Verified in game: predator + pavelow overrides work when loaded from .gsc via hotload.
* Bots: still paused; bot scripts are NOT shipped in TeknoGSC (dist has mb.gsc with bots_main 0 only).

## Update (final): TeknoGSC v0.3.0 - entry point with no overrides
* Entry: maps/mp/gametypes/_tweakables.gsc = stock + `thread maps\mp\_tekno_entry::start();` in init(). The engine loads _tweakables by id (29) on every map/gametype (_globallogic::init calls it first). It is a dependency -> the loader replaces it as a NEW script (no stock slot). No dm/map/_load/_callbacksetup override. Verified in game (killstreaks + HUD).
* Engine rules (control-verified): a stock script's slot == its size (no override may grow); scripts with registered callbacks (_callbacksetup, gametype, map) cannot be replaced as new (registrations lost -> clean "Server Shutdown"); dependencies only if all their functions are kept.
* Loader: id->path resolution via gsc-tool token table; replace-by-id; stack-overflow refusal; gsc_cache dvar; gsc_slotdump; .cache/ dir; entryhook.c at 0x49f613 (observation only: VM globals are (0,0,0,0) there; starting a GSC thread from C needs a VM slot id that only exists after the engine loads the script - not solved, not needed with the _tweakables entry).
* Repo: github.com/S3VDITO/TeknoGSC (d3ea1d6, release v0.3.0). tools/gsc_hook here is synced from it.
* Bots: still paused, not shipped.

## Update: IS reverted; Bot Warfare shipped in TeknoGSC
* InfinityScript array work REVERTED (ScriptArray read 0 elements: the child-record layout is decoded two different ways by the engine, and the object id from Script_GetEntRef was never confirmed to index 0x1D43B00). 13 NotImplementedException are back as they were. Verified engine facts for a future attempt: stack type 1 = object (kind 21 entity / 22 array / 19 struct at 0x1CFBB00+id*8+4); firstChild = u16 @ 0x1D43B00+id*4; child record 0x1D87B00+idx*16 {value@0, type@6, key=(u16@8<<8)|u8@7, +12 toward older, +14 toward newer}; canonical strings inline at [0x1CBB980]+id*12+4; key thresholds 0x4D991D.
* Bot Warfare now ships in TeknoGSC (examples/bot_warfare, dist/custom_scripts/maps/mp/bots) through the _tweakables entry: mb::bw_init. All scripts compile+load, addtestclient works, 1 bot enters the world. Still crashes on the 2nd add_bot (0xDECA6) - bots_manage_fill stays 1.
* The "lite bot" (script_model + waypoints + magicbullet/radiusdamage, no client slots) was a draft and is NOT shipped.
