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
    SYSTEM_INFO si; GetSystemInfo(&si);
    SIZE_T gran = si.dwAllocationGranularity;
    BYTE* base = (BYTE*)(((ULONG_PTR)nearAddr) & ~(gran - 1));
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
static HotCompileFn g_hotCompile = NULL;
static int  g_hotCompileAttempted = 0;
static char g_stockDir[MAX_PATH] = "";

static int g_hotDbg = 0;
static int TryHotCompile(const char* path, const char* engineName)
{
    if (!g_hotCompile) return 0;
    char gscPath[MAX_PATH]; _snprintf(gscPath, sizeof(gscPath) - 1, "%s.gsc", path);
    HANDLE hg = CreateFileA(gscPath, GENERIC_READ, FILE_SHARE_READ, NULL, OPEN_EXISTING, 0, NULL);
    if (hg == INVALID_HANDLE_VALUE) return 0;   // no source: nothing to compile
    FILETIME srcTime; GetFileTime(hg, NULL, NULL, &srcTime); CloseHandle(hg);

    // cache: the packed pair is rewritten by hand or by pack_gsc.py; a source that is not newer
    // than the cached .code means the pair is up to date -> keep it.
    char codePath[MAX_PATH]; _snprintf(codePath, sizeof(codePath) - 1, "%s.code", path);
    HANDLE hc = CreateFileA(codePath, GENERIC_READ, FILE_SHARE_READ, NULL, OPEN_EXISTING, 0, NULL);
    if (hc != INVALID_HANDLE_VALUE)
    {
        FILETIME codeTime; int have = GetFileTime(hc, NULL, NULL, &codeTime); CloseHandle(hc);
        if (have && CompareFileTime(&srcTime, &codeTime) <= 0) return 0;
    }
    if (g_hotDbg < 3) { g_hotDbg++; Log("hotload: %s source is newer than the cache -> recompiling", engineName); }

    unsigned char *stk = NULL, *code = NULL; unsigned long stkLen = 0, codeLen = 0; char err[512];
    if (!g_hotCompile(gscPath, g_stockDir[0] ? g_stockDir : ".", 0, &stk, &stkLen, &code, &codeLen, err, sizeof(err)))
    {
        Log("hotload: %s: compile error: %s", engineName, err);
        ConPrint("[GSC] ERROR in %s.gsc: %s\n", engineName, err);
        if (stk) HeapFree(g_heap, 0, stk); if (code) HeapFree(g_heap, 0, code);
        return 0;
    }

    // cache next to the source: <engine-name> (stack) + <engine-name>.code (bytecode), i.e. the
    // exact files pack_gsc.py would have produced, so the normal path serves every later fetch.
    int ok = 0;
    HANDLE hw = CreateFileA(path, GENERIC_WRITE, FILE_SHARE_READ, NULL, CREATE_ALWAYS, 0, NULL);
    if (hw != INVALID_HANDLE_VALUE)
    {
        DWORD w = 0; WriteFile(hw, stk, stkLen, &w, NULL); CloseHandle(hw);
        char cpath[MAX_PATH]; _snprintf(cpath, sizeof(cpath) - 1, "%s.code", path);
        hw = CreateFileA(cpath, GENERIC_WRITE, FILE_SHARE_READ, NULL, CREATE_ALWAYS, 0, NULL);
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

    char path[MAX_PATH];
    int n = _snprintf(path, sizeof(path) - 1, "%s\\%s", g_root, name);
    if (n <= 0 || n >= (int)sizeof(path) - 1) return g_orig(type, nameSL, wait);
    for (char* p = path; *p; ++p) if (*p == '/') *p = '\\';

    // TeknoGSC: a .gsc source next to the pair (or without one) is compiled on first fetch and
    // whenever it is newer than the cached pair; pack_gsc.py output is never overwritten by an
    // older source.
    TryHotCompile(path, name);

    HANDLE h = CreateFileA(path, GENERIC_READ, FILE_SHARE_READ, NULL, OPEN_EXISTING, 0, NULL);
    if (h == INVALID_HANDLE_VALUE)
    {
        void* o = g_orig(type, nameSL, wait);
        SptHeader* oh = (SptHeader*)o;
        if (oh && oh->len2 > 0 && oh->fieldC > 0 && (!g_templateHeader || oh->len2 > g_templateHeader->len2))
        {
            if (!g_templateHeader) g_templateHeader = (SptHeader*)HeapAlloc(g_heap, HEAP_ZERO_MEMORY, sizeof(SptHeader));
            *g_templateHeader = *oh;
            Log("template header <- %s (len=%u len2=%u code=%u)", name, oh->len, oh->len2, oh->fieldC + 1);
        }
        return o;
    }

    DWORD size = 0;
    BYTE* stackBlob = ReadWholeFile(h, &size);
    CloseHandle(h);
    if (!stackBlob) { Log("short read on %s", name); return g_orig(type, nameSL, wait); }

    DWORD codeSize = 0; BYTE* code = NULL;
    char cpath[MAX_PATH]; _snprintf(cpath, sizeof(cpath) - 1, "%s.code", path);
    HANDLE hc = CreateFileA(cpath, GENERIC_READ, FILE_SHARE_READ, NULL, OPEN_EXISTING, 0, NULL);
    if (hc != INVALID_HANDLE_VALUE) { code = ReadWholeFile(hc, &codeSize); CloseHandle(hc); }

    SptHeader* orig = (SptHeader*)g_orig(type, nameSL, wait);

    // capture template from real stock assets (overrides too)
    if (orig && orig->len2 > 0 && orig->fieldC > 0 && (!g_templateHeader || orig->len2 > g_templateHeader->len2))
    {
        if (!g_templateHeader) g_templateHeader = (SptHeader*)HeapAlloc(g_heap, HEAP_ZERO_MEMORY, sizeof(SptHeader));
        *g_templateHeader = *orig;
        Log("template header <- %s (len=%u len2=%u code=%u)", name, orig->len, orig->len2, orig->fieldC + 1);
    }

    // ---- brand-new script: placeholder (len2 == 0) or NULL ----
    if (!orig || orig->len2 == 0)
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
        // the fastfile handle; raising len2 would read past the fastfile section. Keep
        // the stock len2 and let ReadRaw deliver only what fits.
        Log("override %s: stack %lu > slot %u - only the first %u bytes will be used", name, size, orig->len2 + 1, orig->len2 + 1);
        size = orig->len2 + 1;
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
    // which happens from InitGame (dm::init -> maps\mp\bots\mb::init -> ...::init), i.e. AFTER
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
