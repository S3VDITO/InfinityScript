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
    // Log the caller and the raw args first: a garbage fmt means Sys_Error was reached with a
    // corrupted stack, and the formatted line alone cannot tell us who did it.
    { DWORD ret = *(DWORD*)_AddressOfReturnAddress(); Log("Sys_Error: caller=%08X fmt=%p a1=%08X a2=%08X a3=%08X", ret, fmt, a1, a2, a3); }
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


// ---- catch VM script errors: the engine longjmps out of a thread on a type/runtime error
// (FID_conflict____longjmp_internal used from FUN_004de060 and friends). A jmp_buf per VM depth
// lives at DAT_01f3db98 + depth*0x40. Hook the CRT longjmp and log the caller + the last opcode.
typedef void (__cdecl *LongjmpFn)(void* buf, int val);
static BYTE g_ljStub[32];
static LONG g_vmerrLog = 0;
static void __cdecl LongjmpHook(void* buf, int val)
{
    // NO __try here: longjmp unwinding through an SEH frame is undefined on x86 MSVC and froze the
    // server once. Only plain reads + one WriteFile through Log.
    if ((ULONG_PTR)buf >= 0x1F3DB98 && (ULONG_PTR)buf < 0x1F3DB98 + 0x40 * 64 && g_vmerrLog < 60)
    {
        g_vmerrLog++;
        Log("VMERR: longjmp val=%d depth=%d codecur=%08X", val, *(int*)0x1F3BB7C, *(int*)0x1F3E3DC);
    }
    ((LongjmpFn)g_ljStub)(buf, val);
}
void InstallLongjmpLog(void)
{
    // find CRT longjmp: referenced from FUN_004de060 (CALL near). Parse the call at the known site.
    BYTE* site = (BYTE*)0x4DE0A8;   // inside FUN_004de060 after 'inVm' check
    // scan FUN_004de060 for E8 call whose target is outside .text engine range (CRT is in-image too) - take the first E8
    BYTE* fn = (BYTE*)0x4DE060; void* target = NULL;
    for (int i = 0; i < 0x80; i++) if (fn[i] == 0xE8) { LONG rel = *(LONG*)(fn + i + 1); target = fn + i + 5 + rel; break; }
    if (!target) { Log("VMERR: no longjmp call found"); return; }
    BYTE* t = (BYTE*)target;
    static const int PROLOGUE = 6;   // 55 | 8B EC | 83 EC 50
    memcpy(g_ljStub, t, PROLOGUE);
    g_ljStub[PROLOGUE] = 0xE9;
    *(LONG*)(g_ljStub + PROLOGUE + 1) = (LONG)((LONG_PTR)(t + PROLOGUE) - (LONG_PTR)(g_ljStub + PROLOGUE + 5));
    DWORD op; VirtualProtect(g_ljStub, sizeof(g_ljStub), PAGE_EXECUTE_READWRITE, &op);
    VirtualProtect(t, PROLOGUE, PAGE_EXECUTE_READWRITE, &op);
    t[0] = 0xE9;
    *(LONG*)(t + 1) = (LONG)((LONG_PTR)(void*)LongjmpHook - (LONG_PTR)(t + 5));
    t[5] = 0x90;
    VirtualProtect(t, PROLOGUE, op, &op);
    Log("VMERR: longjmp hooked @%p", target);
}

// ---- dump the builtin table A[] (0x1BF84E4) once after it is populated: which ids are Tekno stubs
// (0x47B700 = bare RET) and which are real. Builtin ids used by Bot Warfare (from gsc-tool) are logged.
void DumpBuiltinTable(void)
{
    DWORD* A = (DWORD*)0x1BF84E4; int stubs = 0, zeros = 0;
    for (int i = 0; i < 420; i++) { if (A[i] == 0x47B700) stubs++; else if (A[i] == 0) zeros++; }
    Log("builtins: stubs=%d zeros=%d (of 420); 157=%08X 202=%08X 203=%08X 0x98=%08X 0x28=%08X 0xCA=%08X", stubs, zeros, A[157], A[202], A[203], A[0x98], A[0x28], A[0xCA]);
    Log("builtins: 87=%08X 88=%08X 116=%08X 118=%08X 119=%08X 252=%08X 253=%08X", A[87], A[88], A[116], A[118], A[119], A[252], A[253]);
    char line[1024]; int n = 0;
    for (int i = 0; i < 420; i++) if (A[i] == 0x47B700) n += _snprintf(line + n, sizeof(line) - n - 1, "%d ", i);
    line[n] = 0; Log("builtins: stubbed ids: %s", line);
}

// ---- VM_Error (FUN_004DC680): log who raised it (return address) - covers type errors from builtins
typedef void (__cdecl *VmErrorFn)(void);
static BYTE g_veStub[16];
static void __cdecl VmErrorHook(void)
{
    static LONG k = 0;
    if (InterlockedIncrement(&k) < 80)
    {
        DWORD ret = *(DWORD*)_AddressOfReturnAddress();
        DWORD ebp; __asm { mov ebp, ebp }
        char chain[128]; int n = _snprintf(chain, sizeof(chain) - 1, "%08X", ret);
        for (int i = 0; i < 4; i++) { DWORD* f = (DWORD*)*(DWORD*)ebp; if (!f || (ULONG_PTR)f < 0x10000 || (ULONG_PTR)f > 0x2000000) break; DWORD r = f[1]; ebp = (DWORD)f; if (r >= 0x401000 && r < 0x600000) n += _snprintf(chain + n, sizeof(chain) - n - 1, " %08X", r); }
        Log("VMERR: VM_Error codecur=%08X chain=%s", *(int*)0x1F3E3DC, chain);
    }
    ((VmErrorFn)g_veStub)();
}
void InstallVmErrorLog(void)
{
    BYTE* fn = (BYTE*)0x4DC680;
    // prologue: 83 3D xx xx xx xx 00 (CMP [flag],0) 75 xx (JNZ) = 8 bytes; use 8
    static const int PROLOGUE = 8;
    memcpy(g_veStub, fn, PROLOGUE); g_veStub[PROLOGUE] = 0xE9;
    *(LONG*)(g_veStub + PROLOGUE + 1) = (LONG)((LONG_PTR)(fn + PROLOGUE) - (LONG_PTR)(g_veStub + PROLOGUE + 5));
    DWORD op; VirtualProtect(g_veStub, sizeof(g_veStub), PAGE_EXECUTE_READWRITE, &op);
    VirtualProtect(fn, PROLOGUE, PAGE_EXECUTE_READWRITE, &op);
    fn[0] = 0xE9; *(LONG*)(fn + 1) = (LONG)((LONG_PTR)(void*)VmErrorHook - (LONG_PTR)(fn + 5)); memset(fn + 5, 0x90, PROLOGUE - 5);
    VirtualProtect(fn, PROLOGUE, op, &op);
    Log("VMERR: VM_Error hooked");
}
