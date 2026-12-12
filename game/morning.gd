extends Node3D

const PLACE = [Vector3(-2.2, 0, -0.4), Vector3(1.1, 0, -1.25), Vector3(1.7, 0, 1.3), Vector3(1.7, 0, 3.2)]
const LABELS = ["Tend the hearth", "Break your fast", "Open the latch"]
const LINES = [
	"The last ember is nearly out. Feed it before the room goes cold.",
	"Smoke curls into the rafters. There's dark bread and a little cheese on the table.",
	"Warm enough now. Outside, the lane is turning blue with morning.",
	"Beyond the threshold, the village is waking."
]
var stage := 0
var minutes := 360
var warmth := 22
var hunger := 74
var target := Vector3.ZERO
var moving := false
var actor := Node3D.new()
var camera := Camera3D.new()
var fire := OmniLight3D.new()
var flame := Node3D.new()
var door := Node3D.new()
var ember_clock := 0.0
var cam_turn := 0.0
var zoom := 11.7
var title: Label
var body: Label
var stats: Label
var action: Button
var leg_l: MeshInstance3D
var leg_r: MeshInstance3D
var boot_l: MeshInstance3D
var boot_r: MeshInstance3D
var rng := RandomNumberGenerator.new()
var materials := {}

func _ready() -> void:
	rng.seed = 1450
	_build_world()
	_build_hud()
	_reset()
	if "--smoke" in OS.get_cmdline_user_args():
		_smoke.call_deferred()
	elif "--capture" in OS.get_cmdline_user_args():
		_capture.call_deferred()

func _material(color: Color, emissive: bool = false) -> StandardMaterial3D:
	var key := str(color) + str(emissive)
	if materials.has(key):
		return materials[key]
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = 0.92
	if emissive:
		m.emission_enabled = true
		m.emission = color
		m.emission_energy_multiplier = 1.1
	materials[key] = m
	return m

func _shape(mesh: Mesh, p: Vector3, c: Color, parent: Node3D = self, glowing: bool = false) -> MeshInstance3D:
	var piece := MeshInstance3D.new()
	piece.mesh = mesh
	piece.material_override = _material(c, glowing)
	parent.add_child(piece)
	piece.position = p
	return piece

func _box(p: Vector3, size: Vector3, c: Color, parent: Node3D = self) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = size
	return _shape(mesh, p, c, parent)

func _round(p: Vector3, size: Vector3, c: Color, parent: Node3D = self, glowing: bool = false) -> MeshInstance3D:
	var mesh := SphereMesh.new()
	mesh.radial_segments = 10
	mesh.rings = 6
	var piece := _shape(mesh, p, c, parent, glowing)
	piece.scale = size
	return piece

func _timber(a: Vector3, b: Vector3, thick: float, color: Color) -> void:
	var piece := _box((a+b)*0.5, Vector3(thick, thick, a.distance_to(b)), color)
	piece.look_at(b, Vector3.FORWARD if absf((b-a).normalized().dot(Vector3.UP)) > 0.95 else Vector3.UP)

func _build_world() -> void:
	var bark := Color("#493127")
	var oak := Color("#855539")
	var clay := Color("#aa8260")
	var wool := Color("#385356")
	var iron := Color("#363b3b")
	var stone := Color("#66665d")
	var yard := Color("#334632")
	var enclosure := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("#111a20")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("#91a4b2")
	env.ambient_light_energy = 0.53
	enclosure.environment = env
	add_child(enclosure)
	var dawn := DirectionalLight3D.new()
	add_child(dawn)
	dawn.rotation_degrees = Vector3(-44, -105, 0)
	dawn.light_color = Color("#dfccac")
	dawn.light_energy = 0.86
	dawn.shadow_enabled = true
	_box(Vector3(0,-0.5,0),Vector3(23,0.8,20),yard)
	_box(Vector3(0,-0.12,0),Vector3(7.2,0.33,5.9), stone)
	for ix in range(19):
		for iz in range(3):
			var wash := rng.randf_range(0.79,1.20)
			_box(Vector3(-3.42+ix*0.38,0.075,-1.94+iz*1.95),Vector3(0.366,0.12,1.94),oak*wash)
	for i in range(15):
		var p := Vector3(-3.43+i*0.49,0.26,-2.85)
		_box(p,Vector3(0.47,0.34,0.40),stone*rng.randf_range(0.8,1.25))
	_box(Vector3(0,1.56,-2.88),Vector3(7.15,2.31,0.18),clay)
	_box(Vector3(-3.52,1.56,-0.55),Vector3(0.18,2.31,4.63),clay)
	for x in [-3.5,-1.25,0.65,3.50]:
		_timber(Vector3(x,0.28,-2.76),Vector3(x,2.76,-2.76),0.15,bark)
	_timber(Vector3(-3.6,2.72,-2.76),Vector3(3.6,2.72,-2.76),0.22,bark)
	_timber(Vector3(-3.46,2.72,-2.92),Vector3(-3.46,2.72,1.86),0.22,bark)
	_timber(Vector3(0.72,0.43,-2.76),Vector3(1.61,1.96,-2.76),0.1,bark)
	_timber(Vector3(3.46,0.43,-2.76),Vector3(2.65,1.96,-2.76),0.1,bark)
	_box(Vector3(2.12,1.70,-2.75),Vector3(1.3,1.05,0.08),bark)
	_box(Vector3(2.12,1.70,-2.69),Vector3(1.09,0.85,0.04),Color("#829caa"))
	_box(Vector3(2.12,1.70,-2.65),Vector3(0.06,0.94,0.07),bark)
	_box(Vector3(2.12,1.70,-2.65),Vector3(1.12,0.06,0.07),bark)
	# Stone chimney, a black opening and an iron pot on the embers.
	for i in range(7):
		for j in range(6):
			if i < 3 and j > 0 and j < 5:
				continue
			_box(Vector3(-2.85+j*0.28,0.26+i*0.27,-2.55),Vector3(0.27,0.26,0.49),stone*rng.randf_range(0.77,1.21))
	_box(Vector3(-2.15,0.19,-1.93),Vector3(1.78,0.19,1.08),stone)
	add_child(flame)
	flame.position = Vector3(-2.15,0.38,-2.14)
	for i in range(7):
		var f := _round(Vector3(rng.randf_range(-0.35,0.35),rng.randf_range(0.04,0.20),rng.randf_range(-0.12,0.19)),Vector3(0.19,rng.randf_range(0.24,0.55),0.20),Color("#f37d32") if i%2==0 else Color("#ffc35f"),flame,true)
		f.rotation.z = rng.randf_range(-0.4,0.4)
	add_child(fire)
	fire.position = Vector3(-2.15,0.84,-1.82)
	fire.light_color = Color("#ff9d44")
	fire.omni_range = 4.4
	fire.shadow_enabled = true
	_round(Vector3(-2.18,1.03,-2.45),Vector3(0.49,0.36,0.45),iron)
	# Bed, folded blanket, bolster.
	_box(Vector3(-2.73,0.40,1.14),Vector3(1.00,0.42,2.1),bark)
	_box(Vector3(-2.73,0.65,1.14),Vector3(0.94,0.18,2.05),Color("#a89973"))
	_box(Vector3(-2.73,0.76,1.43),Vector3(0.96,0.09,1.40),wool)
	for i in range(5):
		_box(Vector3(-2.73,0.811,1.87+i*0.035),Vector3(0.97,0.008,0.012),Color("#a78c5f"))
	_round(Vector3(-2.73,0.79,0.39),Vector3(0.70,0.23,0.34),Color("#cfbba0"))
	# Breakfast table, bench, rush mat and vessels.
	_box(Vector3(1.95,0.92,-1.36),Vector3(1.38,0.13,0.89),oak)
	for x in [1.38,2.52]:
		for z in [-1.72,-1.02]:
			_box(Vector3(x,0.49,z),Vector3(0.1,0.8,0.1),bark)
	_box(Vector3(2.03,0.41,-0.60),Vector3(1.17,0.13,0.29),oak)
	_round(Vector3(1.64,1.02,-1.43),Vector3(0.38,0.12,0.26),Color("#b6854a"))
	_round(Vector3(2.12,1.14,-1.61),Vector3(0.22,0.35,0.22),Color("#965737"))
	_box(Vector3(-0.12,0.151,-0.22),Vector3(1.45,0.019,1.67),Color("#6c433d"))
	for i in range(11):
		_box(Vector3(-0.12,0.165,-0.97+i*0.15),Vector3(1.36,0.007,0.025),Color("#ba8a59"))
	for i in range(8):
		var z := 3.0+i*0.46
		_box(Vector3(1.7+rng.randf_range(-0.17,0.17),-0.045,z),Vector3(1.1,0.18,0.42),stone*rng.randf_range(0.74,0.98))
	for x in [1.15,2.23]:
		_box(Vector3(x,1.05,2.59),Vector3(0.13,1.91,0.14),bark)
	_box(Vector3(1.69,1.97,2.59),Vector3(1.22,0.13,0.14),bark)
	_box(Vector3(1.69,0.11,2.59),Vector3(1.23,0.13,0.42),stone)
	add_child(door)
	door.position = Vector3(2.2,0.12,2.60)
	for i in range(5):
		_box(Vector3(-0.1-i*0.20,0.88,0),Vector3(0.19,1.76,0.09),oak*rng.randf_range(0.86,1.15),door)
	for y in [0.28,1.28]:
		_box(Vector3(-0.49,y,0.056),Vector3(0.91,0.10,0.04),iron,door)
	_round(Vector3(-0.85,0.91,0.08),Vector3(0.11,0.10,0.08),iron,door)
	for i in range(20):
		var x := rng.randf_range(-8,8)
		var z := rng.randf_range(-6,7)
		if absf(x) < 4.0 and z > -3.2:
			continue
		_box(Vector3(x,0.48,z),Vector3(0.19,1.18,0.19),bark)
		_round(Vector3(x,1.45,z),Vector3(1.12,1.6,1.00),yard*rng.randf_range(0.9,1.45))
	add_child(actor)
	_round(Vector3(0,1.49,0.025),Vector3(0.34,0.39,0.35),Color("#c6a081"),actor)
	_round(Vector3(0,1.63,-0.038),Vector3(0.36,0.25,0.38),bark,actor)
	_round(Vector3(0,1.53,0.18),Vector3(0.09,0.11,0.09),Color("#b48765"),actor)
	var coat := CylinderMesh.new()
	coat.top_radius=0.21
	coat.bottom_radius=0.27
	coat.height=0.62
	coat.radial_segments=12
	_shape(coat,Vector3(0,1.01,0),wool,actor)
	_box(Vector3(0,0.94,0),Vector3(0.47,0.075,0.34),bark,actor)
	_box(Vector3(0,0.94,0.189),Vector3(0.083,0.067,0.025),Color("#caa467"),actor)
	for x in [-0.24,0.24]:
		_round(Vector3(x,1.03,0),Vector3(0.15,0.48,0.16),wool,actor)
		_round(Vector3(x,0.80,0.02),Vector3(0.12,0.13,0.13),Color("#c6a081"),actor)
	leg_l = _box(Vector3(-0.10,0.52,0),Vector3(0.15,0.46,0.17),bark,actor)
	leg_r = _box(Vector3(0.10,0.52,0),Vector3(0.15,0.46,0.17),bark,actor)
	boot_l = _round(Vector3(-0.10,0.23,0.04),Vector3(0.18,0.17,0.31),bark,actor)
	boot_r = _round(Vector3(0.10,0.23,0.04),Vector3(0.18,0.17,0.31),bark,actor)
	add_child(camera)
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.current = true
	_update_camera()

func _update_camera() -> void:
	camera.size = zoom
	camera.position = Vector3(9.8, 9.6, 11.8).rotated(Vector3.UP, cam_turn) + Vector3(0,0,0.3)
	camera.look_at(Vector3(0,0.7,0.1))

func _build_hud() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	var margin := MarginContainer.new()
	layer.add_child(margin)
	margin.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	margin.offset_top = -166
	margin.add_theme_constant_override("margin_left",30)
	margin.add_theme_constant_override("margin_right",30)
	margin.add_theme_constant_override("margin_bottom",27)
	margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var bar := PanelContainer.new()
	margin.add_child(bar)
	var style := StyleBoxFlat.new()
	style.bg_color = Color("#181d20ee")
	style.border_color = Color("#90714c")
	style.set_border_width_all(1)
	style.set_corner_radius_all(8)
	style.content_margin_left = 22
	style.content_margin_top = 14
	style.content_margin_right = 22
	style.content_margin_bottom = 15
	bar.add_theme_stylebox_override("panel",style)
	var row := HBoxContainer.new()
	bar.add_child(row)
	row.add_theme_constant_override("separation",26)
	var stack := VBoxContainer.new()
	row.add_child(stack)
	stack.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title = Label.new()
	title.add_theme_font_size_override("font_size",26)
	title.modulate = Color("#f3ddaa")
	stack.add_child(title)
	body = Label.new()
	body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	stack.add_child(body)
	stats = Label.new()
	stats.modulate = Color("#b8b6a7")
	stack.add_child(stats)
	action = Button.new()
	action.custom_minimum_size = Vector2(218,0)
	action.pressed.connect(_begin)
	row.add_child(action)
	var stamp := Label.new()
	stamp.text = "B O R N   B A C K   T H E N\nEngland, c. 1450  /  Before First Light"
	stamp.position = Vector2(32,24)
	stamp.modulate = Color("#f3ddaa")
	layer.add_child(stamp)

func _reset() -> void:
	stage=0
	minutes=360
	warmth=22
	hunger=74
	moving=false
	actor.position=Vector3(-2.05,0,0.88)
	actor.rotation.y=0.6
	boot_l.position.z=0.04
	boot_r.position.z=0.04
	door.rotation.y=0
	_update_hud()

func _update_hud() -> void:
	title.text = ["The room is cold","Bread by the window","Morning at the door","The first morning"][stage]
	body.text = LINES[stage]
	stats.text = "%02d:%02d   ·   Warmth %d%%   ·   Hunger %d%%    |    Q/E rotate   Scroll zoom" % [minutes/60,minutes%60,warmth,hunger]
	action.text = LABELS[stage] if stage < 3 else "Play again"
	action.disabled = moving

func _begin() -> void:
	if moving:
		return
	if stage == 3:
		_reset()
		return
	if stage == 2:
		door.rotation.y = -1.58
	target = PLACE[stage if stage < 2 else 3]
	# Walk around the table before approaching the door, not through it.
	if stage == 2:
		target = PLACE[2]
	moving=true
	_update_hud()

func _arrive() -> void:
	if stage == 2 and target == PLACE[2]:
		target = PLACE[3]
		return
	moving=false
	leg_l.rotation.x=0
	leg_r.rotation.x=0
	boot_l.position.z=0.04
	boot_r.position.z=0.04
	stage += 1
	match stage:
		1:
			minutes += 7
			warmth += 35
		2:
			minutes += 8
			hunger -= 52
		3:
			minutes += 2
			warmth -= 8
	_update_hud()

func _process(delta: float) -> void:
	ember_clock += delta
	flame.scale=Vector3(1,0.22+0.02*sin(ember_clock*12),1) if stage == 0 else Vector3(1,0.94+0.12*sin(ember_clock*12),1)
	fire.light_energy=(0.65 if stage == 0 else 3.0) + 0.13*sin(ember_clock*9)
	if moving:
		var d := target-actor.position
		if d.length() <= 0.11:
			actor.position = target
			_arrive()
		else:
			actor.rotation.y = atan2(d.x,d.z)
			actor.position=actor.position.move_toward(target,delta*2.6)
			leg_l.rotation.x = 0.43*sin(ember_clock*10)
			leg_r.rotation.x = -leg_l.rotation.x
			boot_l.position.z = 0.04 - 0.095*sin(ember_clock*10)
			boot_r.position.z = 0.04 + 0.095*sin(ember_clock*10)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		match event.physical_keycode:
			KEY_SPACE, KEY_ENTER:
				_begin()
			KEY_Q:
				cam_turn=maxf(-0.40,cam_turn-0.14)
				_update_camera()
			KEY_E:
				cam_turn=minf(0.22,cam_turn+0.14)
				_update_camera()
	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_WHEEL_UP:
			zoom=maxf(7.7,zoom-0.55)
			_update_camera()
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			zoom=minf(15.3,zoom+0.55)
			_update_camera()

func _capture() -> void:
	stage = 1
	warmth = 57
	minutes = 367
	actor.position = PLACE[0]
	actor.rotation.y = PI
	_update_hud()
	await get_tree().create_timer(0.3).timeout
	await RenderingServer.frame_post_draw
	var result := get_viewport().get_texture().get_image().save_png(ProjectSettings.globalize_path("res://../Origins-Before-First-Light.png"))
	get_tree().quit(result)

func _smoke() -> void:
	var expected := [[1,367,57,74],[2,375,57,22],[3,377,49,22]]
	for e in expected:
		action.pressed.emit()
		var frames := 0
		while moving and frames < 480:
			_process(1.0/60.0)
			frames += 1
		if [stage,minutes,warmth,hunger] != e or moving:
			push_error("Morning transition failed: %s" % str(e))
			get_tree().quit(1)
			return
	if door.rotation.y > -1.5 or actor.position != PLACE[3]:
		get_tree().quit(2)
		return
	action.pressed.emit()
	if stage != 0 or warmth != 22 or hunger != 74 or door.rotation.y != 0.0:
		get_tree().quit(3)
		return
	print("PASS: hearth, breakfast, exit, time and needs, and complete reset")
	get_tree().quit()
