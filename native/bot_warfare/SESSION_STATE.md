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

## Session 21.12 (DirectConnect port + lightweight dll) — статус
* Цель сессии: перенести механику ботов в НАШ лёгкий d3d9.dll (native/gsc_hook, без встроенного компилятора) из TeknoGSC + найти первоисточник механики.
* Первоисточник найден и доказан: master131 "MW3 Server Addon Extensions" (ItsMods, 2012), TestClients.cs (credits NTAuthority/InfinityScript) — сохранён как mw3-addon-decomp/TestClients_master131_ref.cs. Механика: НЕ ручной слот, а настоящий SV_DirectConnect: tokenize("connect botN \"\\...\\protocol\\P\\checksum\\C\\statver\\M N\\qport\\Q\"") -> SV_DirectConnect(netadr NA_BOT) -> движок сам делает netchan/userinfo/ClientBegin; затем SV_SendClientGameState + SV_ClientEnterWorld(client, пустой usercmd 44B). Хуки: SV_CheckTimeouts (skip ботов), steam-auth bypass, inline-фикс reliable-cmd. Бот-флаг: steamid=-1 (в 1.4.382 xuid в client+0x452B8).
* Адреса 1.4.382 найдены Ghidra headless (проект ghidra_proj/iw5server, скрипты ghidra_scripts/DumpDecomp.java|DecompByAddress.java|FindCallers.java, JDK21 /c/tools/jdk): SV_Cmd_TokenizeString=0x4BF6E0, SV_Cmd_EndTokenizedString=0x4BF710, SV_DirectConnect=0x4E8200 (cdecl, netadr 6 dword by value, NA_BOT type=0 обходит challenge - FUN_004D1DC0), protocol=FUN_0051B440()=19816, checksum=FUN_004199F0, statver=FUN_004C1E50/0x4C1E70; SV_DirectConnect валидирует protocol/checksum/statver/qport; SV_BotFrame=0x4EC790 вызывается ТОЛЬКО 3 раза при загрузке карты (FUN_004E9490), НЕ каждый кадр! Per-frame путь: SV_Main 0x4ECA70 -> main loop 0x4EC7F0 -> 0x4EC470 -> SV_CheckTimeouts 0x4EC300.
* Сделано: addtestclient.c v2 (DirectConnect-подход, builtin только клэймит слот, коннект отложен в BotPump()); BotPump() хостится в CheckTimeoutsHook (botcmd.c, хук ре-enabled);_far-call displacement bridge в fixupfix.c (24-bit operand, thunks jmp rel32); HotTokenName в d3d9.c с таблицей {29:_tweakables, 987:_globallogic, 943:_callbacksetup, 366:_utility} (без него стоковые скрипты фетчатся по числовым id и оверрайды не работают!); скрипты Bot Warfare скомпилированы ОФЛАЙН gsc-tool.exe 1.6.2 (tools/gsc-tool) в .cache-пары (workdir = custom_scripts/compile_wd: stock/ + наши .gsc, компиляция по порядку зависимостей); mb.gsc исправлен: _bw_adapter::init() и _bot::init() НЕ СУЩЕСТВУЮТ - в TeknoGSC dist входы переименованы в bw_init() (анти-токен мера), mb.gsc звал старые имена - тред умирал на unknown function.
* Доказано живым сервером: entry chain исполняется (_tweakables replaced-as-new -> start() -> mb::bw_init -> _bot::bw_init, "No waypoints loaded"), addtestclient вызывается Bot Warfare (claimed free slot 0), диспетчер setrank/setarchive работает (printconsole-маркеры).
* БЛОКЕРЫ (в порядке):
  1) Наша сборка без компилятора требует корректных .cache-пар; старые пары (dm!) надо вычищать - устаревший dm-оверрайд вызвал MAX_PRECACHE_ENTRIES exceeded.
  2) Тихая смерть процесса на загрузке после fetch #91 (845 - gametype-цепочка _bot_script) - БЕЗ CRASH/Com_Error строк; предшественник: в конфигурации с мостом был CRASH eip=мусор при линке dm (подозрение на двойной хук 0x4D6800 farlog+bridge - farlog сейчас отключён, мост активен).
  3) 24-bit far-call displacement: our->stock вызовы из блоков 0x22BFxxxx в ханк ~0x1F4xxxx не помещаются в операнд; thunk-мост написан, но требует проверки. Near-аллокация невозможна (весь район ханка committed движком).
  4) SV_BotFrame 3x/load - botcmd st3-EnterWorld через SV_BotUsercmd для рантайм-ботов не работает, EnterWorld перенесён в BotPump.
* Следующие шаги: (а) вычистить .cache от всех устаревших пар (lite_bot, dm) и перегенерить ВСЁ офлайн-компилятором; (б) тихую смерть ловить x32dbg (debug_server.cmd) на iw5mp_server.exe; (в) альтернатива нашему лёгкому dll: воткнуть DirectConnect-версию addtestclient в TeknoGSC-лоадер (его скриптовый пайплайн проверен живьём) и собраться через loader/build.bat.

## ФИНАЛ (работает): 10 тест-клиентов подключаются автоматически
* Рабочая связка (проверено живьём): DoManualConnect (v1 manual prep: userinfo+0x670, Netchan NA_BOT, rate/snaps, name, state=3) в билдине -> deferred ClientBegin (SV_BotUsercmd hook, st3) -> deferred EnterWorld (BotPump) -> state 5, player count 10.
* Pump-хосты: SV_BotFrame trampoline (0x4EC790, self-heal E9+relocated call 56 57 E8->FUN_004E9080) - основной; CheckTimeouts hook (0x4EC300) - резерв. ВАЖНО: любой C-hook на per-frame функции (SV_Frame 0x4E9490 / SV_BotFrame) ДОЛЖЕН сохранять EAX/ECX/EDX - SV_Frame принимает неявный аргумент в EAX (`mov esi,eax` второй инструкцией); C-обёртка, забивающая EAX, ломает VM (краш при загрузке). Для SV_Frame нужен naked-гейт с push/pop eax,ecx,edx.
* GSC builtin 331 (addtestclient): движок/Tekno дёргает сайт 0x49F613 (server-frame init, orig 0x47B700) ВНЕ GSC-вызова (vmDepth==0) - хендлер обязан быть no-op при *(int*)0x1F3BB7C == 0, иначе порча VM.
* SV_DirectConnect (0x4E8200) на Tekno НЕ работает: TeknoMW3S перехватывает и отвечает "1004 Invalid challenge" - только ручной prep.
* Адреса/факты 1.4.382 (Ghidra headless, ghidra_proj/iw5server): TokenizeString 0x4BF6E0, EndTokenizedString 0x4BF710, DirectConnect 0x4E8200 (validates protocol=FUN_0051B440=19816/checksum=FUN_004199F0/statver=FUN_004C1E50+0x4C1E70; challenge skip при adr.type==0: FUN_004D1DC0), SV_BotFrame 0x4EC790 (per frame), SV_BotUsercmd 0x4EC5F0 (client в EDI), builtin table 0x1BF84E4, svs.clients 0x049EB690 stride 0x78688.
* BotsSpawn.auto.dll (InfinityScript): PlayerConnected -> EntRef<10 -> menuresponse team_marinesopfor/autoassign + changeclass/class0 -> боты спавнятся как игроки. Компиляция: build-botsspawn.cmd (roslyn, mono 4.0 refs), деплой scripts/BotsSpawn.auto.dll.
* Порядок бота: manual prep (state 3) -> ClientBegin (state 3) -> EnterWorld (state 5) -> IS menuresponse (3s+1s) -> спавн как игрок.
