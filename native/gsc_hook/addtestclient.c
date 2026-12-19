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
typedef int  (__cdecl *UserinfoChangedFn)(void* client, const char* userinfo, char allow);

static int g_testClientCounter = 0;
static unsigned char g_isBot[64];
#define SVS_TIME 0x049EB680
#define SV_FRAME 0x4E26A0
typedef void (__cdecl *SvFrameFn)(int msec);
static BYTE g_svFrameStub[32];

static void __cdecl SvFrameHook(int msec)
{
    ((SvFrameFn)g_svFrameStub)(msec);   // run the engine's frame first...

    // ...then repair what it did to bot slots. Inside SV_Frame the engine runs the
    // packet/config path for every slot with state >= 3; for a client that never sends
    // anything it re-runs SV_ClientBegin and sets state 3 (CS_CONFIGURING) every frame.
    BYTE* clients = (BYTE*)SVS_CLIENTS;
    int maxc = *(int*)SVS_MAXCLIENTS; if (maxc > 64) maxc = 64;
    int now = *(int*)SVS_TIME;
    for (int i = 0; i < maxc; i++)
    {
        if (!g_isBot[i]) continue;
        BYTE* cl = clients + (size_t)i * CLIENT_STRIDE;
        int st = *(int*)cl;
        if (st == 0) { g_isBot[i] = 0; continue; }          // dropped: forget it
        *(int*)(cl + 0x2146C) = now;
        *(int*)(cl + 0x21464) = now;
        *(int*)(cl + 0x21468) = now;
        if (st == 3) *(int*)cl = 5;                          // back to CS_ACTIVE
    }
}

static void InstallSvFrameHook(void)
{
    BYTE* fn = (BYTE*)SV_FRAME;
    static const int PROLOGUE = 11;   // 53 | 33 DB | 83 3D 8C B6 9E 04 03
    memcpy(g_svFrameStub, fn, PROLOGUE);
    g_svFrameStub[PROLOGUE] = 0xE9;
    *(LONG*)(g_svFrameStub + PROLOGUE + 1) = (LONG)((LONG_PTR)(fn + PROLOGUE) - (LONG_PTR)(g_svFrameStub + PROLOGUE + 5));
    DWORD op; VirtualProtect(g_svFrameStub, sizeof(g_svFrameStub), PAGE_EXECUTE_READWRITE, &op);
    VirtualProtect(fn, PROLOGUE, PAGE_EXECUTE_READWRITE, &op);
    fn[0] = 0xE9;
    *(LONG*)(fn + 1) = (LONG)((LONG_PTR)(void*)SvFrameHook - (LONG_PTR)(fn + 5));
    memset(fn + 5, 0x90, PROLOGUE - 5);
    VirtualProtect(fn, PROLOGUE, op, &op);
    Log("addtestclient: SV_Frame hook installed");
}
#define SV_ENTER_WORLD 0x4E6E10
#define SV_CLIENT_BEGIN 0x477CA0
typedef void (__cdecl *EnterWorldFn)(void* client, void* userinfo);
typedef const char* (__cdecl *ClientBeginFn)(int clientNum, unsigned short seq);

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

        // client->name lives at +0x41C94 (SV_Status prints piVar8[0x8207] with piVar8=client+0x21478).
        memset(cl + 0x41C94, 0, 0x40);
        _snprintf((char*)(cl + 0x41C94), 0x3F, "bot%d", g_testClientCounter);

        // Mirror the tail of SV_DirectConnect (0x4E89C4..0x4E8B3B) for a client with a
        // zeroed netchan (a bot never sent a packet):
        //   SV_ClientBegin(num, seq) -> NULL on success
        //   state = 3 (configuring), lastPacketTime/gamestate fields = svs.time
        //   client+0x10 = 0 (gamestate message seq), +0x20E80 = -1
        // then SV_HandleConnect's step for a primed client: SV_ClientEnterWorld -> CS_ACTIVE.
        const char* reason = ((ClientBeginFn)SV_CLIENT_BEGIN)(i, 0);
        if (reason != NULL)
        {
            Log("addtestclient: ClientBegin refused slot %d: %s", i, reason);
            *(int*)(cl + CL_STATE) = 0;
        }
        else
        {
            *(int*)(cl + CL_STATE) = 3;
            int now = *(int*)0x049EB680;                 // svs.time
            *(int*)(cl + 0x2146C) = now;
            *(int*)(cl + 0x21464) = now;
            *(int*)(cl + 0x21468) = now;
            *(int*)(cl + 0x10) = 0;
            *(int*)(cl + 0x20E80) = -1;

            g_isBot[i] = 1;
            ((EnterWorldFn)SV_ENTER_WORLD)(cl, (char*)(cl + 0x670));
            Log("addtestclient: slot %d -> state %d, gentity 0x%X, name '%s'", i, *(int*)cl, *(unsigned int*)(cl + 0x21424), (char*)(cl + 0x41C94));
        }

        // Player entities share the client number (gentity[clientNum] == the player).
        ((ScrAddEntityFn)SCR_ADD_ENTITY)(i, 0);
        Log("addtestclient: slot %d primed, entity %d (%s)", i, i, userinfo);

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
    static LONG frameHookDone = 0;
    if (InterlockedCompareExchange(&frameHookDone, 1, 0) == 0) InstallSvFrameHook();
    return (int)*slot;
}
