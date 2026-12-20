// stockdump.c - dump every stock script's STACK (the string/constant table the engine's linker
// walks) under its engine name, so gsc_hook can learn the real canonical ids of far-call targets.
//
// Flow in the engine: Scr_LoadScript 0x4D7080 -> 0x4D6F30 -> DB_FindXAssetHeader + DB_ReadRawFile
// (0x4589D0(rawfile*, dst, len): streams the whole stack into dst) -> Scr_LoadScriptFromFile
// (0x4D6B10(..., stackBuf, count, nameId): links it). We capture (dst, len) in the first hook and
// name it in the second (nameId -> DAT_01cbb980 entry, the "%s" the engine prints "%s.gsc" with).
#include <windows.h>
#include <stdio.h>
#include "hook_core.h"

#define DB_READ_RAW        0x4589D0
#define SCR_LOAD_FROM_FILE 0x4D6B10
typedef void (__cdecl *ReadRawFn)(void* rawfile, void* dst, int len);
typedef void (__cdecl *LoadFromFileFn)(int a, int b, int c, int stackBuf, int count, int nameId);
static BYTE g_stubRead[32], g_stubLoad[32];
static BYTE* g_lastBuf = NULL; static DWORD g_lastLen = 0; static LONG g_n = 0;

static void __cdecl ReadRawHook(void* rawfile, void* dst, int len)
{
    ((ReadRawFn)g_stubRead)(rawfile, dst, len);
    // only the script-stack reads: the walker's buffer (DAT_01f3e3f8) is the destination
    {
        static LONG k = 0;
        if (InterlockedIncrement(&k) < 400) Log("rawread: rawfile=%p dst=%p len=%d walker=%p", rawfile, dst, len, *(void**)0x1F3E3F8);
    }
    if (dst && len > 0 && len < 0x40000 && dst == *(void**)0x1F3E3F8) { g_lastBuf = (BYTE*)dst; g_lastLen = (DWORD)len; }
}

static void __cdecl LoadFromFileHook(int a, int b, int c, int stackBuf, int count, int nameId)
{
    ((LoadFromFileFn)g_stubLoad)(a, b, c, stackBuf, count, nameId);
    __try
    {
        // The stack lives in the walker's buffer DAT_01f3e3f8 (not param_4); its length is whatever
        // DB_ReadRawFile streamed last (the stack is read right before this call).
        BYTE* buf = *(BYTE**)0x1F3E3F8;
        if (!buf || !g_lastLen) return;
        char* base = *(char**)0x1CBB980;
        const char* nm = base ? (const char*)(base + 4 + (size_t)nameId * 12) : NULL;
        if (!nm || !nm[0]) return;
        char root[MAX_PATH]; _snprintf(root, sizeof(root) - 1, "%s\\_stock\\", g_root); root[sizeof(root)-1] = 0;
        CreateDirectoryA(root, NULL);
        char full[MAX_PATH]; _snprintf(full, sizeof(full) - 1, "%s%s.stack", root, nm); full[sizeof(full)-1] = 0;
        if (GetFileAttributesA(full) != INVALID_FILE_ATTRIBUTES) return;
        HANDLE h = CreateFileA(full, GENERIC_WRITE, FILE_SHARE_READ, NULL, CREATE_ALWAYS, 0, NULL);
        if (h == INVALID_HANDLE_VALUE) return;
        DWORD w; WriteFile(h, buf, g_lastLen, &w, NULL); CloseHandle(h);
        if (InterlockedIncrement(&g_n) < 600) Log("stock dump: %s (%lu) count=%d", nm, g_lastLen, count);
    }
    __except (EXCEPTION_EXECUTE_HANDLER) { Log("stock dump: exception (nameId=%d)", nameId); }
}

static void HookAt(BYTE* fn, int prologue, void* target, BYTE* stub)
{
    memcpy(stub, fn, prologue);
    stub[prologue] = 0xE9;
    *(LONG*)(stub + prologue + 1) = (LONG)((LONG_PTR)(fn + prologue) - (LONG_PTR)(stub + prologue + 5));
    DWORD op; VirtualProtect(stub, 32, PAGE_EXECUTE_READWRITE, &op);
    VirtualProtect(fn, prologue, PAGE_EXECUTE_READWRITE, &op);
    fn[0] = 0xE9;
    *(LONG*)(fn + 1) = (LONG)((LONG_PTR)target - (LONG_PTR)(fn + 5));
    memset(fn + 5, 0x90, prologue - 5);
    VirtualProtect(fn, prologue, op, &op);
}

void InstallStockDump(void)
{
    HookAt((BYTE*)DB_READ_RAW, 6, (void*)ReadRawHook, g_stubRead);          // 83 EC 3C | 53 56 57
    HookAt((BYTE*)SCR_LOAD_FROM_FILE, 11, (void*)LoadFromFileHook, g_stubLoad); // 83 EC 10 | 8B 4C 24 20 | 8B 54 24 28
    Log("stockdump: hooked DB_ReadRawFile + Scr_LoadScriptFromFile");
}
