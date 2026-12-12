"""Fetch versioned CC0 assets; validate GLB structure before use."""
import json
import struct
import hashlib
import urllib.request
from pathlib import Path

out = Path("art/downloads")
out.mkdir(parents=True, exist_ok=True)
records = []
for lod in range(3):
    url = f"https://tevy.dev/models/timber-frame-house/v1/lod{lod}.glb"
    with urllib.request.urlopen(url, timeout=60) as response:
        data = response.read(16 * 1024 * 1024 + 1)
    if len(data) > 16 * 1024 * 1024 or len(data) < 20:
        raise ValueError("Invalid asset size")
    magic, version, length, chunk_size, chunk_type = struct.unpack_from("<4sIIII", data)
    if magic != b"glTF" or version != 2 or length != len(data) or chunk_type != 0x4E4F534A or chunk_size > len(data)-20:
        raise ValueError("Invalid GLB header")
    model = json.loads(data[20:20+chunk_size])
    if not model.get("meshes"):
        raise ValueError("No meshes")
    name = f"cottage-lod{lod}.glb"
    (out / name).write_bytes(data)
    records.append(dict(file=name, source=url, license="CC0-1.0", sha256=hashlib.sha256(data).hexdigest(), bytes=len(data)))
(out / "manifest.json").write_text(json.dumps(records, indent=2))
print(json.dumps(records, indent=2))
