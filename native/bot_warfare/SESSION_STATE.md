# Session state — Bot Warfare on Tekno (handoff, end of this session)

## DONE (verified live, commits 9b26064 / 39792db / 2763a96 + this)
* All 7 BW scripts link (mb, _bw_adapter, _bot, _bot_utility, _custom_map, _bot_internal, _bot_script). `Server started`.
* Root causes fixed (3 agents + Ghidra): stack = per-function blocks (`u32 codeLen | name entry | literals`), `80 06` = token
  `init`, all pack_gsc.py rewrites removed (deployed == raw gscbin), BW funcs renamed with `bw_` where gsc-tool emits a
  token slot (init/added/inLastStand/isInUse/...), original BW bugs fixed (grnd::isingrindzone, println, isweaponcliponly,
  missing _custom_map::main/doTheCheck_, _bot_utility<->_bot_internal cycle broken by moving 9 funcs).
* Bots enter world WITHOUT VM corruption: addtestclient() claims slot (state 3, netchan NA_BOT, userinfo) and returns
  undefined; SV_BotUsercmd hook (game thread, naked gate: client comes in EDI) does SV_ClientBegin, next frame
  SV_ClientEnterWorld; next addtestclient() call returns the fresh entity. Stock callback_playerconnect -> "connected" ->
  BW connected() runs (conn:1..9), bw_added runs once (add_bot guards on pers["isBotWarfare"]).
* SV_CheckTimeouts hook: bots never time out (NA_BOT would otherwise be dropped after 5 checks).
* Builtin ids verified == IS ScriptNames.FunctionList (isdefined 40, sin 156, cos 157, log 202, sqrt 203) — no remap needed.

## OPEN: server dies (Event Log 0xc0000005 @ 0xDECA6 = VM opcode fetch) after the 2nd bot's add_bot returns
* VMERR longjmp hook (farlog.c): most longjmp(-1) are normal thread completion (chain 004DC6B0 004E1623 = FUN_004e15b0
  thread runner). The suspicious one: codecur=22C900BC (_bw_adapter do_printconsole -> OP_CallBuiltin2 setarchive)
  chain=004DD806 (inside FUN_004dd7b0 Scr_GetConstString) -> a type error raised while setarchive's args are read.
  Dispatcher slots are ours every frame (re-assert in SV_BotUsercmd). g_logCalls limit hides later ops.
* Diag markers that concatenated "text" + int were removed (they caused exactly this longjmp: non-string arg to printconsole).
* Next: log arg types at every Scr_Get* in GscBotDispatch (wrap each with a type check + Log), and check whether
  FUN_004dd7b0 is reached from the VM's own OP_GetString handler for "printconsole" (SL_FindString returning a non-const
  string?) rather than from our dispatcher. Then: 10 bots (bots_manage_fill 10 in mb.gsc), in-game test.

## Loop
tools\gsc_hook\build_d3d9.bat -> taskkill iw5mp_server.exe + TeknoMW3_Server_Launcher.exe -> sleep 3 -> copy d3d9.dll ->
del gsc_hook.log -> run_server.cmd -> sleep 25 -> grep gsc_hook.log. Sources: %TEMP%\bw6 (maps\mp\bots = _bot_utility,
_bot, _bw_adapter, waypoints\_custom_map; dep\maps\mp\bots = _bot_internal, _bot_script, mb; dep\..\dm_build = dm.gsc).
Compile order: _custom_map, _bw_adapter, _bot_utility (in bw6\) -> copy .gscbin to dep -> _bot_internal, _bot_script, mb
(in dep\) -> _bot (bw6\). pack_gsc.py <gscbin> <engine name> <custom_scripts dir> (no env vars needed).
