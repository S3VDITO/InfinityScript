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
struct SptHeader;
typedef struct SptHeader SptHeader;

static FindAssetFn   g_orig        = NULL;
static AssetReadyFn  g_origReady   = NULL;
static ReadRawFileFn g_origReadRaw = NULL;

static HANDLE g_heap = NULL;
static HANDLE g_log  = INVALID_HANDLE_VALUE;
static CRITICAL_SECTION g_lock;
static LONG g_hits = 0, g_served = 0;
static char  g_root[MAX_PATH] = "custom_scripts";

static char  g_readyName[128] = {0};
static const char* g_dumpName = "maps/mp/gametypes/dm";   // study target
static volatile LONG g_dumpArmed = 0;
static SptHeader* g_dumpHeader = NULL;
// The loader reads a script in two DB_ReadRawFile calls: first the stack map
// (header + imports + string pool), then the bytecode. We deliver them in order.
static BYTE* g_pendingStack = NULL;    static DWORD g_pendingStackLen = 0;
static BYTE* g_pendingCode  = NULL;    static DWORD g_pendingCodeLen  = 0;
static SptHeader* g_pendingHeader = NULL;

struct SptHeader {
    unsigned int name;      // +0  SL name id
    unsigned int len;       // +4  compressed stack length
    unsigned int len2;      // +8  decompressed stack length (DB_ReadRawFile reads len2+1)
    unsigned int fieldC;    // +0xC CODE LENGTH
    unsigned int data;      // +0x10 pointer to asset start in fastfile memory
    unsigned int dataEnd;   // +0x14 pointer past the compressed stack = code starts at +1
};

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
    if (h == INVALID_HANDLE_VALUE)
    {
        if (_stricmp(name, g_dumpName) == 0) g_dumpArmed = 2;   // next raw read belongs to this script
        void* o = g_orig(type, nameSL, wait);
        if (g_dumpArmed == 2) g_dumpHeader = (SptHeader*)o;
        return o;
    }

    DWORD size = 0;
    BYTE* blob = ReadWholeFile(h, &size);
    CloseHandle(h);
    if (!blob) { Log("short read on %s", name); return g_orig(type, nameSL, wait); }

    // optional companion: <name>.code = bytecode. Without it only the stack map is
    // overridden and the engine keeps the stock code (useful for string-only edits).
    DWORD codeSize = 0; BYTE* code = NULL;
    char cpath[MAX_PATH]; _snprintf(cpath, sizeof(cpath) - 1, "%s.code", path);
    HANDLE hc = CreateFileA(cpath, GENERIC_READ, FILE_SHARE_READ, NULL, OPEN_EXISTING, 0, NULL);
    if (hc != INVALID_HANDLE_VALUE) { code = ReadWholeFile(hc, &codeSize); CloseHandle(hc); }

    SptHeader* orig = (SptHeader*)g_orig(type, nameSL, wait);
    if (!orig) { HeapFree(g_heap, 0, blob); if (code) HeapFree(g_heap, 0, code); return NULL; }

    if (g_dumpArmed == 0)
    {
        g_dumpArmed = 1;
        char dir[MAX_PATH]; _snprintf(dir, sizeof(dir) - 1, "%s\\orig_dump", g_root); CreateDirectoryA(dir, NULL);
        char dmp[MAX_PATH]; _snprintf(dmp, sizeof(dmp) - 1, "%s\\orig_dump\\dm_enginecode.bin", g_root);
        HANDLE hf = CreateFileA(dmp, GENERIC_WRITE, 0, NULL, CREATE_ALWAYS, 0, NULL);
        if (hf != INVALID_HANDLE_VALUE) { DWORD w; WriteFile(hf, (LPCVOID)(ULONG_PTR)(orig->dataEnd - 8), orig->fieldC + 16, &w, NULL); CloseHandle(hf); }
        Log("dumped engine code region: data=%X end=%X C=%u", orig->data, orig->dataEnd, orig->fieldC);
    }

    EnterCriticalSection(&g_lock);
    if (g_pendingStack) HeapFree(g_heap, 0, g_pendingStack);
    if (g_pendingCode)  HeapFree(g_heap, 0, g_pendingCode);
    g_pendingStack = blob; g_pendingStackLen = size;
    g_pendingCode  = code; g_pendingCodeLen  = codeSize;
    g_pendingHeader = orig;
    strncpy(g_readyName, name, sizeof(g_readyName) - 1); g_readyName[sizeof(g_readyName) - 1] = 0;
    LeaveCriticalSection(&g_lock);

    Log("override queued %s (stack %lu bytes, code %lu bytes; stock len=%u len2=%u) hits=%ld",
        name, size, codeSize, orig->len, orig->len2, g_hits);
    return orig;
}

// ---- Hook 3: the byte producer. Delivers the parked blob. ----
static void __cdecl ReadRawFileHook(void* rawfile, void* dst, int len)
{
    BYTE* blob = NULL; DWORD blen = 0; const char* which = "?";
    EnterCriticalSection(&g_lock);
    // Only the stack map arrives through DB_ReadRawFile. The bytecode is never read
    // through this call (the VM executes it straight from the asset), so a pending
    // code blob must NOT be delivered into the next unrelated read.
    if (g_pendingStack) { blob = g_pendingStack; blen = g_pendingStackLen; g_pendingStack = NULL; g_pendingStackLen = 0; which = "stack"; }
    LeaveCriticalSection(&g_lock);

    g_origReadRaw(rawfile, dst, len);   // keep the engine's file-position bookkeeping


    // Debug: when a stock script named g_dumpName is being loaded (no override), dump its
    // two raw reads (stack map, then bytecode) so the real Tekno format can be studied.
    // Debug: when the stock target script is loaded, also dump its engine-side bytecode
    // (lives in fastfile memory right after the compressed stack, header +0x14 +1, length +0xC).
    if (!blob && g_dumpArmed == 1 && g_dumpHeader)
    {
        char dir[MAX_PATH]; _snprintf(dir, sizeof(dir) - 1, "%s\\orig_dump", g_root); CreateDirectoryA(dir, NULL);
        char dmp[MAX_PATH]; _snprintf(dmp, sizeof(dmp) - 1, "%s\\orig_dump\\dm_enginecode.bin", g_root);
        HANDLE hf = CreateFileA(dmp, GENERIC_WRITE, 0, NULL, CREATE_ALWAYS, 0, NULL);
        if (hf != INVALID_HANDLE_VALUE) { DWORD w; WriteFile(hf, (LPCVOID)(ULONG_PTR)(g_dumpHeader->dataEnd - 8), g_dumpHeader->fieldC + 16, &w, NULL); CloseHandle(hf); Log("dumped engine code %u bytes", g_dumpHeader->fieldC); }
        g_dumpHeader = NULL;
    }
    if (!blob && g_dumpArmed && len > 8 && len < 0x20000)
    {
        char dir[MAX_PATH]; _snprintf(dir, sizeof(dir) - 1, "%s\\orig_dump", g_root); CreateDirectoryA(dir, NULL);
        char dmp[MAX_PATH]; _snprintf(dmp, sizeof(dmp) - 1, "%s\\orig_dump\\%s_%s.bin", g_root, "dm", g_dumpArmed == 2 ? "stack" : "code");
        HANDLE hf = CreateFileA(dmp, GENERIC_WRITE, 0, NULL, CREATE_ALWAYS, 0, NULL);
        if (hf != INVALID_HANDLE_VALUE) { DWORD w; WriteFile(hf, dst, len, &w, NULL); CloseHandle(hf); Log("dumped %s (%d bytes)", dmp, len); }
        g_dumpArmed--;
    }

    if (blob)
    {
        int n = (int)blen < len ? (int)blen : len;
        memcpy(dst, blob, n);
        if (n < len) memset((BYTE*)dst + n, 0, len - n);
        HeapFree(g_heap, 0, blob);
        InterlockedIncrement(&g_served);
        Log("override delivered %s: %lu bytes into a %d-byte read (served=%ld)", which, blen, len, g_served);

        // The engine executes the bytecode straight from fastfile memory, right after the
        // compressed stack blob (header +0x14 = end of stack; +0xC = code length). Patch our
        // code there too; it must fit into the stock code slot.
        if (which[0] == 's' && g_pendingCode && g_pendingHeader)
        {
            SptHeader* h = g_pendingHeader;
            // Code region starts at dataEnd+0 with a leading OP_End (0x00) marker that the
            // deserializer skips (it walks from +0x14 + 1). +0xC counts bytes AFTER that marker.
            BYTE* codeDst = (BYTE*)(ULONG_PTR)(h->dataEnd);
            DWORD cap = h->fieldC + 1;
            if (g_pendingCodeLen <= cap)
            {
                DWORD op = 0; MEMORY_BASIC_INFORMATION mbi; VirtualQuery(codeDst, &mbi, sizeof(mbi));
                Log("code region: dst=%X cap=%lu oldProtect=%08X state=%08X type=%08X", (unsigned)codeDst, cap, mbi.Protect, mbi.State, mbi.Type);
                Log("code BEFORE: %02X %02X %02X %02X %02X %02X | ours: %02X %02X %02X %02X %02X %02X",
                    codeDst[0], codeDst[1], codeDst[2], codeDst[3], codeDst[4], codeDst[5],
                    g_pendingCode[0], g_pendingCode[1], g_pendingCode[2], g_pendingCode[3], g_pendingCode[4], g_pendingCode[5]);
                VirtualProtect(codeDst, cap, PAGE_EXECUTE_READWRITE, &op);
                memcpy(codeDst, g_pendingCode, g_pendingCodeLen);
                if (g_pendingCodeLen < cap) memset(codeDst + g_pendingCodeLen, 0, cap - g_pendingCodeLen);
                VirtualProtect(codeDst, cap, op, &op);
                h->fieldC = g_pendingCodeLen - 1;   // exclude the leading OP_End marker
                Log("code patched in place: %lu bytes (stock slot %lu)", g_pendingCodeLen, cap);
            }
            else
            {
                Log("code too big for stock slot (%lu > %lu) - stack-only override", g_pendingCodeLen, cap);
            }
            HeapFree(g_heap, 0, g_pendingCode); g_pendingCode = NULL; g_pendingCodeLen = 0;
            g_pendingHeader = NULL;
        }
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
