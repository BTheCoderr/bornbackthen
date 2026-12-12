import json
import pathlib
import sys

source, output = map(pathlib.Path, sys.argv[1:])
for name in ("godot.js", "godot.wasm", "godot.audio.worklet.js"):
    target = name.replace("godot", "index", 1)
    (output / target).write_bytes((source / name).read_bytes())
config = {"executable": "index", "mainPack": "index.pck", "canvasResizePolicy": 2, "focusCanvas": True, "fileSizes": {"index.pck": (output / "index.pck").stat().st_size, "index.wasm": (output / "index.wasm").stat().st_size}}
(output / "index.html").write_text("""<!doctype html><html><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>Born Back Then: Origins | Free Early Access</title><meta name="description" content="Step into medieval life in 1450. Survive your first day in this free early-access historical life simulator."><meta property="og:title" content="Born Back Then: Origins"><meta property="og:description" content="Could you survive a day in 1450? Play the free medieval life simulator."><meta property="og:type" content="website"><style>body{margin:0;background:#171a16;color:#eee;font:16px system-ui}canvas{display:block;width:100vw;height:100vh}#status{position:fixed;inset:0;display:grid;place-content:center;text-align:center;padding:24px;background:#171a16;color:#e8d6af}#status h1{font:normal clamp(32px,7vw,64px) Georgia,serif;margin:0 0 12px}#status p{max-width:420px;line-height:1.6}</style></head><body><canvas id="canvas" tabindex="0"></canvas><div id="status"><h1>Born Back Then: Origins</h1><p>England, 1450 · Free early access</p><p>Loading your village… Tap or click objects and the ground to interact. Landscape recommended.</p></div><script src="index.js"></script><script>const engine=new Engine(""" + json.dumps(config) + """);engine.startGame().then(()=>document.getElementById('status').remove()).catch(e=>{document.getElementById('status').textContent=String(e);console.error(e)});</script></body></html>""")
