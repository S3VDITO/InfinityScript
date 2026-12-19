// hook_core.h - shared detour logic for the IW5 scriptparsetree loader.
//
// Three call sites inside the engine's script deserializer (iw5mp_server.exe,
// Tekno-patched 1.4.382; the image has no relocation table so VAs are fixed):
//
//   0x4DE8DE -> DB_FindXAssetHeader (0x455860)   returns the asset header
//   0x4DE8E8 -> DB_AssetReady       (0x455A40)   "already in memory?" probe
//   0x4DE92B -> DB_ReadRawFile      (0x4589D0)   produces the script bytes
//
// Asset header layout (observed live):
//   +0  SL name id   +4 len(compressed)   +8 len2(decompressed)
//   +0xC small field +0x10 handle/ptr     +0x14 end/offset
// The engine owns the header; we never allocate or free one.
//
// Override protocol: FindXAssetHeader sees a file under custom_scripts\<name>,
// reads it and parks it as the pending blob. The very next DB_ReadRawFile call
// (always the one for this script) gets its destination overwritten with the
// blob after the original read ran. Everything else is forwarded untouched.

#ifndef GSC_HOOK_CORE_H
#define GSC_HOOK_CORE_H

#include <windows.h>
#include <stdio.h>
#include <stdarg.h>

typedef unsigned __int8  BYTE8;
typedef void* (__cdecl *FindAssetFn)(int type, int nameSL, int wait);
typedef int   (__cdecl *AssetReadyFn)(int type, const char* name);
typedef void  (__cdecl *ReadRawFileFn)(void* rawfile, void* dst, int len);

static FindAssetFn   g_orig        = NULL;
static AssetReadyFn  g_origReady   = NULL;
static ReadRawFileFn g_origReadRaw = NULL;

static HANDLE g_heap = NULL;
static HANDLE g_log  = INVALID_HANDLE_VALUE;
static CRITICAL_SECTION g_lock;
static LONG g_hits = 0, g_served = 0;
static char  g_root[MAX_PATH] = "custom_scripts";

static char  g_readyName[128] = {0};
static BYTE* g_pendingBlob = NULL;
static DWORD g_pendingLen = 0;

typedef struct {
    unsigned int name;      // +0
    unsigned int len;       // +4
    unsigned int len2;      // +8
    unsigned int fieldC;    // +0xC
    unsigned int data;      // +0x10
    unsigned int dataEnd;   // +0x14
} SptHeader;

// ---- CRT-free logging: the engine thread must never touch a FILE* opened on
// the Mono thread (different CRT heap => msvcrt access violation). ----
static void Log(const char* fmt, ...)
{
    if (g_log == INVALID_HANDLE_VALUE) return;
    char buf[512];
    va_list ap; va_start(ap, fmt);
    int n = _vsnprintf(buf, sizeof(buf) - 2, fmt, ap);
    va_end(ap);
    if (n < 0) n = 0;
    if (n > (int)sizeof(buf) - 2) n = sizeof(buf) - 2;
    buf[n++] = '\r'; buf[n++] = '\n';
    DWORD written; SetFilePointer(g_log, 0, NULL, FILE_END); WriteFile(g_log, buf, n, &written, NULL);
}

static void WriteJump(BYTE* at, void* target)
{
    DWORD old;
    VirtualProtect(at, 5, PAGE_EXECUTE_READWRITE, &old);
    LONG_PTR rel = (LONG_PTR)target - (LONG_PTR)(at + 5);
    at[0] = 0xE8;                      // keep the CALL so the stack stays balanced
    *(LONG*)(at + 1) = (LONG)rel;
    VirtualProtect(at, 5, old, &old);
}

static const char* SafeName(const char* s) { return s ? s : "(null)"; }

// ---- Hook 1: asset lookup. Parks an override blob if a file exists. ----
static void* __cdecl HookFindAsset(int type, int nameSL, int wait)
{
    if (type != 0x27 || !nameSL) return g_orig(type, nameSL, wait);
    const char* name = (const char*)(ULONG_PTR)nameSL;   // raw char*, built by the caller
    InterlockedIncrement(&g_hits);
    if (g_hits <= 400) Log("fetch #%ld %s", g_hits, SafeName(name));

    char path[MAX_PATH];
    int n = _snprintf(path, sizeof(path) - 1, "%s\\%s", g_root, name);
    if (n <= 0 || n >= (int)sizeof(path) - 1) return g_orig(type, nameSL, wait);
    for (char* p = path; *p; ++p) if (*p == '/') *p = '\\';

    HANDLE h = CreateFileA(path, GENERIC_READ, FILE_SHARE_READ, NULL, OPEN_EXISTING, 0, NULL);
    if (h == INVALID_HANDLE_VALUE) return g_orig(type, nameSL, wait);   // stock asset

    DWORD size = GetFileSize(h, NULL);
    BYTE* blob = (BYTE*)HeapAlloc(g_heap, 0, size + 16);
    DWORD read = 0;
    ReadFile(h, blob, size, &read, NULL);
    CloseHandle(h);
    memset(blob + size, 0, 16);
    if (read != size) { Log("short read on %s", name); HeapFree(g_heap, 0, blob); return g_orig(type, nameSL, wait); }

    SptHeader* orig = (SptHeader*)g_orig(type, nameSL, wait);
    if (!orig) { HeapFree(g_heap, 0, blob); return NULL; }

    EnterCriticalSection(&g_lock);
    if (g_pendingBlob) HeapFree(g_heap, 0, g_pendingBlob);
    g_pendingBlob = blob; g_pendingLen = size;
    strncpy(g_readyName, name, sizeof(g_readyName) - 1); g_readyName[sizeof(g_readyName) - 1] = 0;
    LeaveCriticalSection(&g_lock);

    Log("override queued %s (%lu bytes; stock len=%u len2=%u) hits=%ld", name, size, orig->len, orig->len2, g_hits);
    return orig;
}

// ---- Hook 3: the byte producer. Delivers the parked blob. ----
static void __cdecl ReadRawFileHook(void* rawfile, void* dst, int len)
{
    BYTE* blob = NULL; DWORD blen = 0;
    EnterCriticalSection(&g_lock);
    if (g_pendingBlob) { blob = g_pendingBlob; blen = g_pendingLen; g_pendingBlob = NULL; g_pendingLen = 0; }
    LeaveCriticalSection(&g_lock);

    g_origReadRaw(rawfile, dst, len);   // keep the engine's file-position bookkeeping

    if (blob)
    {
        int n = (int)blen < len ? (int)blen : len;
        memcpy(dst, blob, n);
        if (n < len) memset((BYTE*)dst + n, 0, len - n);
        HeapFree(g_heap, 0, blob);
        InterlockedIncrement(&g_served);
        Log("override delivered: %lu bytes into a %d-byte read (served=%ld)", blen, len, g_served);
    }
}

// ---- Hook 2: only meaningful for the late-bound gsc_hook.dll path; the early
// d3d9 proxy leaves this call site untouched. ----
static int __cdecl ReadyHook(int type, const char* name)
{
    EnterCriticalSection(&g_lock);
    int ours = (name != NULL && g_readyName[0] && strcmp(name, g_readyName) == 0);
    LeaveCriticalSection(&g_lock);
    if (type == 0x27 && ours) return 1;
    return g_origReady(type, name);
}

#endif // GSC_HOOK_CORE_H
