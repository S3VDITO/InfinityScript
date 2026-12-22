# InfinityScript for IW5/TeknoMW3

Enhanced version of InfinityScript — a C# server-side scripting framework for Call of Duty: Modern Warfare 3 (TeknoMW3).

Scripts are managed .NET assemblies (`scripts/*.auto.dll`); each one subclasses `BaseScript` and overrides `On*` event hooks. The whole game loop runs on a single thread — timers, notifies and event dispatch all execute there.

## What modified/added

* GetEntArray and SortByDistance can returns arrays, this was not achieved through in-game functions
* Endon function added
* Fix ControlsLinkTo
* GetField(fieldID, parameter) is static method and can be called out IS library
* WaitTill's can return parameters
* Coroutine class updated, again...
* Removed OnNotify, notify handling only Coroutine(WaitTill's)
* ScriptArray added: read-only view of GSC arrays/structs — wraps a live engine VM object by variable id (kind 22/19 at 0x1CFBB00+id*8, layout verified by rizin disassembly, see native/bot_warfare/SESSION_STATE.md) or holds C#-produced values; stack values of type 1 now resolve to Entity (kind 21) or ScriptArray (kind 22/19); `VariableType.Array = 7` added as a synthetic C#-side marker
* Deliberate public-API exception to the freeze: the System.Array placeholders in GSCFunctions are now ScriptArray-typed — StrTok, GetArrayKeys, GetFirstArrayKey (now returns Parameter), GetNextArrayKey (now takes/returns Parameter), BulletTrace, GetNoteTrackTimes, CanPlayerPlaceSentry/Tank, AveragePoint, AverageNormal, GetWeaponHideTags

## Documentation
soon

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
GSCFunctions (partial, per-category files) ──── typed C# wrappers over
   │                                            all 850+ GSC built-ins
   ▼
Function ──── script-stack protocol: reverse argument push, call,
   │          typed result read, stack cleanup
   ▼
GameInterface ──── the only native boundary: DllImport("TeknoMW3S.dll",
                   EntryPoint="GI_*") and CLR InternalCall registrations
```

Compatibility rules for contributors:

* **Public API is frozen.** Third-party `.auto.dll` scripts link against `Entity`, `HudElem`, `BaseScript`, `GSCFunctions`, `Parameter`, `Notifiable`, `ThreadScript` — do not rename or re-sign public members.
* **Engine contracts are frozen.** `GameInterface` entry points, `ScriptNames.FunctionList` opcode values, VM field ids (Entity 0–13/24576+, HudElem 0–21), raw client-struct offsets, enum values, and the reverse argument-push order.
* Target stays .NET Framework 4.0 (the patched CLR host loads this assembly); stick to C# 7.3-level features without extra NuGet dependencies.
* StyleCop analyzers run with `IncludeAll Action="Error"` — the build is the style gate.

## Credits

* 4D1 Developers - InfinityScript
* Slvr11 - Coroutines and GSCFunctions class
