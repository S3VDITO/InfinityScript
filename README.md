# InfinityScript for IW5 / TeknoMW3

Enhanced version of InfinityScript — a C# server-side scripting framework for Call of Duty: Modern Warfare 3 (TeknoMW3, game version 1.4.382).

Scripts are managed .NET assemblies (`scripts/*.auto.dll`); each one subclasses `BaseScript` and overrides the `On*` event hooks. The whole game loop runs on a single thread — timers, notifies and event dispatch all execute there.

## ScriptArray (new in v1.7.0)

Read-only view of GSC arrays and structs. Wraps a live engine VM object by its variable id and walks the engine's variable tables directly on the game thread — or holds values produced on the C# side (managed mode).

```csharp
// Any builtin / entity call / field that returns a GSC array now comes back as a ScriptArray:
ScriptArray trace = GSCFunctions.BulletTrace(from, to, false, Entity.Level);
Parameter hitPos = trace["position"];          // string / int / entity keys all work
Vector3 position = hitPos.As<Vector3>();
Log.Info(trace.Count + " fields: " + trace);   // struct(6) { position = ..., normal = ..., ... }

// Managed arrays (C#-produced):
ScriptArray tokens = GSCFunctions.StrTok("alpha beta gamma", " ");   // Count == 3
ScriptArray keys   = GSCFunctions.GetArrayKeys(tokens);              // 0, 1, 2

// GetArrayKeys / GetFirstArrayKey / GetNextArrayKey / StrTok / BulletTrace /
// GetNoteTrackTimes / CanPlayerPlaceSentry / CanPlayerPlaceTank / AveragePoint /
// AverageNormal / GetWeaponHideTags are implemented and ScriptArray-typed.
```

Notes:

* Engine layouts (object/child tables, child pools, key encodings, canonical strings) were verified by rizin disassembly of `iw5mp_server.exe` 1.4.382.
* Return values are snapshotted automatically — the engine frees temp return objects when the return stack is cleaned.
* Arrays are read-only: `PushValue` throws `NotSupportedException`. `VariableType.Array = 7` is a synthetic C#-side marker.
* `Entity.GetGscField("name")` / `HasGscField("name")` read the GSC script fields set on an entity by GSC code — verified live (239 fields decoded from a test bot; nested arrays walk correctly). Write access to GSC fields is not implemented yet (arrays are read-only in this build).
* Reading an entity's VM variable goes through the engine's own `GetVariableForEntref` — never a stale cache, and the variable is created on first access exactly like a stock GSC access does.
* Null / untyped call arguments push the GSC `undefined` value — every argument keeps its positional slot in builtin calls and notifies.
* `Function.CallRaw` is exception-safe: a failed call resets the entref and cleans the engine stack.
* Dump diagnostics on `ScriptArray`: `DumpEntityFields(entity)` / `DumpVarFields(varId)` (kinds, keys, values) and `LastStackDiagnostic`.

## What modified / added

* ScriptArray (see above)
* `Endon` function added, `WaitTill`s can return parameters
* `GetEntArray` and `SortByDistance` can return arrays (not via in-game functions)
* `ControlsLinkTo` fix
* `GetField(fieldID, parameter)` is static and callable outside the IS library
* Removed `OnNotify` — notify handling only via coroutines (`WaitTill`s)
* GSCFunctions: typed C# wrappers over all 850+ GSC builtins

## Architecture

```
your script (.auto.dll)          BaseScript subclass, event hooks
        │
        ▼
SHManager  ──── engine event pump: OnSay cascade, damage/kill events,
   │             connect/disconnect, server commands
   ▼
Notifiable / ThreadScript ──── global timers + notify queue (one pass
   │                            per frame), coroutine-style WaitTill
   ▼
Entity / HudElem ──── cached wrappers over engine entities and HUD
   │                   elements (VM field ids are engine constants)
   ▼
ScriptArray ──── read-only GSC array/struct views (VM table walk)
   │
   ▼
GSCFunctions (partial, per-category files) ──── typed C# wrappers over
   │                                            all 850+ GSC built-ins
   ▼
Function ──── script-stack protocol: reverse argument push, call,
   │          typed result read, stack cleanup
   ▼
GameInterface ──── the only native boundary: DllImport("TeknoMW3S.dll",
                   EntryPoint="GI_*") and CLR InternalCall registrations
```

## Building

`build-mono.cmd [server-folder]` compiles `InfinityScript.dll` against the server's bundled Mono (2.10.9, 4.0 profile) with Roslyn (`tools\roslyn311`) — output: `tools\bin\mono\InfinityScript.dll`. Copy it into the server folder root.

Script projects compile the same way:

| Command | Output |
|---|---|
| `build-mono.cmd` | `InfinityScript.dll` (the library) |
| `build-istest.cmd` | `ISTest.dll` — connect/field smoke test |
| `build-botsspawn.cmd` | `BotsSpawn.dll` — auto team/class join for test-client bots |
| `build-scriptarraytest.cmd` | `ScriptArrayTest.dll` — ScriptArray API smoke test |
| `build-remotemortartest.cmd` | `RemoteMortarTest.dll` — playable remote mortar killstreak (`!mortar` / `!end`) |

Deploy library → server root, script dlls → `scripts/`, then start the server.

## Compatibility rules for contributors

* **Public API is frozen.** Third-party `.auto.dll` scripts link against `Entity`, `HudElem`, `BaseScript`, `GSCFunctions`, `Parameter`, `Notifiable`, `ThreadScript`, `ScriptArray` — do not rename or re-sign public members. Documented exceptions exist (ScriptArray-typed GSCFunctions stubs, see git history).
* **Engine contracts are frozen.** `GameInterface` entry points, `ScriptNames.FunctionList` opcode values, VM field ids (Entity 0–13 / 24576+, HudElem 0–21), raw client-struct offsets, enum values, and the reverse argument-push order.
* Target stays .NET Framework 4.0 (the patched CLR host loads this assembly); stick to C# 7.3-level features without extra NuGet dependencies.

## Credits

* 4D1 Developers — InfinityScript
* Slvr11 — Coroutines and GSCFunctions class
* NTAuthority — the original MW3 scripting groundwork
