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
HANDLE g_log = INVALID_HANDLE_VALUE;   // single definition shared by both TUs

extern void InstallFarFixupBridge(void);
extern int InstallAddTestClientHook(void);
extern void InstallMemDiag(void);
extern void InstallCrashCatch(void);
extern void InstallBotCmd(void);
extern void DumpStringList(void);
extern void DumpStringListLate(void);
extern void InstallConLog(void);
extern void InstallStockDump(void);
extern void InstallSlFnFix(void);
extern void InstallFarLog(void);
extern void InstallComErrorLog(void);
extern void InstallScrErrorLog(void);
extern void InstallSysErrorLog(void);
extern void InstallNameToIdLog(void);
extern void InstallReadScriptIdLog(void);
extern void InstallReadFnIdLog(void);
extern void InstallFixupFix(void);
extern void InstallVmErrorLog(void);
extern void InstallLongjmpLog(void);
extern void DumpBuiltinTable(void);
extern void InstallCase3Log(void);
extern void InstallCanonLog(void);
extern void InstallStackDump(void);
extern void InstallExitLog(void);
extern void InstallSlFnLog(void);
extern void InstallFarFnLog(void);
extern void InstallFarFnLog(void);
extern void InstallReqLog(void);
extern void InstallReqLog2(void);
extern void InstallErrLog(void);
extern void ConLog_Enable(int on);
extern void InstallSlFnLog(void);
extern void InstallFarFnLog(void);
extern void InstallFarFnLog(void);
extern void InstallReqLog(void);
extern void InstallReqLog2(void);
extern void InstallErrLog(void);
extern void ConLog_Enable(int on);
extern void InstallSpawnWatch(void);


typedef void* (WINAPI *D3D9CreateFn)(UINT);

// hotload.cpp is not linked in OUR build, so token-id -> path resolution uses a small static
// table instead of the gsc-tool token database. The engine fetches stock scripts by DECIMAL
// token id (e.g. "29" = maps/mp/gametypes/_tweakables, the TeknoGSC entry point); without the
// translation the stock script is served and our entry chain never runs.
int HotTokenName(unsigned long id, char* out, int outLen)
{
    static const struct { unsigned long id; const char* path; } kStockScripts[] = {
        { 29,   "maps/mp/gametypes/_tweakables" },   // the TeknoGSC entry point (loaded every map)
        { 987,  "maps/mp/gametypes/_globallogic" },
        { 943,  "maps/mp/gametypes/_callbacksetup" },
        { 366,  "maps/mp/_utility" },
    };
    for (int i = 0; i < (int)(sizeof(kStockScripts) / sizeof(kStockScripts[0])); i++)
    {
        if (kStockScripts[i].id == id)
        {
            int n = _snprintf(out, outLen - 1, "%s", kStockScripts[i].path);
            out[outLen - 1] = 0;
            return n > 0 ? n : 0;
        }
    }
    return 0;
}

DWORD g_lastRawLen = 0;
static HMODULE g_realD3d9 = NULL;

static DWORD WINAPI HookTeknoThread(LPVOID param)
{
    for (int i = 0; i < 600; i++)   // up to ~60s after process start
    {
        HMODULE m = GetModuleHandleA("TeknoMW3S.dll");
        // The engine fills the GSC builtin table during startup (FUN_004A2DA0), i.e. AFTER
        // DllMain; keep re-asserting our handler for a while in case the table is rebuilt.
        if (m) { int r = InstallAddTestClientHook(); Log("addtestclient: slot -> %p (pass 1)", (void*)(ULONG_PTR)r); InstallBotCmd(); }
        for (int k = 0; k < 50; k++) { Sleep(200); InstallAddTestClientHook(); InstallBotCmd(); }
        for (int k = 0; k < 600; k++) { Sleep(1000); InstallAddTestClientHook(); if (k == 25) DumpStringListLate(); if (k == 3) DumpBuiltinTable(); }   // keep slots asserted for ~10 min   // table is full by now (10s after TeknoMW3S.dll appeared)
        break;
        Sleep(100);
    }
    if (!GetModuleHandleA("TeknoMW3S.dll")) Log("tekno: TeknoMW3S.dll never appeared in this process");
    return 0;
}

static D3D9CreateFn g_realCreate = NULL;

// The hook needs no log path from the outside when it is this early; use a
// fixed file next to the executable.
void InstallEntryHook(void);
void InstallObjDump(int enabled);
static int g_slotDump = 0;
// TeknoGSC entry hook: installed once the engine is up. The hook site runs at every map load
// (server frame init), so the first one to go through it is the next map / map_restart.
static DWORD WINAPI SlotDumpThread(LPVOID p)
{
    (void)p; Sleep(15000);   // after "Server started": every stock header is valid by then
    SlotDump(1); return 0;
}

static void EarlyInstall(void)
{
    g_heap = GetProcessHeap();
    InitializeCriticalSection(&g_lock);

    char exeDir[MAX_PATH]; GetModuleFileNameA(NULL, exeDir, MAX_PATH);
    char* slash = strrchr(exeDir, '\\'); if (slash) *slash = 0;
    _snprintf(g_root, MAX_PATH - 1, "%s\\custom_scripts", exeDir);
    _snprintf(g_stockDir, MAX_PATH - 1, "%s\\stock", g_root);   // stock .gscbin for #include
    _snprintf(g_cacheDir, MAX_PATH - 1, "%s\\.cache", g_root);   // compiled pairs (gsc_cache dvar)
    CreateDirectoryA(g_cacheDir, NULL);
    // OUR build: no embedded compiler (hotload.cpp/xsk-gsc are NOT linked). Sources are
    // compiled OFFLINE with tools\gsc-tool\gsc-tool.exe + pack_gsc.py into .cache pairs;
    // g_hotCompile stays NULL so TryHotCompile no-ops and the loader serves the cache as-is.
    g_hotCompile = NULL;
    {   // gsc_slotdump 1: print the stock slot of every gametype once the engine can answer (read-only)
        char cfg[MAX_PATH]; _snprintf(cfg, sizeof(cfg) - 1, "%s\\admin\\Server.cfg", exeDir);
        HANDLE hc = CreateFileA(cfg, GENERIC_READ, FILE_SHARE_READ, NULL, OPEN_EXISTING, 0, NULL);
        if (hc != INVALID_HANDLE_VALUE) { char b[8192]; DWORD n = 0; ReadFile(hc, b, sizeof(b) - 1, &n, NULL); CloseHandle(hc); b[n] = 0;
            if (strstr(b, "gsc_slotdump") && strstr(strstr(b, "gsc_slotdump"), "1")) g_slotDump = 1; }
    }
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
    // ReadyHook now only answers for brand-new assets (g_readyIsNew); stock overrides
    // keep the engine's own ready-state, so this detour is safe to install early.
    if (readySite[0] == 0xE8 && (readySite + 5 + *(LONG*)(readySite + 1)) == readyFn) {
        g_origReady = (AssetLoadingFn)readyFn;
        WriteJump(readySite, (void*)ReadyHook);
        Log("ready-hook: site %p -> %p", readySite, ReadyHook);
    }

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
    InstallLoadScriptHook(base, preferred);
    InstallEntryHook();   // TeknoGSC: the server-frame init site, before any map load can reach it
    InstallCrashCatch();
    InstallConLog(); ConLog_Enable(1); /* InstallFarLog: superseded by FarFixupBridge on the same address */ InstallComErrorLog(); InstallScrErrorLog(); InstallSysErrorLog(); InstallFixupFix(); InstallBotCmd(); InstallExitLog();
    InstallFarLog();           // far-call resolve logging (stock bases are NEAR our blocks - no bridge needed)
    if (GetEnvironmentVariableA("GSC_HOOK_DUMP", NULL, 0) > 0) { InstallStockDump(); }
    InstallMemDiag();   // TEMP: catch the bad memcpy
    // (diagnostic detours on SV_ClientBegin/SV_ClientEnterWorld removed - they altered the
    // engine's frame path and crashed real clients): why bot slots never activate
    // TeknoMW3S.dll loads after us; poll for it briefly and hook GI_AddTestClient.
    CreateThread(NULL, 0, HookTeknoThread, NULL, 0, NULL);
    WriteJump(callSite, (void*)HookFindAsset);
    Log("early: hooks installed (find %p, ready %p, root=%s)", callSite, readySite, g_root);
    if (g_slotDump) CreateThread(NULL, 0, SlotDumpThread, NULL, 0, NULL);
    InstallObjDump(strstr(GetCommandLineA(), "-gsc_objdump") != NULL || GetEnvironmentVariableA("GSC_OBJDUMP", NULL, 0) > 0);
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
        // Only the dedicated server gets the detours. The game client (iw5mp.exe) shares
        // the folder and also loads this proxy for its d3d9 import; for it we must stay
        // a pure pass-through, otherwise the server-specific call sites are garbage.
        char exeName[MAX_PATH]; GetModuleFileNameA(NULL, exeName, MAX_PATH);
        char* leaf = strrchr(exeName, '\\'); leaf = leaf ? leaf + 1 : exeName;
        if (_stricmp(leaf, "iw5mp_server.exe") == 0)
            EarlyInstall();
    }
    if (reason == DLL_PROCESS_DETACH && g_log != INVALID_HANDLE_VALUE) { CloseHandle(g_log); g_log = INVALID_HANDLE_VALUE; }
    return TRUE;
}
