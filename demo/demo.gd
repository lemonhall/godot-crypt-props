extends Node3D
## Crypt & Graveyard Props Kit demo — a small graveyard diorama assembled only
## from CryptProps.make(). Run the project, press Space to pause/resume the
## slow camera orbit, or pass `-- --shot=<path> --frames=90` to save a png.

const CAM_TARGET := Vector3(0.0, 1.25, -0.4)
const CAM_RADIUS := 13.8
const CAM_HEIGHT := 6.2
const CAM_START_YAW := 0.46  # radians, camera sits front-right

var camera: Camera3D
var ui_layer: CanvasLayer
var env_res: Environment
var moon_light: DirectionalLight3D
var _layout := "diorama"
var orbit := true
var orbit_intensity := 1.0
var _shot_path := ""
var _shot_frames := 90
var _frame_count := 0
var _t := 0.0
var _done := false


func _ready() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--shot="):
			_shot_path = a.trim_prefix("--shot=")
		elif a.begins_with("--frames="):
			_shot_frames = int(a.trim_prefix("--frames="))
		elif a.begins_with("--layout="):
			_layout = a.trim_prefix("--layout=")
		elif a == "--no-orbit":
			orbit = false
	_build_environment()
	_build_ground(_layout != "lineup")
	if _layout == "lineup":
		_build_lineup()
	else:
		_build_diorama()
	_build_camera()
	_build_ui()
	if _shot_path != "":
		ui_layer.visible = false
		orbit = false


func _build_environment() -> void:
	var we := WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = Color(0.012, 0.016, 0.028)
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color(0.34, 0.42, 0.62)
	e.ambient_light_energy = 0.6
	e.tonemap_mode = Environment.TONE_MAPPER_ACES
	e.tonemap_exposure = 1.04
	e.tonemap_white = 3.5
	e.glow_enabled = true
	e.glow_intensity = 0.58
	e.glow_strength = 1.0
	e.glow_bloom = 0.03
	e.glow_hdr_threshold = 1.05
	e.fog_enabled = true
	e.fog_light_color = Color(0.09, 0.13, 0.24)
	e.fog_light_energy = 1.0
	e.fog_density = 0.012
	e.fog_sky_affect = 0.4
	e.ssao_enabled = true
	e.ssao_radius = 1.4
	e.ssao_intensity = 1.6
	env_res = e
	we.environment = e
	add_child(we)

	var moon := DirectionalLight3D.new()
	moon.light_color = Color(0.55, 0.68, 1.0)
	moon.light_energy = 0.72
	moon.rotation_degrees = Vector3(-42.0, -34.0, 0.0)
	moon.shadow_enabled = true
	moon.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS
	moon.directional_shadow_max_distance = 48.0
	moon.shadow_bias = 0.07
	moon.shadow_normal_bias = 1.6
	moon.shadow_blur = 1.5
	moon.light_angular_distance = 0.8
	moon_light = moon
	add_child(moon)

	var rim := DirectionalLight3D.new()
	rim.light_color = Color(0.42, 0.56, 1.0)
	rim.light_energy = 0.32
	rim.rotation_degrees = Vector3(-26.0, 142.0, 0.0)
	add_child(rim)


func _build_ground(with_slab: bool = true) -> void:
	var pm := PlaneMesh.new()
	pm.size = Vector2(64.0, 64.0)
	var gmat := CryptMatLib.pbr("stone_floor", 11.0, Color(0.46, 0.49, 0.62), 0.94, 0.0, 1.6)
	pm.material = gmat
	var ground := MeshInstance3D.new()
	ground.mesh = pm
	ground.name = "Ground"
	ground.position = Vector3(0.0, -0.12, 0.0)
	add_child(ground)

	# A slightly raised stone platform gives the props a readable silhouette.
	# Its top is at y=0.0, 12 cm above the ground plane: never coplanar with it.
	if with_slab:
		var slab := CryptMeshKit.box(Vector3(21.0, 0.12, 15.0), CryptMatLib.pbr("brick_crypt", 2.0, Color(0.42, 0.45, 0.55), 0.92, 0.0, 1.4), Vector3(0.0, -0.06, -1.0))
		add_child(slab)


func _wall_block(pos: Vector3, size: Vector3, tint: Color) -> void:
	var m := CryptMatLib.pbr("brick_crypt", 1.65, tint, 0.93, 0.0, 1.5)
	add_child(CryptMeshKit.box(size, m, pos))
	# cap stone, slightly wider than the wall block and clearly above its top
	var cap := CryptMeshKit.box(Vector3(size.x + 0.18, 0.3, size.z + 0.18), CryptMatLib.pbr("rock", 0.6, Color(0.56, 0.6, 0.7), 0.92, 0.0, 1.4), pos + Vector3(0, size.y * 0.5 + 0.08, 0))
	add_child(cap)


func _build_diorama() -> void:
	var root := Node3D.new()
	root.name = "PropDiorama"
	add_child(root)

	# Back wall: two blocks with a doorway gap. Wall fronts are at z = -4.4.
	_wall_block(Vector3(-5.25, 2.32, -4.9), Vector3(6.3, 4.64, 1.0), Color(0.52, 0.55, 0.66))
	_wall_block(Vector3(5.25, 2.12, -4.9), Vector3(6.3, 4.24, 1.0), Color(0.48, 0.51, 0.62))
	add_child(CryptMeshKit.box(Vector3(4.6, 0.7, 1.1), CryptMatLib.pbr("brick_crypt", 1.65, Color(0.45, 0.48, 0.58), 0.93, 0.0, 1.5), Vector3(0.0, 4.44, -4.9)))
	# dark inner passage suggested behind the arch
	add_child(CryptMeshKit.box(Vector3(4.2, 4.2, 0.3), CryptMatLib.solid(Color(0.012, 0.014, 0.022), 1.0), Vector3(0.0, 2.1, -4.82)))

	# --- focal gateway
	CryptProps.spawn(root, "ruin_arch", Vector3(0.0, 0.0, -4.15), 0.0, 1)
	CryptProps.spawn(root, "pillar1", Vector3(-2.65, 0.0, -3.5), 0.12, 1)
	CryptProps.spawn(root, "pillar2", Vector3(2.65, 0.0, -3.5), -0.08, 2)

	# --- wall dressing
	CryptProps.spawn(root, "walltorch", Vector3(-6.2, 0.0, -4.39), 0.0, 1)
	CryptProps.spawn(root, "walltorch", Vector3(6.15, 0.0, -4.39), 0.0, 2)
	CryptProps.spawn(root, "wall_drape", Vector3(-3.55, 0.0, -4.39), 0.0, 1)
	CryptProps.spawn(root, "wall_skull", Vector3(3.7, 0.0, -4.39), 0.0, 1)
	CryptProps.spawn(root, "banner", Vector3(-7.0, 0.0, -3.55), 0.25, 1)

	# --- hero graveyard pieces
	CryptProps.spawn(root, "sarcophagus", Vector3(-2.75, 0.0, -1.55), 0.26, 1)
	CryptProps.spawn(root, "grave_cluster", Vector3(3.2, 0.0, -1.55), -0.32, 1)
	CryptProps.spawn(root, "obelisk", Vector3(-6.6, 0.0, -2.75), 0.15, 1)
	CryptProps.spawn(root, "standing_stones", Vector3(6.35, 0.0, -2.45), -0.2, 2)
	CryptProps.spawn(root, "tombstone1", Vector3(-5.65, 0.0, -0.55), 0.10, 1)
	CryptProps.spawn(root, "tombstone2", Vector3(-4.35, 0.0, 0.68), -0.12, 2)
	CryptProps.spawn(root, "tombstone3", Vector3(5.7, 0.0, -0.45), -0.18, 3)
	CryptProps.spawn(root, "tombstone4", Vector3(6.95, 0.0, 0.95), 0.12, 4)
	CryptProps.spawn(root, "tombstone1", Vector3(-0.95, 0.0, 2.12), -0.22, 5)
	CryptProps.spawn(root, "tombstone2", Vector3(1.45, 0.0, 2.7), 0.12, 6)
	CryptProps.spawn(root, "cairn", Vector3(-7.55, 0.0, 0.9), 0.3, 1)
	CryptProps.spawn(root, "fallen_log", Vector3(-6.0, 0.0, 2.75), 1.1, 1)

	# --- light sources (the props carry their own embers, smoke and omni light)
	CryptProps.spawn(root, "campfire", Vector3(0.35, 0.0, 0.36), 0.0, 1)
	CryptProps.spawn(root, "torch", Vector3(3.95, 0.0, 1.9), 0.0, 2)
	CryptProps.spawn(root, "torch", Vector3(-3.55, 0.0, 1.55), 0.0, 3)

	# --- dungeon containers and small dressing
	CryptProps.spawn(root, "chest1", Vector3(-4.7, 0.0, -3.15), 0.25, 1)
	CryptProps.spawn(root, "stash", Vector3(4.45, 0.0, -3.05), -0.2, 1)
	CryptProps.spawn(root, "crate1", Vector3(4.35, 0.0, 2.9), 0.18, 1)
	CryptProps.spawn(root, "crate2", Vector3(5.15, 0.0, 2.25), -0.28, 2)
	CryptProps.spawn(root, "barrel1", Vector3(4.45, 0.0, 1.6), 0.3, 1)
	CryptProps.spawn(root, "barrel2", Vector3(5.85, 0.0, 2.95), 0.1, 2)
	CryptProps.spawn(root, "rubble1", Vector3(-5.2, 0.0, 1.95), 0.4, 1)
	CryptProps.spawn(root, "rubble2", Vector3(2.55, 0.0, 1.35), -0.5, 2)
	CryptProps.spawn(root, "bones1", Vector3(-1.55, 0.02, 0.55), 0.6, 1)
	CryptProps.spawn(root, "bones2", Vector3(2.0, 0.02, -0.25), -0.2, 2)
	CryptProps.spawn(root, "skull1", Vector3(1.65, 0.02, 0.75), 0.4, 1)
	CryptProps.spawn(root, "mushroom1", Vector3(-7.0, 0.0, 2.2), 0.0, 1)
	CryptProps.spawn(root, "mushroom2", Vector3(2.6, 0.0, 3.1), 0.0, 2)


func _build_lineup() -> void:
	# Catalogue arrangement: every asset id once, on a 7 x 5 grid.
	env_res.ambient_light_energy = 1.0
	env_res.tonemap_exposure = 1.26
	env_res.glow_intensity = 0.55
	env_res.fog_density = 0.004
	moon_light.light_energy = 1.45
	moon_light.rotation_degrees = Vector3(-52.0, -24.0, 0.0)
	moon_light.directional_shadow_max_distance = 70.0
	var rows := [
		["tombstone1", "tombstone2", "tombstone3", "tombstone4", "sarcophagus", "grave_cluster", "cairn"],
		["obelisk", "ruin_wall", "ruin_arch", "pillar1", "pillar2", "standing_stones", "fallen_log"],
		["torch", "walltorch", "campfire", "wall_drape", "wall_skull", "banner", "waypoint"],
		["bones1", "bones2", "skull1", "rubble1", "rubble2", "mushroom1", "mushroom2"],
		["crate1", "crate2", "barrel1", "barrel2", "chest1", "stash"],
	]
	for r in rows.size():
		for c in rows[r].size():
			var id: String = rows[r][c]
			var node := CryptProps.make(id, 0)
			node.position = Vector3((c - 3.0) * 4.3, 0.0, (r - 2.0) * 5.8)
			add_child(node)
			var top := _node_top(node)
			var lab := Label3D.new()
			lab.text = id
			lab.billboard = BaseMaterial3D.BILLBOARD_ENABLED
			lab.no_depth_test = true
			lab.font_size = 48
			lab.pixel_size = 0.0115
			lab.outline_size = 10
			lab.outline_modulate = Color(0.03, 0.04, 0.07, 1.0)
			lab.modulate = Color(0.86, 0.9, 1.0, 1.0)
			lab.position = Vector3(node.position.x, top + 0.38, node.position.z)
			add_child(lab)


func _node_top(node: Node3D) -> float:
	var top := 0.0
	for n in node.find_children("*", "MeshInstance3D", true, false):
		var mi := n as MeshInstance3D
		if mi.mesh == null:
			continue
		var aabb := mi.get_aabb()
		for i in 8:
			var p: Vector3 = mi.global_transform * aabb.get_endpoint(i)
			top = maxf(top, p.y)
	return top


func _build_camera() -> void:
	camera = Camera3D.new()
	camera.fov = 39.0
	camera.near = 0.25
	camera.far = 180.0
	add_child(camera)
	camera.current = true
	if _layout == "lineup":
		camera.fov = 38.0
		camera.position = Vector3(0.0, 23.0, 30.0)
		camera.look_at(Vector3(0.0, 1.5, 0.0), Vector3.UP)
	else:
		_update_camera(0.0)


func _update_camera(elapsed: float) -> void:
	var yaw: float = CAM_START_YAW + sin(elapsed * 0.16) * 0.15 * orbit_intensity
	var center := Vector3(0.0, 0.0, -0.6)
	camera.position = center + Vector3(sin(yaw) * CAM_RADIUS, CAM_HEIGHT, cos(yaw) * CAM_RADIUS)
	camera.look_at(CAM_TARGET + center, Vector3.UP)


func _build_ui() -> void:
	ui_layer = CanvasLayer.new()
	ui_layer.layer = 5
	add_child(ui_layer)
	var title := Label.new()
	title.text = "CRYPT & GRAVEYARD PROPS KIT"
	title.position = Vector2(38.0, 30.0)
	title.add_theme_font_size_override("font_size", 26)
	title.add_theme_color_override("font_color", Color(0.84, 0.9, 1.0, 0.94))
	title.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.8))
	title.add_theme_constant_override("shadow_offset_x", 2)
	title.add_theme_constant_override("shadow_offset_y", 2)
	ui_layer.add_child(title)
	var sub := Label.new()
	sub.text = "34 procedural props · pure GDScript · no imported meshes"
	sub.position = Vector2(40.0, 68.0)
	sub.add_theme_font_size_override("font_size", 18)
	sub.add_theme_color_override("font_color", Color(0.64, 0.7, 0.82, 0.92))
	ui_layer.add_child(sub)
	var help := Label.new()
	help.text = "Space: pause camera orbit     Esc: quit"
	help.position = Vector2(40.0, 842.0)
	help.add_theme_font_size_override("font_size", 15)
	help.add_theme_color_override("font_color", Color(0.55, 0.62, 0.76, 0.82))
	ui_layer.add_child(help)


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_SPACE:
			orbit = not orbit
		elif event.keycode == KEY_ESCAPE:
			get_tree().quit()


func _process(delta: float) -> void:
	_t += delta
	if orbit and _layout != "lineup":
		_update_camera(_t)
	if _shot_path != "" and not _done:
		_frame_count += 1
		if _frame_count >= _shot_frames:
			_done = true
			await RenderingServer.frame_post_draw
			var img := get_viewport().get_texture().get_image()
			img.save_png(_shot_path)
			print("screenshot saved: ", _shot_path)
			get_tree().quit()
