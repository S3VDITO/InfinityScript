# -*- coding: utf-8 -*-
# Packs a gsc-tool .gscbin into the two files the GSC loader expects.
#
#   custom_scripts/<engine-name>       = stack map   (what DB_ReadRawFile delivers)
#   custom_scripts/<engine-name>.code  = bytecode    (patched in place, must fit the stock slot)
#
# Usage:  python pack_gsc.py <compiled.gscbin> <engine-name> [custom_scripts_root]
#   engine-name like "maps/mp/gametypes/dm" (no extension)
import sys, os, zlib, struct

def stack_ops_from_disasm(gscbin):
    """Every opcode in code order that consumes a stack entry, as ('str', name) or ('far', script, func)."""
    import subprocess, re, os, glob
    exe = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "gsc-tool", "gsc-tool.exe")
    if not os.path.exists(exe): return []
    subprocess.run([exe, "-m", "disasm", "-g", "iw5", "-s", "pc", gscbin], capture_output=True)
    base = os.path.splitext(os.path.basename(gscbin))[0]
    cands = glob.glob(os.path.join("disassembled", "iw5", base + ".gscasm")) + glob.glob(os.path.join(os.path.dirname(gscbin), "..", "..", "disassembled", "iw5", base + ".gscasm"))
    if not cands: return []
    ops = []
    for ln in open(cands[0], encoding="utf-8", errors="replace"):
        m = re.search(r"OP_ScriptFar\w+ (\S+) (\S+)", ln)
        if m: ops.append(("far", m.group(1), m.group(2))); continue
        m = re.search(r"OP_GetFarFunction (\S+) (\S+)", ln)
        if m: ops.append(("farfn", m.group(2))); continue           # case 10: ONE (func) entry
        m = re.search(r'OP_GetString "(.*)"', ln)
        if m: ops.append(("str", m.group(1))); continue
        # field-variable evaluations take their field name from the stack (linker case 3)
        m = re.search(r"OP_Eval(?:Level|Self|Game|LocalVariable\w*|LocalVariableObject\w*)?FieldVariable(?:Ref)? (\S+)", ln)
        if m: ops.append(("str", m.group(1))); continue

        m = re.search(r"OP_GetIString \"(.*)\"|OP_GetIString (.*)", ln)
        if m: ops.append(("str", (m.group(1) or m.group(2) or "").strip('"')))
    return ops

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
    # --- Tekno linker compatibility ------------------------------------------------------------
    # NOTHING to rewrite in the stack. Verified three ways (Ghidra decompile of the linker
    # FUN_004DE8D0 + SL_FindString FUN_004D7D70, an empirical gsc-tool 1.6.2 encoding study, and a
    # lockstep code+stack walker over stock and BW files):
    #   stack := func_block* ; func_block := u32 codeLen, (u16 nameSlot | u16 0 + "name\0"),
    #            literal* in bytecode-consumption order
    #   literal := "str\0"                      (GetString 0x0A / GetIString 0x37)
    #            | (u16 slot | u16 0 + "name\0")  (EvalField*, one entry)
    #            | entry, entry                   (far call 0x28-0x2E, GetFarFunction 0x65)
    #   entry   := u16 token_id (gsc-tool's fixed string table; e.g. 0x0680 = "init",
    #   0x016E = "maps/mp/_utility") | u16 0 + inline "name\0".
    # The engine maps a token id through SL_FindString("%d"); that only works for ids the stock
    # compiler also uses (366 -> _utility). Names of OUR scripts/functions are always inline, and
    # every function name that would collide with a gsc-tool token (init, added, inlaststand, ...)
    # has been renamed with a bw_ prefix at the source level, so no slot rewriting is needed.
    # Earlier heuristics that stripped "80 06" or rewrote "00 00" -> "80 06" corrupted function
    # records (0x0680 is the token for init) and were the actual cause of "unknown function".
    out = os.path.join(root, name.replace("/", os.sep))
    os.makedirs(os.path.dirname(out), exist_ok=True)
    open(out, "wb").write(stack)
    open(out + ".code", "wb").write(code)
    print(f"packed {name}: stack={len(stack)} code={len(code)} -> {out}(+.code)")

if __name__ == "__main__":
    main()
