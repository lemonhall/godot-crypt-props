"""Pack addons/crypt_props into dist/crypt_props-<version>.zip for the Godot Asset Store."""
import hashlib
import os
import zipfile

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
VERSION = "1.0.0"
OUT = os.path.join(ROOT, "dist", f"crypt_props-{VERSION}.zip")
BASE = os.path.join(ROOT, "addons", "crypt_props")

os.makedirs(os.path.dirname(OUT), exist_ok=True)
with zipfile.ZipFile(OUT, "w", zipfile.ZIP_DEFLATED, compresslevel=9) as z:
    for dp, dns, fns in os.walk(BASE):
        dns[:] = [d for d in dns if d != "__pycache__"]
        for f in sorted(fns):
            if f.endswith((".log", ".tmp")):
                continue
            full = os.path.join(dp, f)
            arc = os.path.join("addons", "crypt_props", os.path.relpath(full, BASE)).replace("\\", "/")
            z.write(full, arc)

print("wrote", OUT, os.path.getsize(OUT), "bytes")
print("sha256", hashlib.sha256(open(OUT, "rb").read()).hexdigest())
