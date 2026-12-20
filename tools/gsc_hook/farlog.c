// farlog.c - TEMP: log every far-call resolve (FUN_004D6800 = Scr_GetFarFunction) and its result,
// naming the script/function through the stack walker's own helpers: the script id comes in as
// param_2 (already canonical), the function name is read from the stack cursor before the call.
#include <windows.h>
#include <stdio.h>
#include "hook_core.h"

#define SCR_FARFN 0x4D6800
typedef unsigned int (__cdecl *GetFnFn)(int scriptObj, int funcId);
static BYTE g_stub[32];
static LONG g_n = 0;

static int __cdecl FarFnHook(int scriptObj, int nameId, void* codeptr)
{
    // Try to show the function name: FUN_004d7990(id) works for FF-SL ids (what stock uses).
    typedef const char* (__cdecl *NameFn)(int id);
    // log BEFORE the original: on a miss it raises Com_Error("unknown function") and never returns
    // BEFORE the original: a miss raises Com_Error("unknown function") and never returns.
    // Cheap ring of the last 8 (script, func, codeptr) so the failing one is the last logged.
    static LONG last[8][3]; static LONG idx = 0;
    last[idx & 7][0] = scriptObj; last[idx & 7][1] = nameId; last[idx & 7][2] = (LONG)codeptr; idx++;
    if ((ULONG_PTR)codeptr >= 0x22C80000 && (ULONG_PTR)codeptr < 0x23000000)
        Log("farfn(OURS): scriptId=%d funcId=%d codeptr=0x%p", scriptObj, nameId, codeptr);
    return ((int (__cdecl *)(int, int, void*))g_stub)(scriptObj, nameId, codeptr);
}

void InstallFarLog(void)
{
    BYTE* fn = (BYTE*)SCR_FARFN;
    static const int PROLOGUE = 8;   // 83 EC 18 | 56 | 8B 74 24 20 | 57
    memcpy(g_stub, fn, PROLOGUE);
    g_stub[PROLOGUE] = 0xE9;
    *(LONG*)(g_stub + PROLOGUE + 1) = (LONG)((LONG_PTR)(fn + PROLOGUE) - (LONG_PTR)(g_stub + PROLOGUE + 5));
    DWORD op; VirtualProtect(g_stub, sizeof(g_stub), PAGE_EXECUTE_READWRITE, &op);
    VirtualProtect(fn, PROLOGUE, PAGE_EXECUTE_READWRITE, &op);
    fn[0] = 0xE9;
    *(LONG*)(fn + 1) = (LONG)((LONG_PTR)(void*)FarFnHook - (LONG_PTR)(fn + 5));
    memset(fn + 5, 0x90, PROLOGUE - 5);
    VirtualProtect(fn, PROLOGUE, op, &op);
    Log("farlog: hooked");
}

// ---- Com_Error logger: redirect Com_Error's first "call 0x4C5300" (e8 9b 88 00 00) to a shim that
// logs (code, fmt, args) and then tail-jumps to the original callee with the stack untouched.
typedef int (__cdecl *OrigFn)(void);
static void* g_origTarget = (void*)0x4D5300;   // e8 9b 88 00 00 at 0x4CCA60 -> 0x4CCA65+0x889B
static void __cdecl ComErrorShim(int code, const char* fmt, int a1, int a2, int a3)
{
    char buf[512];
    __try { _snprintf(buf, sizeof(buf) - 1, fmt ? fmt : "(null)", a1, a2, a3); buf[sizeof(buf)-1] = 0; } __except(EXCEPTION_EXECUTE_HANDLER) { buf[0] = 0; }
    for (char* q = buf; *q; q++) if (*q == '\n' || *q == '\r') *q = ' ';
    Log("Com_Error(%d): %s", code, buf);
}
__declspec(naked) void ComErrorThunk(void)
{
    __asm {
        mov eax, g_origTarget
        jmp eax            // Com_Error's "call 0x4D5300" -> callee's ret goes back to Com_Error+5
    }
}
// Com_Error formats its message with FUN_005217A0(buf, 0x1000, fmt, va) into DAT_01b7b9a8; hook that
// wrapper and log whenever the destination is Com_Error's buffer.
static BYTE g_snStub[32];
static void LogComErrorBuffer(char* buf)
{
    if ((ULONG_PTR)buf == 0x1B7B9A8)
    {
        char out[512]; strncpy(out, buf, 511); out[511] = 0;
        for (char* q = out; *q; q++) if (*q == '\n' || *q == '\r') *q = ' ';
        Log("Com_Error: %s", out);
    }
}
void InstallComErrorLog(void)
{
    // nothing to install: Com_Error's message buffer (0x1B7B9A8) is read by conlog when the
    // engine announces "Server Shutdown" (Com_Error always precedes it).
    Log("farlog: Com_Error buffer reader armed");
}

// ---- Scr_Error (0x4D7930)(fmt, arg): log (fmt, arg) before the original. cdecl.
typedef void (__cdecl *ScrErrorFn)(const char* fmt, int arg);
static BYTE g_seStub[32];
static void __cdecl ScrErrorHook(const char* fmt, int arg)
{
    __try { Log("Scr_Error: '%s' arg=%d (0x%X)", fmt ? fmt : "?", arg, arg); } __except(EXCEPTION_EXECUTE_HANDLER) {}
    ((ScrErrorFn)g_seStub)(fmt, arg);
}
void InstallScrErrorLog(void)
{
    BYTE* fn = (BYTE*)0x4D7930;
    static const int PROLOGUE = 10;   // 8B 4C 24 08 | 81 EC 00 04 00 00
    memcpy(g_seStub, fn, PROLOGUE);
    g_seStub[PROLOGUE] = 0xE9;
    *(LONG*)(g_seStub + PROLOGUE + 1) = (LONG)((LONG_PTR)(fn + PROLOGUE) - (LONG_PTR)(g_seStub + PROLOGUE + 5));
    DWORD op; VirtualProtect(g_seStub, sizeof(g_seStub), PAGE_EXECUTE_READWRITE, &op);
    VirtualProtect(fn, PROLOGUE, PAGE_EXECUTE_READWRITE, &op);
    fn[0] = 0xE9;
    *(LONG*)(fn + 1) = (LONG)((LONG_PTR)(void*)ScrErrorHook - (LONG_PTR)(fn + 5));
    memset(fn + 5, 0x90, PROLOGUE - 5);
    VirtualProtect(fn, PROLOGUE, op, &op);
    Log("screrror: hooked Scr_Error");
}

// ---- Sys_Error (0x5259C0)(fmt, ...): log the formatted text before the original (it exits).
typedef void (__cdecl *SysErrorFn)(const char* fmt, int a1, int a2, int a3);
static BYTE g_sysStub[48];
static void __cdecl SysErrorHook(const char* fmt, int a1, int a2, int a3)
{
    extern void Case3Dump(void); Case3Dump();
    char buf[512];
    __try { _snprintf(buf, sizeof(buf) - 1, fmt ? fmt : "(null)", a1, a2, a3); buf[sizeof(buf)-1] = 0; } __except(EXCEPTION_EXECUTE_HANDLER) { buf[0] = 0; }
    for (char* q = buf; *q; q++) if (*q == '\n' || *q == '\r') *q = ' ';
    Log("Sys_Error: %s", buf);
    ((SysErrorFn)g_sysStub)(fmt, a1, a2, a3);
}
void InstallSysErrorLog(void)
{
    BYTE* fn = (BYTE*)0x5259C0;
    static const int PROLOGUE = 10;   // 55 | 8B EC | 6A FF | 68 90 13 6D 00
    memcpy(g_sysStub, fn, PROLOGUE);
    g_sysStub[PROLOGUE] = 0xE9;
    *(LONG*)(g_sysStub + PROLOGUE + 1) = (LONG)((LONG_PTR)(fn + PROLOGUE) - (LONG_PTR)(g_sysStub + PROLOGUE + 5));
    DWORD op; VirtualProtect(g_sysStub, sizeof(g_sysStub), PAGE_EXECUTE_READWRITE, &op);
    VirtualProtect(fn, PROLOGUE, PAGE_EXECUTE_READWRITE, &op);
    fn[0] = 0xE9;
    *(LONG*)(fn + 1) = (LONG)((LONG_PTR)(void*)SysErrorHook - (LONG_PTR)(fn + 5));
    memset(fn + 5, 0x90, PROLOGUE - 5);
    VirtualProtect(fn, PROLOGUE, op, &op);
    Log("farlog: Sys_Error hooked");
}

// ---- Scr_LoadScript name -> id (FUN_004D8690(name) -> SL id). Log every (name, id) so pack_gsc.py
// can map script names to the engine's slot numbers (gsc-tool's own table differs: _utility 1664 vs 366).
typedef unsigned int (__cdecl *NameToIdFn)(const char* name);
static BYTE g_n2iStub[32];
char g_lastScriptName[128] = "";
static unsigned int __cdecl NameToIdHook(const char* name)
{
    unsigned int id = ((NameToIdFn)g_n2iStub)(name);
    if (name && name[0] && name[0] >= 'a' && name[0] <= 'z')
    {
        Log("scriptid: '%s' -> %u", name, id);
        strncpy(g_lastScriptName, name, sizeof(g_lastScriptName) - 1); g_lastScriptName[sizeof(g_lastScriptName)-1] = 0;
    }
    return id;
}
void InstallNameToIdLog(void)
{
    BYTE* fn = (BYTE*)0x4D8690;
    static const int PROLOGUE = 10;   // 8B 44 24 04 | 81 EC 00 04 00 00
    memcpy(g_n2iStub, fn, PROLOGUE);
    g_n2iStub[PROLOGUE] = 0xE9;
    *(LONG*)(g_n2iStub + PROLOGUE + 1) = (LONG)((LONG_PTR)(fn + PROLOGUE) - (LONG_PTR)(g_n2iStub + PROLOGUE + 5));
    DWORD op; VirtualProtect(g_n2iStub, sizeof(g_n2iStub), PAGE_EXECUTE_READWRITE, &op);
    VirtualProtect(fn, PROLOGUE, PAGE_EXECUTE_READWRITE, &op);
    fn[0] = 0xE9;
    *(LONG*)(fn + 1) = (LONG)((LONG_PTR)(void*)NameToIdHook - (LONG_PTR)(fn + 5));
    memset(fn + 5, 0x90, PROLOGUE - 5);
    VirtualProtect(fn, PROLOGUE, op, &op);
    Log("name2id: hooked");
}

// ---- walker's script-id reader FUN_004DE840(): returns the engine id for the u16/inline at the stack cursor.
typedef unsigned int (__cdecl *ReadScriptIdFn)(void);
static BYTE g_rsiStub[32];
static unsigned int __cdecl ReadScriptIdHook(void)
{
    DWORD cur = *(DWORD*)0x1F3BB78; DWORD base = *(DWORD*)0x1F3E3F8;
    unsigned short raw = *(unsigned short*)(cur + base);
    const char* inl = raw ? "" : (const char*)(cur + base + 2);
    unsigned int r = ((ReadScriptIdFn)g_rsiStub)();
    static LONG k = 0;
    if (InterlockedIncrement(&k) < 40) Log("readscriptid: raw=%u inline='%s' -> %u", raw, inl, r);
    return r;
}
void InstallReadScriptIdLog(void)
{
    BYTE* fn = (BYTE*)0x4DE840;
    static const int PROLOGUE = 6;
    memcpy(g_rsiStub, fn, PROLOGUE);
    g_rsiStub[PROLOGUE] = 0xE9;
    *(LONG*)(g_rsiStub + PROLOGUE + 1) = (LONG)((LONG_PTR)(fn + PROLOGUE) - (LONG_PTR)(g_rsiStub + PROLOGUE + 5));
    DWORD op; VirtualProtect(g_rsiStub, sizeof(g_rsiStub), PAGE_EXECUTE_READWRITE, &op);
    VirtualProtect(fn, PROLOGUE, PAGE_EXECUTE_READWRITE, &op);
    fn[0] = 0xE9;
    *(LONG*)(fn + 1) = (LONG)((LONG_PTR)(void*)ReadScriptIdHook - (LONG_PTR)(fn + 5));
    *(fn + 5) = 0x90;
    VirtualProtect(fn, PROLOGUE, op, &op);
    Log("readscriptid: hooked");
}

// ---- walker's function-id reader FUN_004DE7E0(): (u16 slot | 0 + inline name) -> engine func id.
typedef int (__cdecl *ReadFnIdFn)(void);
static BYTE g_rfiStub[32];
static int __cdecl ReadFnIdLogHook(void)
{
    DWORD cur = *(DWORD*)0x1F3BB78; DWORD base = *(DWORD*)0x1F3E3F8;
    unsigned short raw = *(unsigned short*)(cur + base);
    const char* inl = raw ? "" : (const char*)(cur + base + 2);
    int r = ((ReadFnIdFn)g_rfiStub)();
    if (raw == 0 && inl[0]) Log("fnid: '%s' -> %d", inl, r);
    return r;
}
void InstallReadFnIdLog(void)
{
    BYTE* fn = (BYTE*)0x4DE7E0;
    static const int PROLOGUE = 6;
    memcpy(g_rfiStub, fn, PROLOGUE);
    g_rfiStub[PROLOGUE] =0xE9;
    *(LONG*)(g_rfiStub + PROLOGUE + 1) = (LONG)((LONG_PTR)(fn + PROLOGUE) - (LONG_PTR)(g_rfiStub + PROLOGUE + 5));
    DWORD op; VirtualProtect(g_rfiStub, sizeof(g_rfiStub), PAGE_EXECUTE_READWRITE, &op);
    VirtualProtect(fn, PROLOGUE, PAGE_EXECUTE_READWRITE, &op);
    fn[0] = 0xE9;
    *(LONG*)(fn + 1) = (LONG)((LONG_PTR)(void*)ReadFnIdLogHook - (LONG_PTR)(fn + 5));
    *(fn + 5) = 0x90;
    VirtualProtect(fn, PROLOGUE, op, &op);
    Log("readfnid: hooked");
}

