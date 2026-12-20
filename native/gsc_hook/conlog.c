// conlog.c - mirror the engine's console output into gsc_hook.log by replacing the single
// "CALL Com_PrintCore" instruction inside Com_Printf (0x4CB980 -> 0x4CB8A0). No prologue detour,
// so the jcc in Com_PrintCore's prologue stays intact.
#include <windows.h>
#include <stdio.h>
#include "hook_core.h"

#define COM_PRINTF_CALLSITE 0x4CB980
#define COM_PRINT_CORE 0x4CB8A0
typedef void (__cdecl *ComPrintCoreFn)(int level, const char* text);
static volatile LONG g_on = 0;

// exact signature of the replaced call: cdecl (level, text); the caller cleans the stack
static void __cdecl ComPrintCoreLog(int level, const char* text)
{
    if (g_on && text && *text)
    {
        char buf[320]; size_t n = strlen(text); if (n > 300) n = 300;
        memcpy(buf, text, n); buf[n] = 0;
        for (size_t k = 0; k < n; k++) if (buf[k] == '\n' || buf[k] == '\r') buf[k] = ' ';
        Log("con[%d]: %s", level, buf);
    }
    ((ComPrintCoreFn)COM_PRINT_CORE)(level, text);
}

void InstallConLog(void)
{
    BYTE* site = (BYTE*)COM_PRINTF_CALLSITE;   // E8 <rel32>
    DWORD op; VirtualProtect(site, 5, PAGE_EXECUTE_READWRITE, &op);
    site[0] = 0xE8;
    *(LONG*)(site + 1) = (LONG)((LONG_PTR)(void*)ComPrintCoreLog - (LONG_PTR)(site + 5));
    VirtualProtect(site, 5, op, &op);
    Log("conlog: Com_Printf callsite hooked");
}
void ConLog_Enable(int on) { g_on = on; }
