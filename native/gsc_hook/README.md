# GSC Loader for TeknoMW3 (InfinityScript)

Loads **custom compiled GSC scripts** into the IW5 script VM from
`custom_scripts/<engine-name>` (no extension), overriding stock scripts.

## Why a d3d9 proxy

`iw5mp_server.exe` imports `Direct3DCreate9` from `d3d9.dll` (never called in
dedicated mode). Placing our `d3d9.dll` next to the exe makes Windows load it
**before the engine's entry point** - the only moment that precedes the first
script load. Mono (and InfinityScript) only starts after the first map, so a
C#-side hook is always too late for the initial scripts.

A managed reverse-P/Invoke stub is also unsafe here: the engine's script-VM
thread is not attached to the Mono domain, so calling into managed code from
the detour crashes in msvcrt. The hot path is 100% native C.

## How it works (3 detours inside the engine's script deserializer)

| Call site | Engine function | Role |
|-----------|-----------------|------|
| `0x4DE8DE` | `DB_FindXAssetHeader` (0x455860) | asset lookup; we park an override blob if `custom_scripts\<name>` exists |
| `0x4DE92B` | `DB_ReadRawFile` (0x4589D0) | byte producer; we overwrite its destination with the parked blob |
| `0x4DE8E8` | `DB_AssetReady` (0x455A40) | only used by the late-bound path; the proxy leaves it alone |

The engine owns the asset header at all times (we never allocate or free one).
Addresses are absolute VAs - the image has no relocation table (base 0x400000).

## Override format

`custom_scripts/maps/mp/gametypes/dm` = **raw IW5 script bytecode**, exactly what
`DB_ReadRawFile` delivers: the first DWORD is a size, then imports, then the
string pool and code. Verified: the stock `dm` blob (966 bytes, extracted via
the `orig_dump/` debug dump) round-trips and the server runs all 272 scripts.

**Not** the gsc-tool `.gscbin` container and **not** zlib - the fastfile is
zlib-compressed on disk, but `DB_ReadRawFile` hands the engine *decompressed*
bytes.

### Compiler caveat (open)

`gsc-tool` (xensik) targets Plutonium's IW5 bytecode, which carries a stack
map and different local-variable bookkeeping. Its output deserializes but dies
with `unknown function` at the first call. A Tekno-compatible compiler is the
missing piece (candidates: zonetool's `.cgsc` + `.cgsc.stack` pipeline, or a
patch of gsc-tool's iw5_pc backend to emit the stackless format).

## Build (MSVC x86)

```
tools\gsc_hook\build_d3d9.bat        -> d3d9.dll   (early proxy, production)
tools\gsc_hook\build.bat             -> gsc_hook.dll (late fallback via GscLoader.Install)
```

## Deploy

```
<server>\d3d9.dll
<server>\custom_scripts\maps\mp\gametypes\dm     (raw bytecode)
```

`InfinityScript.log` shows `GscLoader: d3d9 proxy present, hooks already installed`.
`gsc_hook.log` (next to the exe) lists every fetched script and every override.
