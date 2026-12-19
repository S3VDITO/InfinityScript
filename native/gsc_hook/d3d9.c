// d3d9.dll - early-load proxy for iw5mp_server.exe.
//
// The server imports exactly one symbol from d3d9.dll (Direct3DCreate9), and
// never calls it in dedicated mode. Windows loads this DLL before the engine's
// entry point runs, which is the only moment that precedes the first script
// load - Mono (and therefore InfinityScript) only starts after the first map.
//
// We install the scriptparsetree detour right here in DllMain, then forward
// Direct3DCreate9 to the real system d3d9.dll so nothing else changes.
//
// Build (MSVC x86):  cl /LD /O2 /DWIN32_LEAN_AND_MEAN d3d9.c hook_core.h /link kernel32.lib /OUT:d3d9.dll

#include <windows.h>
#include <stdio.h>
#include <stdarg.h>
#include "hook_core.h"

typedef void* (WINAPI *D3D9CreateFn)(UINT);

static HMODULE g_realD3d9 = NULL;
static D3D9CreateFn g_realCreate = NULL;

// The hook needs no log path from the outside when it is this early; use a
// fixed file next to the executable.
static void EarlyInstall(void)
{
    g_heap = GetProcessHeap();
    InitializeCriticalSection(&g_lock);

    char exeDir[MAX_PATH]; GetModuleFileNameA(NULL, exeDir, MAX_PATH);
    char* slash = strrchr(exeDir, '\\'); if (slash) *slash = 0;
    _snprintf(g_root, MAX_PATH - 1, "%s\\custom_scripts", exeDir);
    char logPath[MAX_PATH]; _snprintf(logPath, MAX_PATH - 1, "%s\\gsc_hook.log", exeDir);
    g_log = CreateFileA(logPath, FILE_APPEND_DATA, FILE_SHARE_READ, NULL, OPEN_ALWAYS, 0, NULL);

    // Install is defined in gsc_hook.c; to keep this proxy self-contained we
    // re-implement the (identical) two detours here.
    BYTE* base = (BYTE*)GetModuleHandleA(NULL);
    LONG_PTR preferred = 0x400000;
    BYTE* callSite = base + (0x4DE8DE - preferred);
    BYTE* origFn   = base + (0x455860 - preferred);
    BYTE* readySite = base + (0x4DE8E8 - preferred);
    BYTE* readyFn   = base + (0x455A40 - preferred);

    if (callSite[0] != 0xE8 || (callSite + 5 + *(LONG*)(callSite + 1)) != origFn) {
        Log("early: find call site not at expected state"); return;
    }
    g_orig = (FindAssetFn)origFn;
    // No ReadyHook here: with the detour installed before the first load, the
    // engine allocates the asset itself and we patch it in place afterwards, so
    // the engine's own ready-state bookkeeping stays untouched. (The late-bound
    // gsc_hook.dll path needed ReadyHook only because it ran after the fact.)
    (void)readySite; (void)readyFn;

    // Third detour: DB_ReadRawFile, called right after the lookup with the engine's
    // rawfile struct. This is where the script bytes are actually produced, so this
    // is where the override is delivered (the header itself stays engine-owned).
    BYTE* readSite = base + (0x4DE92B - preferred);
    BYTE* readFn   = base + (0x4589D0 - preferred);
    if (readSite[0] == 0xE8 && (readSite + 5 + *(LONG*)(readSite + 1)) == readFn) {
        g_origReadRaw = (ReadRawFileFn)readFn;
        WriteJump(readSite, (void*)ReadRawFileHook);
        Log("read-hook: site %p -> %p", readSite, ReadRawFileHook);
    } else {
        Log("read-hook: site not at expected state (%02X)", readSite[0]);
    }
    WriteJump(callSite, (void*)HookFindAsset);
    Log("early: hooks installed (find %p, ready %p, root=%s)", callSite, readySite, g_root);
}

__declspec(dllexport) void* WINAPI Direct3DCreate9(UINT sdkVersion)
{
    if (!g_realD3d9) {
        char sysPath[MAX_PATH];
        GetSystemDirectoryA(sysPath, MAX_PATH);
        strcat(sysPath, "\\d3d9.dll");
        g_realD3d9 = LoadLibraryA(sysPath);
        if (g_realD3d9) g_realCreate = (D3D9CreateFn)GetProcAddress(g_realD3d9, "Direct3DCreate9");
    }
    return g_realCreate ? g_realCreate(sdkVersion) : NULL;
}

BOOL APIENTRY DllMain(HMODULE h, DWORD reason, LPVOID r)
{
    if (reason == DLL_PROCESS_ATTACH) {
        DisableThreadLibraryCalls(h);
        EarlyInstall();
    }
    if (reason == DLL_PROCESS_DETACH && g_log != INVALID_HANDLE_VALUE) { CloseHandle(g_log); g_log = INVALID_HANDLE_VALUE; }
    return TRUE;
}
