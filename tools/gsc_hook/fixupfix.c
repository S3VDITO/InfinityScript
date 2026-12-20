// fixupfix.c - Scr_FixupFarCalls (FUN_004D6950)(int* codeptrFix, char flag).
// Ghidra: it walks the script object's imported functions and, for each, patches the 3-byte
// far-call operand with (func - site)*4. When codeptrFix[1] == 0 (the script has no code base to
// fix up against) it raises Scr_Error("unknown function") at 0x4D69EE/0x4D6A05 BEFORE looking at
// anything else. Brand-new scripts loaded from custom_scripts/ are linked through this path with
// codeptrFix[1] == 0 (the engine only fills that for FastFile scripts), so every NEW script turned
// the next stock script's fixup pass into a fatal error. Hook: if codeptrFix[1] == 0 -> return 0
// quietly (nothing to patch); otherwise run the original.
#include <windows.h>
#include <stdio.h>
#include "hook_core.h"

#define SCR_FIXUP 0x4D6950
typedef int (__cdecl *FixupFn)(int* codeptrFix, char flag);
static BYTE g_stub[32];
static LONG g_skipped = 0;

static int __cdecl FixupHook(int* codeptrFix, char flag)
{
    if (!codeptrFix || codeptrFix[1] == 0)
    {
        if (InterlockedIncrement(&g_skipped) < 10) Log("fixup: skipped (no code base) codeptrFix=%p flag=%d", codeptrFix, flag);
        return 0;
    }
    return ((FixupFn)g_stub)(codeptrFix, flag);
}

void InstallFixupFix(void)
{
    BYTE* fn = (BYTE*)SCR_FIXUP;
    static const int PROLOGUE = 8;   // 83 EC 08 | 55 | 8B 6C 24 10
    memcpy(g_stub, fn, PROLOGUE);
    g_stub[PROLOGUE] = 0xE9;
    *(LONG*)(g_stub + PROLOGUE + 1) = (LONG)((LONG_PTR)(fn + PROLOGUE) - (LONG_PTR)(g_stub + PROLOGUE + 5));
    DWORD op; VirtualProtect(g_stub, sizeof(g_stub), PAGE_EXECUTE_READWRITE, &op);
    VirtualProtect(fn, PROLOGUE, PAGE_EXECUTE_READWRITE, &op);
    fn[0] = 0xE9;
    *(LONG*)(fn + 1) = (LONG)((LONG_PTR)(void*)FixupHook - (LONG_PTR)(fn + 5));
    memset(fn + 5, 0x90, PROLOGUE - 5);
    VirtualProtect(fn, PROLOGUE, op, &op);
    Log("fixup: Scr_FixupFarCalls hooked");
}
