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

        ((UserinfoChangedFn)SV_USERINFO_CHANGED)(cl, userinfo, 1);

        // CS_PRIMED: SV_Frame picks this up and runs SV_ClientEnterWorld -> spawn.
        *(int*)(cl + CL_STATE) = 4;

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
    return (int)*slot;
}
