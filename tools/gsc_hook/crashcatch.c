// crashcatch.c - in-process vectored exception handler: on an access violation / divide error
// write EIP, registers and the stack (with return addresses) to the hook log, then exit.
// Runs inside the 32-bit server, so no WOW64 debugger plumbing is needed.
#include <windows.h>
#include <stdio.h>
#include "hook_core.h"

static LONG WINAPI VehHandler(PEXCEPTION_POINTERS ep)
{
    DWORD code = ep->ExceptionRecord->ExceptionCode;
    if (code != EXCEPTION_ACCESS_VIOLATION && code != EXCEPTION_INT_DIVIDE_BY_ZERO && code != EXCEPTION_PRIV_INSTRUCTION && code != EXCEPTION_STACK_OVERFLOW)
        return EXCEPTION_CONTINUE_SEARCH;

    CONTEXT* c = ep->ContextRecord;
    // first-chance AV inside our own DLL: let SEH (__try) handle it
    HMODULE me = NULL; GetModuleHandleExA(GET_MODULE_HANDLE_EX_FLAG_FROM_ADDRESS | GET_MODULE_HANDLE_EX_FLAG_UNCHANGED_REFCOUNT, (LPCSTR)c->Eip, &me);
    if (me && ep->ExceptionRecord->ExceptionFlags == 0 && (ULONG_PTR)c->Eip >= (ULONG_PTR)me && (ULONG_PTR)c->Eip < (ULONG_PTR)me + 0x100000) return EXCEPTION_CONTINUE_SEARCH;
    // Stack overflow: there is no room for formatting below. Use a static buffer + WriteFile only.
    static char so[160];
    if (code == EXCEPTION_STACK_OVERFLOW)
    {
        int n = _snprintf(so, sizeof(so) - 1, "CRASH STACK_OVERFLOW eip=0x%08X esi=0x%08X edi=0x%08X esp=0x%08X\r\n", c->Eip, c->Esi, c->Edi, c->Esp);
        if (g_log && g_log != INVALID_HANDLE_VALUE) { DWORD w; WriteFile(g_log, so, n, &w, NULL); FlushFileBuffers(g_log); }
        TerminateProcess(GetCurrentProcess(), 2);
    }
    ULONG_PTR bad = ep->ExceptionRecord->NumberParameters >= 2 ? (ULONG_PTR)ep->ExceptionRecord->ExceptionInformation[1] : 0;
    DWORD kind = ep->ExceptionRecord->NumberParameters >= 1 ? ep->ExceptionRecord->ExceptionInformation[0] : 9;
    Log("CRASH code=0x%08X eip=0x%08X %s @0x%08X", code, c->Eip,
        kind == 0 ? "read" : kind == 1 ? "write" : kind == 8 ? "exec" : "?", (unsigned)bad);
    Log("CRASH eax=0x%08X ecx=0x%08X edx=0x%08X ebx=0x%08X esp=0x%08X ebp=0x%08X esi=0x%08X edi=0x%08X",
        c->Eax, c->Ecx, c->Edx, c->Ebx, c->Esp, c->Ebp, c->Esi, c->Edi);

    // walk the stack and print anything that looks like a code address (return addresses)
    DWORD* sp = (DWORD*)c->Esp;
    char line[512]; int n = 0;
    for (int i = 0; i < 96 && (DWORD)sp + i * 4 < 0x001FFFFF; i++)
    {
        DWORD v = sp[i];
        if (v >= 0x00401000 && v < 0x007C0000)
        {
            n += _snprintf(line + n, sizeof(line) - n - 1, "%s0x%08X", n ? " " : "", v);
            if (n > 400) break;
        }
    }
    Log("CRASH stack code addrs (innermost first): %s", line);

    // module of eip
    HMODULE hm; char mod[MAX_PATH] = "?";
    if (GetModuleHandleEx(GET_MODULE_HANDLE_EX_FLAG_FROM_ADDRESS | GET_MODULE_HANDLE_EX_FLAG_UNCHANGED_REFCOUNT, (LPCSTR)c->Eip, &hm) && hm)
        GetModuleFileNameA(hm, mod, MAX_PATH);
    Log("CRASH module: %s (eip offset 0x%X)", mod, (unsigned)(c->Eip - (DWORD)hm));
    if (g_log && g_log != INVALID_HANDLE_VALUE) FlushFileBuffers(g_log);
    TerminateProcess(GetCurrentProcess(), 1);
    return EXCEPTION_CONTINUE_SEARCH;
}

void InstallCrashCatch(void)
{
    ULONG g = 64 * 1024; SetThreadStackGuarantee(&g);   // reserve room for the handler on overflow
    AddVectoredExceptionHandler(1, VehHandler);
    Log("crashcatch: VEH installed");
}
