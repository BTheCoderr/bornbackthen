import bpy
import json
import sys
from mathutils import Vector

source, output = sys.argv[sys.argv.index("--")+1:]
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=source)
rows = []
for obj in bpy.context.scene.objects:
    if obj.type != "MESH":
        continue
    points = [obj.matrix_world @ Vector(v) for v in obj.bound_box]
    rows.append({
        "name": obj.name,
        "parent": obj.parent.name if obj.parent else None,
        "vertices": len(obj.data.vertices),
        "materials": [m.name for m in obj.data.materials if m],
        "min": [round(min(p[i] for p in points), 3) for i in range(3)],
        "max": [round(max(p[i] for p in points), 3) for i in range(3)],
    })
assert rows
with open(output, "w") as f:
    json.dump(rows, f, indent=2)
print(json.dumps(rows, indent=2))
