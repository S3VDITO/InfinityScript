// exitlog.c - catch silent process termination (EXITCODE=0 with an empty console): detour
// kernel32!ExitProcess and msvcrt!exit/_exit, log the return address chain before continuing.
#include <windows.h>
#include <stdio.h>
#include "hook_core.h"

typedef void (WINAPI *ExitProcessFn)(UINT code);
typedef void (__cdecl *CrtExitFn)(int code);
static ExitProcessFn g_origExitProcess;
static CrtExitFn g_origExit, g_orig__exit;
static volatile LONG g_inExit = 0;

static void LogCallers(const char* tag, int code)
{
    if (InterlockedIncrement(&g_inExit) != 1) return;
    Log("EXIT: %s code=%d", tag, code);
    DWORD* ebp; __asm { mov ebp, ebp }
    for (int i = 0; i < 12; i++)
    {
        __try {
            DWORD* frame = (DWORD*)*ebp; if (!frame || (ULONG_PTR)frame < 0x10000) break;
            DWORD ret = frame[1]; ebp = (DWORD*)frame;
            if (ret < 0x400000 || ret > 0x600000) { if (ret > 0x70000000) continue; else if (ret) { Log("EXIT:   ret=%08X (non-image)", ret); continue; } }
            HMODULE hm = NULL; char mod[MAX_PATH] = "?";
            GetModuleHandleExA(GET_MODULE_HANDLE_EX_FLAG_FROM_ADDRESS | GET_MODULE_HANDLE_EX_FLAG_UNCHANGED_REFCOUNT, (LPCSTR)ret, &hm);
            if (hm) GetModuleFileNameA(hm, mod, MAX_PATH);
            Log("EXIT:   ret=%08X (%s+0x%X)", ret, strrchr(mod, '\\') ? strrchr(mod, '\\') + 1 : mod, hm ? ret - (DWORD)hm : 0);
        } __except(EXCEPTION_EXECUTE_HANDLER) { break; }
    }
}

typedef void (NTAPI *RtlExitFn)(int);
static RtlExitFn g_origRtlExit; static ExitProcessFn g_origExitProcessKB;
static void NTAPI ExitProcessHook2(int code) { LogCallers("RtlExitUserProcess", code); g_origRtlExit(code); }
static void WINAPI ExitProcessHook(UINT code) { LogCallers("ExitProcess", (int)code); g_origExitProcess(code); }
static void __cdecl ExitHook(int code) { LogCallers("exit", code); g_origExit(code); }
static void __cdecl _ExitHook(int code) { LogCallers("_exit", code); g_orig__exit(code); }

static void Patch(LPVOID target, LPVOID hook, LPVOID* orig, int prologueLen)
{
    BYTE* fn = (BYTE*)target; BYTE* stub = (BYTE*)VirtualAlloc(NULL, 64, MEM_COMMIT | MEM_RESERVE, PAGE_EXECUTE_READWRITE);
    memcpy(stub, fn, prologueLen); stub[prologueLen] = 0xE9;
    *(LONG*)(stub + prologueLen + 1) = (LONG)((LONG_PTR)(fn + prologueLen) - (LONG_PTR)(stub + prologueLen + 5));
    *orig = stub;
    DWORD op; VirtualProtect(fn, prologueLen, PAGE_EXECUTE_READWRITE, &op);
    fn[0] = 0xE9; *(LONG*)(fn + 1) = (LONG)((LONG_PTR)hook - (LONG_PTR)(fn + 5));
    if (prologueLen > 5) memset(fn + 5, 0x90, prologueLen - 5);
    VirtualProtect(fn, prologueLen, op, &op);
}

void InstallExitLog(void)
{
    HMODULE k32 = GetModuleHandleA("kernel32.dll"); HMODULE crt = GetModuleHandleA("msvcrt.dll");
    if (k32) { FARPROC p = GetProcAddress(k32, "ExitProcess"); BYTE* fn = (BYTE*)p;
        int pl = (fn[0] == 0xFF && fn[1] == 0x25) ? 6 : 5;   // jmp [import] or standard
        if (fn[0] == 0xFF && fn[1] == 0x25) { // forwarded: patch the real target
            LPVOID real = *(LPVOID*)(*(DWORD*)(fn + 2)); fn = (BYTE*)real; pl = 5; }
        Patch(fn, (LPVOID)ExitProcessHook, (LPVOID*)&g_origExitProcess, pl); Log("EXIT: ExitProcess hooked @%p", fn); }
    HMODULE ntdll = GetModuleHandleA("ntdll.dll");
    if (ntdll) { FARPROC p = GetProcAddress(ntdll, "RtlExitUserProcess"); if (p) { Patch((LPVOID)p, (LPVOID)ExitProcessHook2, (LPVOID*)&g_origRtlExit, 5); Log("EXIT: RtlExitUserProcess hooked @%p", (void*)p); } }
    HMODULE kb = GetModuleHandleA("kernelbase.dll");
    if (kb) { FARPROC p = GetProcAddress(kb, "ExitProcess"); if (p) { Patch((LPVOID)p, (LPVOID)ExitProcessHook, (LPVOID*)&g_origExitProcessKB, 5); Log("EXIT: kernelbase!ExitProcess hooked"); } }
    if (crt) { FARPROC p = GetProcAddress(crt, "exit"); if (p) { Patch((LPVOID)p, (LPVOID)ExitHook, (LPVOID*)&g_origExit, 5); Log("EXIT: exit hooked"); }
                 p = GetProcAddress(crt, "_exit"); if (p) { Patch((LPVOID)p, (LPVOID)_ExitHook, (LPVOID*)&g_orig__exit, 5); Log("EXIT: _exit hooked"); } }
}
