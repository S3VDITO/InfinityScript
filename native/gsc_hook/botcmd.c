// botcmd.c - Tekno port of Plutonium's bot built-ins (what Bot Warfare drives its bots with).
//
// Bot Warfare calls, on the bot entity:  self botaction("+attack"), self botstop(),
// self botmovement(fwd, right), self botangles(pitch, yaw, roll),
// self botremoteangles(pitch, yaw), self botmeleeparams(ent, dist), self botisclientvisible(e)
// Each call feeds a per-bot BotCmd block; SV_BotUsercmd (0x4EC5F0) then builds the frame's
// usercmd from that block instead of the engine's random test-client input.
#include <windows.h>
#include <stdio.h>
#include "hook_core.h"

#define SV_BOT_USERCMD 0x4EC5F0
#define SV_EXEC_USERCMD 0x4E7760
#define SVS_CLIENTS 0x049EB690
#define SVS_TIME 0x049EB680
static void InstallCheckTimeoutsHook(void);
#define G_ENTITIES 0x018FBB28
#define ENT_STRIDE 0x274
#define CLIENT_STRIDE 0x78688
#define MAX_BOTS 64
#define GSC_BUILTIN_TABLE 0x1BF84E4
#define GSC_ID_SETRANK  364   // method, Tekno stub -> self setrank("botaction", ...)
#define GSC_ID_SETARCHIVE 333   // function, Tekno stub -> setarchive("printconsole", s)
static void __cdecl GscBotDispatch(void);
#define GSC_METHOD_TABLE 0x1BF84E4   // methods live in the SAME table (A[363]=iprintlnbold handler proves it)

// --- VM API (Ghidra: FUN_004de1b0 / 004dd9a0 / 004dd930 / 004ddb70 / 004ddd10 -> 004a6750) ---
typedef int  (__cdecl *Scr_GetNumParamFn)(void);
typedef int  (__cdecl *Scr_GetIntFn)(int param);
typedef float (__cdecl *Scr_GetFloatFn)(int param);
typedef const char* (__cdecl *Scr_GetStringFn)(int param);
typedef void* (__cdecl *Scr_GetEntityFn)(int param);       // returns gentity_t*
#define Scr_GetNumParam() ((Scr_GetNumParamFn)0x4DE1B0)()
#define Scr_GetInt(p) (SCR_GET_TYPE(p) == 6 ? ((Scr_GetIntFn)0x4DD7B0)(p) : (Log("botcmd: BAD TYPE int@%d type=%d op=%s", p, SCR_GET_TYPE(p), op), 0))   // type 6 = int (Ghidra Scr_AddInt 0x4DE1C0 stores 6); Scr_GetInt = 0x4DD7B0
#define Scr_GetFloat(p) (SCR_GET_TYPE(p) == 5 ? ((Scr_GetFloatFn)0x4DD930)(p) : (Log("botcmd: BAD TYPE float@%d type=%d op=%s", p, SCR_GET_TYPE(p), op), 0.0f))   // type 5 = float
#define Scr_GetString(p) ((Scr_GetStringFn)0x4DDB70)(p)
#define Scr_GetEntity(p) ((Scr_GetEntityFn)0x4A6750)(p)
#define SCR_GET_TYPE(p) ((int (__cdecl *)(int))0x4DE060)(p)

typedef struct {
    volatile LONG active;
    int buttons;
    int pitch, yaw, roll;
    int forward, right;
    int remotePitch, remoteYaw;
    int meleeTarget, meleeDist;
} BotCmd;
static BotCmd g_cmd[MAX_BOTS];
static LONG g_logCalls = 0;

// IW5 usercmd button bits (from ClientThink 0x475DC0: 0x400028 = sprint|...; BTN list per gsc)
#define BTN_ATTACK      0x00000001
#define BTN_FRAG        0x00000002
#define BTN_SMOKE_flash 0x00000004
#define BTN_SMOKE       0x00000004
#define BTN_RELOAD      0x00000008
#define BTN_USE         0x00000010
#define BTN_SPRINT      0x00000020
#define BTN_MELEE       0x00000400
#define BTN_HOLD_BREATH 0x00000200
#define BTN_GOSTAND     0x00010000
#define BTN_REMOTE      0x00800000

static int ButtonBit(const char* name)
{
    struct { const char* n; int b; } T[] = {
        {"attack", BTN_ATTACK}, {"frag", BTN_FRAG}, {"smoke", BTN_SMOKE}, {"reload", BTN_RELOAD},
        {"usereload", BTN_RELOAD}, {"use", BTN_USE}, {"sprint", BTN_SPRINT}, {"melee", BTN_MELEE},
        {"holdbreath", BTN_HOLD_BREATH}, {"breath_sprint", BTN_HOLD_BREATH}, {"gostand", BTN_GOSTAND},
        {"remote", BTN_REMOTE}, {"stance", 0}, {"mlook", 0}, {"movedown", 0}, {"moveup", 0},
    };
    for (int i = 0; i < sizeof(T) / sizeof(T[0]); i++) if (!_stricmp(name, T[i].n)) return T[i].b;
    return 0;
}

// self = the entity slot right after the explicit params (GSC method convention in IW5 VM)
static int SelfNumSafe(void)
{
    int np = Scr_GetNumParam();
    // the slot after the params is only an entity for METHOD calls; for plain function calls it is
    // not ours to read. Probe the VM type first (1 = object), then the object class: only a real
    // entity (class 0x15, see Scr_GetEntity 0x4DDD10) is a bot; "level" is class 0.
    // Read the type word straight from the VM stack slot (Ghidra: type = *(DWORD*)(stackTop - 8*(i+1) + 4)).
    // Scr_GetType (0x4DE060) raises a VM error (longjmp) when i >= numParams, and the self slot of a
    // METHOD call IS index numParams - so calling it there killed the calling thread every time
    // (-> corrupted VM cursor -> crash 0xDECA6 on the next opcode fetch).
    {
        DWORD top = *(DWORD*)0x1F3E410;
        DWORD t = *(DWORD*)(top - 8 * (np + 1) + 4);
        if (t != 1) return -1;
    }
    typedef int (__cdecl *Scr_GetObjClassFn)(int);
    int id = ((int (__cdecl *)(int))0x4DD9A0)(np);          // object id
    if (((Scr_GetObjClassFn)0x4D9350)(id) != 0x15) return -1;
    void* ge = Scr_GetEntity(np);
    if (!ge) return -1;
    return (int)(((BYTE*)ge - (BYTE*)G_ENTITIES) / ENT_STRIDE);
}

static int SelfNum(void) { return SelfNumSafe(); }
static BotCmd* Self(void) { int n = SelfNum(); return (n >= 0 && n < MAX_BOTS) ? &g_cmd[n] : NULL; }

// botisclientvisible(ent) - Bot Warfare uses it as an optional perf hint; always say "visible".
typedef void (__cdecl *Scr_AddIntFn)(int v);
static void __cdecl GscBotIsClientVisible(void) { ((Scr_AddIntFn)0x4DE3A0)(1); }

// --- SV_BotUsercmd hook -----------------------------------------------------------------
typedef void (__cdecl *SvBotUsercmdFn)(void* client);
typedef void (__cdecl *SvExecUsercmdFn)(void* client, void* cmd);
static BYTE g_stub[32];

// Deferred EnterWorld: addtestclient() runs INSIDE the VM (a GSC builtin). Calling
// SV_ClientEnterWorld from there re-enters the VM (ClientConnect/ClientSpawn are GSC) and the
// engine's single VM frame gets corrupted (AV at 0x4DECA6 on the next opcode fetch). So the
// builtin only prepares the slot (state 3) and flags it. SV_BotUsercmd is called by SV_BotFrame
// (FUN_004EC790, from SV_Frame) for every client with state != 0, on the game thread outside any
// VM call - that is where the deferred EnterWorld happens.
extern volatile LONG g_botNeedsEnter[64];
extern LONG g_isBot[64];
typedef void* (__cdecl *EnterWorldRawFn)(void* client, const char* userinfo);
typedef const char* (__cdecl *ClientBeginRawFn)(int clientNum, unsigned short seq);
#define CL_STATE_HERE 0
#define SVS_MAXCLIENTS 0x049EB68C
// SV_BotUsercmd receives its client in EDI (register convention: prologue CMP [EDI+0x21424],0),
// so a cdecl hook cannot read it from the stack. A naked gate moves EDI -> [ESP+4] and tail-calls
// the body; the body then calls the original through the trampoline with EDI preserved.
static void __cdecl SvBotUsercmdBody(void* client);
static void __declspec(naked) SvBotUsercmdGate(void)
{
    __asm
    {
        push ebp
        mov  ebp, esp
        push edi                     // arg
        call SvBotUsercmdBody
        add  esp, 4
        pop  ebp
        ret
    }
}
static LONG g_botFrameLogs = 0;
static void __cdecl SvBotUsercmdBody(void* client)
{
    if (InterlockedIncrement(&g_botFrameLogs) < 6) Log("botcmd: SV_BotUsercmd client=%p (slot %d, state %d)", client, (int)(((BYTE*)client - (BYTE*)SVS_CLIENTS) / CLIENT_STRIDE), ((BYTE*)client >= (BYTE*)SVS_CLIENTS && (BYTE*)client < (BYTE*)SVS_CLIENTS + 64 * CLIENT_STRIDE) ? *(int*)client : -999);
    // The engine rebuilds the GSC builtin table on every FastFile (re)load, which wipes our two
    // dispatcher slots; re-assert them every frame (two compares when nothing changed).
    { DWORD* m = (DWORD*)(0x1BD8BF8 + (0x8000 | GSC_ID_SETRANK) * 4); DWORD* f = (DWORD*)(GSC_BUILTIN_TABLE + GSC_ID_SETARCHIVE * 4);
      if (*m != (DWORD)(void*)GscBotDispatch || *f != (DWORD)(void*)GscBotDispatch) { extern void BotCmd_Reassert(void); BotCmd_Reassert(); } }
    int num = (int)(((BYTE*)client - (BYTE*)SVS_CLIENTS) / CLIENT_STRIDE);
    if (num >= 0 && num < 64 && g_isBot[num])
    {
        BYTE* cl = (BYTE*)client; int st = *(int*)cl;
        // CS_CONFIGURING (3): SV_BotFrame hands the slot to us every frame (netchan type 0). Do the
        // deferred SV_ClientEnterWorld here - game thread, outside any VM call, exactly like the
        // stock engine does it one frame after "client_begin". Never feed usercmds to it before.
        // SV_BotFrame hands us every client with state != 0 and netchan type 0. Our claimed slots
        // come through here in two steps, one frame apart, both on the game thread outside the VM.
        if (st == 3)
        {
            Log("botcmd: st3 bot %d needs=%d vmdepth=%d vmcur=%08X", num, g_botNeedsEnter[num], *(int*)0x1F3BB7C, *(int*)0x1F3E3DC);
            // Two steps, one frame apart, both on the game thread outside the VM (stock timing).
            if (g_botNeedsEnter[num] == 2)
            {
                InterlockedExchange(&g_botNeedsEnter[num], 1);
                ((ClientBeginRawFn)0x477CA0)(num, 0);   // gclient + gentity, CS_CONFIGURING, notify "begin"
                Log("botcmd: ClientBegin bot %d from SV_BotUsercmd -> state %d", num, *(int*)cl);
            }
            else if (g_botNeedsEnter[num] == 1)
            {
                ((EnterWorldRawFn)0x4E6E10)(cl, (const char*)(cl + 0x670));
                InterlockedExchange(&g_botNeedsEnter[num], 0);
                Log("botcmd: EnterWorld bot %d from SV_BotUsercmd -> state %d", num, *(int*)cl);
            }
            return;
        }
        if (st != 5) return;
    }
    if (num < 0 || num >= MAX_BOTS || !g_cmd[num].active)
    {
        // the trampoline's first instruction reads [EDI+0x21424]: EDI must be the client
        __asm { mov edi, client }
        ((SvBotUsercmdFn)g_stub)(client);
        return;
    }
    BotCmd* c = &g_cmd[num];
    // usercmd_t (44 bytes) exactly as SV_BotUsercmd builds it and ClientThink reads it:
    //   +0x00 serverTime, +0x04 buttons, +0x08 angles (3 x short, deg*65536/360), +0x23 fwd, +0x24 right
    BYTE cmd[44]; memset(cmd, 0, sizeof(cmd));
    *(int*)(cmd + 0x00) = *(int*)SVS_TIME - 200;
    *(int*)(cmd + 0x04) = c->buttons;
    *(short*)(cmd + 0x08) = (short)(c->pitch * 65536 / 360);
    *(short*)(cmd + 0x0A) = (short)(c->yaw   * 65536 / 360);
    *(short*)(cmd + 0x0C) = (short)(c->roll  * 65536 / 360);
    *(char*)(cmd + 0x23) = (char)c->forward;
    *(char*)(cmd + 0x24) = (char)c->right;
    ((SvExecUsercmdFn)SV_EXEC_USERCMD)(client, cmd);   // our cmd instead of the engine's bot-AI cmd
}

static void InstallBotUsercmdHook(void)
{
    BYTE* fn = (BYTE*)SV_BOT_USERCMD;
    static const int PROLOGUE = 10;   // 83 EC 2C | 83 BF 24 14 02 00 00
    memcpy(g_stub, fn, PROLOGUE);
    g_stub[PROLOGUE] = 0xE9;
    *(LONG*)(g_stub + PROLOGUE + 1) = (LONG)((LONG_PTR)(fn + PROLOGUE) - (LONG_PTR)(g_stub + PROLOGUE + 5));
    DWORD op; VirtualProtect(g_stub, sizeof(g_stub), PAGE_EXECUTE_READWRITE, &op);
    VirtualProtect(fn, PROLOGUE, PAGE_EXECUTE_READWRITE, &op);
    fn[0] = 0xE9;
    *(LONG*)(fn + 1) = (LONG)((LONG_PTR)(void*)SvBotUsercmdGate - (LONG_PTR)(fn + 5));
    memset(fn + 5, 0x90, PROLOGUE - 5);
    VirtualProtect(fn, PROLOGUE, op, &op);
    Log("botcmd: SV_BotUsercmd hook installed");
}

// --- install -----------------------------------------------------------------------------
// gsc-tool only knows stock IW5 builtin names, so Bot Warfare's "botaction" etc. cannot be
// compiled. The Tekno adapter routes every bot call through ONE stock METHOD builtin whose slot
// Tekno emptied (stub 0x47B700):   self setrank("botaction", "+attack")
// Here that slot gets a dispatcher that branches on the first (string) argument.
// Scr_AddUndefined = 0x4DE300 (Ghidra: "if (numParams) Scr_ClearOutParams(); if (top==limit) Sys_Error(overflow); push type 0").
// 0x4DE2D0 is the raw pusher WITHOUT the ClearOutParams: calling it leaves the call's arguments on the
// VM stack and every call leaks 8+ bytes -> "Internal script stack overflow" (Sys_Error, server hangs).
#define Scr_AddUndefined() ((void (__cdecl *)(void))0x4DE300)()
typedef void (__cdecl *ScrAddIntRawFn)(int);
#define Scr_AddInt(v) ((ScrAddIntRawFn)0x4DE1C0)(v)

// Every path out of this dispatcher MUST leave exactly one value on the VM stack: the compiler
// emits OP_DecTop after each builtin call, and GSC code reads the result. Returning nothing
// shifts the whole VM stack (next call's arguments land on the wrong slots -> "parameter is not
// a const string" longjmp inside the engine -> corrupted VM cursor -> crash 0xDECA6).
static void __cdecl GscBotDispatch(void)
{
    int np = Scr_GetNumParam();
    if (np < 1) { Scr_AddUndefined(); return; }
    // The stock game ALSO calls setrank (maps\mp\gametypes\_rank: "self setrank(x)", "ent setrank(a,b)")
    // with INT arguments, and our dispatcher sits in that slot. Reading such an argument as a string
    // raises a VM type error (Scr_GetString -> longjmp -> corrupted VM -> AV on the next opcode
    // fetch, crash at 0x4DECA6). Only take calls whose first argument really is a string; every
    // other call is the stock setrank, which Tekno stubbed to a bare 'ret' anyway.
    if (np < 1) return;
    {
        // VM value types (Ghidra FUN_004dd7b0 / FUN_004dd9a0): 1 = object/entity, 2 = string (returned
        // by builtins), 6 = const/literal string (as pushed by OP_GetString). Ints are type 3.
        int t0 = SCR_GET_TYPE(0);
        if (np <= 0 || t0 != 2) { if (g_logCalls < 400) { g_logCalls++; Log("botcmd: non-string arg0 (type %d, np %d) -> stock stub", t0, np); } Scr_AddUndefined(); return; }
    }
    const char* op = Scr_GetString(0);
    if (g_logCalls < 400) g_logCalls++;
    Log("botcmd: op='%s' np=%d", op, np);
    if (!_stricmp(op, "printconsole") && np >= 2)
    {
        // the message must be a string; "text" + int in GSC yields a non-string value and
        // Scr_GetString would longjmp (kill the calling thread -> corrupted VM cursor -> crash)
        int t1 = SCR_GET_TYPE(1);
        if (t1 == 2) { if (g_logCalls < 4000) Log("gsc: %s", Scr_GetString(1)); }
        else if (g_logCalls < 4000) Log("gsc: <non-string msg type %d>", t1);
        Scr_AddUndefined(); return;
    }
    if (!_stricmp(op, "fileexists") && np >= 2) { Scr_AddInt(0); return; }
    if (!_stricmp(op, "fileread")) { Scr_AddUndefined(); return; }
    int n = SelfNum();
    if (n >= 0 && n < MAX_BOTS)
    {
    BotCmd* c = &g_cmd[n];

    if (!_stricmp(op, "botaction") && np >= 2)
    {
        const char* a = Scr_GetString(1); c->active = 1;
        int bit = ButtonBit(a[0] == '+' || a[0] == '-' ? a + 1 : a);
        if (bit) { if (a[0] == '-') c->buttons &= ~bit; else c->buttons |= bit; }
    }
    else if (!_stricmp(op, "botstop")) { c->active = 0; c->buttons = 0; c->forward = 0; c->right = 0; }
    else if (!_stricmp(op, "botmovement") && np >= 3) { c->active = 1; c->forward = Scr_GetInt(1); c->right = Scr_GetInt(2); }
    else if (!_stricmp(op, "botangles") && np >= 4) { c->active = 1; c->pitch = (int)Scr_GetFloat(1); c->yaw = (int)Scr_GetFloat(2); c->roll = (int)Scr_GetFloat(3); }
    else if (!_stricmp(op, "botremoteangles") && np >= 3) { c->active = 1; c->remotePitch = Scr_GetInt(1); c->remoteYaw = Scr_GetInt(2); }
    else if (!_stricmp(op, "botmeleeparams") && np >= 3) { c->meleeTarget = Scr_GetInt(1); c->meleeDist = Scr_GetInt(2); }
    else if (!_stricmp(op, "botisclientvisible")) { Scr_AddInt(1); }
    else if (!_stricmp(op, "printconsole") && np >= 2) { Log("gsc: %s", Scr_GetString(1)); }
    else if (!_stricmp(op, "fileexists") && np >= 2) { Scr_AddInt(0); }
    else if (!_stricmp(op, "fileread")) { Scr_AddUndefined(); }
    }
    // anything else (the engine's own logprint use) falls through: the slot was an empty stub
}

// Method-call builtins live in the SAME table (ids overlap the function range; the VM distinguishes
// by opcode 0x76 CallBuiltin vs 0x8C CallBuiltinMethod). "setrank" compiles to method id 364,
// which Tekno emptied -> our dispatcher.
static void InstallBuiltins(void)
{
    DWORD op;
    // Method calls: VM indexes [0x1BD8BF8 + rawId*4] where rawId = 0x8000 | methodId (verified:
    // 0x1BD8BF8 + 0x826C*4 == 0x1BF84E4 + 364*4). Plain calls index [0x1BF84E4 + id*4].
    DWORD* m = (DWORD*)(0x1BD8BF8 + (0x8000 | GSC_ID_SETRANK) * 4);   // == A[364]
    DWORD* f = (DWORD*)(GSC_BUILTIN_TABLE + GSC_ID_SETARCHIVE * 4);
    VirtualProtect(m, 4, PAGE_EXECUTE_READWRITE, &op); *m = (DWORD)(void*)GscBotDispatch; VirtualProtect(m, 4, op, &op);
    VirtualProtect(f, 4, PAGE_EXECUTE_READWRITE, &op); *f = (DWORD)(void*)GscBotDispatch; VirtualProtect(f, 4, op, &op);
    Log("botcmd: dispatcher installed: method setrank (A[364]) + function setarchive (A[333])");
    InstallBotUsercmdHook();
    InstallCheckTimeoutsHook();   // per-frame pump host: drives BotPump every SV_Frame
}

void InstallBotCmd(void)
{
    static LONG once = 0;
    if (InterlockedCompareExchange(&once, 1, 0) == 0) { memset(g_cmd, 0, sizeof(g_cmd)); InstallBuiltins(); }
}

// called every poll alongside InstallAddTestClientHook: the engine rebuilds the builtin table on
// every FastFile load, so keep re-asserting our slots (same trick as the addtestclient slot).
void BotCmd_Reassert(void)
{
    DWORD op;
    DWORD* targets[2] = { (DWORD*)(0x1BD8BF8 + (0x8000 | GSC_ID_SETRANK) * 4), (DWORD*)(GSC_BUILTIN_TABLE + GSC_ID_SETARCHIVE * 4) };
    for (int k = 0; k < 2; k++) if (*targets[k] != (DWORD)(void*)GscBotDispatch) { VirtualProtect(targets[k], 4, PAGE_EXECUTE_READWRITE, &op); Log("botcmd: re-asserted slot %d (was %08X)", k, *targets[k]); *targets[k] = (DWORD)(void*)GscBotDispatch; VirtualProtect(targets[k], 4, op, &op); }
    Log("botcmd: slots now seTrank=%08X setarchive=%08X dispatch=%08X", *(DWORD*)(0x1BD8BF8 + (0x8000 | GSC_ID_SETRANK) * 4), *(DWORD*)(GSC_BUILTIN_TABLE + GSC_ID_SETARCHIVE * 4), (DWORD)(void*)GscBotDispatch);
}

// --- SV_CheckTimeouts (0x4EC300) -------------------------------------------------------------------
// Ghidra: it skips clients whose netchan type is 2 (NA_LOOPBACK) and drops everything else whose
// lastPacketTime is older than sv_timeout (EXE_TIMEDOUT). Our bots use NA_BOT (0) because
// SV_BotFrame only feeds SV_BotUsercmd to type-0 clients, so they would be dropped after ~5 checks
// (seen live: slots falling back to state 1). Skip our bot slots entirely (CoD4x does the same in
// SV_CalcPings: "if (netchan.remoteAddress.type == NA_BOT) lastPacketTime = svs.time").
typedef void (__cdecl *CheckTimeoutsFn)(void);
static BYTE g_ctStub[32];
extern void BotPump(void);
static void __cdecl CheckTimeoutsHook(void)
{
    BotPump();   // deferred connect + EnterWorld for bot slots (game thread, outside any VM)
    BYTE* clients = (BYTE*)SVS_CLIENTS; int maxc = *(int*)SVS_MAXCLIENTS; if (maxc > 64) maxc = 64;
    int now = *(int*)SVS_TIME;
    for (int i = 0; i < maxc; i++)
        if (g_isBot[i]) { BYTE* cl = clients + (size_t)i * CLIENT_STRIDE; if (*(int*)cl != 0) { *(int*)(cl + 0x21464) = now; *(int*)(cl + 0x21468) = now; *(int*)(cl + 0x2146C) = now; *(int*)(cl + 0x21470) = 0; } }
    ((CheckTimeoutsFn)g_ctStub)();
}
static void InstallCheckTimeoutsHook(void)
{
    BYTE* fn = (BYTE*)0x4EC300;   // 83 EC 08 | A1 60 D9 75 05   (SUB ESP,8; MOV EAX,[svs.time])
    static const int PROLOGUE = 8;
    memcpy(g_ctStub, fn, PROLOGUE);
    g_ctStub[PROLOGUE] = 0xE9;
    *(LONG*)(g_ctStub + PROLOGUE + 1) = (LONG)((LONG_PTR)(fn + PROLOGUE) - (LONG_PTR)(g_ctStub + PROLOGUE + 5));
    DWORD op; VirtualProtect(g_ctStub, sizeof(g_ctStub), PAGE_EXECUTE_READWRITE, &op);
    VirtualProtect(fn, PROLOGUE, PAGE_EXECUTE_READWRITE, &op);
    fn[0] = 0xE9;
    *(LONG*)(fn + 1) = (LONG)((LONG_PTR)(void*)CheckTimeoutsHook - (LONG_PTR)(fn + 5));
    memset(fn + 5, 0x90, PROLOGUE - 5);
    VirtualProtect(fn, PROLOGUE, op, &op);
    Log("botcmd: SV_CheckTimeouts hook installed (bots never time out)");
}

// --- IS bridge: InfinityScript (managed) drives bot inputs through these exports. ----------
// Bot_SetInput(clientNum, buttons, pitch, yaw, forward, right): fill the per-bot command
// block consumed by SV_BotUsercmd this frame. Bot_SetActive toggles injection per slot.
__declspec(dllexport) void __cdecl Bot_SetInput(int clientNum, int buttons, int pitch, int yaw, int forward, int right)
{
    if (clientNum < 0 || clientNum >= MAX_BOTS) return;
    BotCmd* c = &g_cmd[clientNum];
    c->buttons = buttons;
    c->pitch = pitch;
    c->yaw = yaw;
    c->forward = forward;
    c->right = right;
}

__declspec(dllexport) void __cdecl Bot_SetActive(int clientNum, int active)
{
    if (clientNum < 0 || clientNum >= MAX_BOTS) return;
    g_cmd[clientNum].active = active ? 1 : 0;
}

__declspec(dllexport) int __cdecl Bot_IsActive(int clientNum)
{
    return (clientNum >= 0 && clientNum < MAX_BOTS) ? g_cmd[clientNum].active : 0;
}
