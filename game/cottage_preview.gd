extends SceneTree

func _initialize() -> void:
	call_deferred("_preview")

func _preview() -> void:
	var scene := Node3D.new()
	root.add_child(scene)
	var asset := load("res://assets/cottage.glb") as PackedScene
	if asset == null:
		push_error("Cottage import failed")
		quit(1)
		return
	var cottage := asset.instantiate() as Node3D
	scene.add_child(cottage)
	var bounds := AABB()
	var found := false
	for item in cottage.find_children("*", "MeshInstance3D", true, false):
		var mesh := item as MeshInstance3D
		if mesh.mesh == null:
			continue
		var box := mesh.global_transform * mesh.get_aabb()
		bounds = bounds.merge(box) if found else box
		found = true
	if not found or bounds.size.length() < 0.1:
		quit(2)
		return
	var center := bounds.get_center()
	# Assemble a small street using the validated building asset.
	for i in range(1, 5):
		var house := asset.instantiate() as Node3D
		scene.add_child(house)
		var side := -1.0 if i % 2 == 0 else 1.0
		house.rotation.y = PI if side < 0.0 else 0.0
		house.position = Vector3(side * bounds.size.x * 1.6, 0, float((i + 1) / 2) * bounds.size.z * 1.7)
	var road := MeshInstance3D.new()
	var road_mesh := PlaneMesh.new()
	road_mesh.size = Vector2(bounds.size.x * 0.8, bounds.size.z * 6.0)
	road.mesh = road_mesh
	var dirt := StandardMaterial3D.new()
	dirt.albedo_color = Color(0.32, 0.23, 0.15)
	dirt.roughness = 1.0
	road.material_override = dirt
	scene.add_child(road)
	road.position = Vector3(center.x + bounds.size.x * 0.65, bounds.position.y - 0.01, center.z + bounds.size.z * 1.5)
	var extent := maxf(bounds.size.length(), 1.0) * 2.5
	var ground := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(extent * 8.0, extent * 8.0)
	ground.mesh = plane
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.24, 0.28, 0.16)
	mat.roughness = 1.0
	ground.material_override = mat
	scene.add_child(ground)
	ground.position = Vector3(center.x, bounds.position.y - 0.02, center.z)
	var env := WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_COLOR
	env.environment.background_color = Color(0.55, 0.65, 0.74)
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color = Color(0.72, 0.79, 0.9)
	env.environment.ambient_light_energy = 0.55
	scene.add_child(env)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-35, -40, 0)
	sun.light_color = Color(1.0, 0.83, 0.63)
	sun.light_energy = 1.2
	sun.shadow_enabled = true
	scene.add_child(sun)
	var camera := Camera3D.new()
	scene.add_child(camera)
	camera.position = center + Vector3(0.85, 0.38, 0.85) * extent
	camera.look_at(center + Vector3(0, 0, bounds.size.z * 1.2))
	camera.current = true
	for i in range(12):
		await process_frame
	await RenderingServer.frame_post_draw
	var shot := root.get_texture().get_image()
	if shot == null or shot.is_empty():
		quit(3)
		return
	var err := shot.save_png("res://cottage-preview.png")
	print("Cottage bounds: ", bounds, " screenshot: ", shot.get_size())
	quit(0 if err == OK else 4)
