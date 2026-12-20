// stockdump.c - dump every stock script's STACK (the string/constant table the engine's linker
// walks) as it is streamed in by DB_ReadRawFile (FUN_004589D0(rawfile*, dst, len)). Written to
// <root>/_stock/<n>.stack; the file name is a running counter, the script name is resolved later
// from the rawfile's name field (rawfile[0]) when needed. These stacks carry the engine's real
// canonical ids for far-call targets, which is what gsc-tool cannot know.
#include <windows.h>
#include <stdio.h>
#include "hook_core.h"

#define DB_READ_RAW 0x4589D0
typedef void (__cdecl *ReadRawFn)(void* rawfile, void* dst, int len);
static BYTE g_stub[32];
static LONG g_n = 0;

static void __cdecl ReadRawHook(void* rawfile, void* dst, int len)
{
    ((ReadRawFn)g_stub)(rawfile, dst, len);
    if (!dst || len <= 0 || len > 0x40000) return;
    const char* nm = rawfile ? *(const char**)rawfile : NULL;   // rawfile->name
    if (!nm || !nm[0] || _strnicmp(nm, "maps/", 5) == 0 || strstr(nm, "/bots/")) { /* stock scripts only: names are canonical ids ("366") or "maps/..." */ }
    __try
    {
        char root[MAX_PATH]; _snprintf(root, sizeof(root) - 1, "%s\\_stock\\", g_root); root[sizeof(root)-1] = 0;
        CreateDirectoryA(root, NULL);
        char full[MAX_PATH];
        if (nm && nm[0]) _snprintf(full, sizeof(full) - 1, "%s%s.stack", root, nm); else _snprintf(full, sizeof(full) - 1, "%s_%ld.stack", root, InterlockedIncrement(&g_n));
        full[sizeof(full)-1] = 0;
        for (char* q = full + strlen(root); *q; q++) if (*q == '/' || *q == '\\') { *q = 0; CreateDirectoryA(full, NULL); *q = '\\'; }
        HANDLE h = CreateFileA(full, GENERIC_WRITE, FILE_SHARE_READ, NULL, CREATE_ALWAYS, 0, NULL);
        if (h == INVALID_HANDLE_VALUE) return;
        DWORD w; WriteFile(h, dst, (DWORD)len, &w, NULL); CloseHandle(h);
        if (InterlockedIncrement(&g_n) < 500) Log("stock dump: %s (%d)", nm ? nm : "?", len);
    }
    __except (EXCEPTION_EXECUTE_HANDLER) { }
}

void InstallStockDump(void)
{
    BYTE* fn = (BYTE*)DB_READ_RAW;
    static const int PROLOGUE = 6;   // 83 EC 3C | 53 56 57  (next is a 5-byte push: keep it whole)
    memcpy(g_stub, fn, PROLOGUE);
    g_stub[PROLOGUE] = 0xE9;
    *(LONG*)(g_stub + PROLOGUE + 1) = (LONG)((LONG_PTR)(fn + PROLOGUE) - (LONG_PTR)(g_stub + PROLOGUE + 5));
    DWORD op; VirtualProtect(g_stub, sizeof(g_stub), PAGE_EXECUTE_READWRITE, &op);
    VirtualProtect(fn, PROLOGUE, PAGE_EXECUTE_READWRITE, &op);
    fn[0] = 0xE9;
    *(LONG*)(fn + 1) = (LONG)((LONG_PTR)(void*)ReadRawHook - (LONG_PTR)(fn + 5));
    *(fn + 5) = 0x90;
    VirtualProtect(fn, PROLOGUE, op, &op);
    Log("stockdump: hooked DB_ReadRawFile");
}
