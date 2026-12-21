// objdump.c - TeknoGSC diagnostic: dump the IW5 script OBJECT TABLE once the VM is running.
// Purpose: verify, on this exact binary, the layout InfinityScript needs to read GSC arrays
// directly (the GI_* exports of TeknoMW3S.dll have no "array element" entry point):
//   object record : 0x1CFBB00 + id*8   { u16 w0, u8 ?, u8 ?, u8 kind@+4 (21 entity, 22 array, 19 struct), ... }
//   object children: 0x1CFBB00 region / childVariableValue 0x1D87B00 + idx*16
//   (kind codes cross-checked: iw5-gsc-utils structs.hpp + engine IsArray 0x4d92e0)
// Read-only. Enabled by  gsc_objdump 1  in admin\Server.cfg.
#include "hook_core.h"

#define OBJ_TABLE   0x01CFBB00
#define CHILD_TABLE 0x01D87B00

typedef unsigned int u32_t;
static DWORD WINAPI ObjDumpThread(LPVOID p)
{
    (void)p; Sleep(20000);   // after "Server started"
    BYTE* obj = (BYTE*)OBJ_TABLE; BYTE* child = (BYTE*)CHILD_TABLE;
    Log("objdump: object table @%p, child table @%p", obj, child);
    ConPrint("[GSC] object table: first records (id: kind byte @+4, w0)\\n");
    int arrays = 0, ents = 0, structs = 0, other = 0, shown = 0;
    for (int id = 1; id < 4096 && shown < 40; id++)
    {
        BYTE* r = obj + id * 8; BYTE kind = r[4]; unsigned short w0 = *(unsigned short*)r;
        if (w0 == 0 && kind == 0) continue;
        if (kind == 22) arrays++; else if (kind == 21) ents++; else if (kind == 19) structs++; else if (kind) other++;
        if (shown < 40 && (kind == 22 || kind == 19)) { ConPrint("  obj %4d: kind=%3u  w0=%5u  raw=%02X %02X %02X %02X %02X %02X %02X %02X\\n", id, kind, w0, r[0],r[1],r[2],r[3],r[4],r[5],r[6],r[7]); shown++; }
    }
    ConPrint("[GSC] object table summary (ids 1..4095): arrays=%d entities=%d structs=%d other=%d\\n", arrays, ents, structs, other);
    Log("objdump: arrays=%d entities=%d structs=%d other=%d", arrays, ents, structs, other);
    // ---- locate the diagnostic array by its content and dump everything about it -------------
    // _tekno_entry::start() makes level.tekno_test_array = [0]=111, [1]=222, ["name"]="seven", [2]=3.5.
    // A child record (16 bytes @ 0x1D87B00): { u32 value, u16 ?@+4, u8 type@+6, u8 ?, u16 key@+8, u16 keyhi@+10, u16 ?@+12, u16 ?@+14 }
    // int 111 = 0x6F, 222 = 0xDE, float 3.5 = 0x40700000. Find children with type 6 (int) and these values.
    ConPrint("[GSC] objdump: searching the diagnostic array (int 111 / 222 / float 3.5 / string 'seven')\n");
    BYTE* ch4 = (BYTE*)0x01D43B00;
    int found111 = -1, found222 = -1, found35 = -1;
    for (int i = 1; i < 0x20000; i++)
    {
        BYTE* c = child + i * 16; u32_t v = *(u32_t*)c; BYTE ty = c[6];
        if (ty == 6 && v == 111 && found111 < 0) found111 = i;
        if (ty == 6 && v == 222 && found222 < 0) found222 = i;
        if (ty == 5 && v == 0x40700000 && found35 < 0) found35 = i;
    }
    ConPrint("  child idx: int111=%d int222=%d float3.5=%d\n", found111, found222, found35);
    // the object-table candidates table 0x1D43B00 (stride 4: {u16 firstChild, u16 lastChild}?): find the
    // object id whose record points at one of those children
    // Print the found children DIRECTLY, then walk the sibling chain both ways from child 111.
    // Record (16 B): { u32 value, u16 ?@+4, u8 type@+6, u8 ?@+7, u16 key_lo@+8, u16 key_hi@+10, u16 prevSibling@+12, u16 nextSibling@+14 }
    // Decode the diagnostic array with the ENGINE's own two formulas (no manual byte reading):
    //   key   = (u16@+8 << 8) | u8@+7          (0x4DA28F / 0x4DB540)
    //   kind  : key < 0x10000 -> int key ; 0x10000..0x19000 -> string id (key-0x10000) ; else int (key-0x800000)   (0x4DB557)
    //   prev  = u16@+12 ; next = u16@+14      (0x4DA2E8/F1)
    // and print the chain from the owner's firstChild (word @ 0x1D43B00+id*4) following next.
    ConPrint("[GSC] objdump: diagnostic array decoded with the engine formulas\n");
    int owner = -1; for (int id = 1; id < 8192; id++) { if ((int)*(unsigned short*)(ch4 + id * 4) == found111 || *(unsigned short*)(ch4 + id * 4 + 2) == found111) { owner = id; break; } }
    for (int idx = found111 - 2, g = 0; idx <= found111 + 4 && g < 8; idx++, g++)
    {
        BYTE* c = child + idx * 16; unsigned key = ((unsigned)*(unsigned short*)(c + 8) << 8) | c[7];
        const char* kk = key < 0x10000 ? "int" : (key < 0x19000 ? "STRING" : "int");
        long kv = key < 0x10000 ? (long)key : (key < 0x19000 ? (long)(key - 0x10000) : (long)key - 0x800000);
        ConPrint("  child %5d: type=%u val=%08X  key=0x%06X -> %s %ld   prev=%u next=%u\n", idx, c[6], *(u32_t*)c, key, kk, kv, *(unsigned short*)(c + 12), *(unsigned short*)(c + 14));
    }
    ConPrint("[GSC] objdump: chain from owner obj %d firstChild\n", owner);
    if (owner > 0) { int cur = *(unsigned short*)(ch4 + owner * 4), g = 0; while (cur && g++ < 10) { BYTE* c = child + cur * 16; unsigned key = ((unsigned)*(unsigned short*)(c + 8) << 8) | c[7]; ConPrint("  -> child %5d: type=%u val=%08X key=0x%06X next=%u\n", cur, c[6], *(u32_t*)c, key, *(unsigned short*)(c + 14)); cur = *(unsigned short*)(c + 14); } }
    ConPrint("[GSC] objdump: the diagnostic children, raw\n");
    for (int k = found222 - 3; k <= found222 + 6; k++)
    {
        BYTE* c = child + k * 16;
        ConPrint("  child %5d: val=%08X | %02X%02X type=%02X %02X | key=%02X%02X keyhi=%02X%02X | prev=%02X%02X next=%02X%02X\n", k,
            *(u32_t*)c, c[5],c[4], c[6], c[7], c[9],c[8], c[11],c[10], c[13],c[12], c[15],c[14]);
    }
    // walk the chain from the 111 child following nextSibling (+14) and prevSibling (+12)
    ConPrint("[GSC] objdump: sibling walk from child %d\n", found111);
    int cur = found111, guard = 0;
    while (cur && guard++ < 16) { BYTE* c = child + cur * 16; ConPrint("  -> child %5d: val=%08X type=%02X key=%02X%02X%02X%02X next=%02X%02X\n", cur, *(u32_t*)c, c[6], c[8],c[9],c[10],c[11], c[15],c[14]); cur = c[14] | (c[15] << 8); }
    cur = found111; guard = 0;
    while (cur && guard++ < 16) { BYTE* c = child + cur * 16; ConPrint("  <- child %5d: val=%08X type=%02X key=%02X%02X%02X%02X prev=%02X%02X\n", cur, *(u32_t*)c, c[6], c[8],c[9],c[10],c[11], c[13],c[12]); cur = c[12] | (c[13] << 8); }
    // which object has 111's child as firstChild/lastChild in the 0x1D43B00 table (stride 4)?
    ConPrint("[GSC] objdump: owner object (0x1D43B00[id*4] == {first,last} touching child %d)\n", found111);
    for (int id = 1; id < 8192; id++) { unsigned short f = *(unsigned short*)(ch4 + id * 4), l = *(unsigned short*)(ch4 + id * 4 + 2); if (f == found111 || l == found111 || f == found222 || l == found222) { BYTE* r = obj + id * 8; ConPrint("  obj %4d: first=%d last=%d kind=%u  ch4rec=%02X %02X %02X %02X\n", id, f, l, r[4], ch4[id*4],ch4[id*4+1],ch4[id*4+2],ch4[id*4+3]); } }
    // ---- canonical string pool check (NO blind dereference: the earlier char* read crashed the server) ----
    // Print the raw pool bytes for a few ids so the record layout is read from data, not assumed.
    {
        BYTE* pool = *(BYTE**)0x01CBB980;
        Log("objdump: string pool ptr = %p", (void*)pool);
        MEMORY_BASIC_INFORMATION mbi; VirtualQuery(pool, &mbi, sizeof(mbi));
        ConPrint("[GSC] objdump: string pool @%p  region=%p size=%lu protect=%lX\n", pool, mbi.BaseAddress, (unsigned long)mbi.RegionSize, mbi.Protect);
        if (mbi.State != MEM_COMMIT || (mbi.Protect & PAGE_GUARD) || mbi.Protect == PAGE_NOACCESS) { ConPrint("[GSC] objdump: pool not readable - skipped\n"); return 0; }
        ConPrint("[GSC] objdump: pool bytes (id*12): first 6 records, raw\n");
        for (int id = 0; id < 6; id++) { BYTE* e = pool + id * 12; ConPrint("  id %2d: %02X %02X %02X %02X | %02X %02X %02X %02X | %02X %02X %02X %02X\n", id, e[0],e[1],e[2],e[3], e[4],e[5],e[6],e[7], e[8],e[9],e[10],e[11]); }
        // the diagnostic string: child 4303 value 0xD47. Read its 12 bytes; the pointer (if any) is
        // validated as a readable address before it is followed, and printed as hex only.
        for (int id = 0; id < 2; id++) { int sid = id == 0 ? 0xD47 : 0x558A; BYTE* e = pool + (long)sid * 12;
            BYTE* ptr = *(BYTE**)(e + 4); MEMORY_BASIC_INFORMATION q; VirtualQuery(ptr, &q, sizeof(q));
            int ok = ptr && q.State == MEM_COMMIT && !(q.Protect & PAGE_GUARD) && q.Protect != PAGE_NOACCESS;
            char buf[48]; buf[0] = 0;
            if (ok) { strncpy(buf, (char*)ptr, 47); buf[47] = 0; for (char* c = buf; *c; c++) if ((unsigned char)*c < 32 || (unsigned char)*c > 126) *c = '.'; }
            ConPrint("  id 0x%04X: rec=%02X %02X %02X %02X | %02X %02X %02X %02X | %02X %02X %02X %02X  ptr=%p readable=%d \"%s\"\n", sid, e[0],e[1],e[2],e[3], e[4],e[5],e[6],e[7], e[8],e[9],e[10],e[11], ptr, ok, ok ? buf : "");
        }
    }
    return 0;
}

void InstallObjDump(int enabled) { if (enabled) CreateThread(NULL, 0, ObjDumpThread, NULL, 0, NULL); }
