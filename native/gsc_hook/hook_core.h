// hook_core.h - detours for the IW5 scriptparsetree loader (TeknoMW3 1.4.382).
//
// Engine facts (from Ghidra, iw5mp_server.exe, image base 0x400000, no relocation):
//
//   Scr_LoadScript(char*)                      0x4D7080  (cdecl int)
//     -> FUN_004d6f30(SL_id)                   0x4D6F30  lookup-or-create script record
//        -> FUN_004d6b10                       0x4D6B10  load: deserialize, then imports
//           -> FUN_004de8d0(char* name)        0x4DE8D0  deserializer
//                DB_FindXAssetHeader(0x27,n,1)  @0x4DE8DE -> 0x455860  returns SptHeader*
//                DB_AssetLoading(0x27,n)       @0x4DE8E8 -> 0x455A40  true = still streaming
//                DB_ReadRawFile(rawfile,dst,l) @0x4DE92B -> 0x4589D0  streams the stack map
//                then walks bytecode at dataEnd+1 .. dataEnd+fieldC, patching far calls
//
// Asset header (SptHeader), observed live:
//   +0  SL name id      +4 compressed stack len    +8 stack len (ReadRaw reads len2+1)
//   +0xC code len       +0x10 rawfile handle/base  +0x14 end of stack = code start (OP_End marker)
//
// Override protocol: if custom_scripts\<name> exists, Find parks the stack (and optional
// <name>.code), ReadRaw overwrites its destination with ours, and the bytecode is either
// patched in place (fits the stock slot) or placed in its own RX block (header clone).
//
// Brand-new scripts (no fastfile asset): the engine returns a placeholder (len2=0). We
// clone the header of the largest real stock asset seen so far (valid fastfile handle),
// point dataEnd at our own RX code block, and answer "not loading" in the AssetLoading
// hook so the engine streams the stack through ReadRaw (which we overwrite). Such scripts
// must be loaded BEFORE the first script that references them (see _preload.txt).

#ifndef GSC_HOOK_CORE_H
#define GSC_HOOK_CORE_H

#include <windows.h>
#include <stdio.h>
#include <stdarg.h>

typedef void* (__cdecl *FindAssetFn)(int type, int nameSL, int wait);
typedef unsigned char (__cdecl *AssetLoadingFn)(int type, const char* name);
typedef void  (__cdecl *ReadRawFileFn)(void* rawfile, void* dst, int len);
typedef int   (__cdecl *LoadScriptStubFn)(const char* name);

static FindAssetFn     g_orig        = NULL;
static AssetLoadingFn  g_origReady   = NULL;
static ReadRawFileFn   g_origReadRaw = NULL;

static HANDLE g_heap = NULL;
#ifndef GSC_HOOK_CORE_IMPL
#define GSC_HOOK_CORE_IMPL 1
extern HANDLE g_log;
#endif
static CRITICAL_SECTION g_lock;
static LONG g_hits = 0, g_served = 0;
static char  g_root[MAX_PATH] = "custom_scripts";

typedef struct SptHeader {
    unsigned int name;      // +0
    unsigned int len;       // +4  compressed stack length
    unsigned int len2;      // +8  stack length (ReadRaw reads len2+1)
    unsigned int fieldC;    // +0xC code length (bytes after the OP_End marker)
    unsigned int data;      // +0x10 rawfile handle / asset base
    unsigned int dataEnd;   // +0x14 end of stack; code marker at dataEnd, code at dataEnd+1
} SptHeader;

static char        g_readyName[128] = {0};
static volatile LONG g_readyIsNew = 0;
static BYTE*       g_pendingStack = NULL;  static DWORD g_pendingStackLen = 0;
static BYTE*       g_pendingCode  = NULL;  static DWORD g_pendingCodeLen  = 0;
static SptHeader*  g_pendingHeader = NULL;
static BOOL        g_pendingCodeOver = FALSE;
static char         g_pendingName[96] = "";     // engine name of the script being parked (for the console line)
static SptHeader*  g_templateHeader = NULL;
static const char* g_dumpName = "maps/mp/gametypes/dm";
static volatile LONG g_dumpArmed = 0;

// preload of brand-new scripts
static BYTE  g_loadScriptStub[16];
static LONG  g_preloadListLoaded = 0;
static LONG  g_preloadDone = 0;
// set once the stock maps/mp/_utility has finished loading (Scr_LoadScript for it returned); the
// Bot Warfare scripts reference stock scripts by slot number, and those slots only resolve once
// the stock script has registered its name in the engine string table.
static LONG  g_stockUtilityLoaded = 0;
static char  g_preloadList[64][96];
static int   g_preloadCount = 0;

// ---- CRT-free logging (a FILE* opened on another CRT crashes in msvcrt). ----
// Log() is called from the game thread, the VM, our keeper thread, VEH handlers and CRT exit
// paths. _vsnprintf takes CRT locks; two threads inside it plus an exit()/exception on a third
// deadlocked the whole process ("alive but dead"). Serialise every call and never let a VEH-time
// Log block: a dedicated CS with a spin count, and the formatting itself is CRT-free for the common
// case (strings/ints/hex) via a tiny formatter; %s of a possibly-bad pointer is guarded.
static CRITICAL_SECTION g_logLock; static LONG g_logLockInit = 0;
static void LogLockInit(void) { if (InterlockedCompareExchange(&g_logLockInit, 1, 0) == 0) { InitializeCriticalSectionAndSpinCount(&g_logLock, 4000); g_logLockInit = 2; } else { while (g_logLockInit != 2) Sleep(0); } }
static void LogRaw(const char* s, int n) { if (g_log == INVALID_HANDLE_VALUE) return; DWORD written; SetFilePointer(g_log, 0, NULL, FILE_END); WriteFile(g_log, s, n, &written, NULL); }
void ConPrint(const char* fmt, ...);   // conlog.c: print into the server console

static void Log(const char* fmt, ...)
{
    if (g_log == INVALID_HANDLE_VALUE) return;
    LogLockInit();
    char buf[640]; int n = 0;
    if (TryEnterCriticalSection(&g_logLock))
    {
        va_list ap; va_start(ap, fmt);
        n = _vsnprintf(buf, sizeof(buf) - 2, fmt, ap);
        va_end(ap);
        LeaveCriticalSection(&g_logLock);
        if (n < 0) n = 0; if (n > (int)sizeof(buf) - 2) n = sizeof(buf) - 2;
    }
    else
    {
        // busy (another thread is formatting, or we are on an exception/exit path): copy fmt raw
        while (n < (int)sizeof(buf) - 3 && fmt[n]) { buf[n] = fmt[n]; n++; }
    }
    buf[n++] = '\r'; buf[n++] = '\n';
    LogRaw(buf, n);
}

static void WriteJump(BYTE* at, void* target)
{
    DWORD old;
    VirtualProtect(at, 5, PAGE_EXECUTE_READWRITE, &old);
    LONG_PTR rel = (LONG_PTR)target - (LONG_PTR)(at + 5);
    at[0] = 0xE8;                      // keep the CALL: stack stays balanced
    *(LONG*)(at + 1) = (LONG)rel;
    VirtualProtect(at, 5, old, &old);
}

static const char* SafeName(const char* s) { return s ? s : "(null)"; }

// The engine encodes far calls as (funcAddr - target) * 4 (FUN_004d6800), where funcAddr
// lives in the script hunk (~0x01F40000). Our code must sit in the same neighbourhood or the
// displacement overflows. Walk outward from the hunk until VirtualAlloc succeeds.
static BYTE* AllocCodeNear(void* nearAddr, SIZE_T size)
{
    // Allocate FAR from the engine's script/FF heap. Measured live: the FF script region GROWS
    // upward through ~0x22B3xxxx-0x22C8xxxx (boot-dependent), and any reservation we place in
    // its growth path makes the engine's allocator fail later -> silent TerminateProcess(self,1)
    // during map load. 0x40000000 is never touched by the engine. (Far-call displacement does
    // not matter while our scripts make no far calls into/out of stock code.)
    SYSTEM_INFO si; GetSystemInfo(&si);
    SIZE_T gran = si.dwAllocationGranularity;
    BYTE* base = (BYTE*)0x40000000ULL;
    (void)nearAddr;
    for (LONG step = 0; step < 4096; step++)
    {
        LONG sign = (step & 1) ? -1 : 1; LONG mag = (step + 1) / 2;   // upward first
        BYTE* hint = base + (LONG_PTR)(sign * mag * (LONG)gran);
        BYTE* p = (BYTE*)VirtualAlloc(hint, size, MEM_COMMIT | MEM_RESERVE, PAGE_EXECUTE_READWRITE);
        if (p) return p;
    }
    return (BYTE*)VirtualAlloc(NULL, size, MEM_COMMIT | MEM_RESERVE, PAGE_EXECUTE_READWRITE);
}

static BYTE* ReadWholeFile(HANDLE h, DWORD* outSize)
{
    DWORD size = GetFileSize(h, NULL);
    BYTE* buf = (BYTE*)HeapAlloc(g_heap, 0, size + 16);
    DWORD read = 0;
    if (!ReadFile(h, buf, size, &read, NULL) || read != size) { HeapFree(g_heap, 0, buf); return NULL; }
    memset(buf + size, 0, 16);
    *outSize = size;
    return buf;
}

static void LoadPreloadList(void)
{
    char path[MAX_PATH]; _snprintf(path, sizeof(path) - 1, "%s\\_preload.txt", g_root);
    HANDLE h = CreateFileA(path, GENERIC_READ, FILE_SHARE_READ, NULL, OPEN_EXISTING, 0, NULL);
    if (h == INVALID_HANDLE_VALUE) return;
    char buf[2048]; DWORD rd = 0; ReadFile(h, buf, sizeof(buf) - 1, &rd, NULL); CloseHandle(h); buf[rd] = 0;
    char* ctx = NULL; char* line = strtok_s(buf, "\r\n", &ctx);
    while (line && g_preloadCount < 64)
    {
        while (*line == ' ' || *line == '\t') line++;
        if (*line && *line != '/' && *line != ';') strncpy(g_preloadList[g_preloadCount++], line, 95);
        line = strtok_s(NULL, "\r\n", &ctx);
    }
    Log("preload list: %d script(s)", g_preloadCount);
}

// ---- Hook 2: "still loading?" probe. For our brand-new assets answer "no" so the
// engine takes the streaming path (DB_ReadRawFile) instead of waiting forever. ----
static unsigned char __cdecl ReadyHook(int type, const char* name)
{
    EnterCriticalSection(&g_lock);
    int ours = (name != NULL && g_readyName[0] && strcmp(name, g_readyName) == 0 && g_readyIsNew);
    LeaveCriticalSection(&g_lock);
    if (type == 0x27 && ours) return 0;
    return g_origReady(type, name);
}


extern DWORD g_lastRawLen;   // defined in d3d9.c
// ---- Hook 1: asset lookup. ----
static char g_inflight[16][96]; static int g_inflightCount = 0;   // our scripts currently being loaded
static int Inflight(const char* n) { for (int i = 0; i < g_inflightCount; i++) if (!_stricmp(g_inflight[i], n)) return 1; return 0; }
// NEW assets we built, by name: once a brand-new script is loaded, every later lookup of that
// name (e.g. a ::-call resolved while loading another new script) must hand back the same asset.
static struct { char name[96]; void* hdr; } g_built[32]; static int g_builtCount = 0;
static void* BuiltLookup(const char* n) { for (int i = 0; i < g_builtCount; i++) if (!_stricmp(g_built[i].name, n)) return g_built[i].hdr; return NULL; }
static int g_builtDbg = 0;

// TeknoGSC hot-compile: compile custom_scripts\<name>.gsc in memory and cache <name> + .code.
// Returns 1 when the pair now exists on disk (caller re-reads it the normal way).
typedef int (*HotCompileFn)(const char*, const char*, int, unsigned char**, unsigned long*, unsigned char**, unsigned long*, char*, int);
// the C++ side (hotload.cpp) exports HotCompile; the C side links it directly (see d3d9.c)
extern int HotCompile(const char*, const char*, int, unsigned char**, unsigned long*, unsigned char**, unsigned long*, char*, int);
extern int HotTokenName(unsigned long id, char* out, int outLen);   // stock script token id -> engine path
static HotCompileFn g_hotCompile = NULL;
static char g_stockDir[MAX_PATH] = "";
static char g_cacheDir[MAX_PATH] = "";      // <custom_scripts>\.cache  (compiled pairs live here)

// gsc_cache dvar (admin\Server.cfg: "seta gsc_cache 0"). 1 = default: a source is recompiled only
// when it is newer than its cached pair. 0 = every source is recompiled on every map load.
// Read once, lazily: the loader has no engine dvar access, so the config file is parsed directly.
static int g_cacheMode = -1;
static int ReadCacheMode(void)
{
    if (g_cacheMode >= 0) return g_cacheMode;
    g_cacheMode = 1;
    char exeDir[MAX_PATH]; GetModuleFileNameA(NULL, exeDir, MAX_PATH); exeDir[MAX_PATH - 1] = 0;
    char* slash = strrchr(exeDir, '\\'); if (slash) *slash = 0;
    char cfg[MAX_PATH]; _snprintf(cfg, sizeof(cfg) - 1, "%s\\admin\\Server.cfg", exeDir);
    HANDLE h = CreateFileA(cfg, GENERIC_READ, FILE_SHARE_READ, NULL, OPEN_EXISTING, 0, NULL);
    if (h == INVALID_HANDLE_VALUE) return g_cacheMode;
    char buf[16384]; DWORD n = 0; ReadFile(h, buf, sizeof(buf) - 1, &n, NULL); CloseHandle(h); buf[n] = 0;
    // last "set/seta gsc_cache <n>" wins, like the engine
    char* ctx = NULL; char* line = strtok_s(buf, "\r\n", &ctx);
    for (; line; line = strtok_s(NULL, "\r\n", &ctx))
    {
        char word[32], dvar[32], val[32];
        if (sscanf_s(line, "%31s %31s %31s", word, (unsigned)sizeof(word), dvar, (unsigned)sizeof(dvar), val, (unsigned)sizeof(val)) != 3) continue;
        if (_stricmp(word, "set") && _stricmp(word, "seta") && _stricmp(word, "sets")) continue;
        if (_stricmp(dvar, "gsc_cache")) continue;
        g_cacheMode = atoi(val) ? 1 : 0;
    }
    return g_cacheMode;
}

// full path of the cached pair for an engine name: <custom_scripts>\.cache\maps\mp\...(+".code")
static int CachePathFor(const char* engineName, const char* ext, char* out, int outLen)
{
    char rel[MAX_PATH]; _snprintf(rel, sizeof(rel) - 1, "%s", engineName);
    for (char* p = rel; *p; ++p) if (*p == '/') *p = '\\';
    int n = _snprintf(out, outLen - 1, "%s\\%s%s", g_cacheDir, rel, ext);
    // make sure the directory exists (create every level under .cache)
    char tmp[MAX_PATH]; strncpy(tmp, out, sizeof(tmp) - 1); tmp[sizeof(tmp) - 1] = 0;
    for (char* q = tmp + strlen(g_cacheDir) + 1; *q; ++q) if (*q == '\\') { *q = 0; CreateDirectoryA(tmp, NULL); *q = '\\'; }
    return (n > 0 && n < outLen - 1);
}

static int g_hotDbg = 0;
static int g_idResolvedDbg = 0;

// Diagnostic (gsc_slotdump 1 in admin\Server.cfg): ask the engine for the stock header of every
// gametype script and print the real stack/code slot sizes. Read-only: the engine's own lookup is
// called with the canonical string, nothing is patched. Needed because a gametype's slot is only
// visible to the loader when the engine actually loads that gametype.
static const char* const kGametypes[] = { "dm","war","tdm","dom","sd","sab","ctf","ctfpro","oneflag","dd","conf","grnd","gtnw","gun","infect","jugg","tjugg","koth","oic","tdef","vip","arena" };
static void SlotDump(int enabled)
{
    if (!enabled || !g_orig) return;
    ConPrint("[GSC] stock slots (stack bytes / code bytes) - an override must not exceed these:\n");
    {   // the map script: the engine loads it by name, so it can be overridden - if it fits
        char mapname[64]; int mi = 0;
        // current map from the dvar-free source we have: the engine fetched maps/mp/<map> last; read it from the last parked name is unreliable, so ask by the known live one
        const char* maps[] = { "mp_dome", "mp_alpha", "mp_bootleg", "mp_carbon", "mp_hardhat", "mp_interchange", "mp_lambeth", "mp_mogadishu", "mp_overwatch", "mp_paris", "mp_park", "mp_seatown", "mp_underground", "mp_village", "mp_aground_ss", "mp_boardwalk", "mp_bravo", "mp_burn_ss", "mp_cement", "mp_courtyard_ss", "mp_crosswalk_ss", "mp_exchange", "mp_hillside_ss", "mp_italy", "mp_meteora", "mp_moab", "mp_morningwood", "mp_nola", "mp_plaza2", "mp_qadeem", "mp_radar", "mp_restrepo_ss", "mp_roughneck", "mp_shipbreaker", "mp_six_ss", "mp_terminal_cls" };
        SptHeader* any = NULL;
        for (int k = 0; k < 36 && !any; k++) { char pp[96]; _snprintf(pp, sizeof(pp) - 1, "maps/mp/%s", maps[k]); any = (SptHeader*)g_orig(0x27, (int)(ULONG_PTR)pp, 0); if (any && any->len2) { ConPrint("  [map]    %-18s stack %6u   code %6u\n", maps[k], any->len2 + 1, any->fieldC + 1); } else any = NULL; }
    }
    for (int i = 0; i < (int)(sizeof(kGametypes) / sizeof(kGametypes[0])); i++)
    {
        char path[96]; _snprintf(path, sizeof(path) - 1, "maps/mp/gametypes/%s", kGametypes[i]);
        SptHeader* h = (SptHeader*)g_orig(0x27, (int)(ULONG_PTR)path, 0);
        if (!h || h->len2 == 0) { ConPrint("  %-8s (not loaded on this map/server)\n", kGametypes[i]); continue; }
        ConPrint("  %-8s stack %6u   code %6u\n", kGametypes[i], h->len2 + 1, h->fieldC + 1);
    }
}
// Compile <custom_scripts>\<name>.gsc into the cache. Not called when a pair sits next to the
// source: such a pair is either hand-built with pack_gsc.py (stock overrides) or deliberately
// shipped, and the loader never overwrites it.
// Returns 1 when a fresh pair is in the cache.
static int TryHotCompile(const char* path, const char* engineName)
{
    if (!g_hotCompile) return 0;
    char gscPath[MAX_PATH]; _snprintf(gscPath, sizeof(gscPath) - 1, "%s.gsc", path);
    HANDLE hg = CreateFileA(gscPath, GENERIC_READ, FILE_SHARE_READ, NULL, OPEN_EXISTING, 0, NULL);
    if (hg == INVALID_HANDLE_VALUE) return 0;   // no source: nothing to compile
    FILETIME srcTime; GetFileTime(hg, NULL, NULL, &srcTime); CloseHandle(hg);

    // cached pair up to date? (only when caching is on)
    char stackPath[MAX_PATH], codePath[MAX_PATH];
    if (!CachePathFor(engineName, "", stackPath, sizeof(stackPath)) || !CachePathFor(engineName, ".code", codePath, sizeof(codePath))) return 0;

    if (ReadCacheMode())
    {
        HANDLE hc = CreateFileA(codePath, GENERIC_READ, FILE_SHARE_READ, NULL, OPEN_EXISTING, 0, NULL);
        if (hc != INVALID_HANDLE_VALUE)
        {
            FILETIME codeTime; int have = GetFileTime(hc, NULL, NULL, &codeTime); CloseHandle(hc);
            if (have && CompareFileTime(&srcTime, &codeTime) <= 0) return 0;
        }
        if (g_hotDbg < 3) { g_hotDbg++; Log("hotload: %s source is newer than the cache -> recompiling", engineName); }
    }

    unsigned char *stk = NULL, *code = NULL; unsigned long stkLen = 0, codeLen = 0; char err[512];
    if (!g_hotCompile(gscPath, g_stockDir[0] ? g_stockDir : ".", 0, &stk, &stkLen, &code, &codeLen, err, sizeof(err)))
    {
        Log("hotload: %s: compile error: %s", engineName, err);
        ConPrint("[GSC] ERROR in %s.gsc: %s\n", engineName, err);
        if (stk) HeapFree(g_heap, 0, stk); if (code) HeapFree(g_heap, 0, code);
        return 0;
    }

    int ok = 0;
    HANDLE hw = CreateFileA(stackPath, GENERIC_WRITE, FILE_SHARE_READ, NULL, CREATE_ALWAYS, 0, NULL);
    if (hw != INVALID_HANDLE_VALUE)
    {
        DWORD w = 0; WriteFile(hw, stk, stkLen, &w, NULL); CloseHandle(hw);
        hw = CreateFileA(codePath, GENERIC_WRITE, FILE_SHARE_READ, NULL, CREATE_ALWAYS, 0, NULL);
        if (hw != INVALID_HANDLE_VALUE) { WriteFile(hw, code, codeLen, &w, NULL); CloseHandle(hw); ok = 1; }
    }
    HeapFree(g_heap, 0, stk); HeapFree(g_heap, 0, code);
    Log("hotload: compiled %s (stack %lu code %lu) -> cached", engineName, stkLen, codeLen);
    ConPrint("[GSC] compiled %s.gsc -> %lu bytes bytecode\n", engineName, codeLen);
    return ok;
}

static void* __cdecl HookFindAsset(int type, int nameSL, int wait)
{
    if (type != 0x27 || !nameSL) return g_orig(type, nameSL, wait);
    const char* name = (const char*)(ULONG_PTR)nameSL;
    InterlockedIncrement(&g_hits);
    if (g_hits <= 400) Log("fetch #%ld %s", g_hits, SafeName(name));
    // A brand-new script's stack names other scripts (maps\mp\bots\_bot_internal ...); while
    // loading A the engine asks for B, and B's stack names A -> load cycle / hang. Scripts are
    // all preloaded in dependency order, so during a load only answer for the script being loaded.
    void* built = BuiltLookup(name);
    if (g_builtDbg < 20) { g_builtDbg++; Log("fetch %s: built-cache has %d, hit=%d, names=[%s|%s|%s]", SafeName(name), g_builtCount, built ? 1 : 0, g_builtCount > 0 ? g_built[0].name : "", g_builtCount > 1 ? g_built[1].name : "", g_builtCount > 2 ? g_built[2].name : ""); }
    if (built) return built;
    // (the old "another load is in flight" guard is gone: the engine legitimately asks for our
    //  scripts as required-dependencies while another of ours is being linked - blocking that
    //  was the "unknown function" crash. Real cycles cannot happen: the engine loads each script once.)

    // Stock scripts are requested by token id as a decimal string ("987"). Resolve it to the
    // engine path so custom_scripts\<path>.gsc can override it (universal entry point: e.g.
    // maps/mp/_load.gsc is loaded on every map and before any gametype).
    char resolved[MAX_PATH]; const char* lookup = name; int cameById = 0;
    if (name[0] >= '0' && name[0] <= '9')
    {
        int isNum = 1; for (const char* q = name; *q; ++q) if (*q < '0' || *q > '9') { isNum = 0; break; }
        if (isNum && HotTokenName(strtoul(name, NULL, 10), resolved, sizeof(resolved)))
        {
            lookup = resolved;
            if (g_idResolvedDbg < 40) { g_idResolvedDbg++; Log("fetch id %s -> %s", name, resolved); }
            name = resolved;   // everything below (log, cache, console) speaks the engine path
            cameById = 1;
        }
    }

    char path[MAX_PATH];
    int n = _snprintf(path, sizeof(path) - 1, "%s\\%s", g_root, lookup);
    if (n <= 0 || n >= (int)sizeof(path) - 1) return g_orig(type, nameSL, wait);
    for (char* p = path; *p; ++p) if (*p == '/') *p = '\\';

    // TeknoGSC: a pair next to the source (hand-built with pack_gsc.py, e.g. stock overrides) is
    // used as is. Otherwise the source is compiled (first time, when newer than the cache, or
    // always if gsc_cache is 0) and the pair is read from <custom_scripts>\.cache\.
    char pairPath[MAX_PATH]; strncpy(pairPath, path, sizeof(pairPath) - 1); pairPath[sizeof(pairPath) - 1] = 0;
    {
        HANDLE hp = CreateFileA(path, GENERIC_READ, FILE_SHARE_READ, NULL, OPEN_EXISTING, 0, NULL);
        if (hp == INVALID_HANDLE_VALUE)
        {
            // No hand-built pair: the pair for this script lives in the cache. TryHotCompile
            // refreshes it if needed (or always, with gsc_cache 0) and returns 1 only when it
            // compiled; a fresh cache returns 0, so the cache path must be used regardless.
            char cp[MAX_PATH];
            if (CachePathFor(name, "", cp, sizeof(cp))) strncpy(pairPath, cp, sizeof(pairPath) - 1);
            TryHotCompile(path, name);
        }
        else CloseHandle(hp);
    }

    HANDLE h = CreateFileA(pairPath, GENERIC_READ, FILE_SHARE_READ, NULL, OPEN_EXISTING, 0, NULL);
    if (h == INVALID_HANDLE_VALUE)
    {
        void* o = g_orig(type, nameSL, wait);
        SptHeader* oh = (SptHeader*)o;
        if (oh && oh->len2 > 0 && oh->fieldC > 0 && (!g_templateHeader || oh->len2 > g_templateHeader->len2))
        {
            if (!g_templateHeader) g_templateHeader = (SptHeader*)HeapAlloc(g_heap, HEAP_ZERO_MEMORY, sizeof(SptHeader));
            *g_templateHeader = *oh;
            Log("template header <- %s (len=%u len2=%u code=%u) data=%08X dataEnd=%08X", name, oh->len, oh->len2, oh->fieldC + 1, oh->data, oh->dataEnd);
        }
        return o;
    }

    DWORD size = 0;
    BYTE* stackBlob = ReadWholeFile(h, &size);
    CloseHandle(h);
    if (!stackBlob) { Log("short read on %s", name); return g_orig(type, nameSL, wait); }

    DWORD codeSize = 0; BYTE* code = NULL;
    char cpath[MAX_PATH]; _snprintf(cpath, sizeof(cpath) - 1, "%s.code", pairPath);
    HANDLE hc = CreateFileA(cpath, GENERIC_READ, FILE_SHARE_READ, NULL, OPEN_EXISTING, 0, NULL);
    if (hc != INVALID_HANDLE_VALUE) { code = ReadWholeFile(hc, &codeSize); CloseHandle(hc); }

    SptHeader* orig = (SptHeader*)g_orig(type, nameSL, wait);

    // capture template from real stock assets (overrides too)
    if (orig && orig->len2 > 0 && orig->fieldC > 0 && (!g_templateHeader || orig->len2 > g_templateHeader->len2))
    {
        if (!g_templateHeader) g_templateHeader = (SptHeader*)HeapAlloc(g_heap, HEAP_ZERO_MEMORY, sizeof(SptHeader));
        *g_templateHeader = *orig;
        Log("template header <- %s (len=%u len2=%u code=%u) data=%08X dataEnd=%08X", name, orig->len, orig->len2, orig->fieldC + 1, orig->data, orig->dataEnd);
    }

    // ---- replacement of a stock script (loaded by token id): our file takes the whole slot ----
    // The engine asked for a stock id (e.g. 943 = _callbacksetup) and we have a hot-compiled .gsc
    // for it. Such a file REPLACES the stock script wholesale (it must keep the stock functions it
    // wants to keep), so it is sized like a brand-new script and is not bound by the stock slot.
    // Only sources built by the loader qualify (cache pair, no hand-built pair next to the source).
    // NOT for the gametype / _callbacksetup / codescripts: the engine registers callbacks and main()
    // IN THE HEADER of scripts it loads itself; handing it a copy of the header (the new-script
    // path) loses those registrations -> clean "Server Shutdown" before the map starts (verified).
    BOOL replaceById = FALSE;
    if (orig && orig->len2 && cameById) replaceById = TRUE;

    // ---- brand-new script: placeholder (len2 == 0) or NULL, or a stock-id replacement ----
    if (!orig || orig->len2 == 0 || replaceById)
    {
        if (!g_templateHeader)
        {
            Log("NEW script %s: no template header yet - cannot build asset", name);
            HeapFree(g_heap, 0, stackBlob); if (code) HeapFree(g_heap, 0, code);
            return orig;
        }
        // The template only lends its fastfile handle. We set len/len2 to OUR sizes:
        // the engine allocates len2+1 bytes and streams that many from the handle's
        // offset (whatever bytes those are - we overwrite the destination in ReadRawFileHook).


        BYTE* cb = AllocCodeNear((void*)(ULONG_PTR)g_templateHeader->data, codeSize + 16);
        if (!cb) { Log("VirtualAlloc failed for %s", name); HeapFree(g_heap, 0, stackBlob); if (code) HeapFree(g_heap, 0, code); return orig; }
        memset(cb, 0, codeSize + 16);
        if (code) memcpy(cb, code, codeSize);     // cb[0] = OP_End marker; code at cb+1

        SptHeader* nh = (SptHeader*)HeapAlloc(g_heap, HEAP_ZERO_MEMORY, sizeof(SptHeader));
        *nh = *g_templateHeader;                  // real fastfile handle -> engine can stream
        nh->len     = size;                       // our stack length (uncompressed == compressed as far as the engine cares)
        nh->len2    = size - 1;                   // engine reads len2+1 = size bytes
        nh->fieldC  = codeSize ? (codeSize - 1) : 0;
        nh->dataEnd = (unsigned int)(ULONG_PTR)cb;

        EnterCriticalSection(&g_lock);
        if (g_pendingStack) HeapFree(g_heap, 0, g_pendingStack);
        if (g_pendingCode)  HeapFree(g_heap, 0, g_pendingCode);
        g_pendingStack = stackBlob; g_pendingStackLen = size;
        strncpy(g_pendingName, name, sizeof(g_pendingName) - 1); g_pendingName[sizeof(g_pendingName) - 1] = 0;
        g_pendingCode  = NULL;  g_pendingCodeLen  = 0;
        g_pendingHeader = NULL; g_pendingCodeOver = TRUE;
        strncpy(g_readyName, name, sizeof(g_readyName) - 1); g_readyName[sizeof(g_readyName) - 1] = 0;
        g_readyIsNew = 1;
        LeaveCriticalSection(&g_lock);
        if (code) HeapFree(g_heap, 0, code);
        if (g_builtCount < 32) { strncpy(g_built[g_builtCount].name, name, 95); g_built[g_builtCount].name[95] = 0; g_built[g_builtCount].hdr = nh; g_builtCount++; }
        Log("NEW script %s (stack %lu/%u, code %lu) -> code block %p", name, size, nh->len2 + 1, codeSize, cb);
        ConPrint("[GSC] loaded %s (new script, %lu bytes)\n", name, codeSize);
        return nh;
    }

    // ---- override of a stock script ----
    BOOL stackOver = size > (orig->len2 + 1);
    BOOL codeOver  = code && codeSize > (orig->fieldC + 1);
    SptHeader* hdr = orig;

    if (codeOver)
    {
        // bytecode is executed straight from the asset region; give it its own RX block
        BYTE* cb = AllocCodeNear((void*)(ULONG_PTR)orig->data, codeSize + 16);
        if (cb)
        {
            memset(cb, 0, codeSize + 16);
            memcpy(cb, code, codeSize);
            hdr = (SptHeader*)HeapAlloc(g_heap, HEAP_ZERO_MEMORY, sizeof(SptHeader));
            *hdr = *orig;
            hdr->dataEnd = (unsigned int)(ULONG_PTR)cb;
            hdr->fieldC  = codeSize - 1;
        }
    }
    if (stackOver)
    {
        // The engine sizes the stack buffer from len2+1 and streams len2+1 bytes from
        // the fastfile handle; raising len2 would read past the fastfile section. A
        // truncated stack is a corrupt script (its last literals are gone), so refuse the
        // override and leave the stock script in place rather than loading broken bytecode.
        Log("override %s REFUSED: stack %lu > stock slot %u", name, size, orig->len2 + 1);
        ConPrint("[GSC] OVERRIDE REFUSED: %s - its stack (%lu bytes) is larger than the stock slot (%u bytes). The stock script stays active. Shrink the script (fewer/shorter strings, split code into another file).\n", name, size, orig->len2 + 1);
        HeapFree(g_heap, 0, stackBlob); if (code) HeapFree(g_heap, 0, code);
        return orig;
    }

    EnterCriticalSection(&g_lock);
    if (g_pendingStack) HeapFree(g_heap, 0, g_pendingStack);
    if (g_pendingCode)  HeapFree(g_heap, 0, g_pendingCode);
    g_pendingStack = stackBlob; g_pendingStackLen = size;
    strncpy(g_pendingName, name, sizeof(g_pendingName) - 1); g_pendingName[sizeof(g_pendingName) - 1] = 0;
    g_pendingCode  = code; g_pendingCodeLen = codeSize;
    g_pendingHeader = hdr; g_pendingCodeOver = codeOver;
    strncpy(g_readyName, name, sizeof(g_readyName) - 1); g_readyName[sizeof(g_readyName) - 1] = 0;
    g_readyIsNew = 0;
    LeaveCriticalSection(&g_lock);

    Log("override queued %s (stack %lu/%u, code %lu/%u%s) hits=%ld",
        name, size, orig->len2 + 1, codeSize, orig->fieldC + 1, codeOver ? " code->RX" : "", g_hits);
    return hdr;
}


// ---- stock script dumper -------------------------------------------------------------------
// Every stock script's stack flows through here on first load. Remember the last asset we looked
// up (name + header) and, when its rawfile is read, write <root>/_stock/<name>.gscbin in gsc-tool's
// container format ("GSC\0" compLen stackLen codeLen + zlib-stored(stack) + code). gsc-tool can
// then use those as include targets so far calls into stock scripts carry the engine's real ids.
// ---- Hook 3: the stack-map producer. ----
static void __cdecl ReadRawFileHook(void* rawfile, void* dst, int len)
{
    BYTE* blob = NULL; DWORD blen = 0;
    EnterCriticalSection(&g_lock);
    if (g_pendingStack) { blob = g_pendingStack; blen = g_pendingStackLen; g_pendingStack = NULL; g_pendingStackLen = 0; }
    LeaveCriticalSection(&g_lock);

    g_origReadRaw(rawfile, dst, len);   // keep the engine's file-position bookkeeping

    if (blob)
    {
        int n = (int)blen < len ? (int)blen : len;
        memcpy(dst, blob, n);
        if (n < len) memset((BYTE*)dst + n, 0, len - n);
        HeapFree(g_heap, 0, blob);
        InterlockedIncrement(&g_served);
        Log("override delivered stack: %lu bytes into a %d-byte read (served=%ld)", blen, len, g_served);

        // in-place bytecode patch when the stock code slot is big enough
        if (!g_pendingCodeOver && g_pendingCode && g_pendingHeader)
        {
            SptHeader* h = g_pendingHeader;
            BYTE* codeDst = (BYTE*)(ULONG_PTR)(h->dataEnd);   // OP_End marker lives here
            DWORD cap = h->fieldC + 1;
            if (g_pendingCodeLen <= cap)
            {
                DWORD op; VirtualProtect(codeDst, cap, PAGE_EXECUTE_READWRITE, &op);
                memcpy(codeDst, g_pendingCode, g_pendingCodeLen);
                if (g_pendingCodeLen < cap) memset(codeDst + g_pendingCodeLen, 0, cap - g_pendingCodeLen);
                VirtualProtect(codeDst, cap, op, &op);
                h->fieldC = g_pendingCodeLen - 1;
                Log("code patched in place: %lu bytes (slot %lu)", g_pendingCodeLen, cap);
                ConPrint("[GSC] loaded %s (override, %lu bytes)\n", SafeName(g_pendingName), g_pendingCodeLen);
            }
            HeapFree(g_heap, 0, g_pendingCode); g_pendingCode = NULL; g_pendingCodeLen = 0;
            g_pendingHeader = NULL;
        }
    }
}

// ---- Hook 4: Scr_LoadScript. Preloads brand-new scripts once a real template exists. ----
static int __cdecl LoadScriptHook(const char* name)
{
    if (InterlockedCompareExchange(&g_preloadListLoaded, 1, 0) == 0) LoadPreloadList();


    // Preload brand-new scripts on the very first Scr_LoadScript call of the map.
    // By then the engine has already loaded _globallogic/_utility directly (not through
    // this wrapper), so a real template header is available: ask the engine for it.
    // Preload once the engine asks for a gametype script: by then _globallogic/_utility are
    // fully loaded (their headers are real), and the gametype script is deserialized AFTER
    // this call returns - so far calls into preloaded scripts resolve.
    // Trigger on the ACTIVE gametype script (maps/mp/gametypes/<g_gametype>): by then the whole
    // stock dependency chain (_utility, _class, _rank, _killstreaks, ...) is loaded, so far
    // calls from our scripts into stock ones resolve (gsc-tool emits them as inline names,
    // which the engine turns into canonical-string slots at link time).
    // Preload is intentionally NOT hooked to an early fetch any more: brand-new scripts are
    // pulled in on demand when a script references them (DB_FindXAssetHeader -> HookFindAsset),
    // which happens from InitGame (_tweakables::init -> _tekno_entry::start -> ...::init), i.e. AFTER
    // the whole stock dependency chain is loaded, so far calls into stock scripts resolve.
    // Trigger on the gametype script itself (dm): it is the LAST stock script fetched before
    // dm::main() runs, i.e. after _utility/_globallogic/... are loaded, so stock far-call slots
    // (366 = _utility etc.) already exist in the string table and resolve to the engine's ids.
    if (g_preloadCount > 0 && !g_preloadDone && name && strncmp(name, "maps/mp/gametypes/", 17) == 0) Log("preload: trigger-check name='%s' (done=%d)", SafeName(name), g_preloadDone);
    if (g_preloadCount > 0 && !g_preloadDone && name && strcmp(name, "maps/mp/gametypes/dm") == 0)

    {
        // Need a template with a large stack slot; the tiny early scripts won't do.
        // Ask the engine for the big stock scripts that are already loaded by now.
        static const char* probe[] = { "maps/mp/gametypes/_globallogic", "maps/mp/_utility", "maps/mp/gametypes/_damage", "maps/mp/gametypes/_playerlogic", "maps/mp/gametypes/_gamelogic" };
        for (int k = 0; k < 5; k++)
        {
            SptHeader* oh = (SptHeader*)g_orig(0x27, (int)(ULONG_PTR)probe[k], 1);
            if (oh && oh->len2 > 0 && oh->fieldC > 0 && (!g_templateHeader || oh->len2 > g_templateHeader->len2))
            {
                if (!g_templateHeader) g_templateHeader = (SptHeader*)HeapAlloc(g_heap, HEAP_ZERO_MEMORY, sizeof(SptHeader));
                *g_templateHeader = *oh;
                Log("template header <- %s (len2=%u code=%u)", probe[k], oh->len2, oh->fieldC + 1);
            }
        }
        if (g_templateHeader)
        {
            g_preloadDone = 1;
            for (int i = 0; i < g_preloadCount; i++)
            {
                if (g_inflightCount < 16) { strncpy(g_inflight[g_inflightCount++], g_preloadList[i], 95); g_inflight[g_inflightCount-1][95] = 0; }
                int r = ((LoadScriptStubFn)g_loadScriptStub)(g_preloadList[i]);
                g_inflightCount--;
                Log("preload: %s -> %d", g_preloadList[i], r);
            }
        }
    }
    int r = ((LoadScriptStubFn)g_loadScriptStub)(name);
    return r;
}

static void InstallLoadScriptHook(BYTE* base, LONG_PTR preferred)
{
    BYTE* fn = base + (0x4D7080 - preferred);
    static const int PROLOGUE = 9;   // 83 EC 08 | 56 | 68 00 08 00 00  (all before the first call)
    if (fn[0] != 0x83 || fn[1] != 0xEC) { Log("load-hook: unexpected prologue"); return; }
    memcpy(g_loadScriptStub, fn, PROLOGUE);
    g_loadScriptStub[PROLOGUE] = 0xE9;
    *(LONG*)(g_loadScriptStub + PROLOGUE + 1) = (LONG)((LONG_PTR)(fn + PROLOGUE) - (LONG_PTR)(g_loadScriptStub + PROLOGUE + 5));
    DWORD op; VirtualProtect(g_loadScriptStub, sizeof(g_loadScriptStub), PAGE_EXECUTE_READWRITE, &op);
    VirtualProtect(fn, PROLOGUE, PAGE_EXECUTE_READWRITE, &op);
    fn[0] = 0xE9;
    *(LONG*)(fn + 1) = (LONG)((LONG_PTR)(void*)LoadScriptHook - (LONG_PTR)(fn + 5));
    if (PROLOGUE > 5) memset(fn + 5, 0x90, PROLOGUE - 5);
    VirtualProtect(fn, PROLOGUE, op, &op);
    Log("load-hook: %p -> %p", fn, LoadScriptHook);
}

#endif // GSC_HOOK_CORE_H
