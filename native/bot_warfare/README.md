# Bot Warfare port for TeknoMW3 (status)

Source: https://github.com/ineedbots/iw5_bot_warfare (Plutonium IW5, GSC).

## What works (verified live)
* `addtestclient()` creates a real test-client slot (CS_ACTIVE, gentity in use, team selected).
* The Plutonium bot-input builtins are routed through the stock METHOD builtin `setrank`
  (slot 364, emptied by Tekno) via `native/gsc_hook/botcmd.c` + `_bw_adapter.gsc`:
  `self setrank("botaction", "+attack")` == `self botaction("+attack")`, same for
  `botstop`, `botmovement(f, r)`, `botangles(p, y, r)`, `botremoteangles`, `botmeleeparams`,
  `botisclientvisible`. Function form (`printconsole`) uses the emptied `setarchive` slot (333).
  `SV_BotUsercmd` (0x4EC5F0) builds the frame's usercmd from that block instead of the random
  test-client input. Verified: `botaction -> botmovement -> botstop` all reach the dispatcher.
* `mb.gsc` (loaded from `custom_scripts/` through `_preload.txt`) is the entry point.

## What does not work yet: loading the full mod
`_bot.merged.gsc` is the four mod files merged into one script (cross-file `::` calls rewritten
to local ones, duplicate names suffixed `_Bu`/`_Bi`/`_Bs`, stock `_utility` calls qualified).
It compiles with gsc-tool (`-m comp -g iw5 -s pc`) but the engine aborts the map load with
`Com_Error("unknown function")` while linking it: the brand-new-script loader answers far-function
lookups (`FUN_004D6800` -> `Scr_GetFunction`) from the script's own object only, and the stack
format gsc-tool emits (function-first stacks start with a `00 00` entry the walker loops on;
`80 06`-led stacks are fine) is not fully understood. Scripts up to ~40 KB of code load fine
(`_size2400` probe), so it is a linking/format issue, not a size limit.

Known-good facts for whoever continues (all from Ghidra on iw5mp_server_patched.exe):
* `Scr_LoadScript` 0x4D7080 -> 0x4D6F30 -> `Scr_LoadScriptFromFile` 0x4D6B10: loads the stack
  (0x4DE8D0 walker), then walks the required-script list (`Scr_LoadScript` 0x4D6F30 per entry),
  then copies functions (0x4D6A20).
* far call resolve: 0x4D6800 -> `Scr_GetFunction` 0x4D8910(scriptObj, nameId); 0 -> Com_Error.
* plain builtin calls index `[0x1BF84E4 + id*4]`, method calls `[0x1BD8BF8 + (0x8000|id)*4]`
  (== `[0x1BF84E4 + id*4]`), `self` is the VM stack slot after the explicit params.
* Preload limit raised 16 -> 64 (`hook_core.h`); NEW-asset cache so `::`-refs to already loaded
  brand-new scripts resolve (`BuiltLookup`).

## Next steps
1. Decode the stack entry format gsc-tool emits for `OP_GetFarFunction` / far-call targets
   (`27 00 00 00 00 00 name\0 00 00 script\0`) and make the walker accept it, or patch
   `pack_gsc.py` to rewrite it into the `80 06` form.
2. Alternatively load the merged mod through the FastFile path (zonetool-style rawfile in a
   custom FF) instead of the brand-new-script hook, so the engine's own linker does the work.
