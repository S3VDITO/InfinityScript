# GSC Loader for TeknoMW3 (InfinityScript)

Loads **custom compiled GSC scripts** into the IW5 script VM. Any stock script can
be overridden by dropping a compiled copy under `custom_scripts/<engine-name>`.

## Status: WORKING (verified on a live TeknoMW3 2.8.1.3 server)

A custom `maps/mp/gametypes/dm.gsc` with `givekillstreak()` on spawn was compiled
with gsc-tool, loaded through the loader and executed by the engine: players
receive UAV / Predator / Airstrike on spawn.

## Deploy

```
<server>\d3d9.dll                                        (early-load proxy, see below)
<server>\custom_scripts\maps\mp\gametypes\dm             (stack map)
<server>\custom_scripts\maps\mp\gametypes\dm.code        (bytecode)
```

`gsc_hook.log` next to the exe lists every script fetch and every override.

## Workflow

1. Write / edit `foo.gsc` (start from a decompile of the stock script).
2. `gsc-tool.exe -m comp -g iw5 -s pc -w <custom_scripts> foo.gsc`  -> `compiled/iw5/foo.gscbin`
3. `python tools\gsc_hook\pack_gsc.py compiled\iw5\foo.gscbin maps\mp\gametypes\foo`
4. Restart the server.

Both files must fit the stock slots (stack <= stock stack, code <= stock code);
the log prints `stock len=... len2=...` and refuses otherwise.

## Architecture

`iw5mp_server.exe` imports `Direct3DCreate9` from `d3d9.dll` (never called in
dedicated mode). Placing our `d3d9.dll` next to the exe makes Windows load it
**before the engine's entry point** - the only moment that precedes the first
script load. Mono (and InfinityScript) only starts after the first map, so a
C#-side hook is always too late, and a managed reverse-P/Invoke stub is unsafe
anyway (the engine's VM thread is not attached to the Mono domain -> msvcrt AV).
The hot path is 100% native C.

Three call sites inside the engine's script deserializer (`0x4DE8D0`) are detoured:

| Call site | Engine function | Role |
|-----------|-----------------|------|
| `0x4DE8DE` | `DB_FindXAssetHeader` (0x455860) | asset lookup; parks an override if `custom_scripts\<name>` exists |
| `0x4DE92B` | `DB_ReadRawFile` (0x4589D0) | produces the stack map; we overwrite the destination with ours, then patch the bytecode in place |

Asset header layout (observed live): `+0 SL id`, `+4 compressed stack len`,
`+8 stack len (ReadRaw reads len2+1)`, `+0xC code len`, `+0x10 asset base`,
`+0x14 end of compressed stack = bytecode start (leading OP_End marker)`.
The VM executes the bytecode straight from that region; the engine owns the
header at all times. Addresses are absolute VAs - the image has no relocation
table (base 0x400000). Opcode table matches gsc-tool's `iw5_pc` (verified from
the VM jump table at 0x4E1134).

## Build (MSVC x86)

```
native\gsc_hook\build_d3d9.bat     -> d3d9.dll     (production)
native\gsc_hook\build.bat          -> gsc_hook.dll (late fallback used by GscLoader.Install)
```
