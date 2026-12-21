// caselog.c - linker (FUN_004DE8D0) case-3 entry 0x4DEAED tracer.
// Case 3 is the "consume one stack string entry" path (GetString 0x0A / EvalFieldVariable 0x37).
// Logging the code cursor (ESI), the opcode, the stack cursor before and after, and the bytes
// consumed tells exactly where the stack walk diverges from gsc-tool's disassembly order.
#include <windows.h>
#include <stdio.h>
#include "hook_core.h"

#define CASE3 0x4DEAED
#define STK_CUR (*(DWORD*)0x1F3BB78)
#define STK_BASE (*(DWORD*)0x1F3E3F8)
#define STK_END (*(DWORD*)0x1F3E3FC)

static BYTE g_c3stub[32];
static DWORD g_esi;
static DWORD g_before;
static DWORD g_op;
static LONG g_n = 0;

static void __cdecl Case3After(void)
{
    if (g_esi >= 0x22C00000 && g_esi < 0x23000000)
    {
        DWORD after = STK_CUR;
        if (InterlockedIncrement(&g_n) < 3000)
        {
            const BYTE* p = (const BYTE*)(STK_BASE + g_before);
            int len = (int)(after - g_before); if (len > 40) len = 40;
            char hex[128]; int k = 0;
            for (int i = 0; i < len && k < 120; i++) k += _snprintf(hex + k, 4, "%02X ", p[i]);
            hex[k] = 0;
            const char* s = (len >= 2 && p[0] == 0 && p[1] == 0) ? (const char*)p + 2 : "";
            Log("case3: code=%08X op=%02X stk +%u -> +%u  [%s] '%s'", g_esi - 1, *(BYTE*)(g_esi - 1), g_before, after, hex, s);
        }
    }
}

// Simpler + exact: hook FUN_004DE7B0 itself (called only from case 3): (out char** name) -> len.
// Log before/after cursor for calls whose return address is in the walker (0x4DEAF1) while the
// code cursor ESI (saved by the walker in its frame? no - ESI is live) - we log the caller retaddr
// and the stack bytes instead.
typedef int (__cdecl *ReadStrFn)(char** out);
static BYTE g_rsStub[32];
typedef struct { DWORD before, after; DWORD retaddr; WORD raw; char name[48]; } CaseStrRec;
static CaseStrRec g_rec[8192];
static LONG g_recN = 0;
static int __cdecl ReadStrHook(char** out)
{
    DWORD before = STK_CUR;
    const BYTE* p = (const BYTE*)(STK_BASE + before);
    DWORD retaddr = *(DWORD*)_AddressOfReturnAddress();
    int r = ((ReadStrFn)g_rsStub)(out);
    DWORD after = STK_CUR;
    LONG k = InterlockedIncrement(&g_recN) - 1;
    if (k >= 0 && k < 8192)
    {
        g_rec[k].before = before; g_rec[k].after = after; g_rec[k].retaddr = retaddr;
        g_rec[k].raw = (WORD)(p[0] | (p[1] << 8));
        g_rec[k].name[0] = 0;
        if (g_rec[k].raw == 0) { const char* q = (const char*)p + 2; int i = 0; for (; q[i] && i < 46; i++) g_rec[k].name[i] = q[i]; g_rec[k].name[i] = 0; }
    }
    return r;
}
void Case3Dump(void)
{
    LONG n = g_recN; if (n > 8192) n = 8192;
    for (LONG i = 0; i < n; i++) Log("casestr[%ld]: +%u -> +%u raw=%u ret=%08X '%s'", i, g_rec[i].before, g_rec[i].after, g_rec[i].raw, g_rec[i].retaddr, g_rec[i].name);
    Log("casestr: dumped %ld records", n);
}
void InstallCase3Log(void)
{
    BYTE* fn = (BYTE*)0x4DE7B0;
    static const int PROLOGUE = 6;   // 8B 0D 78 BB F3 01 = MOV ECX,[0x1F3BB78]
    memcpy(g_rsStub, fn, PROLOGUE);
    g_rsStub[PROLOGUE] = 0xE9;
    *(LONG*)(g_rsStub + PROLOGUE + 1) = (LONG)((LONG_PTR)(fn + PROLOGUE) - (LONG_PTR)(g_rsStub + PROLOGUE + 5));
    DWORD op; VirtualProtect(g_rsStub, sizeof(g_rsStub), PAGE_EXECUTE_READWRITE, &op);
    VirtualProtect(fn, PROLOGUE, PAGE_EXECUTE_READWRITE, &op);
    fn[0] = 0xE9;
    *(LONG*)(fn + 1) = (LONG)((LONG_PTR)(void*)ReadStrHook - (LONG_PTR)(fn + 5));
    fn[5] = 0x90;
    VirtualProtect(fn, PROLOGUE, op, &op);
    Log("casestr: hooked FUN_004DE7B0 (recording)");
}
