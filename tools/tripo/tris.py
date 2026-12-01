"""GLB üçgen sayısı: python tools/tripo/tris.py a.glb [b.glb ...]"""
import json
import struct
import sys

for p in sys.argv[1:]:
    with open(p, "rb") as f:
        data = f.read()
    n = struct.unpack_from("<I", data, 12)[0]
    j = json.loads(data[20:20 + n])
    t = 0
    for m in j.get("meshes", []):
        for pr in m["primitives"]:
            if "indices" in pr:
                t += j["accessors"][pr["indices"]]["count"] // 3
            else:
                t += j["accessors"][pr["attributes"]["POSITION"]]["count"] // 3
    print(f"{t:>8}  {p}")
