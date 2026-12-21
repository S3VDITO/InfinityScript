// addtestclient.c - GSC builtin "addtestclient" for TeknoMW3 (IW5 DS 1.4.382).
//
// TeknoMW3 removed addtestclient twice: the TeknoMW3S.dll export GI_AddTestClient is
// "xor eax,eax; ret", and the engine's GSC builtin table (id 331) points at an empty
// stub (0x47B700). This file installs a real builtin handler in slot 331 (table
// @ 0x1BF84E4, filled by FUN_004A2DA0 from {handler,id} rows).
//
// CONNECT STRATEGY (v2 - the SV_DirectConnect path):
// The previous version hand-built the client slot (userinfo memset, Netchan_Setup,
// rate/snaps fields, manual state=3, deferred SV_ClientBegin/SV_ClientEnterWorld).
// One bot worked; the 2nd add_bot crashed the VM cursor (0xDECA6) because the engine
// invariants around a freshly connected slot were only partially replicated.
//
// The correct approach is the one master131 shipped for the Steam 1.9.461 server
// (ItsMods "[Release] MW3 Server Addon Extensions", credits NTAuthority for the
// original AddTestClients code): tokenize a REAL "connect" command string and call
// the engine's own SV_DirectConnect with a NA_BOT address - the engine then does
// netchan, userinfo parsing, SV_ClientBegin, gamestate bookkeeping itself.
// Addresses below were re-derived for OUR 1.4.382 exe with Ghidra headless:
//
//   SV_Cmd_TokenizeString(char*)      0x4BF6E0  (wrapper -> FUN_004bf600)
//   SV_Cmd_EndTokenizedString()       0x4BF710  (pops sv_cmd argc @ 0x1B3EB98)
//   SV_DirectConnect(netadr_t 6dw)    0x4E8200  (cdecl; validated fields:
//        protocol  == FUN_0051B440() = 19816 (0x4D68)
//        checksum  == FUN_004199F0() (hash over the 4 stat CSV tables)
//        statver   "%d %d" == FUN_004C1E50() FUN_004C1E70() (mp/playerdata.def hash)
//        qport     used for the duplicate check; challenge SKIPPED when adr.type==0
//                  (NA_BOT): FUN_004D1DC0 returns 1 for type 0 and 2)
//   SV_BotFrame()                     0x4EC790  (hooked: runs on the game thread in
//                  SV_Frame, outside any GSC VM frame - where the connect must happen:
//                  SV_DirectConnect -> SV_ClientBegin -> GSC "begin"/"connected"
//                  callbacks; doing that inside the VM re-enters the VM = crash 0xDECA6)
//   SV_BotUsercmd(client in EDI)      0x4EC5F0  (existing botcmd.c hook does the
//                  deferred SV_ClientEnterWorld one frame later)
//   svs.clients 0x049EB690 stride 0x78688; svs.maxclients *(int*)0x049EB68C
//   client+0x28 = netchan remote adr type (0 = NA_BOT, this is what SV_BotFrame tests);
//   client+0x30 = netchan remote adr port; name +0x41C94; qport field +0x41CA6.
//   steamid (8 bytes) lands at client+0x452B8 from \steamid\ in the userinfo.
//
// The builtin itself ONLY finds a free slot and marks it (inside the VM no engine
// connect code may run). The next SV_BotFrame frame performs the whole connect.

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
#define SV_ENTER_WORLD     0x4E6E10
#define SV_CLIENT_BEGIN    0x477CA0
#define CL_USERINFO        0x20E94
#define NETCHAN_SETUP      0x4D1AF0
typedef void (__cdecl *NetchanSetupFn)(int sock, void* chan, void* adr, int a4, int a5, int a6, int a7, int a8, int a9, int a10, int a11, int a12, int a13);
#define SV_CLIENT_BEGIN    0x477CA0
#define SVS_TIME           0x049EB680

// --- SV_DirectConnect connect path (see header comment) ---
#define SV_CMD_TOKENIZE    0x4BF6E0
#define SV_CMD_ENDTOKENIZE 0x4BF710
#define SV_DIRECT_CONNECT  0x4E8200
#define SV_BOT_FRAME       0x4EC790
#define GET_PROTOCOL       0x51B440
#define GET_CHECKSUM       0x4199F0
#define GET_STATMAJOR      0x4C1E50
#define GET_STATMINOR      0x4C1E70

typedef void (__cdecl *ScrAddEntityFn)(int entnum, int unknown);
typedef void (__cdecl *EnterWorldFn)(void* client, void* userinfo);
typedef const char* (__cdecl *ClientBeginRawFn)(int clientNum, unsigned short seq);
typedef void (__cdecl *SvCmdTokenizeFn)(const char* s);
typedef void (__cdecl *SvCmdEndTokenizeFn)(void);
typedef void (__cdecl *SvDirectConnectFn)(int a1, int a2, int a3, int a4, int a5, int a6);
typedef int  (__cdecl *FuncInt0Fn)(void);
extern void ConLog_Enable(int on);

static int g_testClientCounter = 0;
#define BOT_LIMIT 12  // sv_maxclients is 12 in Server.cfg
LONG g_isBot[64];                     /* shared with botcmd.c (EnterWorld step + usercmd) */
volatile LONG g_botNeedsEnter[64];    /* shared with botcmd.c: 1 = SV_ClientEnterWorld pending */
static volatile LONG g_returnSlot = -1;   // slot whose entity the next builtin call hands to GSC
static volatile LONG g_botPendingClaim = -1;   // slot the builtin claimed; connect runs next frame
static volatile LONG g_botQport = 27600;       // unique per bot (SV_DirectConnect dup check)


// Bot keeper: a bot never sends packets, so nothing in the engine ever refreshes its
// slot clocks (SV_CheckTimeouts would kick it). Refresh the timeouts for bot slots.
// Runs on its own thread, only touching client struct fields (no detours, no VM).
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
            if (st == 0 || st == 1) { g_isBot[i] = 0; continue; }   // dropped/zombie: forget it
            *(int*)(cl + 0x2146C) = now;
            *(int*)(cl + 0x21464) = now;
            *(int*)(cl + 0x21468) = now;
            // reliable command overflow fix (master131's ResetReliableCmd, offsets identical
            // in 1.4.382 - FUN_004EB0B0: sendSeq +0x20E70, ackSeq +0x20E74, kick at diff 0x81):
            // bots never ACK, so keep ackSeq == sendSeq -> pending reliable commands are
            // discarded instead of accumulating to the overflow kick.
            *(int*)(cl + 0x20E74) = *(int*)(cl + 0x20E70);
        }
    }
    return 0;
}

// Passive ClientBegin hook: kept from v1. SV_DirectConnect itself calls SV_ClientBegin,
// and the SV_BotUsercmd hook (botcmd.c) performs the deferred SV_ClientEnterWorld for
// state-3 bot slots one frame later; if that hook is not installed (or missed the slot)
// this hook is the safety net that enters the world right after ClientBegin.
static BYTE g_clientBeginStub[32];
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

// Userinfo inside the connect command. The fields SV_DirectConnect validates
// (protocol/checksum/statver) are filled by the engine's own functions, so the
// values are always exactly what THIS exe expects. \steamid\-1 marks the bot
// (lands at client+0x452B8, the xuid field).
static void BuildUserinfo(char* dst, size_t cap, int n)
{
    _snprintf(dst, cap,
        "\\name\\bot%d\\cl_guid\\00000000000000000000000000000000\\xuid\\%016I64x"
        "\\rate\\25000\\snaps\\20\\cl_punkbuster\\0\\cl_anonymous\\0"
        "\\weap\\1\\cl_allowdownload\\0\\sex\\male\\personality\\0\\purity\\0"
        "\\cl_voice\\0\\team\\axis\\steamid\\-1\\bot\\1",
        n, (unsigned long long)(0x110000100000000ULL + (unsigned)n));
    dst[cap - 1] = 0;
}

// SV_BotFrame prologue hook - the connect happens HERE: game thread, inside SV_Frame,
// with no GSC VM frame active (SV_DirectConnect -> SV_ClientBegin -> GSC "begin" ->
// callback_playerconnect -> "connected" all run from this context, exactly like they
// do for the deferred ClientBegin that already worked in v1).
static BYTE g_botFrameStub[24];
typedef void (__cdecl *BotFrameRawFn)(void);
// The connect pump: called every frame from the SV_CheckTimeouts hook (botcmd.c) on the
// game thread, outside any VM call. (SV_BotFrame only runs 3x at map load - FUN_004E9490 -
// so the SV_BotFrame hook alone can never serve a runtime connect.)
// Manual slot prep (v1 approach, PROVEN on TeknoMW3: SV_DirectConnect goes through Tekno's
// own connect validation -> "1004 Invalid challenge"; the manual path bypasses it entirely).
// Prepare a free slot exactly like a connect would: userinfo, Netchan (NA_BOT), rate/snaps,
// name, state=CS_CONFIGURING. ClientBegin + EnterWorld are deferred to the pump (game thread).
static void PrepSlot(int slot, int n)
{
    BYTE* clients = (BYTE*)SVS_CLIENTS;
    BYTE* cl = clients + (size_t)slot * CLIENT_STRIDE;

    char userinfo[1024];
    BuildUserinfo(userinfo, sizeof(userinfo), n);

    // SV_GetUserinfo reads client+0x670 (the live userinfo string)
    memset(cl + 0x670, 0, 0x400);
    strncpy((char*)(cl + 0x670), userinfo, 0x3FF);
    // zero the remote-address area so snapshot probes see an empty sequence
    memset(cl + 0x41C80, 0, 0x80);
    // SV_ClientEnterWorld copies 44 bytes of userinfo from the slot's own copy area
    memset(cl + CL_USERINFO, 0, 0x80);
    strncpy((char*)(cl + CL_USERINFO), userinfo, 0x7F);

    // netchan (client+0x18, 0x630 bytes) with a NA_BOT address (type 0)
    int adr[7] = { 0, 0, 0, 0, 0, 0, 0 };
    ((NetchanSetupFn)NETCHAN_SETUP)(4, cl + 0x18, adr, 0, 0, 0, 0, 0, 0,
                                     (int)(cl + 0x21494), 0x20000, (int)(cl + 0x41494), 0x800);
    *(int*)(cl + 0x28) = 0;   // force NA_BOT (SV_BotFrame/SV_BotUsercmd gate on it)

    // fields SV_SendClientMessages divides by / validates
    *(int*)(cl + 0x2148C) = 25000;        // rate (a zero crashes with #DE)
    *(int*)(cl + 0x21490) = 20;           // snaps
    *(int*)(cl + 0x21494) = 0x7FFFFFFF;   // maxsnapshots

    // client->name at +0x41C94
    memset(cl + 0x41C94, 0, 0x40);
    _snprintf((char*)(cl + 0x41C94), 0x3F, "bot%d", n);

    // mirror the tail of SV_DirectConnect for a slot that never sent a packet:
    // state = CS_CONFIGURING(3), clocks = svs.time, gamestate seq 0, +0x20E80 = -1
    *(int*)(cl + CL_STATE) = 3;
    int now = *(int*)SVS_TIME;
    *(int*)(cl + 0x2146C) = now;
    *(int*)(cl + 0x21464) = now;
    *(int*)(cl + 0x21468) = now;
    *(int*)(cl + 0x10) = 0;
    *(int*)(cl + 0x20E80) = -1;

    g_isBot[slot] = 1;
    g_botNeedsEnter[slot] = 2;   // 2 = SV_ClientBegin pending, then 1 = EnterWorld pending
    Log("addtestclient: prep slot %d as bot%d -> state 3 (ClientBegin deferred)", slot, n);
}

static void DoManualConnect(int slot)
{
    int n = ++g_testClientCounter;
    PrepSlot(slot, n);
    g_returnSlot = slot;
}

// Auto test clients: the dll itself connects AUTO_BOTS clients once the server is running
// frames (svs.time advancing past 15s of game time), one per second. No GSC involvement.
#define AUTO_BOTS        10
#define AUTO_START_TIME  15000    // svs.time ms: ~15s of running frames (past prematch start)
#define AUTO_SPACING     1000     // ms between connects
static int  g_autoSpawned = 0;
static int  g_lastSpawnTime = -1000000;

void BotPump(void)
{
    { static LONG ticks = 0; if (InterlockedIncrement(&ticks) == 400) Log("addtestclient: bot pump alive (400 frames)"); }

    // GSC builtin path (kept for future script use): a pending claim from addtestclient()
    int claim = InterlockedExchange(&g_botPendingClaim, -1);
    if (claim >= 0) DoManualConnect(claim);

    // deferred SV_ClientBegin (needs==2) then SV_ClientEnterWorld (needs==1), ONE FRAME APART.
    // Both re-enter GSC (callbacks are script), so they must run here on the game thread at
    // VM depth 0 - exactly the context the engine's own load pump uses for ClientBegin.
    {
        BYTE* clients = (BYTE*)SVS_CLIENTS;
        int maxc = *(int*)SVS_MAXCLIENTS; if (maxc < 1 || maxc > 64) maxc = 64;
        for (int i = 0; i < maxc; i++)
        {
            if (!g_isBot[i] || g_botNeedsEnter[i] != 1) continue;
            BYTE* cl = clients + (size_t)i * CLIENT_STRIDE;
            if (*(int*)cl != 3) { g_botNeedsEnter[i] = 0; continue; }
            InterlockedExchange(&g_botNeedsEnter[i], 0);
            ((EnterWorldFn)SV_ENTER_WORLD)(cl, (char*)(cl + 0x670));
            Log("addtestclient: EnterWorld bot %d -> state %d", i, *(int*)cl);
        }
        for (int i = 0; i < maxc; i++)
        {
            if (!g_isBot[i] || g_botNeedsEnter[i] != 2) continue;
            BYTE* cl = clients + (size_t)i * CLIENT_STRIDE;
            int st = *(int*)cl;
            if (st != 3 && st != 2) { g_botNeedsEnter[i] = 0; continue; }
            InterlockedExchange(&g_botNeedsEnter[i], 1);
            const char* err = ((ClientBeginRawFn)SV_CLIENT_BEGIN)(i, *(unsigned short*)(cl + 0x41CA6));
            Log("addtestclient: ClientBegin bot %d -> err=%s state %d", i, err ? err : "(ok)", *(int*)cl);
        }
    }

    // auto test clients: maintain AUTO_BOTS connected slots, one new connect per second.
    // Population-based (not one-shot): kicked/dropped/map-changed bots are replaced.
    {
        int now = *(int*)SVS_TIME;
        // map change / map_restart: svs.time jumps backwards.
        //  - map_restart keeps the slots occupied (clients sit in CS_CONNECTED/"CNnC") ->
        //    re-arm ClientBegin for every bot slot; the pump redoes Begin+EnterWorld.
        //  - a real map change frees slots (state 0) -> the population logic reconnects.
        { static int prevTime = 0;
          if (now + 5000 < prevTime)
          {
              BYTE* cl2 = (BYTE*)SVS_CLIENTS;
              int re = 0;
              for (int i = 0; i < 64; i++)
              {
                  if (!g_isBot[i]) continue;
                  int st2 = *(int*)(cl2 + (size_t)i * CLIENT_STRIDE);
                  if (st2 != 0)
                  {
                      // full re-prep: a state-2 slot ("CNnC") ticked by the engine breaks the
                      // game thread (lag); a fresh prep mirrors a clean connect instead.
                      PrepSlot(i, ++g_testClientCounter);
                      g_botNeedsEnter[i] = 2;
                      re++;
                  }
                  else g_isBot[i] = 0;
              }
              g_lastSpawnTime = 0;
              Log("addtestclient: map restart/change (svs.time %d -> %d), re-prepped %d bots", prevTime, now, re);
          }
          prevTime = now; }
        if (now > AUTO_START_TIME && now - g_lastSpawnTime > AUTO_SPACING)
        {
            BYTE* clients = (BYTE*)SVS_CLIENTS;
            int maxc = *(int*)SVS_MAXCLIENTS; if (maxc < 1 || maxc > 64) maxc = 18;
            int liveBots = 0;
            for (int i = 0; i < maxc; i++)
                if (g_isBot[i] && *(int*)(clients + (size_t)i * CLIENT_STRIDE) != 0) liveBots++;
            if (liveBots < AUTO_BOTS)
            {
                for (int i = 0; i < maxc; i++)
                {
                    BYTE* cl = clients + (size_t)i * CLIENT_STRIDE;
                    if (*(int*)(cl + CL_STATE) != 0) continue;      // CS_FREE only
                    g_lastSpawnTime = now;
                    Log("addtestclient: auto test client %d (live %d/%d, svs.time %d)", ++g_autoSpawned, liveBots + 1, AUTO_BOTS, now);
                    DoManualConnect(i);
                    break;
                }
            }
        }
    }
}

static void __cdecl BotFrameHook(void)
{
    BotPump();
    ((BotFrameRawFn)g_botFrameStub)();
}

static void InstallBotFrameHook(void)
{
    BYTE* fn = (BYTE*)SV_BOT_FRAME;
    // prologue: 56 57 E8 rel32 (call FUN_004E9080). Copy the two pushes, re-emit the call
    // with a fixed-up relative address, then jump back to fn+7. Self-heal: never rewrite
    // while the bytes are already ours (frames execute through this every tick).
    static const int PLAIN = 2;       // 56 57
    static const int TOTAL = 7;       // 56 57 + E8 rel32
    LONG expectedRel = (LONG)((LONG_PTR)(void*)BotFrameHook - (LONG_PTR)(fn + 5));
    BYTE cur[8]; memcpy(cur, fn, 8);
    if (cur[0] == 0xE9 && *(LONG*)(fn + 1) == expectedRel)
        return;   // already ours
    memcpy(g_botFrameStub, fn, PLAIN);
    g_botFrameStub[PLAIN] = 0xE8;
    *(LONG*)(g_botFrameStub + PLAIN + 1) = (LONG)(0x4E9080L - ((LONG_PTR)(void*)g_botFrameStub + PLAIN + 5));
    *(LONG*)(g_botFrameStub + TOTAL) = 0xE9;   // jmp back to the instruction after the call
    *(LONG*)(g_botFrameStub + TOTAL + 1) = (LONG)((LONG_PTR)(fn + TOTAL) - ((LONG_PTR)(void*)g_botFrameStub + TOTAL + 5));
    DWORD op; VirtualProtect(g_botFrameStub, sizeof(g_botFrameStub), PAGE_EXECUTE_READWRITE, &op);
    VirtualProtect(fn, TOTAL, PAGE_EXECUTE_READWRITE, &op);
    fn[0] = 0xE9;
    *(LONG*)(fn + 1) = expectedRel;
    memset(fn + 5, 0x90, TOTAL - 5);
    VirtualProtect(fn, TOTAL, op, &op);
    { static LONG installs = 0; if (InterlockedIncrement(&installs) == 1) Log("addtestclient: SV_BotFrame hook installed (connect executor)"); }
}

// The builtin handler: void __cdecl (void). Claims a free slot; the connect itself is
// deferred to the SV_BotFrame hook. Returns the new player's entity once it is active.
static void __cdecl GscAddTestClient(void)
{
    // IMPORTANT: the engine/Tekno ALSO routes the server-frame init site (call site 0x49F613,
    // original target 0x47B700 = this table slot) through this handler - outside any GSC call
    // (VM depth == 0). Touching the VM there (numParams / Scr_AddEntity) corrupts the VM and
    // crashes the next frame. Behave as the original bare `ret` stub whenever there is no
    // active script call: vmDepth (0x1F3BB7C) == 0.
    if (*(int*)0x1F3BB7C == 0) return;

    BYTE* clients = (BYTE*)SVS_CLIENTS;
    int maxc = *(int*)SVS_MAXCLIENTS;
    if (maxc <= 0 || maxc > 64) maxc = 18;

    // Cap: once BOT_LIMIT bot slots are alive, return the first live bot instead of
    // creating another (GSC calls this every tick; level.players only lists spawned bots).
    int liveBots = 0, firstBot = -1, pending = -1;
    for (int i = 0; i < maxc; i++)
    {
        if (!g_isBot[i]) continue;
        int st = *(int*)(clients + (size_t)i * CLIENT_STRIDE);
        if (st == 0) { g_isBot[i] = 0; continue; }                 // dropped
        if (st == 3 || st == 1) { pending = i; continue; }         // waiting for the deferred EnterWorld
        liveBots++; if (firstBot < 0) firstBot = i;
    }
    if (g_botPendingClaim >= 0) { pending = g_botPendingClaim; }   // claimed, connect next frame
    // A slot that is still connecting has no gentity/gclient yet. Never hand it to GSC
    // (its fields would initialise gentity without a ps -> G_Damage recursion next frame).
    // Return undefined; Bot Warfare's add_bot() simply calls addtestclient again next tick.
    if (pending >= 0) { Log("addtestclient: slot %d still connecting -> undefined", pending); return; }
    // A bot that finished EnterWorld since our last call is what the caller is waiting for:
    // hand back the most recently activated one (it is not in level.bots yet - add_bot adds it).
    if (g_returnSlot >= 0 && g_isBot[g_returnSlot] && *(int*)(clients + (size_t)g_returnSlot * CLIENT_STRIDE) == 5)
    {
        // Make sure the VM stack is exactly as a builtin must leave it (numParams cleared
        // first, exactly one value pushed).
        int r = g_returnSlot; g_returnSlot = -1;
        *(DWORD*)0x1F3E418 = 0;
        ((ScrAddEntityFn)SCR_ADD_ENTITY)(r, 0);
        Log("addtestclient: returning freshly entered bot %d", r);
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

        // Claim only. NOTHING else happens inside the VM: the engine connect path
        // (SV_DirectConnect -> SV_ClientBegin -> GSC connect callbacks) must run on the
        // game thread outside any VM call - the SV_BotFrame hook does it next frame.
        InterlockedExchange(&g_botPendingClaim, i);
        Log("addtestclient: claimed free slot %d for connect (deferred to SV_BotFrame)", i);
        // No return value yet: the slot has no gentity/gclient until the connect has run.
        // Bot Warfare's add_bot() sees undefined and calls again on its next tick, at which
        // point the "pending" check at the top hands back the freshly entered entity.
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
    if (InterlockedCompareExchange(&keeperStarted, 1, 0) == 0)
    {
        CreateThread(NULL, 0, BotKeeperThread, NULL, 0, NULL);
        Log("addtestclient: keeper thread started");
    }
    InstallBotFrameHook();   // per-frame pump host (SV_BotFrame ticks every frame; the load
                             // crash it showed earlier only happened with GSC pairs present)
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
    Log("SL dump (late): CreateFile(%s)", path);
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
