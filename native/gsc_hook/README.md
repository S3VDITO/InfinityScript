# GSC Loader for TeknoMW3 (synced from TeknoGSC)

This folder is a **synced copy** of the loader sources from
[S3VDITO/TeknoGSC](https://github.com/S3VDITO/TeknoGSC) (`loader/`, commit `37a2706`,
"feat: ship Bot Warfare"). TeknoGSC is the single source of truth - edit there,
re-sync here. Do not develop in this copy.

## What d3d9.dll does (production build of these sources)

`iw5mp_server.exe` imports `Direct3DCreate9` from `d3d9.dll` (never called in
dedicated mode), so dropping our `d3d9.dll` next to the exe loads it before the
engine entry point - the only moment before the first script load (Mono /
InfinityScript only starts after the first map; a managed reverse-P/Invoke stub
on the engine VM thread is unsafe).

* **Script loading**: detours `DB_FindXAssetHeader` (call site `0x4DE8DE`),
  `DB_AssetLoading` (`0x4DE8E8`) and `DB_ReadRawFile` (`0x4DE92B`);
  hot-compiles `custom_scripts\<name>.gsc` in-process via the embedded
  xensik gsc-tool (`hotload.cpp` + `third_party/gsc-tool`), caches pairs in
  `custom_scripts\.cache\`, resolves stock token ids to paths, replaces
  stock scripts by id.
* **Entry point**: stock `maps/mp/gametypes/_tweakables.gsc` (loaded by id 29 on
  every map) is replaced as a NEW script with `thread maps\mp\_tekno_entry::start();`
  appended to `init()` - no gametype/map overrides needed.
* **Bots**: `addtestclient()` GSC builtin restored. TeknoMW3 emptied it twice:
  the `TeknoMW3S.dll` export `GI_AddTestClient` is `xor eax,eax; ret`, and the
  engine builtin table (id **331**, table `0x1BF84E4`) points at an empty stub
  (`0x47B700` = bare `ret`; verified against the live `iw5mp_server.exe`).
  `addtestclient.c` installs a real handler: prepares a free client slot like a
  connect (userinfo, `Netchan_Setup` `0x4D1AF0` with NA_BOT, rate/snaps),
  then **defers** `SV_ClientBegin` (`0x477CA0`) / `SV_ClientEnterWorld`
  (`0x4E6E10`) to the `SV_BotUsercmd` hook (`0x4EC5F0`, client passed in EDI
  via a naked gate) - both run on the game thread outside any VM call, because
  calling them inside the VM re-enters GSC and corrupts the VM frame.
  A keeper thread refreshes bot clocks (bots never send packets).
* **Bot input**: Bot Warfare's Plutonium builtins (`botaction`, `botmovement`,
  `botstop`, `botangles`, ...) are routed through the emptied stock slots
  `setrank` (method, id 364) and `setarchive` (function, id 333) by
  `botcmd.c`; `SV_BotUsercmd` then builds the usercmd from that block.
  `botcmd.c` reads VM stack types directly (`int=6`, `float=5`) - `Scr_GetType`
  longjmps on the self slot of method calls and killed the calling thread.
* Diagnostics: console mirror (`conlog.c`), crash catcher (`crashcatch.c`),
  string/case/canon dumps, `SV_CheckTimeouts` skip for bots.

## Build

Not buildable from this folder alone: `hotload.cpp` links against the
xsk-gsc static libs. Build in the TeknoGSC repo:

```
git clone https://github.com/S3VDITO/TeknoGSC
cd TeknoGSC\loader
build.bat        # downloads premake5, builds third_party\gsc-tool, links ..\dist\d3d9.dll
```

Requires Visual Studio 2022/2026 with the x86 C++ toolset. Result:
`dist\d3d9.dll` (~1.9 MB, statically linked compiler) - copy next to
`iw5mp_server.exe`.

## Status

* Killstreak/HUD overrides through the entry point: **working** (verified live).
* Bots: `addtestclient()` works, 1 bot reaches CS_ACTIVE and `connected()`.
  **Open**: the 2nd `add_bot` crashes the VM cursor (`0xDECA6`, garbage ESI,
  empty VM stack). Next step (from the InfinityScript `native/bot_warfare`
  SESSION_STATE): DLL-side per-thread-start log (`FUN_004E1480`, arg `param_2`)
  to find the bad start position.

## Legacy files (kept for history, unused)

* `gsc_hook.c` - the original `Install()`-style DLL loaded by hand (superseded
  by the d3d9 early-load proxy).
* `build_d3d9.bat` - legacy single-TU build (does not link the bot/compiler TUs).
