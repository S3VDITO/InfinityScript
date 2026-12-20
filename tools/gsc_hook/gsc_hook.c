// gsc_hook.dll - native detour for IW5's DB_FindXAssetHeader (scriptparsetree).
//
// Why native: TeknoMW3 runs InfinityScript on Mono 2.10.9. A managed reverse
// P/Invoke stub called from the engine's script-VM thread crashes in msvcrt
// (thread is not attached to the Mono domain). So the hot path stays 100%
// native; C# only drops compiled .gsc blobs into a folder before map load.
//
// Hook: the script loader at iw5mp_server.exe+0xDE8D0 calls
//   DB_FindXAssetHeader(0x27, "name.gsc", 1)
// at 0x4DE8DE (E8 rel32). We retarget that call to our own cdecl function,
// which serves a blob from custom_scripts\<name> if present and otherwise
// forwards to the original.
//
// Build (MSVC):  cl /LD /O2 /Gz- gsc_hook.c /link kernel32.lib
//   (Gz- = cdecl default; our hook is explicitly __cdecl anyway)

#include <windows.h>
#include "hook_core.h"

__declspec(dllexport) int __cdecl Install(const char* scriptsRoot, const char* logPath)
{
    g_heap = GetProcessHeap();
    InitializeCriticalSection(&g_lock);
    if (scriptsRoot && *scriptsRoot) strncpy(g_root, scriptsRoot, MAX_PATH - 1);
    if (logPath && *logPath) g_log = CreateFileA(logPath, FILE_APPEND_DATA, FILE_SHARE_READ, NULL, OPEN_ALWAYS, 0, NULL);

    HMODULE exe = GetModuleHandleA("iw5mp_server.exe");
    if (!exe) { Log("no iw5mp_server.exe"); return 0; }
    BYTE* base = (BYTE*)exe;

    // The image is not relocated (no .reloc); still use the real base to be safe.
    LONG_PTR imageBase = (LONG_PTR)base;
    LONG_PTR preferred = 0x400000;
    BYTE* callSite = base + (0x4DE8DE - preferred);
    BYTE* origFn   = base + (0x455860 - preferred);

    if (callSite[0] != 0xE8) { Log("unexpected byte at call site %02X", callSite[0]); return 0; }
    LONG rel = *(LONG*)(callSite + 1);
    BYTE* target = callSite + 5 + rel;
    if (target == (BYTE*)HookFindAsset)
    {
        // Re-entered on map_restart: the hooks are still in place, but the
        // "ready" key from the previous map is stale - drop it.
        EnterCriticalSection(&g_lock); g_readyName[0] = 0; LeaveCriticalSection(&g_lock);
        Log("already installed (hits=%ld served=%ld), ready-key reset", g_hits, g_served);
        return 1;
    }
    if (target != origFn) { Log("call site target mismatch: %p != %p", target, origFn); return 0; }

    g_orig = (FindAssetFn)origFn;

    // Second detour: the loader's AssetReady probe right after the lookup. For our
    // served assets it must return "already in memory" so the loader takes the
    // pointer shape (+0x10 = blob ptr) instead of going through DB_ReadRawFile.
    BYTE* readySite = base + (0x4DE8E8 - preferred);
    BYTE* readyFn   = base + (0x455A40 - preferred);
    if (readySite[0] == 0xE8 && (readySite + 5 + *(LONG*)(readySite + 1)) == readyFn)
    {
        g_origReady = (AssetReadyFn)readyFn;
        WriteJump(readySite, (void*)ReadyHook);
        Log("ready-hook: site %p -> %p", readySite, ReadyHook);
    }
    else
    {
        Log("ready-hook: site not at expected state (%02X)", readySite[0]);
    }

    WriteJump(callSite, (void*)HookFindAsset);
    Log("installed: call site %p -> hook %p, orig %p, root=%s", callSite, HookFindAsset, origFn, g_root);
    return 1;
}

__declspec(dllexport) long __cdecl Hits(void)  { return g_hits; }
__declspec(dllexport) long __cdecl Served(void){ return g_served; }

BOOL APIENTRY DllMain(HMODULE h, DWORD reason, LPVOID r)
{
    if (reason == DLL_PROCESS_ATTACH) DisableThreadLibraryCalls(h);
    if (reason == DLL_PROCESS_DETACH && g_log != INVALID_HANDLE_VALUE) { CloseHandle(g_log); g_log = INVALID_HANDLE_VALUE; }
    return TRUE;
}
