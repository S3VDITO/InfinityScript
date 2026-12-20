// addtestclient.c - GSC builtin "addtestclient" for TeknoMW3.
//
// TeknoMW3 removed addtestclient twice: the TeknoMW3S.dll export GI_AddTestClient is
// "xor eax,eax; ret", and the engine's GSC builtin table (id 331) points at an empty
// stub (0x47B700). The rest of the testclient machinery is intact (SV_BotUsercmd at
// 0x4EC5F0 drives any connected client whose gentity pointer is set).
//
// This file installs a real builtin handler in slot 331 (table @ 0x1BF84E4, filled by
// FUN_004A2DA0 from {handler,id} rows) that prepares a free client slot like a connect
// would and returns the player entity to the script VM.
//
// Engine facts (Ghidra, iw5mp_server.exe, base 0x400000):
//   GSC builtin table (level funcs)   0x1BF84E4  [id] = handler
//   Scr_AddEntity(entnum, ?)          0x4DE360   - pushes an entity value on the VM stack
//   svs.clients                       0x049EB690 stride 0x78688
//   svs.maxclients                    *(int*)0x049EB68C
//   client.state                      +0x00   0=CS_FREE 4=CS_PRIMED 5=CS_ACTIVE
//   client.userinfo                   +0x20E94 (copied 11 dwords by SV_ClientEnterWorld)
//   SV_ClientUserinfoChanged          0x4E6760 (client, userinfo, allowSpectate)
//   SV_Frame (0x4E26A0) primes CS_PRIMED slots with no player via SV_ClientEnterWorld
//   gentity table                     0x018FBB28 stride 0x274, +0x40C = inuse, +0 = entnum
//
// Builtin convention (from getent @ 0x4A6840): handler(void), reads args from the VM
// stack, calls Scr_AddEntity to return.

#include <windows.h>
#include <stdio.h>
#include "hook_core.h"

#define GSC_BUILTIN_TABLE  0x1BF84E4
#define GSC_ID_ADDTESTCLIENT 331
#define SCR_ADD_ENTITY     0x4DE360
#define SVS_CLIENTS        0x049EB690
#define SVS_MAXCLIENTS     0x049EB68C
#define CLIENT_STRIDE      0x78688
#define CL_STATE           0x00
#define CL_USERINFO        0x20E94
#define SV_USERINFO_CHANGED 0x4E6760

typedef void (__cdecl *ScrAddEntityFn)(int entnum, int unknown);
typedef void (__cdecl *EnterWorldFn)(void* client, void* userinfo);
typedef const char* (__cdecl *ClientBeginFn)(int clientNum, unsigned short seq);
extern void ConLog_Enable(int on);
#define SV_ENTER_WORLD 0x4E6E10
#define SV_CLIENT_BEGIN 0x477CA0
#define NETCHAN_SETUP 0x4D1AF0
// Netchan_Setup @ 0x4D1AF0, as called by SV_DirectConnect @ 0x4E899D:
//   (sock=4, netchan=client+0x18, netadr=client+0x41C94 [7 dwords], EBP, client+0x21494,
//    0x20000, client+0x41494, 0x800); chan[0x12] = message buffer (NULL = crash on transmit).
typedef void (__cdecl *NetchanSetupFn)(int sock, void* chan, void* adr, int a4, int a5, int a6, int a7, int a8, int a9, int a10, int a11, int a12, int a13);
typedef int  (__cdecl *UserinfoChangedFn)(void* client, const char* userinfo, char allow);

static int g_testClientCounter = 0;
#define BOT_LIMIT 12  // sv_maxclients is 12 in Server.cfg
LONG g_isBot[64];               /* shared with botcmd.c (deferred EnterWorld) */
volatile LONG g_botNeedsEnter[64];    /* shared with botcmd.c */
static volatile LONG g_returnSlot = -1;   // slot whose entity the next call hands to GSC
#define SVS_TIME 0x049EB680


// Bot keeper: a bot never sends packets, so nothing in the engine ever advances its slot
// past CS_CONFIGURING (3) - a real client would send "client_begin". Poll the bot slots and
// play that part. Runs on its own thread, only touching client struct fields (no detours).
static DWORD WINAPI BotKeeperThread(LPVOID param)
{
    for (;;)
    {
        Sleep(50);
    BYTE* clients = (BYTE*)SVS_CLIENTS;
    int maxc = *(int*)SVS_MAXCLIENTS; if (maxc > 64) maxc = 64;
    int now = *(int*)SVS_TIME;
    for (int i = 0; i < maxc; i++)
    {
        if (!g_isBot[i]) continue;
        BYTE* cl = clients + (size_t)i * CLIENT_STRIDE;
        int st = *(int*)cl;
        static LONG tick = 0;
        if (InterlockedIncrement(&tick) % 100 == 0)
        {
            BYTE* gclients = *(BYTE**)0x1B01C80;
            BYTE* gc = gclients ? gclients + (size_t)i * 0x38A4 : NULL;
            BYTE* ge = (BYTE*)0x018FBB28 + (size_t)i * 0x274;
            Log("addtestclient: keeper slot %d state=%d name='%s' | gclient +4=%d team(+0x3338)=%d score=%d | gentity inuse(+0x103)=%d client(+0x158)=0x%X health(+0x84)=%d",
                i, st, (char*)(cl + 0x41C94), gc ? *(int*)(gc + 4) : -1, gc ? *(int*)(gc + 0x3338) : -1, gc ? *(int*)(gc + 0x3324) : -1,
                ge[0x103], *(unsigned int*)(ge + 0x158), *(int*)(ge + 0x84));
        }
        if (st == 0) { g_isBot[i] = 0; continue; }          // dropped: forget it
        *(int*)(cl + 0x2146C) = now;
        *(int*)(cl + 0x21464) = now;
        *(int*)(cl + 0x21468) = now;
        // (flag handling lives in the builtin + SV_BotUsercmd hook; the keeper only refreshes clocks)
    }
    }
    return 0;
}

static BYTE g_clientBeginStub[32];
typedef const char* (__cdecl *ClientBeginRawFn)(int clientNum, unsigned short seq);
typedef const char* (__cdecl *ClientBeginRawFn2)(int clientNum, unsigned short seq);

static const char* __cdecl ClientBeginHook(int clientNum, unsigned short seq)
{
    const char* r = ((ClientBeginRawFn)g_clientBeginStub)(clientNum, seq);
    if (r == NULL && clientNum >= 0 && clientNum < 64 && g_isBot[clientNum] && InterlockedExchange(&g_botNeedsEnter[clientNum], 0) == 1)
    {
        BYTE* cl = (BYTE*)SVS_CLIENTS + (size_t)clientNum * CLIENT_STRIDE;
        ((EnterWorldFn)SV_ENTER_WORLD)(cl, (char*)(cl + 0x670));
        Log("addtestclient: re-entered world for bot %d on game thread -> state %d", clientNum, *(int*)cl);
    }
    return r;
}

static void InstallClientBeginHook(void)
{
    BYTE* fn = (BYTE*)SV_CLIENT_BEGIN;
    static const int PROLOGUE = 10;   // 81 EC 04 04 00 00 | 53 55 56 57
    memcpy(g_clientBeginStub, fn, PROLOGUE);
    g_clientBeginStub[PROLOGUE] = 0xE9;
    *(LONG*)(g_clientBeginStub + PROLOGUE + 1) = (LONG)((LONG_PTR)(fn + PROLOGUE) - (LONG_PTR)(g_clientBeginStub + PROLOGUE + 5));
    DWORD op; VirtualProtect(g_clientBeginStub, sizeof(g_clientBeginStub), PAGE_EXECUTE_READWRITE, &op);
    VirtualProtect(fn, PROLOGUE, PAGE_EXECUTE_READWRITE, &op);
    fn[0] = 0xE9;
    *(LONG*)(fn + 1) = (LONG)((LONG_PTR)(void*)ClientBeginHook - (LONG_PTR)(fn + 5));
    memset(fn + 5, 0x90, PROLOGUE - 5);
    VirtualProtect(fn, PROLOGUE, op, &op);
    Log("addtestclient: SV_ClientBegin hook installed");
}

static void BuildUserinfo(char* dst, size_t cap, int n)
{
    _snprintf(dst, cap,
        "\\name\\bot%d\\cl_guid\\00000000000000000000000000000000\\xuid\\%016I64x"
        "\\rate\\25000\\snaps\\20\\cl_punkbuster\\0\\cl_anonymous\\0"
        "\\weap\\1\\cl_allowdownload\\0\\sex\\male\\personality\\0\\purity\\0"
        "\\cl_voice\\0\\team\\axis\\bot\\1",
        n, (unsigned long long)(0x110000100000000ULL + (unsigned)n));
}

// The builtin handler: void __cdecl (void). Returns the new player's entity to the VM.
static void __cdecl GscAddTestClient(void)
{
    BYTE* clients = (BYTE*)SVS_CLIENTS;
    int maxc = *(int*)SVS_MAXCLIENTS;
    if (maxc <= 0 || maxc > 64) maxc = 18;

    // (the old "heal pass" that called SV_ClientEnterWorld from here was removed: this builtin
    //  runs inside the VM and EnterWorld re-enters GSC -> corrupted VM frame. EnterWorld is now
    //  done by the SV_BotUsercmd hook in botcmd.c, on the game thread outside any VM call.)

    // Cap: once BOT_LIMIT bot slots are alive, return the first live bot instead of
    // creating another (GSC calls this every tick; level.players only lists spawned bots).
    int liveBots = 0, firstBot = -1, pending = -1;
    for (int i = 0; i < maxc; i++)
    {
        if (!g_isBot[i]) continue;
        int st = *(int*)(clients + (size_t)i * CLIENT_STRIDE);
        if (st == 0) { g_isBot[i] = 0; continue; }                 // dropped
        if (st == 3 || st == 1) { pending = i; continue; }             // waiting for the deferred ClientBegin/EnterWorld
        liveBots++; if (firstBot < 0) firstBot = i;
    }
    // A slot that is still CS_CONFIGURING has no gentity/gclient yet. Never hand it to GSC (its
    // fields would initialise gentity without a ps -> G_Damage recursion on the next frame).
    // Return undefined; Bot Warfare's add_bot() simply calls addtestclient again on its next tick.
    if (pending >= 0) { Log("addtestclient: slot %d still configuring -> undefined", pending); return; }
    // A bot that finished EnterWorld since our last call is what the caller is waiting for:
    // hand back the most recently activated one (it is not in level.bots yet - add_bot adds it).
    if (g_returnSlot >= 0 && g_isBot[g_returnSlot] && *(int*)(clients + (size_t)g_returnSlot * CLIENT_STRIDE) == 5)
    {
        // TEMP bisect: hand back the entity but make sure the VM stack is exactly as a builtin must
        // leave it (numParams cleared first, exactly one value pushed).
        int r = g_returnSlot; g_returnSlot = -1;
        *(DWORD*)0x1F3E418 = 0;
        ((ScrAddEntityFn)SCR_ADD_ENTITY)(r, 0);
        Log("addtestclient: returning freshly entered bot %d (stackTop=%08X top=%08X)", r, *(int*)0x1F3E410, *(int*)0x1F3E404);
        return;
    }
    if (liveBots >= BOT_LIMIT)
    {
        if (firstBot >= 0) { *(DWORD*)0x1F3E418 = 0; ((ScrAddEntityFn)SCR_ADD_ENTITY)(firstBot, 0); }
        return;
    }

    for (int i = 0; i < maxc; i++)
    {
        BYTE* cl = clients + (size_t)i * CLIENT_STRIDE;
        if (*(int*)(cl + CL_STATE) != 0) continue;      // CS_FREE only

        g_testClientCounter++;
        char userinfo[1024];
        BuildUserinfo(userinfo, sizeof(userinfo), g_testClientCounter);

        // SV_GetUserinfo (0x4E9700) reads client+0x670 - that is where the live userinfo
        // string lives (client+0x20E94 is only the copy SV_ClientEnterWorld makes).
        memset(cl + 0x670, 0, 0x400);
        strncpy((char*)(cl + 0x670), userinfo, 0x3FF);
        // A bot has no netchan: zero the remote-address area so SV_Frame's snapshot probe
        // (FUN_00477CA0(client, client+0x41CA6)) sees an empty sequence.
        memset(cl + 0x41C80, 0, 0x80);

        // SV_ClientEnterWorld(client, client+0x20E94) copies 44 bytes of userinfo from the
        // slot's own copy area - fill it too.
        memset(cl + CL_USERINFO, 0, 0x80);
        strncpy((char*)(cl + CL_USERINFO), userinfo, 0x7F);

        // netadr_t (7 dwords) built on the stack: NA_LOOPBACK so Netchan_Transmit takes the
        // loopback branch (FUN_004D2210) instead of a real socket send to 0.0.0.0:0.
        int adr[7] = { 0, 0, 0, 0, 0, 0, 0 };   // type = NA_BOT (SV_BotFrame only feeds SV_BotUsercmd to clients whose netchan type is 0; NET_SendPacket ignores NA_BOT)
        // Netchan (client+0x18, 0x630 bytes): gives the channel a real message buffer.
        ((NetchanSetupFn)NETCHAN_SETUP)(4, cl + 0x18, adr, 0, 0, 0, 0, 0, 0,
                                         (int)(cl + 0x21494), 0x20000, (int)(cl + 0x41494), 0x800);

        // SV_BotFrame only hands a client to SV_BotUsercmd when client+0x28 (netchan address type)
        // is 0 (NA_BOT). Netchan_Setup may re-derive the type from the socket, so force it.
        *(int*)(cl + 0x28) = 0;
        Log("addtestclient: slot %d netchan type forced to NA_BOT (+0x28=%d, +0x18=%d)", i, *(int*)(cl + 0x28), *(int*)(cl + 0x18));

        // Fields the userinfo parser (SV_HandleConnect) would normally fill from \rate, \snaps...
        // SV_SendClientMessages divides by client->rate (0x2148C) - a zero crashes with #DE.
        *(int*)(cl + 0x2148C) = 25000;                 // rate
        *(int*)(cl + 0x21490) = 20;                   // snaps (also the "XUID set" check)
        *(int*)(cl + 0x21494) = 0x7FFFFFFF;           // maxsnapshots?

        // client->name lives at +0x41C94 (SV_Status prints piVar8[0x8207] with piVar8=client+0x21478).
        memset(cl + 0x41C94, 0, 0x40);
        _snprintf((char*)(cl + 0x41C94), 0x3F, "bot%d", g_testClientCounter);

        // Mirror the tail of SV_DirectConnect (0x4E89C4..0x4E8B3B) for a client with a
        // zeroed netchan (a bot never sent a packet):
        //   SV_ClientBegin(num, seq) -> NULL on success
        //   state = 3 (configuring), lastPacketTime/gamestate fields = svs.time
        //   client+0x10 = 0 (gamestate message seq), +0x20E80 = -1
        // then SV_HandleConnect's step for a primed client: SV_ClientEnterWorld -> CS_ACTIVE.
        // Neither SV_ClientBegin nor SV_ClientEnterWorld runs inside the VM: ClientBegin notifies
        // "begin" -> callback_playerconnect -> notifies "connected" -> Bot Warfare's connected()
        // runs nested in the caller's VM frame and clobbers the VM's global code cursor (crash
        // 0xDECA6). The builtin only claims the slot (CS_CONFIGURING, userinfo/netchan ready) and
        // flags it; the SV_BotUsercmd hook does ClientBegin now and EnterWorld one frame later,
        // both on the game thread outside any VM call.
        {
            *(int*)(cl + CL_STATE) = 3;                  // CS_CONFIGURING: SV_BotFrame picks it up
            int now = *(int*)0x049EB680;                 // svs.time
            *(int*)(cl + 0x2146C) = now;
            *(int*)(cl + 0x21464) = now;
            *(int*)(cl + 0x21468) = now;
            *(int*)(cl + 0x10) = 0;
            *(int*)(cl + 0x20E80) = -1;

            g_isBot[i] = 1;
            g_botNeedsEnter[i] = 2;   // 2 = SV_ClientBegin pending, 1 = SV_ClientEnterWorld pending
            g_returnSlot = i;
            Log("addtestclient: slot %d -> state %d (EnterWorld deferred), name '%s'", i, *(int*)cl, (char*)(cl + 0x41C94));
        }

        // No return value yet: the slot has no gentity/gclient until the deferred EnterWorld has
        // run (next frame). Bot Warfare's add_bot() sees undefined and calls again on its next
        // tick, at which point the "pending" check at the top returns the live entity.
        return;
    }
    Log("addtestclient: no free slot (max %d)", maxc);
    // return undefined: push nothing
}

// Replace the stub in the builtin table once the engine has filled it.
int InstallAddTestClientHook(void)
{
    DWORD* slot = (DWORD*)(GSC_BUILTIN_TABLE + GSC_ID_ADDTESTCLIENT * 4);
    DWORD op; VirtualProtect(slot, 4, PAGE_READWRITE, &op);
    *slot = (DWORD)(void*)GscAddTestClient;
    VirtualProtect(slot, 4, op, &op);
    { extern void BotCmd_Reassert(void); BotCmd_Reassert(); }
    static LONG keeperStarted = 0;
    if (InterlockedCompareExchange(&keeperStarted, 1, 0) == 0) { CreateThread(NULL, 0, BotKeeperThread, NULL, 0, NULL); Log("addtestclient: keeper thread started"); }
    return (int)*slot;
}

// Dump the engine's canonical-string table (SL) once, so pack_gsc.py can pre-resolve far-call
// targets to the live slot numbers. SL layout (Ghidra FUN_004d6da0): table base =
// *(int*)0x1BF84CC; entry[slot] = *(int*)(base + 4 + slot*4) = offset of the string at
// base + 0x3FFF + offset. Runs on the hook thread (read-only walk).
void DumpStringList(void)
{
    char* base = *(char**)0x1BF84CC;
    Log("SL dump: base=0x%08X", (unsigned)(ULONG_PTR)base);
    if (!base) return;
    char path[MAX_PATH]; _snprintf(path, sizeof(path) - 1, "%s\\sl_dump.txt", g_root); path[sizeof(path)-1] = 0;
    HANDLE h = CreateFileA(path, GENERIC_WRITE, FILE_SHARE_READ, NULL, CREATE_ALWAYS, 0, NULL);
    Log("SL dump: CreateFile(%s) -> %p", path, (void*)h);
    if (h == INVALID_HANDLE_VALUE) return;
    char line[600]; int n; DWORD w; int cnt = 0;
    for (int slot = 1; slot < 0xFFF; slot++)
    {
        int off = *(int*)(base + 4 + (size_t)slot * 4);
        if (off <= 0 || off > 0x3FFF) continue;
        const char* str = base + 0x3FFF + off;
        if (!str[0]) continue;
        n = _snprintf(line, sizeof(line) - 1, "%d\t%s\r\n", slot, str); line[sizeof(line)-1] = 0;
        if (n > 0) WriteFile(h, line, n, &w, NULL);
        cnt++;
    }
    CloseHandle(h);
    Log("SL dump: %d strings", cnt);
}

// second dump once the map is up (all stock scripts loaded): this is the one pack_gsc.py uses.
// The real string list is the SL at 0x1CBB980 (Ghidra FUN_004d7d70): entry[id] = { int refcnt;
// char* str; int len } (12 bytes), id is what far-call targets carry after "%d" canonicalisation.
void DumpStringListLate(void)
{
    // FF string list (Ghidra FUN_004d7990): *(int*)0x1CBB980 + 4 + id*0xC = inline char[] (<= 8 bytes
    // fit; longer names live elsewhere - we just dump what is there, id -> string).
    char path[MAX_PATH]; _snprintf(path, sizeof(path) - 1, "%s\\sl_ff.txt", g_root); path[sizeof(path)-1] = 0;
    HANDLE h = CreateFileA(path, GENERIC_WRITE, FILE_SHARE_READ, NULL, CREATE_ALWAYS, 0, NULL);
    if (h == INVALID_HANDLE_VALUE) return;
    typedef const char* (__cdecl *NameFn)(int id);
    NameFn NameOf = (NameFn)0x4D7990;
    char line[600]; int n; DWORD w; int cnt = 0;
    for (int id = 1; id < 0x7FFF; id++)
    {
        __try
        {
            const char* str = NameOf(id);
            if (!str || (ULONG_PTR)str < 0x400000 || (ULONG_PTR)str > 0x7FFFFFFF) continue;
            if (!str[0] || (unsigned char)str[0] < 0x20) continue;
            n = _snprintf(line, sizeof(line) - 1, "%d\t%s\r\n", id, str); line[sizeof(line)-1] = 0;
            if (n > 0) WriteFile(h, line, n, &w, NULL);
            cnt++;
        }
        __except (EXCEPTION_EXECUTE_HANDLER) { }
    }
    CloseHandle(h);
    Log("SL(ff) dump: %d strings", cnt);
}

void DumpStringListLate_old(void)
{
    char* base = *(char**)0x1BF84CC;
    if (!base) return;
    char path[MAX_PATH]; _snprintf(path, sizeof(path) - 1, "%s\\sl_dump.txt", g_root); path[sizeof(path)-1] = 0;
    HANDLE h = CreateFileA(path, GENERIC_WRITE, FILE_SHARE_READ, NULL, CREATE_ALWAYS, 0, NULL);
    if (h == INVALID_HANDLE_VALUE) return;
    char line[600]; int n; DWORD w; int cnt = 0;
    for (int slot = 1; slot < 0xFFF; slot++)
    {
        int off = *(int*)(base + 4 + (size_t)slot * 4);
        if (off <= 0 || off > 0x3FFF) continue;
        const char* str = base + 0x3FFF + off;
        if (!str[0]) continue;
        n = _snprintf(line, sizeof(line) - 1, "%d\t%s\r\n", slot, str); line[sizeof(line)-1] = 0;
        if (n > 0) WriteFile(h, line, n, &w, NULL);
        cnt++;
    }
    CloseHandle(h);
    Log("SL dump (late): %d strings", cnt);
}
