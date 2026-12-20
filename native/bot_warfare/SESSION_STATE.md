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
