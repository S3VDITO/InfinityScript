# Session state — Bot Warfare on Tekno (handoff)

## Works live (verified)
* `addtestclient()` -> real CS_ACTIVE slot; Bot Warfare input path (botaction/botmovement/botangles/botstop via the
  `setrank` method-slot dispatcher in `botcmd.c` + `_bw_adapter.gsc`); `SV_BotUsercmd` builds the usercmd.
* `mb.gsc` entry (smoke build) -> `Server started`, bot moves/shoots.

## Current line of attack: load the real mod (4 files, compiled with gsc-tool, no stubs)
Sources: `C:\Users\evgen\AppData\Local\Temp\bw4\maps\mp\bots\{_bot_utility,_bot_internal,_bot_script,_bot}.gsc`
(stock `_utility` calls qualified, BW files include each other, `random(<non-literal>)` -> `_utility::random`).
Compiled `.gscbin` in `bw4\compiled\iw5\`; deployed to `<game>\custom_scripts\maps\mp\bots\`; `_preload.txt` =
`_bot_utility, _bot_internal, _bot_script, _bot`. Preload triggers on the first `maps/mp/gametypes/*` fetch.

### Engine facts (Ghidra + cdb, all on the patched exe)
* Linker = walker `FUN_004DE8D0`; per-opcode table at `0x4DEBBC` (byte per opcode-2) -> 13 cases (`0x4DEB88` jump table):
  case 3 (`0x0A`,`0x37`): reads ONE string entry from the stack; case 5 (`0x28/29/2A`): far call, reads SCRIPT then FUNC;
  case 6 (`0x2B..2E`): same, 4-byte operand; case 9 (`0x55`): N strings; case 10: `GetFarFunction`, ONE entry.
* Entry = bare `u16` (<= 0x826A = slot -> `"%d"` -> `SL_FindString`; > 0x826A = already an engine id) or `u16 0 + "name\0"`.
* Script slots AGREE with gsc-tool (`366 -> 7` = _utility); FUNC slots do NOT (`2271` for `_utility::array_thread` misses).
* gsc-tool wraps inline names in a `80 06` header the far-call reader does not expect (read as slot 0x0680).
* `Scr_FixupFarCalls 0x4D6950` raises "unknown function" when `codeptrFix[1]==0` -> hooked in `fixupfix.c` (skip).
* Cycle-guard in `HookFindAsset` removed (it blocked legitimate required-loads of our own scripts).
* `cdb`: `C:\Users\evgen\AppData\Local\Temp\cdb\cdb.exe` (x86), attach to the server pid ~0.3 s after start,
  `-c ".logopen /t ...; \$<cmds"`; `readscriptid`/`readfnid`/`farfn(OURS)` hooks in `farlog.c` are better than cdb.

### Where it stops now
`_bot_utility` loads (227 farfn OK), `_bot_internal` loads, then `Scr_Error: '' "unknown function"`: the walker reads a
string CONSTANT (`bot_builtins`, `isjuggernaut`, `stand`) as a SCRIPT entry -> stack cursor desynced.
`pack_gsc.py` lockstep (`stack_ops_from_disasm`) counts `GetString`, `Eval*FieldVariable`, `ScriptFar*`, `GetFarFunction`.

### Next (Advisor)
1. Hook linker case 3 entry (`0x4DEAED`, prologue `LEA EDI,[ESP+0x10]; CALL …`) and log stack cursor before/after +
   the bytes consumed -> see exactly which entry is eaten where; compare with the disasm order. One iteration.
2. Decide per opcode whether gsc-tool puts the field name in STACK (`0x37`, case 3) or CODE (`0x38`, case 7, 12 bytes).

## Deploy loop
`tools\gsc_hook\build_d3d9.bat` -> taskkill iw5mp_server.exe + TeknoMW3_Server_Launcher.exe -> sleep 4 -> copy d3d9.dll
(check `DLL_OK`!) -> delete gsc_hook.log -> `Start-Process run_server.cmd` -> sleep 25-30 -> grep gsc_hook.log.
