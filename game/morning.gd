extends Node3D

const PLACE: Array[Vector3] = [Vector3(-2.2, 0, -0.4), Vector3(0.8, 0, -1.25), Vector3(1.7, 0, 1.3), Vector3(1.7, 0, 3.2)]
const LABELS = ["Light the hearth", "Eat breakfast", "Step outside"]
const LINES = [
	"The room is cold. Tap the hearth to light it.",
	"The fire is lit. Tap the breakfast table to eat.",
	"Warm and fed. Tap the door to step outside.",
	"Beyond the threshold, the village is waking."
]
const OBJECTS: Array[Vector3] = [Vector3(-2.15,0.85,-2.14), Vector3(1.95,1.05,-1.36), Vector3(1.69,1.05,2.60)]
const MARKS: Array[Vector3] = [Vector3(-2.15,2.30,-2.14), Vector3(1.95,1.65,-1.36), Vector3(1.69,2.25,2.60)]
const CELL := 0.2
const BLOCKS: Array[Rect2] = [Rect2(-3.42,-2.79,2.30,1.47), Rect2(-3.43,-0.08,1.35,2.42), Rect2(1.08,-2.03,1.72,1.75)]
const SAVE_PATH := "user://life-v1.json"
var save_path := SAVE_PATH
const BACKGROUNDS := ["Laborer", "Farmer's child", "Merchant's child", "Smith's apprentice"]
const TRAITS := ["Balanced", "Hardworking", "Sociable"]
const SKIN_COLORS := ["#c6a081", "#e1b99a", "#946044", "#593c2e"]
const HAIR_COLORS := ["#49372c", "#231c19", "#a16b39", "#77716a"]
const CLOTH_COLORS := ["#486b68", "#79503d", "#5c6041", "#424e70"]
var identity := {"name":"Rowan", "background":0, "trait":0, "skin":0, "hair":0, "style":0, "cloth":0}
var skin_parts: Array[MeshInstance3D] = []
var cloth_parts: Array[MeshInstance3D] = []
var hair_part: MeshInstance3D
var identity_button: Button
var identity_dialog: ConfirmationDialog
var identity_name: LineEdit
var identity_options := {}

var at_market := false
const VILLAGE_ORIGIN := Vector3(40,0,0)
var village := Node3D.new()
var villagers: Array[Node3D] = []
var village_names := ["Agnes the baker", "Thomas the smith", "Alice the farmer"]
var village_stops: Array[Vector3] = [Vector3(-3,0,-2),Vector3(3,0,-2),Vector3(0,0,3)]
var village_labels: Array[Label] = []
const JOBS := ["Baking", "Smithing", "Farming"]
const JOB_START := [5, 7, 6]
const JOB_END := [14, 18, 17]
const JOB_PAY := [3, 5, 4]
const JOB_COST := [12, 22, 18]
var skills: Array[int] = [0,0,0]
var relations: Array[int] = [0,0,0]
var selected_job := -1
var last_chat: Array[int] = [-1,-1,-1]
const PROPERTY_PRICE := 40
const BUSINESS_PRICE := [60, 90, 75]
var owns_home := false
var owned_business := -1
var rent_due := 0
var business_stock := 0
var spouse := -1
var courtship: Array[int] = [0,0,0]
var last_court_day := -1
var family_days := 0
var child_age := -1
var generation := 1
var age_years := 20
var age_days := 0
var estate_button: Button
var estate_menu: PopupMenu
var work_button: Button
var crime_buttons: HBoxContainer
var guard := Node3D.new()
var bounty := 0
var thefts := 0
var convictions := 0
var jail_minutes := 0
var market_buttons: HBoxContainer
var resume_button: Button
var free_play := false
var life_clock := 0.0
var energy := 80
var food := 3
var coins := 2
var hearth_lit := false
var life_status := ""
var life_buttons: HBoxContainer
var stage := 0
var minutes := 360
var warmth := 22
var hunger := 74
var target := Vector3.ZERO
var moving := false
var pending_action := false
var interaction_elapsed := -1.0
var arms: Array[Node3D] = []
var breakfast: MeshInstance3D
var held_bread: MeshInstance3D
const ACTION_DURATION := [1.15, 1.65, 0.65]
var waypoints: Array[Vector3] = []
var grid := AStarGrid2D.new()
var actor := Node3D.new()
var camera := Camera3D.new()
var explore_view := false
var camera_button: Button
var fire := OmniLight3D.new()
var flame := Node3D.new()
var door := Node3D.new()
var ember_clock := 0.0
var title: Label
var body: Label
var stats: Label
var action: Button
var hud: Control
var header: PanelContainer
var footer: PanelContainer
var markers: Array[Label] = []
var destination := MeshInstance3D.new()
var leg_l: MeshInstance3D
var leg_r: MeshInstance3D
var boot_l: MeshInstance3D
var boot_r: MeshInstance3D
var rng := RandomNumberGenerator.new()
var materials := {}
var detail_rng := RandomNumberGenerator.new()
var embers: Array[MeshInstance3D] = []

func _ready() -> void:
	rng.seed = 1450
	detail_rng.seed = 1451
	_build_world()
	_build_village()
	_build_navigation()
	_build_hud()
	_reset()
	get_viewport().size_changed.connect(_layout_hud)
	if "--smoke" in OS.get_cmdline_user_args():
		_smoke.call_deferred()
	elif "--touch-smoke" in OS.get_cmdline_user_args():
		_touch_smoke.call_deferred()
	elif "--life-smoke" in OS.get_cmdline_user_args():
		_life_smoke.call_deferred()
	elif "--save-smoke" in OS.get_cmdline_user_args():
		_save_smoke.call_deferred()
	elif "--village-smoke" in OS.get_cmdline_user_args():
		_village_smoke.call_deferred()
	elif "--work-smoke" in OS.get_cmdline_user_args():
		_work_smoke.call_deferred()
	elif "--crime-smoke" in OS.get_cmdline_user_args():
		_crime_smoke.call_deferred()
	elif "--estate-smoke" in OS.get_cmdline_user_args():
		_estate_smoke.call_deferred()
	elif "--family-smoke" in OS.get_cmdline_user_args():
		_family_smoke.call_deferred()
	elif "--identity-smoke" in OS.get_cmdline_user_args():
		_identity_smoke.call_deferred()
	elif "--release-smoke" in OS.get_cmdline_user_args():
		_release_smoke.call_deferred()
	elif "--launch-capture" in OS.get_cmdline_user_args():
		_launch_capture.call_deferred()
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

func _shape(mesh: Mesh, p: Vector3, c: Color, parent: Node3D = null, glowing: bool = false) -> MeshInstance3D:
	var piece := MeshInstance3D.new()
	piece.mesh = mesh
	piece.material_override = _material(c, glowing)
	if parent == null:
		parent = self
	parent.add_child(piece)
	piece.position = p
	return piece

func _box(p: Vector3, size: Vector3, c: Color, parent: Node3D = null) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = size
	return _shape(mesh, p, c, parent)

func _round(p: Vector3, size: Vector3, c: Color, parent: Node3D = null, glowing: bool = false) -> MeshInstance3D:
	var mesh := SphereMesh.new()
	mesh.radial_segments = 10
	mesh.rings = 6
	var piece := _shape(mesh, p, c, parent, glowing)
	piece.scale = size
	return piece

func _timber(a: Vector3, b: Vector3, thick: float, color: Color) -> void:
	var piece := _box((a+b)*0.5, Vector3(thick, thick, a.distance_to(b)), color)
	piece.look_at(b, Vector3.FORWARD if absf((b-a).normalized().dot(Vector3.UP)) > 0.95 else Vector3.UP)

func _authored_material(fragment: String, fallback: Color) -> Material:
	var key := "authored_" + fragment
	if materials.has(key):
		return materials[key]
	if ResourceLoader.exists("res://assets/cottage.glb"):
		var packed := load("res://assets/cottage.glb") as PackedScene
		if packed != null:
			var model := packed.instantiate()
			for item in model.find_children("*", "MeshInstance3D", true, false):
				var mesh := item as MeshInstance3D
				if mesh.mesh == null:
					continue
				for i in range(mesh.mesh.get_surface_count()):
					var mat := mesh.mesh.surface_get_material(i)
					if mat != null and mat.resource_name.to_lower() == fragment:
						materials[key] = mat
						model.free()
						return mat
			model.free()
	return _weathered_surface(fallback, fragment in ["wood","oak","plank"])

func _build_world() -> void:
	var bark := Color("#493127")
	var oak := Color("#855539")
	var clay := Color("#aa8260")
	var wool := Color("#527779")
	var iron := Color("#363b3b")
	var stone := Color("#66665d")
	var yard := Color("#334632")
	var enclosure := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("#101b29")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("#9bb9df")
	env.ambient_light_energy = 0.48
	enclosure.environment = env
	add_child(enclosure)
	var dawn := DirectionalLight3D.new()
	add_child(dawn)
	dawn.rotation_degrees = Vector3(-44, -105, 0)
	dawn.light_color = Color("#a7c5f1")
	dawn.light_energy = 0.78
	dawn.shadow_enabled = true
	_box(Vector3(0,-0.5,0),Vector3(23,0.8,20),yard)
	_box(Vector3(0,-0.12,0),Vector3(7.2,0.33,5.9), stone)
	for ix in range(19):
		for iz in range(3):
			var wash := rng.randf_range(0.79,1.20)
			var plank := _box(Vector3(-3.42+ix*0.38,0.075,-1.94+iz*1.95),Vector3(0.366,0.12,1.94),oak*wash)
			plank.material_override = _authored_material("plank", oak*wash)
	for i in range(15):
		var p := Vector3(-3.43+i*0.49,0.26,-2.85)
		_box(p,Vector3(0.47,0.34,0.40),stone*rng.randf_range(0.8,1.25))
	_box(Vector3(0,1.56,-2.88),Vector3(7.15,2.31,0.18),clay).material_override = _authored_material("daub",clay)
	_box(Vector3(-3.52,1.56,-0.55),Vector3(0.18,2.31,4.63),clay).material_override = _authored_material("daub",clay)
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
	# Cool window fill, deliberately shadowless to stay inexpensive in GL Compatibility.
	var window_fill := OmniLight3D.new()
	add_child(window_fill)
	window_fill.position = Vector3(2.12,1.70,-2.40)
	window_fill.light_color = Color("#a6c9ff")
	window_fill.light_energy = 1.05
	window_fill.omni_range = 4.3
	# Stone chimney, a black opening and an iron pot on the embers.
	for i in range(7):
		for j in range(6):
			if i < 3 and j > 0 and j < 5:
				continue
			var block := _box(Vector3(-2.85+j*0.28,0.26+i*0.27,-2.55),Vector3(0.27,0.26,0.49),stone*rng.randf_range(0.77,1.21))
			block.material_override = _authored_material("stone", stone)
	_box(Vector3(-2.15,0.19,-1.93),Vector3(1.78,0.19,1.08),stone)
	_box(Vector3(-2.15,0.58,-2.76),Vector3(1.10,0.52,0.05),Color("#201b1a"))
	for i in range(3):
		var log_piece := _box(Vector3(-2.15,0.33,-2.10+i*0.13),Vector3(0.78,0.10,0.12),bark)
		log_piece.rotation.y = (i-1)*0.18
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
	_box(Vector3(-2.73,0.40,1.14),Vector3(1.00,0.42,2.1),bark).material_override = _authored_material("wood",bark)
	_box(Vector3(-2.73,0.65,1.14),Vector3(0.94,0.18,2.05),Color("#a89973")).material_override = _authored_material("straw",Color("#a89973"))
	_box(Vector3(-2.73,0.76,1.43),Vector3(0.96,0.09,1.40),wool)
	for i in range(5):
		_box(Vector3(-2.73,0.811,1.87+i*0.035),Vector3(0.97,0.008,0.012),Color("#a78c5f"))
	_round(Vector3(-2.73,0.79,0.39),Vector3(0.70,0.23,0.34),Color("#cfbba0"))
	# Breakfast table, bench, rush mat and vessels.
	_box(Vector3(1.95,0.92,-1.36),Vector3(1.38,0.13,0.89),oak).material_override = _authored_material("oak",oak)
	for x in [1.38,2.52]:
		for z in [-1.72,-1.02]:
			_box(Vector3(x,0.49,z),Vector3(0.1,0.8,0.1),bark)
	_box(Vector3(2.03,0.41,-0.60),Vector3(1.17,0.13,0.29),oak)
	breakfast = _round(Vector3(1.64,1.02,-1.43),Vector3(0.38,0.12,0.26),Color("#b6854a"))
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
	_build_cottage_details()
	add_child(actor)
	skin_parts.append(_round(Vector3(0,1.49,0.025),Vector3(0.34,0.39,0.35),Color("#c6a081"),actor))
	hair_part = _round(Vector3(0,1.63,-0.038),Vector3(0.36,0.25,0.38),bark,actor)
	skin_parts.append(_round(Vector3(0,1.53,0.18),Vector3(0.09,0.11,0.09),Color("#b48765"),actor))
	var coat := CylinderMesh.new()
	coat.top_radius=0.21
	coat.bottom_radius=0.27
	coat.height=0.62
	coat.radial_segments=12
	cloth_parts.append(_shape(coat,Vector3(0,1.01,0),wool,actor))
	_box(Vector3(0,0.94,0),Vector3(0.47,0.075,0.34),bark,actor)
	_box(Vector3(0,0.94,0.189),Vector3(0.083,0.067,0.025),Color("#caa467"),actor)
	for x in [-0.24,0.24]:
		var arm := Node3D.new()
		actor.add_child(arm)
		arm.position = Vector3(x,1.25,0)
		arms.append(arm)
		var sleeve := _round(Vector3(0,-0.22,0),Vector3(0.15,0.48,0.16),wool,arm)
		sleeve.layers = 3
		cloth_parts.append(sleeve)
		var hand := _round(Vector3(0,-0.45,0.02),Vector3(0.12,0.13,0.13),Color("#c6a081"),arm)
		hand.layers = 3
		skin_parts.append(hand)
	held_bread = _round(Vector3(0,-0.45,0.10),Vector3(0.18,0.10,0.13),Color("#b6854a"),arms[1])
	held_bread.hide()
	leg_l = _box(Vector3(-0.10,0.52,0),Vector3(0.15,0.46,0.17),bark,actor)
	leg_r = _box(Vector3(0.10,0.52,0),Vector3(0.15,0.46,0.17),bark,actor)
	boot_l = _round(Vector3(-0.10,0.23,0.04),Vector3(0.18,0.17,0.31),bark,actor)
	boot_r = _round(Vector3(0.10,0.23,0.04),Vector3(0.18,0.17,0.31),bark,actor)
	_build_clothing_details()
	# Soft actor-only rim fill; layer 2 is reserved for the character.
	for child in actor.get_children():
		if child is MeshInstance3D:
			child.layers = 3
	var rim := OmniLight3D.new()
	actor.add_child(rim)
	rim.position = Vector3(-0.65,2.05,0.75)
	rim.light_color = Color("#c5d9f4")
	rim.light_energy = 0.68
	rim.omni_range = 3.0
	rim.light_cull_mask = 2
	var ring := TorusMesh.new()
	ring.inner_radius = 0.15
	ring.outer_radius = 0.20
	ring.rings = 16
	ring.ring_segments = 8
	destination.mesh = ring
	destination.material_override = _material(Color("#e5c48b"), true)
	destination.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(destination)
	destination.hide()
	add_child(camera)
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.current = true
	camera.size = 9.2
	camera.position = Vector3(5.6,11.0,13.7)
	camera.look_at(Vector3(0,0.65,0.30))

func _cylinder(p: Vector3, top: float, bottom: float, height: float, color: Color, parent: Node3D = null) -> MeshInstance3D:
	var mesh := CylinderMesh.new()
	mesh.top_radius = top
	mesh.bottom_radius = bottom
	mesh.height = height
	mesh.radial_segments = 12
	return _shape(mesh,p,color,parent)

func _build_cottage_details() -> void:
	var dark := Color("#50372a")
	var wood := Color("#926747")
	var linen := Color("#c3ad86")
	# All additions stay on existing furniture or walls, outside walking lanes.
	for i in range(7):
		var x := -3.04 + i*0.10
		_box(Vector3(x,0.86,1.43),Vector3(0.018,0.025,1.35),Color("#698483"))
	for z in [0.16,2.13]:
		for x in [-3.15,-2.31]:
			_box(Vector3(x,0.37,z),Vector3(0.12,0.62,0.12),dark)
	# Wall shelf with earthenware and folded cloth.
	_box(Vector3(0.0,1.46,-2.60),Vector3(1.12,0.10,0.36),wood)
	for x in [-0.42,0.42]:
		_box(Vector3(x,1.32,-2.69),Vector3(0.10,0.22,0.15),dark)
	for i in range(3):
		var x := -0.34+i*0.27
		_cylinder(Vector3(x,1.64,-2.56),0.075,0.10,0.25,Color("#94614b"))
		_cylinder(Vector3(x,1.77,-2.56),0.087,0.087,0.035,dark)
	_box(Vector3(0.42,1.55,-2.57),Vector3(0.22,0.08,0.23),linen)
	# Breakfast plate, cup and knife, on the existing tabletop.
	_cylinder(Vector3(1.64,0.995,-1.43),0.25,0.19,0.025,Color("#9b7950"))
	_cylinder(Vector3(2.36,1.08,-1.18),0.085,0.065,0.16,Color("#76503b"))
	_box(Vector3(1.94,1.005,-1.08),Vector3(0.24,0.025,0.035),Color("#77746a"))
	_box(Vector3(2.08,1.005,-1.08),Vector3(0.10,0.035,0.05),dark)
	# Iron nail heads and a second latch detail, attached to the animated door.
	for y in [0.28,1.28]:
		for x in [-0.15,-0.49,-0.83]:
			_round(Vector3(x,y,0.085),Vector3(0.035,0.035,0.025),Color("#8b8172"),door)
	# Sparse grain strokes on floorboards; no extra collision or lights.
	for i in range(54):
		var x := -3.38 + detail_rng.randi_range(0,18)*0.38 + detail_rng.randf_range(-0.09,0.09)
		var z := detail_rng.randf_range(-2.65,2.65)
		var grain := _box(Vector3(x,0.137,z),Vector3(0.012,0.003,detail_rng.randf_range(0.12,0.42)),Color("#725039"))
		grain.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# Glowing coals are separate from the flame and remain visible at dawn.
	for i in range(9):
		var coal := _round(Vector3(-2.15+detail_rng.randf_range(-0.32,0.32),0.38,-2.14+detail_rng.randf_range(-0.13,0.13)),Vector3(0.09,0.045,0.08),Color("#e36b2c"),self,true)
		coal.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		embers.append(coal)

func _build_clothing_details() -> void:
	var trim := Color("#304b4b")
	var linen := Color("#c9b58e")
	var leather := Color("#59402d")
	# Neck opening, hem and seam define the wool tunic silhouette.
	_cylinder(Vector3(0,1.31,0),0.13,0.17,0.065,linen,actor)
	_cylinder(Vector3(0,0.715,0),0.266,0.274,0.055,trim,actor)
	_box(Vector3(0,1.12,0.209),Vector3(0.025,0.28,0.025),trim,actor)
	for y in [1.17,1.10,1.03]:
		_round(Vector3(0,y,0.23),Vector3(0.035,0.035,0.025),Color("#b79a65"),actor)
	_round(Vector3(-0.25,0.89,0.03),Vector3(0.19,0.24,0.15),leather,actor)
	_box(Vector3(-0.25,0.96,0.105),Vector3(0.12,0.055,0.025),trim,actor)
	for arm in arms:
		_cylinder(Vector3(0,-0.36,0),0.081,0.075,0.06,linen,arm).layers = 3
	# Boot cuffs follow the existing animated boot meshes.
	for boot in [boot_l,boot_r]:
		# Child coordinates compensate for the parent's nonuniform scale.
		_box(Vector3(0,0.38,-0.04),Vector3(0.82,0.20,0.66),leather,boot).layers = 3
	for x in [-0.09,0.09]:
		_round(Vector3(x,1.52,0.177),Vector3(0.035,0.025,0.018),Color("#49372c"),actor)
		skin_parts.append(_round(Vector3(x*1.85,1.48,0.01),Vector3(0.055,0.10,0.06),Color("#c6a081"),actor))

func _walkable(p: Vector3) -> bool:
	if at_market:
		var q := p - VILLAGE_ORIGIN
		return absf(q.x) <= 5.0 and q.z >= -3.0 and q.z <= 4.0
	if p.x < -3.0 or p.x > 3.0 or p.z < -2.4 or p.z > 2.2:
		return false
	for block in BLOCKS:
		if block.has_point(Vector2(p.x,p.z)):
			return false
	return true

func _cell(p: Vector3) -> Vector2i:
	return Vector2i(roundi(p.x/CELL),roundi(p.z/CELL))

func _world_cell(p: Vector2i) -> Vector3:
	return Vector3(p.x*CELL,0,p.y*CELL)

func _build_navigation() -> void:
	grid.region = Rect2i(175,-15,51,36) if at_market else Rect2i(-15,-12,31,24)
	grid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	grid.update()
	for x in range(grid.region.position.x,grid.region.end.x):
		for z in range(grid.region.position.y,grid.region.end.y):
			var id := Vector2i(x,z)
			grid.set_point_solid(id,not _walkable(_world_cell(id)))

func _clear_segment(a: Vector3,b: Vector3) -> bool:
	var count := maxi(1,ceili(a.distance_to(b)/0.04))
	for i in range(count+1):
		if not _walkable(a.lerp(b,float(i)/count)):
			return false
	return true

func _near_cell(p: Vector3) -> Vector2i:
	var best := Vector2i(999,999)
	var distance := INF
	var center := _cell(p)
	for x in range(center.x-2,center.x+3):
		for z in range(center.y-2,center.y+3):
			var id := Vector2i(x,z)
			if not grid.region.has_point(id) or grid.is_point_solid(id):
				continue
			var w := _world_cell(id)
			if p.distance_squared_to(w) < distance and _clear_segment(p,w):
				best = id
				distance = p.distance_squared_to(w)
	return best

func _route_to(p: Vector3) -> bool:
	if not _walkable(p):
		return false
	var route: Array[Vector3] = []
	if not _clear_segment(actor.position,p):
		var start := _near_cell(actor.position)
		var finish := _near_cell(p)
		if not grid.region.has_point(start) or not grid.region.has_point(finish):
			return false
		var cells := grid.get_id_path(start,finish)
		if cells.is_empty():
			return false
		for id in cells:
			route.append(_world_cell(id))
	route.append(p)
	# Validate the path with the same clearance used for direct movement.
	var previous := actor.position
	for point in route:
		if not _clear_segment(previous,point):
			return false
		previous = point
	# Remove unnecessary intermediate grid points without cutting corners.
	var compact: Array[Vector3] = []
	var anchor := actor.position
	var index := 0
	while index < route.size():
		var farthest := index
		for j in range(index+1,route.size()):
			if _clear_segment(anchor,route[j]):
				farthest = j
		compact.append(route[farthest])
		anchor = route[farthest]
		index = farthest+1
	waypoints = compact
	target = waypoints.pop_front()
	moving = true
	destination.position = p + Vector3(0,0.18,0)
	destination.visible = not pending_action
	return true

func _panel() -> PanelContainer:
	var panel := PanelContainer.new()
	var style := StyleBoxFlat.new()
	style.bg_color = Color("#141c24ed")
	style.border_color = Color("#9c805b")
	style.set_border_width_all(1)
	style.set_corner_radius_all(10)
	style.content_margin_left = 16
	style.content_margin_right = 16
	style.content_margin_top = 8
	style.content_margin_bottom = 8
	panel.add_theme_stylebox_override("panel",style)
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return panel

func _label(font_size: int,color: Color) -> Label:
	var label := Label.new()
	label.add_theme_font_size_override("font_size",font_size)
	label.add_theme_color_override("font_color",color)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return label

func _build_hud() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	hud = Control.new()
	layer.add_child(hud)
	hud.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	hud.mouse_filter = Control.MOUSE_FILTER_IGNORE
	header = _panel()
	hud.add_child(header)
	var stack := VBoxContainer.new()
	stack.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stack.add_theme_constant_override("separation",2)
	header.add_child(stack)
	var stamp := _label(17,Color("#f3ddaa"))
	stamp.text = "BORN BACK THEN  /  BEFORE FIRST LIGHT"
	stack.add_child(stamp)
	stats = _label(24,Color("#f5eee0"))
	stack.add_child(stats)
	camera_button = Button.new()
	camera_button.text = "Explore view"
	camera_button.pressed.connect(_toggle_camera)
	stack.add_child(camera_button)
	camera_button.hide()
	footer = _panel()
	hud.add_child(footer)
	var row := HBoxContainer.new()
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_theme_constant_override("separation",16)
	footer.add_child(row)
	var prompt := VBoxContainer.new()
	prompt.mouse_filter = Control.MOUSE_FILTER_IGNORE
	prompt.add_theme_constant_override("separation",0)
	row.add_child(prompt)
	prompt.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title = _label(23,Color("#f3ddaa"))
	prompt.add_child(title)
	body = _label(21,Color("#d9dfdf"))
	body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body.custom_minimum_size.x = 360
	prompt.add_child(body)
	action = Button.new()
	action.custom_minimum_size = Vector2(150,64)
	action.add_theme_font_size_override("font_size",22)
	action.focus_mode = Control.FOCUS_NONE
	action.pressed.connect(_begin)
	row.add_child(action)
	life_buttons = HBoxContainer.new()
	prompt.add_child(life_buttons)
	for item in ["Warm", "Eat", "Rest", "Chores"]:
		var b := Button.new()
		b.text = item
		b.custom_minimum_size = Vector2(100,48)
		b.pressed.connect(_life_action.bind(item))
		life_buttons.add_child(b)
	life_buttons.hide()
	market_buttons = HBoxContainer.new()
	prompt.add_child(market_buttons)
	for item in ["Market", "Buy bread", "Sell bread", "Save"]:
		var b := Button.new()
		b.text = item
		b.custom_minimum_size = Vector2(100,48)
		b.pressed.connect(_market_action.bind(item))
		market_buttons.add_child(b)
	work_button = Button.new()
	work_button.text = "Work"
	work_button.custom_minimum_size = Vector2(100,48)
	work_button.pressed.connect(_work_shift)
	market_buttons.add_child(work_button)
	estate_button = Button.new()
	estate_button.text = "Estate"
	estate_button.custom_minimum_size = Vector2(100,48)
	market_buttons.add_child(estate_button)
	estate_menu = PopupMenu.new()
	estate_button.add_child(estate_menu)
	estate_button.pressed.connect(_open_estate)
	estate_menu.id_pressed.connect(_estate_action)
	market_buttons.hide()
	crime_buttons = HBoxContainer.new()
	prompt.add_child(crime_buttons)
	for item in ["Steal bread", "Pay fine", "Surrender"]:
		var b := Button.new()
		b.text = item
		b.custom_minimum_size = Vector2(120,48)
		b.pressed.connect(_crime_action.bind(item))
		crime_buttons.add_child(b)
	crime_buttons.hide()
	resume_button = Button.new()
	resume_button.text = "Resume saved life"
	resume_button.custom_minimum_size = Vector2(150,64)
	resume_button.pressed.connect(_load_life)
	row.add_child(resume_button)
	for i in range(3):
		var marker := _label(22,Color("#f3ddaa"))
		marker.add_theme_color_override("font_outline_color",Color("#101820"))
		marker.add_theme_constant_override("outline_size",8)
		marker.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		marker.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		marker.text = ["HEARTH","BREAKFAST","DOOR"][i]
		marker.size = Vector2(156,48)
		hud.add_child(marker)
		markers.append(marker)
	for i in range(3):
		var tag := _label(19,Color("#fff1ce"))
		tag.add_theme_constant_override("outline_size",6)
		tag.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		tag.text = village_names[i]
		tag.size = Vector2(220,40)
		hud.add_child(tag)
		village_labels.append(tag)
	_build_identity_ui(stack)
	_apply_appearance()
	_layout_hud()

func _safe_rect() -> Rect2:
	var viewport_size := get_viewport().get_visible_rect().size
	var safe := Rect2(Vector2(24,16),viewport_size-Vector2(48,32))
	if OS.get_name() == "iOS" or OS.get_name() == "Android":
		var display := DisplayServer.screen_get_size()
		var native_safe := DisplayServer.get_display_safe_area()
		# Fullscreen, expand stretch: physical display and viewport have the same aspect.
		if display.x > display.y and display.y > 0 and native_safe.size.x > 0 and native_safe.size.y > 0:
			var factor := viewport_size/Vector2(display)
			var scaled := Rect2(Vector2(native_safe.position)*factor,Vector2(native_safe.size)*factor)
			var intersection := safe.intersection(scaled.grow(-12))
			if intersection.size.x > viewport_size.x*0.65 and intersection.size.y > viewport_size.y*0.65:
				safe = intersection
		# Also reserve room for cutouts/home indicator when startup insets are stale.
		safe = safe.intersection(Rect2(Vector2(88,24),viewport_size-Vector2(176,64)))
	return safe

func _layout_hud() -> void:
	if not is_instance_valid(header):
		return
	var viewport_size := get_viewport().get_visible_rect().size
	var aspect := viewport_size.x / maxf(viewport_size.y, 1.0)
	var base_size := 13.5 if at_market else 9.2
	camera.size = base_size * maxf(1.0, 1.6 / maxf(aspect, 0.1))
	var safe := _safe_rect()
	header.position = safe.position
	header.size = header.get_combined_minimum_size()
	footer.size = Vector2(minf(760.0,safe.size.x),maxf(90.0,footer.get_combined_minimum_size().y))
	footer.position = Vector2(safe.get_center().x-footer.size.x/2,safe.end.y-footer.size.y)
	for i in range(markers.size()):
		markers[i].position = camera.unproject_position(MARKS[i])-markers[i].size/2

	for i in range(village_labels.size()):
		village_labels[i].visible = at_market
		village_labels[i].position = camera.unproject_position(villagers[i].global_position+Vector3.UP*1.8)-village_labels[i].size/2

func _reset() -> void:
	free_play=false
	at_market=false
	_set_area(false)
	life_buttons.hide()
	market_buttons.hide()
	stage=0
	minutes=360
	warmth=22
	hunger=74
	moving=false
	pending_action=false
	interaction_elapsed=-1.0
	breakfast.show()
	held_bread.hide()
	waypoints.clear()
	actor.position=Vector3(-2.05,0,0.88)
	actor.rotation.y=0.6
	target=actor.position
	_stop_stride()
	door.rotation.y=0
	destination.hide()
	_update_hud()
	_update_fire()

func _update_hud() -> void:
	identity_button.visible = not free_play and stage == 0 and not moving and interaction_elapsed < 0
	identity_button.text = "Character: " + str(identity.name)
	resume_button.visible = not free_play and stage == 0 and FileAccess.file_exists(save_path)
	market_buttons.visible = free_play
	crime_buttons.visible = free_play and at_market
	crime_buttons.get_child(1).disabled = bounty == 0 or coins < bounty
	crime_buttons.get_child(2).disabled = bounty == 0
	work_button.visible = free_play and at_market
	work_button.disabled = selected_job < 0 or moving
	work_button.text = "Work"
	if free_play:
		market_buttons.get_child(0).text = "Home" if at_market else "Market"
		market_buttons.get_child(1).disabled = not at_market
		market_buttons.get_child(2).disabled = not at_market
		life_buttons.visible = not at_market
		title.text = "Village market" if at_market else "Your day, your choices"
		body.text = life_status
		stats.text = "%02d:%02d  ·  Warmth %d  ·  Hunger %d  ·  Energy %d  ·  Food %d  ·  Coins %d" % [int(minutes/60.0)%24,minutes%60,warmth,hunger,energy,food,coins]
		if at_market:
			stats.text += " · Fine %dd" % bounty
		action.hide()
		for marker in markers:
			marker.hide()
		_layout_hud()
		return
	title.text = ["The room is cold","Bread by the window","Morning at the door","The first morning"][stage]
	body.text = ["Feeding the embers…", "Eating breakfast…", "Lifting the latch…"][stage] if interaction_elapsed >= 0.0 else ("Walking…" if pending_action else LINES[stage])
	stats.text = "%02d:%02d   ·   Warmth %d%%   ·   Hunger %d%%" % [int(minutes/60.0),minutes%60,warmth,hunger]
	action.text = "Live your day" if stage == 3 else LABELS[stage]
	action.visible = stage == 3
	action.disabled = moving
	for i in range(markers.size()):
		markers[i].visible = stage < 3
		markers[i].modulate = Color("#fff1ce") if i == stage else Color(0.78,0.82,0.85,0.75)
	_layout_hud()

func _begin() -> void:
	if pending_action:
		return
	if stage == 3:
		_start_life()
		return
	pending_action = true
	if not _route_to(PLACE[stage]):
		pending_action = false
		push_warning("Unable to reach morning interaction")
		return
	destination.hide()
	_update_hud()

func _stop_stride() -> void:
	leg_l.rotation.x=0
	leg_r.rotation.x=0
	boot_l.position.z=0.04
	boot_r.position.z=0.04
	for arm in arms:
		arm.rotation.x = 0.0

func _arrive() -> void:
	if not waypoints.is_empty():
		target = waypoints.pop_front()
		return
	if pending_action and interaction_elapsed < 0.0 and (stage < 2 or target == PLACE[2]):
		_stop_stride()
		var facing := OBJECTS[stage] - actor.position
		actor.rotation.y = atan2(facing.x, facing.z)
		interaction_elapsed = 0.0
		_update_hud()
		return
	moving=false
	_stop_stride()
	destination.hide()
	if pending_action:
		pending_action=false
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

func _animate_interaction(delta: float) -> void:
	interaction_elapsed += delta
	var progress := clampf(interaction_elapsed / float(ACTION_DURATION[stage]), 0.0, 1.0)
	var reach := sin(progress * PI)
	match stage:
		0:
			arms[0].rotation.x = -1.1 * reach
			arms[1].rotation.x = -1.35 * reach
		1:
			arms[1].rotation.x = -2.35 * reach
			if progress >= 0.2:
				breakfast.hide()
				held_bread.visible = progress < 0.85
		2:
			arms[1].rotation.x = -1.45 * reach
	if progress < 1.0:
		return
	interaction_elapsed = -1.0
	_stop_stride()
	held_bread.hide()
	if stage == 2:
		door.rotation.y = -1.58
		target = PLACE[3]
		_update_hud()
		return
	# Finish the action exactly once, without restarting the arrival animation.
	moving = false
	pending_action = false
	stage += 1
	if stage == 1:
		minutes += 7
		warmth += 35
	else:
		minutes += 8
		hunger -= 52
	_update_hud()

func _update_fire() -> void:
	var lit := hearth_lit if free_play else stage > 0
	for i in range(embers.size()):
		embers[i].visible = lit or i % 3 == 0
	flame.scale=Vector3(1,0.22+0.02*sin(ember_clock*12),1) if not lit else Vector3(1,1.12+0.14*sin(ember_clock*12),1)
	fire.light_energy=(0.33 if not lit else 3.25) + 0.10*sin(ember_clock*9)

func _process(delta: float) -> void:
	if at_market and explore_view:
		var desired := actor.position + Vector3(0,3.2,5.5)
		camera.position = camera.position.lerp(desired, minf(delta*6.0,1.0))
		camera.look_at(actor.position + Vector3(0,1.1,-2.0))
	ember_clock += delta
	if free_play:
		life_clock += delta
		while life_clock >= 3.0:
			life_clock -= 3.0
			_advance_life(1)
			_update_hud()
	_update_fire()
	if at_market:
		_update_villagers(delta)
	if int(ember_clock*2.0) != int((ember_clock-delta)*2.0):
		_layout_hud()
	if interaction_elapsed >= 0.0:
		_animate_interaction(delta)
		return
	if moving:
		var d := target-actor.position
		if d.length() <= 0.04:
			actor.position = target
			_arrive()
		else:
			actor.rotation.y = atan2(d.x,d.z)
			actor.position=actor.position.move_toward(target,delta*2.6)
			leg_l.rotation.x = 0.43*sin(ember_clock*10)
			leg_r.rotation.x = -leg_l.rotation.x
			arms[0].rotation.x = -leg_l.rotation.x * 0.65
			arms[1].rotation.x = leg_l.rotation.x * 0.65
			boot_l.position.z = 0.04 - 0.095*sin(ember_clock*10)
			boot_r.position.z = 0.04 + 0.095*sin(ember_clock*10)

func _object_hit(p: Vector2,i: int) -> bool:
	if markers[i].get_global_rect().has_point(p):
		return true
	var center := camera.unproject_position(OBJECTS[i])
	var right := camera.unproject_position(OBJECTS[i]+camera.global_transform.basis.x*0.85)
	var up := camera.unproject_position(OBJECTS[i]+Vector3.UP*0.95)
	var radius := Vector2(maxf(48.0,absf(right.x-center.x)),maxf(48.0,absf(up.y-center.y)))
	return Rect2(center-radius,radius*2).has_point(p)

func _tap(p: Vector2) -> void:
	if resume_button.visible and resume_button.get_global_rect().has_point(p):
		_load_life()
		return
	if free_play:
		for child in market_buttons.get_children():
			if child == work_button and child.visible and child.get_global_rect().has_point(p):
				_work_shift()
				return
			if child.visible and not child.disabled and child.get_global_rect().has_point(p):
				_market_action(child.text)
				return
		if at_market:
			for child in crime_buttons.get_children():
				if child.visible and not child.disabled and child.get_global_rect().has_point(p):
					_crime_action(child.text)
					return
			if header.get_global_rect().has_point(p) or footer.get_global_rect().has_point(p):
				return
			for i in range(villagers.size()):
				if village_labels[i].get_global_rect().has_point(p) or camera.unproject_position(villagers[i].global_position+Vector3.UP).distance_to(p) < 48:
					_talk_job(i)
					return
			var ray := camera.project_ray_normal(p)
			var start := camera.project_ray_origin(p)
			if absf(ray.y) > 0.001:
				var ground := start + ray * (-start.y/ray.y)
				ground.y = 0
				_route_to(ground)
			return
		for child in life_buttons.get_children():
			if child.get_global_rect().has_point(p):
				_life_action(child.text)
				return
		if header.get_global_rect().has_point(p) or footer.get_global_rect().has_point(p):
			return
		if _object_hit(p,0):
			_life_action("Warm")
			return
		if _object_hit(p,1):
			_life_action("Eat")
			return
	elif stage == 3:
		if action.get_global_rect().has_point(p):
			_start_life()
		return
	if pending_action or header.get_global_rect().has_point(p) or footer.get_global_rect().has_point(p):
		return
	# Current object wins; taps on other objects do not walk into furniture.
	if not free_play and _object_hit(p,stage):
		_begin()
		return
	for i in range(3):
		if _object_hit(p,i):
			return
	var origin := camera.project_ray_origin(p)
	var direction := camera.project_ray_normal(p)
	if absf(direction.y) < 0.001:
		return
	var distance := (0.135-origin.y)/direction.y
	if distance < 0.0:
		return
	var point := origin+direction*distance
	point.y = 0.0
	_route_to(point)

func _dispatch_pointer(event: InputEvent) -> bool:
	if event is InputEventScreenTouch and event.pressed and event.index == 0:
		_tap(event.position)
		return true
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		_tap(event.position)
		return true
	return false

func _input(event: InputEvent) -> void:
	if _dispatch_pointer(event):
		get_viewport().set_input_as_handled()

func _capture() -> void:
	var folder := ProjectSettings.globalize_path("res://captures")
	var error := DirAccess.make_dir_recursive_absolute(folder)
	if error != OK:
		get_tree().quit(error)
		return
	await get_tree().create_timer(0.5).timeout
	await RenderingServer.frame_post_draw
	var result := get_viewport().get_texture().get_image().save_png(folder.path_join("01-cold-hearth.png"))
	if result != OK:
		get_tree().quit(result)
		return
	_begin()
	var deadline := Time.get_ticks_msec() + 15000
	while moving and Time.get_ticks_msec() < deadline:
		await get_tree().process_frame
	if moving or stage != 1:
		get_tree().quit(1)
		return
	await get_tree().create_timer(0.5).timeout
	await RenderingServer.frame_post_draw
	result = get_viewport().get_texture().get_image().save_png(folder.path_join("02-lit-hearth.png"))
	get_tree().quit(result)

func _drain_motion() -> bool:
	var frames := 0
	while moving and frames < 900:
		_process(1.0/60.0)
		frames += 1
	return not moving

func _smoke() -> void:
	var expected := [[1,367,57,74],[2,375,57,22],[3,377,49,22]]
	for e in expected:
		action.pressed.emit()
		if not _drain_motion() or [stage,minutes,warmth,hunger] != e:
			push_error("Morning transition failed: %s" % str(e))
			get_tree().quit(1)
			return
	if door.rotation.y > -1.5 or actor.position != PLACE[3] or breakfast.visible or held_bread.visible:
		get_tree().quit(2)
		return
	_reset()
	if stage != 0 or warmth != 22 or hunger != 74 or door.rotation.y != 0.0 or not breakfast.visible or held_bread.visible:
		get_tree().quit(3)
		return
	print("PASS: hearth, breakfast, exit, time and needs, and complete reset")
	get_tree().quit()

func _test_touch(p: Vector2) -> void:
	var event := InputEventScreenTouch.new()
	event.index = 0
	event.pressed = true
	event.position = p
	# Exercise Node._input through the viewport, not the helper directly.
	get_viewport().push_input(event, true)
	var release := InputEventScreenTouch.new()
	release.index = 0
	release.pressed = false
	release.position = p
	get_viewport().push_input(release, true)

func _touch_smoke() -> void:
	# Wait for HUD minimum sizes and viewport transforms before testing coordinates.
	await get_tree().process_frame
	_layout_hud()
	var floor_point := Vector3(-0.7,0.135,0.3)
	_test_touch(camera.unproject_position(floor_point))
	if not moving or not _drain_motion() or actor.position.distance_to(Vector3(floor_point.x,0,floor_point.z)) > 0.08 or stage != 0:
		push_error("Touch floor movement failed")
		get_tree().quit(11)
		return
	_test_touch(camera.unproject_position(OBJECTS[1]))
	if moving or stage != 0:
		push_error("Out-of-order breakfast changed state")
		get_tree().quit(12)
		return
	var expected := [[1,367,57,74],[2,375,57,22],[3,377,49,22]]
	for i in range(3):
		_test_touch(camera.unproject_position(OBJECTS[i]))
		if not _drain_motion() or [stage,minutes,warmth,hunger] != expected[i]:
			push_error("Touch transition failed: %d" % i)
			get_tree().quit(13+i)
			return
	if actor.position != PLACE[3] or door.rotation.y > -1.5:
		get_tree().quit(16)
		return
	await get_tree().process_frame
	_layout_hud()
	_test_touch(action.get_global_rect().get_center())
	if not free_play:
		get_tree().quit(18)
		return
	_reset()
	if stage != 0 or warmth != 22 or hunger != 74 or door.rotation.y != 0.0 or not breakfast.visible or held_bread.visible:
		get_tree().quit(17)
		return
	print("PASS: synthetic touch floor, ordered objects, exit and reset")
	get_tree().quit()


func _start_life() -> void:
	spouse = -1
	courtship = [0,0,0]
	last_court_day = -1
	family_days = 0
	child_age = -1
	generation = 1
	age_years = 20
	age_days = 0
	free_play = true
	at_market = false
	life_clock = 0.0
	owns_home = false
	owned_business = -1
	rent_due = 0
	business_stock = 0
	energy = 80
	food = 3
	coins = 2
	skills = [0,0,0]
	relations = [0,0,0]
	last_chat = [-1,-1,-1]
	selected_job = -1
	match int(identity.background):
		1: skills[2] = 12; food = 5
		2: coins = 12
		3: skills[1] = 12
	bounty = 0
	thefts = 0
	convictions = 0
	jail_minutes = 0
	hearth_lit = true
	actor.position = PLACE[2]
	target = actor.position
	door.rotation.y = 0.0
	life_status = "Back inside. Choose how to spend your day."
	_update_hud()

func _advance_life(amount: int) -> void:
	for minute in range(amount):
		minutes += 1
		if minutes % 1440 == 0:
			_settle_day()
		if minutes % 5 == 0:
			hunger = mini(100,hunger+1)
			energy = maxi(0,energy-1)
			warmth = maxi(0,warmth-1)

func _life_action(kind: String) -> void:
	if not free_play or moving or at_market:
		return
	match kind:
		"Warm":
			_advance_life(5)
			warmth = mini(100,warmth+20)
			hearth_lit = true
			life_status = "You warm yourself by the hearth."
		"Eat":
			if food == 0:
				life_status = "No food left. Do chores to replenish supplies."
			else:
				food -= 1
				_advance_life(10)
				hunger = maxi(0,hunger-35)
				life_status = "You eat a portion of bread."
		"Rest":
			_advance_life(30)
			energy = mini(100,energy+35)
			life_status = "You rest for half an hour."
		"Chores":
			if energy < 20 or hunger >= 90:
				life_status = "Too tired or hungry to work."
			else:
				_advance_life(30)
				energy = maxi(0,energy-12)
				coins += 1
				food += 1
				life_status = "Household chores earn a penny and a ration."
	_update_hud()

func _life_smoke() -> void:
	_start_life()
	var start := minutes
	_life_action("Eat")
	if food != 2 or minutes != start+10 or hunger >= 74:
		get_tree().quit(21)
		return
	_life_action("Chores")
	if coins != 3 or food != 3:
		get_tree().quit(22)
		return
	food = 0
	start = minutes
	_life_action("Eat")
	if food != 0 or minutes != start:
		get_tree().quit(23)
		return
	_advance_life(1000)
	if hunger != 100 or energy != 0 or warmth != 0:
		get_tree().quit(24)
		return
	print("PASS: life clock, needs, supplies and chores")
	get_tree().quit()

# Market travel switches between the cottage and village.
func _market_action(kind: String) -> void:
	if not free_play or moving:
		return
	match kind:
		"Market", "Home":
			_set_area(not at_market)
			_advance_life(15)
			life_status = "Market: bread costs 2 pennies; sells for 1." if at_market else "You return home."
		"Buy bread":
			if bounty > 0:
				life_status = "Agnes refuses trade until your fine is settled."
			elif at_market and coins >= 2 and food < 99:
				coins -= 2
				food += 1
				life_status = "Bought one ration."
			else:
				life_status = "Cannot buy bread."
		"Sell bread":
			if at_market and food > 0 and coins < 999999:
				food -= 1
				coins += 1
				life_status = "Sold one ration."
			else:
				life_status = "Nothing to sell."
		"Save":
			life_status = "Life saved." if _save_life() else "Save failed. Previous save retained where possible."
	_update_hud()

func _save_life() -> bool:
	if not free_play or moving:
		return false
	var data := {"version":1,"identity":identity,"minutes":minutes,"warmth":warmth,"hunger":hunger,"energy":energy,"food":food,"coins":coins,"hearth":hearth_lit,"market":at_market,"skills":skills,"relations":relations,"last_chat":last_chat,"job":selected_job,"bounty":bounty,"thefts":thefts,"convictions":convictions,"jail_minutes":jail_minutes,"owns_home":owns_home,"owned_business":owned_business,"rent_due":rent_due,"business_stock":business_stock,"spouse":spouse,"courtship":courtship,"last_court_day":last_court_day,"family_days":family_days,"child_age":child_age,"generation":generation,"age_years":age_years,"age_days":age_days}
	var temp := save_path + ".tmp"
	var f := FileAccess.open(temp,FileAccess.WRITE)
	if f == null:
		return false
	f.store_string(JSON.stringify(data))
	f.flush()
	var error := f.get_error()
	f.close()
	if error != OK:
		return false
	return DirAccess.rename_absolute(ProjectSettings.globalize_path(temp),ProjectSettings.globalize_path(save_path)) == OK

func _load_life() -> bool:
	if not FileAccess.file_exists(save_path):
		return false
	var f := FileAccess.open(save_path,FileAccess.READ)
	if f == null or f.get_length() > 8192:
		return false
	var data = JSON.parse_string(f.get_as_text())
	if not data is Dictionary or data.get("version") != 1:
		return false
	for key in ["minutes","warmth","hunger","energy","food","coins"]:
		var value = data.get(key)
		var limit: int = 100 if key in ["warmth","hunger","energy"] else 999999999
		if not (value is float or value is int) or value < 0 or value > limit or floor(value) != value:
			return false
	if not data.get("hearth") is bool or not data.get("market") is bool:
		return false
	for key in ["skills","relations","last_chat"]:
		var values = data.get(key, [-1,-1,-1] if key == "last_chat" else [0,0,0])
		if not values is Array or values.size() != 3:
			return false
		for value in values:
			if not (value is int or value is float) or floor(value) != value or value < (-1 if key == "last_chat" else 0) or value > (999999999 if key == "last_chat" else 100):
				return false
	var job = data.get("job",-1)
	if not (job is int or job is float) or floor(job) != job or job < -1 or job > 2:
		return false
	for key in ["bounty","thefts","convictions","jail_minutes"]:
		var value = data.get(key,0)
		if not (value is int or value is float) or floor(value) != value or value < 0 or value > 999999999:
			return false
	if not data.get("owns_home",false) is bool:
		return false
	for key in ["owned_business","rent_due","business_stock"]:
		var value = data.get(key,-1 if key == "owned_business" else 0)
		if not (value is int or value is float) or floor(value) != value or value < (-1 if key == "owned_business" else 0) or value > (2 if key == "owned_business" else (20 if key == "business_stock" else 999999999)):
			return false
	var family_bounds := {"spouse":[-1,2,-1],"last_court_day":[-1,999999999,-1],"family_days":[0,999999999,0],"child_age":[-1,999999999,-1],"generation":[1,999999999,1],"age_years":[18,999999999,20],"age_days":[0,6,0]}
	for key in family_bounds:
		var bounds: Array = family_bounds[key]
		var value = data.get(key,bounds[2])
		if not (value is int or value is float) or floor(value) != value or value < bounds[0] or value > bounds[1]:
			return false
	var romance = data.get("courtship",[0,0,0])
	if not romance is Array or romance.size() != 3:
		return false
	for value in romance:
		if not (value is int or value is float) or floor(value) != value or value < 0 or value > 100:
			return false
	var saved_identity = data.get("identity", {"name":"Rowan","background":0,"trait":0,"skin":0,"hair":0,"style":0,"cloth":0})
	if not _valid_identity(saved_identity):
		return false
	identity = saved_identity.duplicate()
	_apply_appearance()
	_reset()
	stage = 3
	_start_life()
	for key in family_bounds:
		set(key,int(data.get(key,family_bounds[key][2])))
	for i in range(3):
		courtship[i] = int(romance[i])
	owns_home = data.get("owns_home",false)
	owned_business = int(data.get("owned_business",-1))
	rent_due = int(data.get("rent_due",0))
	business_stock = int(data.get("business_stock",0))
	bounty = int(data.get("bounty",0))
	thefts = int(data.get("thefts",0))
	convictions = int(data.get("convictions",0))
	jail_minutes = int(data.get("jail_minutes",0))
	for i in range(3):
		skills[i] = int(data.get("skills",[0,0,0])[i])
		relations[i] = int(data.get("relations",[0,0,0])[i])
		last_chat[i] = int(data.get("last_chat",[-1,-1,-1])[i])
	selected_job = int(job)
	minutes = int(data.minutes)
	warmth = int(data.warmth)
	hunger = int(data.hunger)
	energy = int(data.energy)
	food = int(data.food)
	coins = int(data.coins)
	hearth_lit = data.hearth
	_set_area(data.market)
	breakfast.hide()
	life_status = "Saved life resumed."
	_update_hud()
	return true

func _save_smoke() -> void:
	save_path = "user://life-test-%s.json" % OS.get_process_id()
	_start_life()
	_market_action("Market")
	_market_action("Buy bread")
	var valid := food == 4 and coins == 0 and at_market
	_market_action("Sell bread")
	valid = valid and food == 3 and coins == 1 and _save_life()
	var saved_minutes := minutes
	_reset()
	valid = valid and _load_life() and at_market and food == 3 and coins == 1 and minutes == saved_minutes
	DirAccess.remove_absolute(ProjectSettings.globalize_path(save_path))
	if not valid:
		get_tree().quit(31)
		return
	print("PASS: market trades and save round trip")
	get_tree().quit()


func _build_village() -> void:
	add_child(village)
	village.position = VILLAGE_ORIGIN
	var wood := Color("#594032")
	var plaster := Color("#c4ab83")
	var ground := _box(Vector3(0,-0.2,0),Vector3(26,0.4,22),Color("#64704b"),village)
	ground.material_override = _weathered_surface(Color("#64704b"), false)
	var road := _box(Vector3(0,0.01,0),Vector3(10.6,0.03,7.6),Color("#a39577"),village)
	road.material_override = _weathered_surface(Color("#a39577"), false)
	_add_village_ground_detail()
	_add_village_landscape()
	for x in [-6.8,0.0,6.8]:
		var house := Node3D.new()
		village.add_child(house)
		house.position = Vector3(x,0,-6.4)
		if _install_cottage(house):
			continue
		_box(Vector3(0,1.2,0),Vector3(3.8,2.4,3.0),plaster,house)
		for side in [-1,1]:
			var roof := _box(Vector3(side*1.0,2.9,0),Vector3(2.35,0.18,3.5),Color("#746044"),house)
			roof.rotation.z = -side*0.48
		for post in [-1.7,1.7]:
			_box(Vector3(post,1.2,1.52),Vector3(0.16,2.4,0.15),wood,house)
		_box(Vector3(0,0.85,1.53),Vector3(0.8,1.7,0.1),wood,house)
		_box(Vector3(1.05,1.55,1.54),Vector3(0.65,0.65,0.1),Color("#40515a"),house)
	for x in [-3.2,3.2]:
		_box(Vector3(x,0.85,-3.7),Vector3(2.2,0.16,0.85),wood,village)
		for dx in [-0.95,0.95]:
			_box(Vector3(x+dx,1.2,-3.7),Vector3(0.12,2.4,0.12),wood,village)
		_box(Vector3(x,2.35,-3.7),Vector3(2.5,0.12,1.2),Color("#945b43"),village)
		for i in range(4):
			_round(Vector3(x-0.75+i*0.45,1.0,-3.7),Vector3(0.32,0.18,0.28),Color("#c59b56"),village)
	for i in range(3):
		var npc := Node3D.new()
		village.add_child(npc)
		npc.position = village_stops[i]
		var cloth: Color = [Color("#855b48"),Color("#43566a"),Color("#68734b")][i]
		_cylinder(Vector3(0,0.95,0),0.20,0.29,0.85,cloth,npc)
		_round(Vector3(0,1.55,0),Vector3(0.34,0.40,0.34),Color("#c6a081"),npc)
		_round(Vector3(0,1.72,-0.03),Vector3(0.36,0.18,0.36),wood,npc)
		for side in [-1,1]:
			_box(Vector3(side*0.13,0.32,0),Vector3(0.17,0.6,0.2),wood,npc)
			_round(Vector3(side*0.26,0.98,0),Vector3(0.15,0.5,0.16),cloth,npc)
		villagers.append(npc)
	village.add_child(guard)
	guard.position = Vector3(4,0,1)
	_cylinder(Vector3(0,0.95,0),0.23,0.30,0.85,Color("#394956"),guard)
	_round(Vector3(0,1.55,0),Vector3(0.34,0.40,0.34),Color("#b99577"),guard)
	_round(Vector3(0,1.74,0),Vector3(0.43,0.24,0.43),Color("#777d80"),guard)
	for side in [-1,1]:
		_box(Vector3(side*0.13,0.32,0),Vector3(0.17,0.6,0.2),wood,guard)
	var guard_tag := Label3D.new()
	guard_tag.text = "Village watch"
	guard_tag.position.y = 2.1
	guard_tag.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	guard.add_child(guard_tag)
	village.hide()

func _set_area(outside: bool) -> void:
	at_market = outside
	explore_view = false
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	if is_instance_valid(camera_button):
		camera_button.visible = outside
		camera_button.text = "Explore view"
	village.visible = outside
	moving = false
	waypoints.clear()
	destination.hide()
	actor.position = VILLAGE_ORIGIN+Vector3(0,0,2) if outside else PLACE[2]
	target = actor.position
	camera.size = 13.5 if outside else 9.2
	var offset := VILLAGE_ORIGIN if outside else Vector3.ZERO
	camera.position = offset+Vector3(5.6,11.0,13.7)
	camera.look_at(offset+Vector3(0,0.65,0.30))
	_build_navigation()
	_layout_hud()

func _update_villagers(delta: float) -> void:
	for i in range(villagers.size()):
		var stop := village_stops[i]
		if int(minutes/60.0)%2 == 1:
			stop += Vector3(0,0,1.0 if i < 2 else -2.0)
		var npc := villagers[i]
		var d := stop-npc.position
		if d.length() > 0.05:
			npc.rotation.y = atan2(d.x,d.z)
			npc.position = npc.position.move_toward(stop,delta*0.8)

func _village_smoke() -> void:
	_start_life()
	_market_action("Market")
	if not at_market or not village.visible or not _route_to(VILLAGE_ORIGIN+Vector3(4,0,-2)):
		get_tree().quit(41)
		return
	if not _drain_motion() or actor.position.distance_to(VILLAGE_ORIGIN+Vector3(4,0,-2)) > 0.05:
		get_tree().quit(42)
		return
	_toggle_camera()
	if not explore_view or camera.projection != Camera3D.PROJECTION_PERSPECTIVE:
		get_tree().quit(44)
		return
	var destination_point := VILLAGE_ORIGIN + Vector3(1,0,1)
	var screen_point := camera.unproject_position(destination_point)
	_tap(screen_point)
	if not _drain_motion() or actor.position.distance_to(destination_point) > 0.35:
		get_tree().quit(45)
		return
	_toggle_camera()
	if explore_view or camera.projection != Camera3D.PROJECTION_ORTHOGONAL:
		get_tree().quit(46)
		return
	_market_action("Home")
	if at_market or village.visible or actor.position != PLACE[2]:
		get_tree().quit(43)
		return
	print("PASS: village travel and walking")
	get_tree().quit()

func _talk_job(i: int) -> void:
	if not free_play or not at_market or moving or i < 0 or i >= JOBS.size():
		return
	selected_job = i
	var day := int(minutes / 1440.0)
	if last_chat[i] != day:
		relations[i] = mini(100,relations[i]+5+(2 if identity.trait == 2 else 0))
		last_chat[i] = day
	life_status = "%s: %s, %02d:00–%02d:00. Skill %d · Trust %d" % [village_names[i],JOBS[i],JOB_START[i],JOB_END[i],skills[i],relations[i]]
	_update_hud()

func _work_shift() -> void:
	if not free_play or not at_market or moving or selected_job < 0:
		return
	var i := selected_job
	var clock := minutes % 1440
	if bounty > 0:
		life_status = "Settle your fine before working."
	elif clock < JOB_START[i]*60 or clock+60 > JOB_END[i]*60:
		life_status = "Not enough time before the workplace closes."
	elif relations[i] < 5:
		life_status = "Speak to the employer first."
	elif energy < JOB_COST[i]+12 or hunger >= 75 or warmth < 15:
		life_status = "Eat, warm up or rest before working."
	else:
		var pay: int = int(JOB_PAY[i])+int(skills[i]/20.0)
		_advance_life(60)
		energy = maxi(0,energy-JOB_COST[i]+(4 if identity.trait == 1 else 0))
		coins = mini(999999999,coins+pay)
		skills[i] = mini(100,skills[i]+4)
		relations[i] = mini(100,relations[i]+2)
		life_status = "%s: earned %dd · Skill %d · Trust %d" % [JOBS[i],pay,skills[i],relations[i]]
	_update_hud()

func _work_smoke() -> void:
	_start_life()
	_set_area(true)
	minutes = 480
	warmth = 57
	hunger = 22
	_talk_job(0)
	_talk_job(0)
	var valid := relations[0] == 5
	var before := coins
	_work_shift()
	valid = valid and coins == before+3 and skills[0] == 4 and relations[0] == 7 and minutes == 540
	minutes = 900
	before = coins
	_work_shift()
	valid = valid and coins == before
	save_path = "user://work-test-%s.json" % OS.get_process_id()
	valid = valid and _save_life()
	skills[0] = 0
	valid = valid and _load_life() and skills[0] == 4 and relations[0] == 7 and selected_job == 0
	DirAccess.remove_absolute(ProjectSettings.globalize_path(save_path))
	if not valid:
		push_error("Work smoke failed")
		get_tree().quit(51)
		return
	print("PASS: work wages, hours, skills and persistence")
	get_tree().quit()


func _crime_action(kind: String) -> void:
	if not free_play or not at_market or moving:
		return
	match kind:
		"Steal bread":
			var clock := minutes % 1440
			if clock < 300 or clock >= 840 or food >= 99:
				life_status = "No bread available to steal."
			elif actor.global_position.distance_to(villagers[0].global_position) > 3.0:
				life_status = "Walk closer to Agnes's stall first."
			else:
				food += 1
				thefts = mini(999999999,thefts+1)
				_advance_life(5)
				# Witnesses use actual scene proximity, not a random roll.
				var witnessed := actor.global_position.distance_to(guard.global_position) <= 5.0
				for npc in villagers:
					witnessed = witnessed or actor.global_position.distance_to(npc.global_position) <= 2.0
				if witnessed:
					bounty = mini(999999999,bounty+4)
					relations[0] = maxi(0,relations[0]-15)
					life_status = "Witnessed! The watch demands a %dd fine." % bounty
				else:
					life_status = "You took bread without being noticed."
		"Pay fine":
			if bounty > 0 and coins >= bounty:
				coins -= bounty
				bounty = 0
				convictions = mini(999999999,convictions+1)
				life_status = "Fine paid. Agnes remembers the theft."
		"Surrender":
			if bounty > 0:
				var sentence := mini(720,bounty*30)
				jail_minutes = mini(999999999,jail_minutes+sentence)
				convictions = mini(999999999,convictions+1)
				bounty = 0
				_advance_life(sentence)
				_set_area(false)
				life_status = "Released after %d minutes in custody." % sentence
	_update_hud()

func _crime_smoke() -> void:
	_start_life()
	_set_area(true)
	minutes = 480
	actor.global_position = villagers[0].global_position
	var before := food
	_crime_action("Steal bread")
	var valid := food == before+1 and bounty == 4 and thefts == 1
	coins = 10
	_crime_action("Pay fine")
	valid = valid and coins == 6 and bounty == 0 and convictions == 1
	_crime_action("Steal bread")
	var start := minutes
	_crime_action("Surrender")
	valid = valid and not at_market and bounty == 0 and minutes == start+120 and jail_minutes == 120
	save_path = "user://crime-test-%s.json" % OS.get_process_id()
	valid = valid and _save_life()
	thefts = 0
	valid = valid and _load_life() and thefts == 2 and convictions == 2 and jail_minutes == 120
	DirAccess.remove_absolute(ProjectSettings.globalize_path(save_path))
	if not valid:
		push_error("Crime smoke failed")
		get_tree().quit(61)
		return
	print("PASS: crime witnesses, fines, custody and persistence")
	get_tree().quit()


func _settle_day() -> void:
	age_days += 1
	if age_days >= 7:
		age_days = 0
		age_years += 1
	if spouse >= 0:
		family_days += 1
		food = maxi(0,food-1)
	if child_age >= 0:
		child_age += 1
		food = maxi(0,food-1)
	if not owns_home:
		rent_due = mini(999999999,rent_due+2)
	if owned_business >= 0 and business_stock > 0:
		business_stock -= 1
		coins = mini(999999999,coins+7+owned_business)

func _open_estate() -> void:
	estate_menu.clear()
	estate_menu.add_item("Buy cottage (40d)",0)
	estate_menu.add_item("Pay rent (%dd)" % rent_due,1)
	for i in range(3):
		estate_menu.add_item("Buy %s business (%dd)" % [JOBS[i],BUSINESS_PRICE[i]],2+i)
	estate_menu.add_item("Stock business (4d)",5)
	estate_menu.add_item("Estate ledger",6)
	estate_menu.add_item("Court selected villager",7)
	estate_menu.add_item("Propose marriage (10d)",8)
	estate_menu.add_item("Welcome child (10d)",9)
	estate_menu.add_item("Family ledger",10)
	estate_menu.add_item("Continue as adult heir",11)
	estate_menu.popup_centered()

func _estate_action(id: int) -> void:
	if not free_play or moving:
		return
	if id >= 7:
		_family_action(id)
		return
	match id:
		0:
			if not owns_home and rent_due == 0 and bounty == 0 and coins >= PROPERTY_PRICE:
				coins -= PROPERTY_PRICE
				owns_home = true
				life_status = "You own your cottage. No further rent."
			else:
				life_status = "Purchase requires 40d, no rent arrears or fine, and no existing home."
		1:
			var payment := mini(coins,rent_due)
			coins -= payment
			rent_due -= payment
			life_status = "Rent paid: %dd. Remaining: %dd." % [payment,rent_due]
		2,3,4:
			var i := id-2
			if at_market and owned_business == -1 and bounty == 0 and rent_due == 0 and coins >= BUSINESS_PRICE[i] and skills[i] >= 40 and relations[i] >= 30:
				coins -= BUSINESS_PRICE[i]
				owned_business = i
				life_status = "Business purchased. Buy stock to earn daily revenue."
			else:
				life_status = "Buy at market: requires price, skill 40, trust 30, no debts and no other business."
		5:
			if at_market and owned_business >= 0 and coins >= 4 and business_stock < 20:
				coins -= 4
				business_stock += 1
				life_status = "Stock purchased. Each day sells one unit."
			else:
				life_status = "Stock requires a business, 4d, market access and storage space."
		6:
			life_status = "%s | Rent due %dd | %s | Stock %d" % ["Homeowner" if owns_home else "Tenant",rent_due,JOBS[owned_business] if owned_business >= 0 else "No business",business_stock]
	_update_hud()

func _estate_smoke() -> void:
	_start_life()
	coins = 200
	minutes = 1439
	_advance_life(1)
	var valid := rent_due == 2
	_estate_action(0)
	valid = valid and not owns_home
	_estate_action(1)
	_estate_action(0)
	valid = valid and owns_home and coins == 158
	_set_area(true)
	skills[0] = 40
	relations[0] = 30
	_estate_action(2)
	_estate_action(5)
	valid = valid and owned_business == 0 and business_stock == 1 and coins == 94
	_advance_life(1440)
	valid = valid and coins == 101 and business_stock == 0 and rent_due == 0
	save_path = "user://estate-test-%s.json" % OS.get_process_id()
	valid = valid and _save_life()
	_start_life()
	valid = valid and _load_life() and owns_home and owned_business == 0 and coins == 101
	DirAccess.remove_absolute(ProjectSettings.globalize_path(save_path))
	if not valid:
		push_error("Estate smoke failed")
		get_tree().quit(1)
		return
	print("PASS: estate rent, purchase, stock, revenue and persistence")
	get_tree().quit()

func _family_action(id: int) -> void:
	if not free_play or moving:
		return
	var day := int(minutes / 1440.0)
	match id:
		7:
			if at_market and selected_job >= 0 and spouse == -1 and relations[selected_job] >= 20 and last_court_day != day:
				courtship[selected_job] = mini(100,courtship[selected_job]+10)
				last_court_day = day
				life_status = "Courtship with %s: %d/100" % [village_names[selected_job],courtship[selected_job]]
			else:
				life_status = "Court at market once daily, with trust 20 and no spouse."
		8:
			if at_market and selected_job >= 0 and spouse == -1 and courtship[selected_job] >= 60 and coins >= 10 and bounty == 0:
				spouse = selected_job
				coins -= 10
				family_days = 0
				life_status = "Married %s. Your household consumes an extra ration daily." % village_names[spouse]
			else:
				life_status = "Marriage requires courtship 60, 10d, market access and no fine."
		9:
			if not at_market and spouse >= 0 and family_days >= 7 and child_age == -1 and coins >= 10 and food >= 3:
				coins -= 10
				child_age = 0
				life_status = "A child joins your household."
			else:
				life_status = "At home: married 7 days, 10d, 3 rations and no existing child."
		10:
			life_status = "Generation %d | Age %d | %s | %s" % [generation,age_years,village_names[spouse] if spouse >= 0 else "Single",("Child age %d" % int(child_age/7.0)) if child_age >= 0 else "No child"]
		11:
			if not at_market and child_age >= 126 and age_years >= 50:
				age_years = int(child_age/7.0)
				age_days = child_age % 7
				generation += 1
				spouse = -1
				child_age = -1
				family_days = 0
				courtship = [0,0,0]
				last_court_day = -1
				skills = [0,0,0]
				selected_job = -1
				life_status = "Your heir takes over the estate. Property and debts remain."
			else:
				life_status = "Succession at home requires age 50 and an adult heir (18)."
	_update_hud()

func _family_smoke() -> void:
	_start_life()
	_set_area(true)
	selected_job = 0
	relations[0] = 30
	coins = 50
	for i in range(6):
		minutes = i*1440+360
		_family_action(7)
	_family_action(7)
	var valid := courtship[0] == 60
	_family_action(8)
	valid = valid and spouse == 0 and coins == 40
	_set_area(false)
	family_days = 7
	food = 5
	_family_action(9)
	valid = valid and child_age == 0 and coins == 30
	_settle_day()
	valid = valid and child_age == 1 and food == 3
	save_path = "user://family-test-%s.json" % OS.get_process_id()
	valid = valid and _save_life()
	_start_life()
	valid = valid and _load_life() and spouse == 0 and child_age == 1
	child_age = 126
	age_years = 50
	owns_home = true
	_family_action(11)
	valid = valid and generation == 2 and age_years == 18 and owns_home and spouse == -1
	DirAccess.remove_absolute(ProjectSettings.globalize_path(save_path))
	if not valid:
		push_error("Family smoke failed")
		get_tree().quit(1)
		return
	print("PASS: family courtship, marriage, household and succession")
	get_tree().quit()


func _valid_identity(value: Variant) -> bool:
	if not value is Dictionary:
		return false
	var n = value.get("name")
	if not n is String or n.strip_edges().is_empty() or n.length() > 24 or n.contains("\n") or n.contains("\r"):
		return false
	var limits := {"background":4,"trait":3,"skin":4,"hair":4,"style":3,"cloth":4}
	for key in limits:
		var v = value.get(key)
		if not (v is int or v is float) or floor(v) != v or v < 0 or v >= limits[key]:
			return false
	return true

func _apply_appearance() -> void:
	for part in skin_parts:
		part.material_override = _material(Color(SKIN_COLORS[int(identity.skin)]))
	for part in cloth_parts:
		part.material_override = _material(Color(CLOTH_COLORS[int(identity.cloth)]))
	hair_part.material_override = _material(Color(HAIR_COLORS[int(identity.hair)]))
	hair_part.scale = [Vector3(0.36,0.25,0.38),Vector3(0.37,0.16,0.38),Vector3(0.39,0.32,0.40)][int(identity.style)]

func _build_identity_ui(stack: VBoxContainer) -> void:
	identity_button = Button.new()
	identity_button.custom_minimum_size.y = 42
	stack.add_child(identity_button)
	identity_button.pressed.connect(_open_identity)
	identity_dialog = ConfirmationDialog.new()
	identity_dialog.title = "Create your character"
	identity_dialog.ok_button_text = "Apply character"
	hud.add_child(identity_dialog)
	var form := VBoxContainer.new()
	identity_dialog.add_child(form)
	identity_name = LineEdit.new()
	identity_name.max_length = 24
	identity_name.placeholder_text = "Character name"
	form.add_child(identity_name)
	var choices := {"background":BACKGROUNDS,"trait":TRAITS,"skin":["Warm","Light","Brown","Deep"],"hair":["Brown","Black","Copper","Gray"],"style":["Crop","Close cut","Full"],"cloth":["Teal","Rust","Olive","Indigo"]}
	for key in choices:
		var row := HBoxContainer.new()
		form.add_child(row)
		var label := Label.new()
		label.text = key.capitalize()
		label.custom_minimum_size.x = 110
		row.add_child(label)
		var option := OptionButton.new()
		option.custom_minimum_size = Vector2(210,40)
		for choice in choices[key]:
			option.add_item(choice)
		row.add_child(option)
		identity_options[key] = option
	identity_dialog.confirmed.connect(_confirm_identity)

func _open_identity() -> void:
	identity_name.text = identity.name
	for key in identity_options:
		identity_options[key].select(int(identity[key]))
	identity_dialog.popup_centered(Vector2i(390,420))

func _confirm_identity() -> void:
	var candidate := {"name":identity_name.text.strip_edges()}
	for key in identity_options:
		candidate[key] = identity_options[key].selected
	if _valid_identity(candidate):
		identity = candidate
		_apply_appearance()
		_update_hud()

func _identity_smoke() -> void:
	save_path = "user://identity-smoke.json"
	identity = {"name":"Edith","background":1,"trait":1,"skin":3,"hair":2,"style":2,"cloth":1}
	_apply_appearance()
	stage = 3
	_start_life()
	if skills[2] != 12 or food != 5 or not _save_life():
		get_tree().quit(1)
		return
	identity.name = "Changed"
	if not _load_life() or identity.name != "Edith" or identity.skin != 3 or skills[2] != 12:
		get_tree().quit(1)
		return
	DirAccess.remove_absolute(ProjectSettings.globalize_path(save_path))
	print("PASS: character identity and background persistence")
	get_tree().quit()

func _install_cottage(parent: Node3D) -> bool:
	var path := "res://assets/cottage.glb"
	if not ResourceLoader.exists(path):
		return false
	var packed := load(path) as PackedScene
	if packed == null:
		return false
	var model := packed.instantiate() as Node3D
	if model == null:
		return false
	parent.add_child(model)
	var bounds := AABB()
	var found := false
	for item in model.find_children("*", "MeshInstance3D", true, false):
		var mesh := item as MeshInstance3D
		if mesh.mesh == null:
			continue
		var box := (parent.global_transform.affine_inverse() * mesh.global_transform) * mesh.get_aabb()
		bounds = bounds.merge(box) if found else box
		found = true
	if not found or bounds.size.x <= 0.01 or bounds.size.z <= 0.01:
		model.free()
		return false
	var factor := minf(5.8 / bounds.size.x, 4.8 / bounds.size.z)
	model.scale *= factor
	model.position -= Vector3(bounds.get_center().x, bounds.position.y, bounds.get_center().z) * factor
	return true

func _add_village_ground_detail() -> void:
	var random := RandomNumberGenerator.new()
	random.seed = 1450
	var grass_mesh := QuadMesh.new()
	grass_mesh.size = Vector2(0.13, 0.24)
	var grass_material := StandardMaterial3D.new()
	grass_material.albedo_color = Color("#788052")
	grass_material.cull_mode = BaseMaterial3D.CULL_DISABLED
	grass_material.roughness = 1.0
	grass_mesh.material = grass_material
	var batch := MultiMesh.new()
	batch.transform_format = MultiMesh.TRANSFORM_3D
	batch.mesh = grass_mesh
	batch.instance_count = 420
	for i in range(batch.instance_count):
		var side := -1.0 if i % 2 == 0 else 1.0
		var x := side * random.randf_range(5.5, 9.7)
		var z := random.randf_range(-2.9, 7.7)
		var basis := Basis(Vector3.UP, random.randf_range(0.0, TAU)).scaled(Vector3.ONE * random.randf_range(0.65, 1.45))
		batch.set_instance_transform(i, Transform3D(basis, Vector3(x, 0.12, z)))
	var grass := MultiMeshInstance3D.new()
	grass.multimesh = batch
	village.add_child(grass)

var surface_cache: Dictionary = {}

func _weathered_surface(tint: Color, wood: bool) -> StandardMaterial3D:
	var key := "wood" if wood else "stone"
	if not surface_cache.has(key):
		var noise := FastNoiseLite.new()
		noise.seed = 1450 if wood else 1451
		noise.frequency = 0.075 if wood else 0.12
		var image := Image.create(128, 128, false, Image.FORMAT_RGB8)
		for y in range(128):
			for x in range(128):
				var n := noise.get_noise_2d(float(x)*5.0 if wood else float(x), float(y)*0.22 if wood else float(y))
				var value := clampf(0.77 + n*0.28, 0.4, 1.0)
				image.set_pixel(x,y,Color(value,value,value))
		image.generate_mipmaps()
		surface_cache[key] = ImageTexture.create_from_image(image)
	var material := StandardMaterial3D.new()
	material.albedo_color = tint
	material.albedo_texture = surface_cache[key]
	material.roughness = 0.93
	return material

func _release_smoke() -> void:
	var tutorial := [[1,367,57,74],[2,375,57,22],[3,377,49,22]]
	for expected in tutorial:
		action.pressed.emit()
		if not _drain_motion() or [stage,minutes,warmth,hunger] != expected:
			push_error("Release tutorial progression failed")
			get_tree().quit(61)
			return
	_start_life()
	_market_action("Market")
	if not at_market or coins != 2:
		get_tree().quit(62)
		return
	_talk_job(0)
	_talk_job(0)
	minutes = 480
	_work_shift()
	if coins != 5 or skills[0] != 4 or minutes != 540:
		push_error("Release work and earnings failed")
		get_tree().quit(63)
		return
	_market_action("Buy bread")
	if coins != 3 or food != 4:
		get_tree().quit(64)
		return
	save_path = "user://release-test-%s.json" % OS.get_process_id()
	var saved := _save_life()
	coins = 99
	var loaded := _load_life()
	var valid := saved and loaded and coins == 3 and food == 4 and skills[0] == 4
	DirAccess.remove_absolute(ProjectSettings.globalize_path(save_path))
	if not valid:
		push_error("Release persistence failed")
		get_tree().quit(65)
		return
	print("PASS: tutorial, village, employer, paid work, market purchase and save/load")
	get_tree().quit()

func _launch_capture() -> void:
	var folder := ProjectSettings.globalize_path("res://captures")
	DirAccess.make_dir_recursive_absolute(folder)
	for i in range(4):
		await get_tree().create_timer(0.6).timeout
		await RenderingServer.frame_post_draw
		var names := ["01-dawn","02-hearth","03-breakfast","04-door"]
		if get_viewport().get_texture().get_image().save_png(folder.path_join(names[i]+".png")) != OK:
			get_tree().quit(71)
			return
		if i < 3:
			_begin()
			var deadline := Time.get_ticks_msec()+15000
			while moving and Time.get_ticks_msec() < deadline:
				await get_tree().process_frame
			if moving or stage != i+1:
				get_tree().quit(72)
				return
	_start_life()
	_market_action("Market")
	await get_tree().create_timer(0.6).timeout
	await RenderingServer.frame_post_draw
	get_tree().quit(get_viewport().get_texture().get_image().save_png(folder.path_join("05-village.png")))

func _add_village_landscape() -> void:
	var random := RandomNumberGenerator.new()
	random.seed = 1452
	# Background vegetation stays beyond the existing navigable village.
	for i in range(32):
		var x := random.randf_range(-12.0, 12.0)
		var z := random.randf_range(-10.4, -8.9)
		if i >= 20:
			x = (-1.0 if i % 2 == 0 else 1.0) * random.randf_range(10.6, 12.3)
			z = random.randf_range(-7.0, 9.5)
		var tree := Node3D.new()
		village.add_child(tree)
		tree.position = Vector3(x, 0, z)
		var h := random.randf_range(2.6, 4.4)
		var trunk := _cylinder(Vector3(0,h*0.42,0),0.09,0.19,h*0.84,Color("#554333"),tree)
		trunk.material_override = _weathered_surface(Color("#554333"),true)
		for j in range(5):
			var crown := _round(Vector3(random.randf_range(-0.65,0.65),h*0.75+random.randf_range(0.0,0.9),random.randf_range(-0.65,0.65)),Vector3(1.45,1.65,1.35)*random.randf_range(0.75,1.25),Color("#46583b").lerp(Color("#78834a"),random.randf()),tree)
			crown.rotation.y = random.randf_range(0.0,TAU)
	for i in range(24):
		var side := -1.0 if i % 2 == 0 else 1.0
		var p := Vector3(side*random.randf_range(9.5,12.0),0.13,random.randf_range(-6.0,9.5))
		var rock := _round(p,Vector3(0.55,0.30,0.45)*random.randf_range(0.5,1.5),Color("#77756a"),village)
		rock.material_override = _weathered_surface(Color("#77756a"),false)

func _toggle_camera() -> void:
	if not at_market:
		return
	explore_view = not explore_view
	camera_button.text = "Overhead view" if explore_view else "Explore view"
	if explore_view:
		camera.projection = Camera3D.PROJECTION_PERSPECTIVE
		camera.fov = 65.0
		camera.position = actor.position + Vector3(0,3.2,5.5)
		camera.look_at(actor.position + Vector3(0,1.1,-2.0))
	else:
		camera.projection = Camera3D.PROJECTION_ORTHOGONAL
		camera.position = VILLAGE_ORIGIN + Vector3(5.6,11.0,13.7)
		camera.look_at(VILLAGE_ORIGIN + Vector3(0,0.65,0.30))
	_layout_hud()
