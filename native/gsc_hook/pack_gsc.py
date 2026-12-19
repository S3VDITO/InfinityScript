# Packs a gsc-tool .gscbin into the two files the GSC loader expects.
#
#   custom_scripts/<engine-name>       = stack map   (what DB_ReadRawFile delivers)
#   custom_scripts/<engine-name>.code  = bytecode    (patched in place, must fit the stock slot)
#
# Usage:  python pack_gsc.py <compiled.gscbin> <engine-name> [custom_scripts_root]
#   engine-name like "maps/mp/gametypes/dm" (no extension)
import sys, os, zlib, struct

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
    out = os.path.join(root, name.replace("/", os.sep))
    os.makedirs(os.path.dirname(out), exist_ok=True)
    open(out, "wb").write(stack)
    open(out + ".code", "wb").write(code)
    print(f"packed {name}: stack={len(stack)} code={len(code)} -> {out}(+.code)")

if __name__ == "__main__":
    main()
