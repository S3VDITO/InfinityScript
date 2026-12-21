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

// --- far-call displacement bridge ------------------------------------------------------------
// FUN_004D6800 (Scr_GetFarFunction, called by the script loader's walker) writes the 3-BYTE
// operand (scriptBase - callSite) * 4. 24 bits sign-extended: |address delta| must stay under
// 0x200000. Our new-script code blocks live at 0x22BFxxxx while stock script bases sit in the
// hunk (~0x1F4xxxx) - deltas of ~0xD00000 overflow, and the first EXECUTED far call into stock
// jumps into garbage (AV eip ~0x1DCxxxx). The link itself succeeds (funfar log shows 1400+
// resolves), so the fix must rewrite the operand AFTER the original.
//
// Bridge: wrap the patcher, resolve the true target with the engine's own lookups (same calls,
// same order as the original), and when the delta does not fit, repoint the operand at a near
// THUNK in our arena: `jmp rel32` reaches +-2GB, i.e. anywhere from anywhere.
//
// NOTE: farlog.c hooks the same address (FarFnHook). The chain is farlog -> (stub) -> here is
// NOT used: this hook re-hooks the ORIGINAL prologue copied by farlog's stub is impossible.
// Instead InstallFarFixupBridge re-patches 0x4D6800 AFTER InstallFarLog, so the prologue the
// bridge copies is farlog's E9 - the bridge stub therefore must JUMP INTO farlog's hook first.
// Simplest correct chain: bridge hook -> call farlog's FarFnHook via its stub? Not exposed.
// Resolution: the bridge REPLACES the farlog hook (farlog only logs; acceptable to lose).

#include <windows.h>
#include <stdio.h>
#include "hook_core.h"

typedef void (__cdecl *FarFixupRawFn)(unsigned int a1, unsigned int a2, char* codeptr);
typedef unsigned int (__cdecl *ResolveFn)(unsigned int rec, unsigned int id);
typedef void (__cdecl *RecPairFn)(unsigned int* out1, unsigned int* out2);
#define FAR_FIXUP_RAW   ((FarFixupRawFn)g_farfixupStub)
#define SL_LOOKUP       ((ResolveFn)0x4D8910)
#define SL_ADDROF       ((ResolveFn)0x4D90A0)
#define SCRIPT_RECS     ((RecPairFn)0x4D6770)
#define FF_SCRIPT_TABLE (*(unsigned int*)0x1BF84C0)

static BYTE g_farfixupStub[32];
static LONG g_farfixupBridged = 0;
static LONG g_farfixupCalls = 0;

static BYTE* g_thunkArena = NULL;
static SIZE_T g_thunkUsed = 0;
#define THUNK_ARENA_SIZE 0x10000

static BYTE* GetThunkFor(unsigned int target)
{
    if (!g_thunkArena)
    {
        g_thunkArena = (BYTE*)VirtualAlloc(NULL, THUNK_ARENA_SIZE, MEM_COMMIT | MEM_RESERVE, PAGE_EXECUTE_READWRITE);
        if (!g_thunkArena) return NULL;
        g_thunkUsed = 0;
    }
    BYTE* thunk = g_thunkArena + g_thunkUsed;
    g_thunkUsed += 8;
    thunk[0] = 0xE9;   // jmp rel32: +-2GB, reaches the stock hunk from our arena
    *(LONG*)(thunk + 1) = (LONG)((LONG_PTR)target - ((LONG_PTR)thunk + 5));
    DWORD op; VirtualProtect(thunk, 8, PAGE_EXECUTE_READWRITE, &op);
    return thunk;
}

static void __cdecl FarFixupHook(unsigned int a1, unsigned int a2, char* codeptr)
{
    unsigned int funcAddr = 0;
    if (++g_farfixupCalls && codeptr)
    {
        __try
        {
            unsigned int rec1 = 0, rec2 = 0;
            SCRIPT_RECS(&rec1, &rec2);
            unsigned int entry = SL_LOOKUP(FF_SCRIPT_TABLE, a1);
            if (entry)
            {
                unsigned long long addrPair = SL_ADDROF(FF_SCRIPT_TABLE, entry);
                if (((addrPair >> 32) & 0xFFFFFFFFULL) == 0 && a2)
                {
                    unsigned int e2 = SL_LOOKUP(rec1, a2);
                    if (e2) funcAddr = SL_ADDROF(rec1, e2);
                }
            }
        }
        __except (EXCEPTION_EXECUTE_HANDLER) { funcAddr = 0; }
    }

    FAR_FIXUP_RAW(a1, a2, codeptr);   // original writes its (possibly overflowing) operand

    if (funcAddr && codeptr)
    {
        LONG delta = (LONG)((LONG_PTR)funcAddr - (LONG_PTR)codeptr);
        if (delta > 0x1FFFFF || delta < -0x200000)
        {
            BYTE* thunk = GetThunkFor(funcAddr);
            if (thunk)
            {
                LONG tdisp = (LONG)((LONG_PTR)thunk - (LONG_PTR)codeptr) * 4;
                codeptr[0] = (char)tdisp;
                codeptr[1] = (char)((unsigned int)tdisp >> 8);
                codeptr[2] = (char)((unsigned int)tdisp >> 16);
                if (g_farfixupBridged < 60)
                {
                    g_farfixupBridged++;
                    Log("fixup: bridged site %p func %08X -> thunk %p (delta %d)", codeptr, funcAddr, thunk, delta);
                }
            }
        }
    }
}

void InstallFarFixupBridge(void)
{
    BYTE* fn = (BYTE*)0x4D6800;
    static const int PROLOGUE = 8;   // 83 EC 18 56 8B 74 24 20 - no relative instructions
    memcpy(g_farfixupStub, fn, PROLOGUE);
    g_farfixupStub[PROLOGUE] = 0xE9;
    *(LONG*)(g_farfixupStub + PROLOGUE + 1) = (LONG)((LONG_PTR)(fn + PROLOGUE) - (LONG_PTR)(g_farfixupStub + PROLOGUE + 5));
    DWORD op; VirtualProtect(g_farfixupStub, sizeof(g_farfixupStub), PAGE_EXECUTE_READWRITE, &op);
    VirtualProtect(fn, PROLOGUE, PAGE_EXECUTE_READWRITE, &op);
    fn[0] = 0xE9;
    *(LONG*)(fn + 1) = (LONG)((LONG_PTR)(void*)FarFixupHook - (LONG_PTR)(fn + 5));
    memset(fn + 5, 0x90, PROLOGUE - 5);
    VirtualProtect(fn, PROLOGUE, op, &op);
    Log("fixup: far-call displacement bridge installed @ %p (replaces farlog hook)", fn);
}
