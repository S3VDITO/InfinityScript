# Bot Warfare port for TeknoMW3 (status)

Source: https://github.com/ineedbots/iw5_bot_warfare (Plutonium IW5, GSC).

## What works (verified live)
* `addtestclient()` creates a real test-client slot (CS_ACTIVE, gentity in use, team selected).
* Plutonium bot-input builtins are routed through the stock METHOD builtin `setrank`
  (slot 364, emptied by Tekno) by `native/gsc_hook/botcmd.c` + `_bw_adapter.gsc`:
  `self setrank("botaction", "+attack")` == `self botaction("+attack")`; same for
  `botstop`, `botmovement(f, r)`, `botangles(p, y, r)`, `botremoteangles`, `botmeleeparams`,
  `botisclientvisible`. Function form (`printconsole`) uses the emptied `setarchive` slot (333).
  `SV_BotUsercmd` (0x4EC5F0) builds the frame's usercmd from that block instead of the random
  test-client input. Verified: `botaction -> botmovement -> botstop` reach the dispatcher.
* `mb.gsc` (pulled on demand from `dm::init() -> maps\mp\bots\mb::init()`) is the entry point.
* `conlog.c` mirrors the console into `gsc_hook.log`; `crashcatch.c` logs eip/regs/stack on AV.

## What does not work yet: loading the full mod (20k lines, 570 far calls into stock scripts)
`_bot.merged.gsc` = the four mod files merged into one (cross-file `::` calls made local,
duplicate names suffixed `_Bu`/`_Bi`/`_Bs`, stock `_utility` calls qualified). It compiles
with gsc-tool but the engine aborts the map load with `Com_Error("unknown function")` while
linking it. Scripts without far calls into stock load fine (probed up to 42 KB of code).

Root cause (Ghidra, all addresses on the patched exe, no relocation):
* Tekno's linker resolves a far call `maps\x::y` at link time in the walker `FUN_004DE8D0`
  (`case 0x28/0x29/0x2A/0x65`): `FUN_004DE840` reads the SCRIPT id, `FUN_004DE7E0` the
  FUNCTION id, as a `u16` each from the script's stack (cursor `DAT_01f3bb78`, base
  `DAT_01f3e3f8`); `0` means "inline `name\0` follows". The pair is then resolved by
  `FUN_004D6800 -> Scr_GetFunction 0x4D8910(scriptId, funcId)`; a miss is fatal.
* Those ids are NOT string hashes: a nonzero `u16` is turned into the string `"%d"` and looked
  up with `SL_FindString` (`FUN_004D7D70`), so the id is whatever the stock FastFile's string
  list assigned when the stock scripts were loaded (`_utility` = 366, `anglestoforward` = 443
  in `dm`'s stack: `6e 01 bb 01`). Stock stacks carry ids only, never names.
* gsc-tool (`-m comp -g iw5 -s pc`) writes ids from ITS OWN canonical table (`_utility` = 1664,
  `anglestoforward` = 366 in the `_t5` probe) -> the engine reads garbage -> unknown function.
  The inline form (`0 + name`) is accepted by the engine but canonicalised through
  `FUN_004D6DA0` (runtime user-string table), which never matches the stock FastFile ids either.
* Verified pair order is (FUNCTION, SCRIPT): after flipping it the script lookup became
  `fetch maps/mp/_utility` instead of `fetch anglestoforward`.
* `pack_gsc.py` has the rewrite behind `PACK_GSC_FIX_FAR=1` (off by default; it was needed to
  prove the order but does not fix the ids).

What was tried and is NOT the fix: decoding the stack entry bytes (`80 06`, `00 00`, `0x21`,
`0x33` are type/offset fields read by code offset, not a sequential list), hooking
`FUN_004DE7E0` to canonicalise inline names through a different table, dumping
`DAT_01BF84CC` (that is the runtime user-string table, 192-134 entries, no stock names) and
`DAT_01CBB980` (hash buckets, not strings).

## Next steps (in order)
1. Get the stock FastFile string list / script stacks with ids. Either
   a) OpenAssetTools `Unlinker zone/english/common_mp.ff` (dumps rawfiles + the string list), or
   b) dump from the live process at the right moment: the stock stacks are NOT streamed
      through `DB_ReadRawFile 0x4589D0` for most scripts (only ~260 files, max 1 KB, no
      function names) - they are already mapped from the FF; hook `FUN_004DE8D0`'s caller
      (`Scr_LoadScriptFromFile 0x4D6B10`, param_2 = stack buffer, `FUN_004D8910`-style lookup
      for its length) and copy the whole buffer after the walker returns.
2. With the `name -> id` map, `pack_gsc.py` rewrites gsc-tool's `(func, script)` pairs to the
   engine's ids (the code path already exists, just feed it real numbers instead of hashes).
3. Then `_bot.merged.gsc` links; wire `mb.gsc` back to `maps\mp\bots\_bot::init()`.

## Engine facts worth keeping
* plain builtin calls index `[0x1BF84E4 + id*4]`; method calls `[0x1BD8BF8 + (0x8000|id)*4]`
  (same address); `self` = the VM stack slot after the explicit params (class `0x15` = entity).
* `Scr_AddEntity 0x4DE360` needs `numParams` (`0x1F3E418`) cleared before pushing.
* The engine rebuilds the builtin table on every FastFile load: slots are re-asserted.
* Preload list limit raised 16 -> 64; NEW-asset cache so `::`-refs to already-loaded
  brand-new scripts resolve; in-flight load guard.
* `GSC_HOOK_DUMP=1` enables the experimental stock/SL dumpers (`stockdump.c`, `DumpStringList`).
