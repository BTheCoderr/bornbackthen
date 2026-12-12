import json
import pathlib
import sys

source, output = map(pathlib.Path, sys.argv[1:])
for ext in ("js", "wasm"):
    files = list(source.glob("*." + ext))
    if len(files) != 1:
        raise RuntimeError(f"Expected one {ext} template, found {files}")
    (output / ("index." + ext)).write_bytes(files[0].read_bytes())
config = {"executable": "index", "mainPack": "index.pck", "canvasResizePolicy": 2, "focusCanvas": True, "fileSizes": {"index.pck": (output / "index.pck").stat().st_size, "index.wasm": (output / "index.wasm").stat().st_size}}
(output / "index.html").write_text("""<!doctype html><html><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>Born Back Then: Origins</title><style>body{margin:0;background:#171a16;color:#eee;font:16px system-ui}canvas{display:block;width:100vw;height:100vh}#status{position:fixed;top:1rem;left:1rem}</style></head><body><canvas id="canvas" tabindex="0"></canvas><div id="status">Loading Origins…</div><script src="index.js"></script><script>const engine=new Engine(""" + json.dumps(config) + """);engine.startGame().then(()=>document.getElementById('status').remove()).catch(e=>{document.getElementById('status').textContent=String(e);console.error(e)});</script></body></html>""")
