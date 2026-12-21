// exitlog.c - catch silent process termination (EXITCODE=0 with an empty console): detour
// ExitProcess / RtlExitUserProcess / TerminateProcess / CRT exit / _exit and log the return
// address chain before continuing. Log() is serialised and non-blocking (see hook_core.h).
#include <windows.h>
#include <stdio.h>
#include "hook_core.h"

typedef void (WINAPI *ExitProcessFn)(UINT code);
typedef void (__cdecl *CrtExitFn)(int code);
typedef void (NTAPI *RtlExitFn)(int code);
typedef BOOL (WINAPI *TerminateProcessFn)(HANDLE, UINT);
static ExitProcessFn g_origExitProcess, g_origExitProcessKB;
static CrtExitFn g_origExit, g_orig__exit;
static RtlExitFn g_origRtlExit;
static TerminateProcessFn g_origTerm;
static volatile LONG g_inExit = 0;

static void LogCallers(const char* tag, int code)
{
    if (InterlockedIncrement(&g_inExit) != 1) return;
    Log("EXIT: %s code=%d", tag, code);
    DWORD* ebp; __asm { mov ebp, ebp }
    for (int i = 0; i < 14; i++)
    {
        __try {
            DWORD* frame = (DWORD*)*ebp; if (!frame || (ULONG_PTR)frame < 0x10000 || (ULONG_PTR)frame > 0x2000000) break;
            DWORD ret = frame[1]; ebp = (DWORD*)frame;
            if (!ret) break;
            HMODULE hm = NULL; char mod[MAX_PATH] = "?";
            GetModuleHandleExA(GET_MODULE_HANDLE_EX_FLAG_FROM_ADDRESS | GET_MODULE_HANDLE_EX_FLAG_UNCHANGED_REFCOUNT, (LPCSTR)ret, &hm);
            if (hm) { GetModuleFileNameA(hm, mod, MAX_PATH); char* b = strrchr(mod, (int)'\\'); if (b) { char nm[MAX_PATH]; strncpy(nm, b + 1, MAX_PATH - 1); nm[MAX_PATH-1] = 0; strcpy(mod, nm); } }
            Log("EXIT:   ret=%08X (%s+0x%X)", ret, mod, hm ? ret - (DWORD)hm : 0);
        } __except(EXCEPTION_EXECUTE_HANDLER) { break; }
    }
}

static void WINAPI ExitProcessHook(UINT code) { LogCallers("ExitProcess", (int)code); g_origExitProcess(code); }
static void NTAPI RtlExitHook(int code) { LogCallers("RtlExitUserProcess", code); g_origRtlExit(code); }
static void __cdecl ExitHook(int code) { LogCallers("exit", code); g_origExit(code); }
static void __cdecl _ExitHook(int code) { LogCallers("_exit", code); g_orig__exit(code); }
static BOOL WINAPI TerminateProcessHook(HANDLE h, UINT code)
{
    if (h == GetCurrentProcess()) LogCallers("TerminateProcess(self)", (int)code);
    return g_origTerm(h, code);
}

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
    HMODULE k32 = GetModuleHandleA("kernel32.dll"), ntdll = GetModuleHandleA("ntdll.dll"), kb = GetModuleHandleA("kernelbase.dll"), crt = GetModuleHandleA("msvcrt.dll");
    if (k32) { FARPROC p = GetProcAddress(k32, "ExitProcess"); if (p) { Patch((LPVOID)p, (LPVOID)ExitProcessHook, (LPVOID*)&g_origExitProcess, 5); Log("EXIT: ExitProcess hooked"); } }
    if (ntdll) { FARPROC p = GetProcAddress(ntdll, "RtlExitUserProcess"); if (p) { Patch((LPVOID)p, (LPVOID)RtlExitHook, (LPVOID*)&g_origRtlExit, 5); Log("EXIT: RtlExitUserProcess hooked"); } }
    if (kb) { FARPROC p = GetProcAddress(kb, "ExitProcess"); if (p) { Patch((LPVOID)p, (LPVOID)ExitProcessHook, (LPVOID*)&g_origExitProcessKB, 5); Log("EXIT: kernelbase!ExitProcess hooked"); }
             p = GetProcAddress(kb, "TerminateProcess"); if (p) { Patch((LPVOID)p, (LPVOID)TerminateProcessHook, (LPVOID*)&g_origTerm, 5); Log("EXIT: TerminateProcess hooked"); } }
    if (crt) { FARPROC p = GetProcAddress(crt, "exit"); if (p) { Patch((LPVOID)p, (LPVOID)ExitHook, (LPVOID*)&g_origExit, 5); Log("EXIT: exit hooked"); }
                 p = GetProcAddress(crt, "_exit"); if (p) { Patch((LPVOID)p, (LPVOID)_ExitHook, (LPVOID*)&g_orig__exit, 5); Log("EXIT: _exit hooked"); } }
}
