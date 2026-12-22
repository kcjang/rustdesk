"""Build the RDPKG blob (same format as libs/portable/generate.py) with Windows paths."""
import brotli, hashlib, os, sys
src, out = sys.argv[1:3]
n = 0
with open(out, "wb") as f:
    f.write(b"rustdesk")
    for root, _, names in os.walk(src):
        for name in sorted(names):
            p = os.path.join(root, name); data = open(p, "rb").read()
            rel = (".\\" + os.path.relpath(p, src).replace("/", "\\")).encode()
            c = brotli.compress(data, quality=11)
            f.write(len(rel).to_bytes(4, "big") + rel + len(c).to_bytes(4, "big") + c + hashlib.md5(data).hexdigest().encode()); n += 1
    f.write(b"rustdesk" + b".\\rustdesk.exe")
print(n, "files", os.path.getsize(out), "bytes")
