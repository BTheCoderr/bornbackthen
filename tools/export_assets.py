"""Run with blender --background --factory-startup --python-exit-code 1 --python tools/export_assets.py -- INPUT OUTPUT."""
import bpy
import sys
from pathlib import Path

args = sys.argv[sys.argv.index("--") + 1:]
if len(args) != 2:
    raise ValueError("Expected input model and output GLB")
source, target = map(Path, args)
if not source.is_file() or target.suffix.lower() != ".glb":
    raise ValueError("Missing source or invalid output")
bpy.ops.wm.read_factory_settings(use_empty=True)
if source.suffix.lower() == ".blend":
    bpy.ops.wm.open_mainfile(filepath=str(source.resolve()))
elif source.suffix.lower() in (".glb", ".gltf"):
    bpy.ops.import_scene.gltf(filepath=str(source.resolve()))
else:
    raise ValueError("Only Blender and glTF sources are supported")
meshes = [o for o in bpy.context.scene.objects if o.type == "MESH"]
triangles = 0
for obj in meshes:
    obj.data.calc_loop_triangles()
    triangles += len(obj.data.loop_triangles)
if not meshes or not triangles:
    raise RuntimeError("Model contains no geometry")
target.parent.mkdir(parents=True, exist_ok=True)
bpy.ops.export_scene.gltf(filepath=str(target.resolve()), export_format="GLB")
if target.read_bytes()[:4] != b"glTF":
    raise RuntimeError("Invalid GLB export")
print(f"ASSET: {len(meshes)} meshes, {triangles} triangles, {target.stat().st_size} bytes")
