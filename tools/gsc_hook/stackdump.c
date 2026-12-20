// stackdump.c - FUN_004D96B0(stack, size): final pass over a loaded script's stack (Ghidra: translates
// every far-call pair into canonical ids). Dump each stack to Temp\stk\<size>_<seq>.bin so stock
// function ids (which live in the stacks as bare u16) can be mapped to names by position.
#include <windows.h>
#include <stdio.h>
#include "hook_core.h"

#define COPYFN 0x4D96B0
typedef void (__cdecl *CopyFn)(const unsigned char* stack, int size);
static BYTE g_cpStub[32];
static LONG g_seq = 0;

static void __cdecl CopyHook(const unsigned char* stack, int size)
{
    if (stack && size > 0 && size < 0x40000)
    {
        char dir[MAX_PATH]; GetTempPathA(sizeof(dir)-1, dir); strncat(dir, "gsc_stk", sizeof(dir)-strlen(dir)-1); CreateDirectoryA(dir, NULL);
        char p[MAX_PATH]; LONG k = InterlockedIncrement(&g_seq);
        extern char g_lastScriptName[];
        char nm[128]; strncpy(nm, g_lastScriptName, 127); nm[127] = 0;
        for (char* q = nm; *q; q++) if (*q == '/') *q = '\\';
        char sub[MAX_PATH]; _snprintf(sub, sizeof(sub)-1, "%s\\%s", dir, nm); sub[sizeof(sub)-1] = 0;
        char* d2 = strrchr(sub, '\\'); if (d2) { *d2 = 0; CreateDirectoryA(sub, NULL); *d2 = '\\'; }
        _snprintf(p, sizeof(p)-1, "%s.stack", sub);
        HANDLE h = CreateFileA(p, GENERIC_WRITE, 0, NULL, CREATE_ALWAYS, 0, NULL);
        if (h != INVALID_HANDLE_VALUE) { DWORD w; WriteFile(h, stack, size, &w, NULL); CloseHandle(h); }
    }
    ((CopyFn)g_cpStub)(stack, size);
}

void InstallStackDump(void)
{
    BYTE* fn = (BYTE*)COPYFN;
    static const int PROLOGUE = 6;   // 56 57 | 8B 7C 24 0C  (PUSH ESI; PUSH EDI; MOV EDI,[ESP+0xC])
    memcpy(g_cpStub, fn, PROLOGUE);
    g_cpStub[PROLOGUE] = 0xE9;
    *(LONG*)(g_cpStub + PROLOGUE + 1) = (LONG)((LONG_PTR)(fn + PROLOGUE) - (LONG_PTR)(g_cpStub + PROLOGUE + 5));
    DWORD op; VirtualProtect(g_cpStub, sizeof(g_cpStub), PAGE_EXECUTE_READWRITE, &op);
    VirtualProtect(fn, PROLOGUE, PAGE_EXECUTE_READWRITE, &op);
    fn[0] = 0xE9;
    *(LONG*)(fn + 1) = (LONG)((LONG_PTR)(void*)CopyHook - (LONG_PTR)(fn + 5));
    fn[5] = 0x90;
    VirtualProtect(fn, PROLOGUE, op, &op);
    Log("stkdump: hooked FUN_004D96B0");
}
