// entryhook.c - TeknoGSC universal entry point. ONE file, no overrides.
//
// The engine's server frame init FUN_0049f4d0 does, in order:
//     0049f609  CALL FUN_0049f120   load the gametype + stock scripts
//     0049f60e  CALL FUN_0049f470   load the map script (and, through it, maps/mp/_load)
//     0049f613  CALL 0x0047b700    <- HOOK SITE (5 bytes: E8 E8 C0 FD FF). Runs exactly once,
//                                   after every script is loaded and before the VM ever runs.
//     0049f618  CALL FUN_00492f30   start the VM
//
// At the hook site every script is loaded and linked, the VM has not executed a single opcode yet
// (verified live: no VM run before this site). The engine starts a GSC thread the same way every
// frame:   [0x01f17b14] = scriptId ; [0x01f17b10] = funcId ; CALL 0x004e19d0
// where scriptId / funcId are canonical string ids (0x4d8690("path") turns a script path into one).
//
// STEP 1 (this file, as committed): only observe. Log the hook state, call the original, return.
// Nothing else is touched, so this proves the 5-byte patch is safe on its own.
#include "hook_core.h"

#define HOOK_SITE       0x0049F613
#define HOOK_ORIG_TARGET 0x0047B700
#define VM_SCRIPT_ID    ((volatile long*)0x01F17B14)
#define VM_FUNC_ID      ((volatile long*)0x01F17B10)
#define VM_DEPTH        ((volatile long*)0x01F3BB7C)
#define VM_CODE_CURSOR  ((volatile long*)0x01F3E3DC)

typedef void (__cdecl *OrigFn)(void);
static OrigFn g_entryOrig = NULL;
static volatile LONG g_entryHits = 0;

static void __cdecl EntryHook(void)
{
    LONG hit = InterlockedIncrement(&g_entryHits);
    Log("entryhook: hit %ld (script=%ld func=%ld depth=%ld cursor=%08lX)", hit, *VM_SCRIPT_ID, *VM_FUNC_ID, *VM_DEPTH, *VM_CODE_CURSOR);

    // STEP 2: can we already resolve a script name to its id? 0x4d8690(name) only reads tables.
    if (hit <= 2)
    {
        typedef unsigned long (__cdecl *NameToIdFn)(const char*);
        NameToIdFn nameToId = (NameToIdFn)0x004D8690;
        const char* probes[] = { "maps/mp/_tekno_entry", "start", "main", "tekno_spawn_killstreaks", "init" };
        for (int i = 0; i < 5; i++)
        {
            __try { Log("entryhook:   name->id %s = %lu", probes[i], nameToId(probes[i])); }
            __except (EXCEPTION_EXECUTE_HANDLER) { Log("entryhook:   name->id %s -> exception", probes[i]); }
        }
        // what does the engine's own thread starter see right now? and what do the VM frame values look like
        // once a frame has run (read-only peek, the same globals the frame writes before 0x4e19d0)
        Log("entryhook:   VM frame globals: script=%ld func=%ld", *VM_SCRIPT_ID, *VM_FUNC_ID);
    }
    if (g_entryOrig) g_entryOrig();
}

void InstallEntryHook(void)
{
    BYTE* site = (BYTE*)HOOK_SITE;
    if (site[0] != 0xE8 || (BYTE*)(site + 5 + *(LONG*)(site + 1)) != (BYTE*)HOOK_ORIG_TARGET)
    {
        Log("entryhook: site %p not at expected state (%02X %02X %02X %02X %02X) - not installed", site, site[0], site[1], site[2], site[3], site[4]);
        return;
    }
    g_entryOrig = (OrigFn)HOOK_ORIG_TARGET;
    DWORD op; VirtualProtect(site, 5, PAGE_EXECUTE_READWRITE, &op);
    site[0] = 0xE8;
    *(LONG*)(site + 1) = (LONG)((LONG_PTR)(void*)EntryHook - (LONG_PTR)(site + 5));
    VirtualProtect(site, 5, op, &op);
    Log("entryhook: installed at %p (orig %p)", site, g_entryOrig);
}
