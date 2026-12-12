# Born Back Then: Origins
## Before First Light

First playable Godot 4 scene, adapted from the cold-hearth opening in the Born Back Then browser stories. This separate project doesn't modify the browser beta or any local checkout. All scene geometry and materials are built in Godot; no external assets, plug-ins, or services required.

### Play on Mac
1. Unzip into a folder. In Godot 4's Project Manager choose Import and select project.godot.
2. Open and press F5 (or select Run Project).
3. Click the current action or press Space. Use Q/E to rotate the camera and the scroll wheel to zoom.

The scene contains one scripted morning, not a free-roaming village or a finished game. Tend the hearth, eat breakfast, and step outside. Each action advances the clock and changes your needs. Play again resets the scene.

### Test
`godot --headless --path . -- --smoke` exercises the three actions, clock/needs changes, movement, the door, and reset. Exit 0 means all checks passed.
