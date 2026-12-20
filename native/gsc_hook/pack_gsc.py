# Packs a gsc-tool .gscbin into the two files the GSC loader expects.
#
#   custom_scripts/<engine-name>       = stack map   (what DB_ReadRawFile delivers)
#   custom_scripts/<engine-name>.code  = bytecode    (patched in place, must fit the stock slot)
#
# Usage:  python pack_gsc.py <compiled.gscbin> <engine-name> [custom_scripts_root]
#   engine-name like "maps/mp/gametypes/dm" (no extension)
import sys, os, zlib, struct

def far_calls_from_disasm(gscbin):
    import subprocess, re, os, glob
    exe = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "gsc-tool", "gsc-tool.exe")
    if not os.path.exists(exe): return []
    subprocess.run([exe, "-m", "disasm", "-g", "iw5", "-s", "pc", gscbin], capture_output=True)
    base = os.path.splitext(os.path.basename(gscbin))[0]
    # gsc-tool writes <workdir>/disassembled/iw5/<base>.gscasm next to its CWD
    cands = glob.glob(os.path.join("disassembled", "iw5", base + ".gscasm")) + glob.glob(os.path.join(os.path.dirname(gscbin), "..", "..", "disassembled", "iw5", base + ".gscasm"))
    if not cands: return []
    asm = open(cands[0], encoding="utf-8", errors="replace").read()
    return re.findall(r"OP_ScriptFar(?:FunctionCall2?|MethodCall|ThreadCall|MethodThreadCall) (\S+) (\S+)", asm)

def main():
    if len(sys.argv) < 3:
        print(__doc__); sys.exit(1)
    gscbin, name = sys.argv[1], sys.argv[2]
    root = sys.argv[3] if len(sys.argv) > 3 else os.path.join(os.getcwd(), "custom_scripts")
    data = open(gscbin, "rb").read()
    if not data.startswith(b"GSC\0"):
        sys.exit("not a gsc-tool .gscbin")
    nl = data.index(b"\0") + 1
    comp_len, stack_len, code_len = struct.unpack("<III", data[nl:nl + 12])
    pos = nl + 12
    stack = zlib.decompress(data[pos:pos + comp_len]); pos += comp_len
    code = data[pos:pos + code_len]
    assert len(stack) == stack_len, (len(stack), stack_len)
    # --- Tekno linker compatibility -----------------------------------------------------------
    # gsc-tool pre-resolves far-call targets (maps\\x::y) to slots of ITS OWN canonical-string
    # table and emits them as (u16 scriptSlot, u16 funcSlot) pairs right after the 4-byte stack
    # header. The engine's SL (Ghidra FUN_004d6da0) is a bkdr hash % 4095 table with linear
    # probing; gsc-tool's numbers are from a different table, so Scr_GetFunction misses and the
    # engine dies with "unknown function". Re-resolve every pair with the engine's hash. When a
    # live dump (sl_dump.txt, written by the DLL) has the string, use its real slot (probed).
    far = far_calls_from_disasm(gscbin) if os.environ.get("PACK_GSC_FIX_FAR") == "1" else []
    if far:
        # Tekno's script walker (FUN_004DE7E0 / FUN_004DE840) reads each far-call target as a
        # (u16, u16) pair right after the 4-byte stack header, in code order: function first,
        # script second. Each u16 is an OFFSET INTO THE STACK of a NUL-terminated name (0 = an
        # inline name follows). gsc-tool writes offsets of its own string table instead, so the
        # engine reads garbage and dies with "unknown function". Rebuild the header area as
        #   header | (funcOff, scriptOff) * N | names... | rest of the original stack
        n = struct.unpack("<I", stack[:4])[0]
        body = stack[4:]
        need = 4 * len(far)
        if len(body) >= need:
            names = bytearray(); offsets = {}
            def put(name, names=names, offsets=offsets, far=far):
                if name not in offsets:
                    offsets[name] = 4 + 4 * len(far) + len(names)      # absolute offset in the new stack
                    names.extend(name.encode() + b"\x00")
                return offsets[name]
            pairs = bytearray()
            for (script, func) in far:
                pairs += struct.pack("<HH", put(func), put(script))
            stack = struct.pack("<I", n) + bytes(pairs) + bytes(names) + body[need:]
            stack_len = len(stack)
            print(f"pack_gsc: rewrote {len(far)} far-call pair(s) as stack offsets (func, script)")
    out = os.path.join(root, name.replace("/", os.sep))
    os.makedirs(os.path.dirname(out), exist_ok=True)
    open(out, "wb").write(stack)
    open(out + ".code", "wb").write(code)
    print(f"packed {name}: stack={len(stack)} code={len(code)} -> {out}(+.code)")

if __name__ == "__main__":
    main()
