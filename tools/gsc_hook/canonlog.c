// canonlog.c - FUN_004D6DA0(name) -> canonical user-string id (idx + 0x826A).
// Ghidra: this is the engine's canonical string table (hash % 0xFFF at DAT_01bf84cc, names at +0x4000).
// Called from 0x4D96E0 (script function registration) and 0x4DE81A (inline name in the linker).
// Recording every (name -> id) gives the "name -> engine function id" table that gsc-tool's own
// slot numbers (different id space) have to be translated into.
#include <windows.h>
#include <stdio.h>
#include "hook_core.h"

#define CANON 0x4D6DA0
typedef int (__cdecl *CanonFn)(const char* name);
static BYTE g_canStub[48];
typedef struct { int id; char name[64]; } CanonRec;
static CanonRec g_can[65536];
static LONG g_canN = 0;
static CRITICAL_SECTION g_canCs; static BOOL g_canCsInit = FALSE;

static int __cdecl CanonHook(const char* name)
{
    int id = ((CanonFn)g_canStub)(name);
    if (name && name[0])
    {
        LONG k = InterlockedIncrement(&g_canN) - 1;
        if (k >= 0 && k < 65536)
        {
            g_can[k].id = id; int i = 0; for (; name[i] && i < 62; i++) g_can[k].name[i] = name[i]; g_can[k].name[i] = 0;
        }
    }
    return id;
}

void CanonDump(void)
{
    char p[MAX_PATH]; GetTempPathA(sizeof(p)-1, p); strncat(p, "canon_ids.txt", sizeof(p)-strlen(p)-1);
    HANDLE h = CreateFileA(p, GENERIC_WRITE, FILE_SHARE_READ, NULL, CREATE_ALWAYS, 0, NULL);
    if (h == INVALID_HANDLE_VALUE) return;
    char line[160]; DWORD w;
    LONG n = g_canN; if (n > 65536) n = 65536;
    for (LONG i = 0; i < n; i++)
    {
        int len = _snprintf(line, sizeof(line) - 1, "%d %s\r\n", g_can[i].id, g_can[i].name);
        WriteFile(h, line, len, &w, NULL);
    }
    CloseHandle(h);
    Log("canon: dumped %ld name->id records", n);
}

void InstallCanonLog(void)
{
    BYTE* fn = (BYTE*)CANON;
    static const int PROLOGUE = 8;   // 51 53 55 56 | 8B 74 24 14  (4 pushes + MOV ESI,[ESP+0x14])
    memcpy(g_canStub, fn, PROLOGUE);
    g_canStub[PROLOGUE] = 0xE9;
    *(LONG*)(g_canStub + PROLOGUE + 1) = (LONG)((LONG_PTR)(fn + PROLOGUE) - (LONG_PTR)(g_canStub + PROLOGUE + 5));
    DWORD op; VirtualProtect(g_canStub, sizeof(g_canStub), PAGE_EXECUTE_READWRITE, &op);
    VirtualProtect(fn, PROLOGUE, PAGE_EXECUTE_READWRITE, &op);
    fn[0] = 0xE9;
    *(LONG*)(fn + 1) = (LONG)((LONG_PTR)(void*)CanonHook - (LONG_PTR)(fn + 5));
    memset(fn + 5, 0x90, PROLOGUE - 5);
    VirtualProtect(fn, PROLOGUE, op, &op);
    Log("canon: hooked FUN_004D6DA0");
}
