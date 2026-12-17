class_name CryptProps
extends RefCounted
## Crypt & Graveyard Props Kit — procedural Godot 4 prop factory.
##
## Usage:
##   var shrine := CryptProps.make("tombstone1", 3)
##   add_child(shrine)
##   CryptProps.spawn(self, "walltorch", Vector3(0, 0, -3), PI)
##
## Every prop is built entirely from code (procedural meshes + procedural
## PBR textures shipped in assets/tex). No scenes, meshes, or animations need
## to be imported. `seed` changes the deterministic random variation.
## Use CryptProps.ids() to list the 34 asset ids and CryptProps.GROUPS to
## browse them by category.

const VERSION := "1.0.0"
const ALL_IDS: Array[String] = [
	"tombstone1", "tombstone2", "tombstone3", "tombstone4", "sarcophagus", "grave_cluster",
	"obelisk", "ruin_wall", "ruin_arch", "pillar1", "pillar2", "standing_stones", "fallen_log", "cairn",
	"torch", "walltorch", "campfire",
	"wall_drape", "wall_skull", "banner", "bones1", "bones2", "skull1", "rubble1", "rubble2",
	"mushroom1", "mushroom2", "waypoint",
	"crate1", "crate2", "barrel1", "barrel2", "chest1", "stash",
]

const GROUPS := {
	"graveyard": ["tombstone1", "tombstone2", "tombstone3", "tombstone4", "sarcophagus", "grave_cluster", "obelisk", "cairn"],
	"ruins": ["ruin_wall", "ruin_arch", "pillar1", "pillar2", "standing_stones", "fallen_log"],
	"light": ["torch", "walltorch", "campfire", "waypoint"],
	"dressing": ["wall_drape", "wall_skull", "banner", "bones1", "bones2", "skull1", "rubble1", "rubble2", "mushroom1", "mushroom2"],
	"containers": ["crate1", "crate2", "barrel1", "barrel2", "chest1", "stash"],
}

static var _cache: Dictionary = {}


## Return a new Node3D for `asset_id`. Unknown ids log an error and return null.
## Node origin is on the ground (y = 0); wall props face -Z into the wall.
static func make(asset_id: String, seed: int = 0) -> Node3D:
	if not ALL_IDS.has(asset_id):
		push_error("CryptProps: unknown asset id '%s'" % asset_id)
		return null
	var key := asset_id + "|" + str(seed)
	if _cache.has(key) and is_instance_valid(_cache[key]):
		return (_cache[key] as Node3D).duplicate()
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(asset_id) * 31 + seed * 7919 + 17
	var node := _build(asset_id, rng)
	if node == null:
		return null
	node.name = asset_id
	_cache[key] = node.duplicate()
	return node


## Build, position, rotate (Y radians) and add to `parent` in one call.
static func spawn(parent: Node, asset_id: String, pos: Vector3 = Vector3.ZERO, rot_y: float = 0.0, seed: int = 0, scale: float = 1.0) -> Node3D:
	var node := make(asset_id, seed)
	if node == null:
		return null
	node.position = pos
	node.rotation.y = rot_y
	node.scale = Vector3.ONE * scale
	parent.add_child(node)
	return node


## Flat list of all asset ids (copy).
static func ids() -> PackedStringArray:
	return PackedStringArray(ALL_IDS)


## Drop cached templates (call after changing textures or before unloading the addon).
static func clear_cache() -> void:
	_cache.clear()


static func _build(asset_id: String, rng: RandomNumberGenerator) -> Node3D:
	match asset_id:
		"tombstone1", "tombstone2", "tombstone3", "tombstone4":
			return _tombstone(rng)
		"sarcophagus":
			return _sarcophagus()
		"grave_cluster":
			return _grave_cluster(rng)
		"obelisk":
			return _obelisk(rng)
		"ruin_wall":
			return _ruin_wall(rng)
		"ruin_arch":
			return _ruin_arch(rng)
		"pillar1":
			return _pillar(rng, false)
		"pillar2":
			return _pillar(rng, true)
		"standing_stones":
			return _standing_stones(rng)
		"fallen_log":
			return _fallen_log(rng)
		"cairn":
			return _cairn(rng)
		"torch":
			return _torch(rng)
		"walltorch":
			return _walltorch(rng)
		"campfire":
			return _campfire(rng)
		"wall_drape":
			return _wall_drape(rng)
		"wall_skull":
			return _wall_skull(rng)
		"banner":
			return _banner(rng)
		"bones1", "bones2":
			return _bones(rng)
		"skull1":
			return _skull(rng)
		"rubble1", "rubble2":
			return _rubble(rng)
		"mushroom1", "mushroom2":
			return _mushrooms(rng)
		"waypoint":
			return _waypoint()
		"crate1", "crate2":
			return _crate(rng)
		"barrel1", "barrel2":
			return _barrel(rng)
		"chest1":
			return _chest(false)
		"stash":
			return _chest(true)
	return null


# ===========================================================================
# Recipes extracted from diablo2-reborn PropFactory (trimmed to crypt kit)
# ===========================================================================

static func _banner(rng: RandomNumberGenerator) -> Node3D:
	var root := Node3D.new()
	root.add_child(CryptMeshKit.cylinder(0.035, 0.045, 3.4, _wood(), Vector3(0, 1.7, 0), Vector3.ZERO, 7))
	root.add_child(CryptMeshKit.cylinder(0.05, 0.05, 1.9, _wood(), Vector3(0.95, 3.3, 0), Vector3(0, 0, 90), 7))
	root.add_child(CryptMeshKit.sphere(0.09, _gold(), Vector3(0, 3.45, 0)))
	var mat := _double(CryptMatLib.detail("cloth", Color(0.34, 0.07, 0.07), 0.9, 0.0, 2.0, 1.2))
	root.add_child(CryptMeshKit.quad(0.85, 2.0, mat, Vector3(0.95, 2.2, 0.0), Vector3(0, 0, 90)))
	root.add_child(CryptMeshKit.quad(0.85, 2.0, mat, Vector3(0.95, 2.2, 0.0), Vector3(0, 90, 90)))
	root.add_child(CryptMeshKit.sphere(0.14, _gold(), Vector3(0.95, 2.6, 0), Vector3.ZERO, Vector3(1, 1, 0.3)))
	root.rotation_degrees = Vector3(0, rng.randf_range(-30, 30), 0)
	return root

static func _barrel(rng: RandomNumberGenerator) -> Node3D:
	var root := Node3D.new()
	var w := _wood()
	var h := rng.randf_range(0.95, 1.15)
	root.add_child(CryptMeshKit.cylinder(0.4, 0.44, h * 0.55, w, Vector3(0, h * 0.275, 0), Vector3.ZERO, 14))
	root.add_child(CryptMeshKit.cylinder(0.44, 0.4, h * 0.45, w, Vector3(0, h * 0.775, 0), Vector3.ZERO, 14))
	# Inner body: keep both caps inside the outer segments (was exactly at y=0
	# and y=h, coplanar with the outer caps -> striped flicker on the barrel top).
	root.add_child(CryptMeshKit.cylinder(0.42, 0.42, h - 0.03, w, Vector3(0, h * 0.5 - 0.005, 0), Vector3.ZERO, 14))
	for y in [0.2, 0.8]:
		root.add_child(CryptMeshKit.torus(0.4, 0.445, _iron(), Vector3(0, h * y, 0)))
	root.add_child(CryptMeshKit.cylinder(0.36, 0.36, 0.04, _wood(), Vector3(0, h + 0.0, 0), Vector3.ZERO, 14))
	return root

static func _bones(rng: RandomNumberGenerator) -> Node3D:
	var root := Node3D.new()
	var bm := CryptMatLib.detail("bone", Color(0.86, 0.82, 0.72), 0.8, 0.0, 1.5)
	for k in 5:
		var a := rng.randf_range(0, TAU)
		var p := Vector3(rng.randf_range(-0.35, 0.35), 0.06 + k * 0.02, rng.randf_range(-0.35, 0.35))
		var d := Vector3(cos(a), rng.randf_range(-0.05, 0.12), sin(a)) * rng.randf_range(0.35, 0.55)
		root.add_child(CryptMeshKit.limb(p - d, p + d, 0.035, 0.035, bm, 6))
		root.add_child(CryptMeshKit.sphere(0.06, bm, p - d))
		root.add_child(CryptMeshKit.sphere(0.06, bm, p + d))
	root.add_child(CryptMeshKit.sphere(0.14, bm, Vector3(0.1, 0.14, 0.05), Vector3(0, 30, 0), Vector3(0.85, 1.0, 1.05)))
	return root

static func _cairn(rng: RandomNumberGenerator) -> Node3D:
	var root := Node3D.new()
	var sm := _rock_mat(Color(0.74, 0.72, 0.76))
	var y := 0.0
	for k in 5:
		var s := 1.25 - k * 0.2
		var mi := CryptMeshKit.rock(rng.randi(), Vector3(s, s * 0.55, s), sm, Vector3(rng.randf_range(-0.15, 0.15), y + s * 0.22, rng.randf_range(-0.1, 0.1)), rng.randf_range(0, 360))
		root.add_child(mi)
		y += s * 0.42
	var glow := CryptMatLib.glow(Color(1.0, 0.35, 0.15), 4.0)
	for k in 4:
		var a := k * 1.7
		root.add_child(CryptMeshKit.box(Vector3(0.12, 0.3, 0.06), glow, Vector3(cos(a) * 0.55, 0.45 + k * 0.22, sin(a) * 0.5), Vector3(0, rad_to_deg(a), 10)))
	CryptFx.add_light(root, Color(1.0, 0.35, 0.2), 1.6, 7.0, Vector3(0, 1.6, 0), 0.3)
	var ramp := CryptFx.gradient_ramp([Color(1, 0.4, 0.2, 0.0), Color(1, 0.4, 0.2, 0.8), Color(1.0, 0.2, 0.1, 0.0)], [0.0, 0.4, 1.0])
	var p := CryptFx.make_particles("p_ember.png", 12, 2.0, 0.3, 0.9, 0.08, 0.16, ramp, 40.0, Vector3(0, 0.5, 0), true, 0.4)
	p.position = Vector3(0, 1.2, 0)
	root.add_child(p)
	return root

static func _campfire(rng: RandomNumberGenerator) -> Node3D:
	var root := Node3D.new()
	var sm := _rock_mat(Color(0.7, 0.68, 0.66))
	for k in 8:
		var a := k * TAU / 8.0 + rng.randf_range(-0.15, 0.15)
		root.add_child(CryptMeshKit.rock(rng.randi(), Vector3(0.34, 0.26, 0.34), sm, Vector3(cos(a) * 0.72, 0.1, sin(a) * 0.72), rng.randf_range(0, 360)))
	var wm := CryptMatLib.pbr("bark", 1.4, Color(0.45, 0.33, 0.24), 0.95)
	for k in 4:
		var a2 := k * TAU / 4.0 + 0.4
		root.add_child(CryptMeshKit.limb(Vector3(cos(a2) * 0.5, 0.1, sin(a2) * 0.5), Vector3(-cos(a2) * 0.1, 0.32, -sin(a2) * 0.1), 0.07, 0.08, wm, 7))
	var fire := CryptFx.make_fire(1.0, true, 2.8, 10.0)
	fire.position = Vector3(0, 0.1, 0)
	root.add_child(fire)
	var smoke := CryptFx.make_smoke_column(0.8)
	smoke.position = Vector3(0, 1.0, 0)
	root.add_child(smoke)
	return root

static func _chest(gold: bool) -> Node3D:
	var root := Node3D.new()
	var w := _wood()
	var metal := _gold() if gold else _iron()
	var s := 1.35 if gold else 1.0
	root.scale = Vector3(s, s, s)
	# body
	root.add_child(CryptMeshKit.box(Vector3(1.1, 0.55, 0.7), w, Vector3(0, 0.3, 0)))
	for x in [-0.42, 0.0, 0.42]:
		root.add_child(CryptMeshKit.box(Vector3(0.08, 0.5, 0.73), metal, Vector3(x, 0.28, 0)))
	root.add_child(CryptMeshKit.box(Vector3(0.14, 0.18, 0.06), _gold(), Vector3(0, 0.42, 0.37)))
	# lid: separate pivot at the back top edge so it can be swung open
	var lid := Node3D.new()
	lid.name = "Lid"
	lid.position = Vector3(0, 0.58, -0.35)
	root.add_child(lid)
	lid.add_child(CryptMeshKit.cylinder(0.35, 0.35, 1.16, w, Vector3(0, 0.02, 0.35), Vector3(0, 0, 90), 14))
	for x2 in [-0.42, 0.0, 0.42]:
		lid.add_child(CryptMeshKit.box(Vector3(0.08, 0.07, 0.72), metal, Vector3(x2, 0.30, 0.35)))
		lid.add_child(CryptMeshKit.torus(0.36, 0.385, metal, Vector3(x2, 0.02, 0.35), Vector3(0, 0, 90), Vector3(1, 1, 1)))
	if gold:
		root.add_child(CryptMeshKit.torus(0.38, 0.46, _gold(), Vector3(0, 0.03, 0)))
		CryptFx.add_light(root, Color(1.0, 0.75, 0.35), 1.0, 5.0, Vector3(0, 1.0, 0), 0.15)
	return root

static func _collect_prop_mi(node: MeshInstance3D, base_xf: Transform3D, groups: Dictionary) -> void:
	var mat: Material = node.material_override
	var key: int = mat.get_instance_id()
	if not groups.has(key):
		groups[key] = {"mat": mat, "items": []}
	groups[key]["items"].append({"mi": node, "xf": base_xf})
	for ch in node.get_children():
		if ch is MeshInstance3D:
			_collect_prop_mi(ch, base_xf * (ch as MeshInstance3D).transform, groups)


## Merge every MeshInstance3D under root by material -> a handful of draw calls per tree.

static func _crate(rng: RandomNumberGenerator) -> Node3D:
	var root := Node3D.new()
	var w := _wood()
	var size := rng.randf_range(0.9, 1.15)
	root.add_child(CryptMeshKit.box(Vector3(size, size, size), w, Vector3(0, size * 0.5, 0), Vector3(0, rng.randf_range(-15, 15), 0)))
	for sx in [-1, 1]:
		for sz in [-1, 1]:
			root.add_child(CryptMeshKit.box(Vector3(0.06, size + 0.04, 0.06), _iron(), Vector3(sx * size * 0.45, size * 0.5, sz * size * 0.45)))
	# Lid sits above the iron corner braces' tops (size + 0.02), instead of
	# sharing their top plane (crate top flickered wood-vs-iron).
	root.add_child(CryptMeshKit.box(Vector3(size * 1.02, 0.08, size * 1.02), _wood(), Vector3(0, size + 0.02, 0)))
	return root

static func _double(mat: Material) -> Material:
	var m: StandardMaterial3D = mat.duplicate()
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	return m


static var _tree_templates: Dictionary = {}


static var _prop_templates: Dictionary = {}

static func _fallen_log(rng: RandomNumberGenerator) -> Node3D:
	var root := Node3D.new()
	var bark: Material = CryptMatLib.pbr("bark", 0.36, Color(0.72, 0.64, 0.56), 0.95, 0.0, 1.25, 0.0, true)
	var wood_m: Material = CryptMatLib.pbr("wood", 0.8, Color(0.62, 0.48, 0.32), 0.9)
	var moss_m: Material = CryptMatLib.detail("cloth", Color(0.3, 0.42, 0.22), 0.96, 0.0, 2.8, 1.6)
	var dark_m: Material = CryptMatLib.solid(Color(0.05, 0.035, 0.025), 0.85)
	var len1: float = rng.randf_range(1.5, 1.9)
	root.add_child(CryptMeshKit.sweep([Vector3(0, 0.3, -len1), Vector3(0.08, 0.34, -len1 * 0.4), Vector3(-0.05, 0.3, len1 * 0.35), Vector3(0.05, 0.26, len1)], [0.26, 0.33, 0.3, 0.24], bark, 12, true, Vector2(1.0, 0.85)))
	root.add_child(CryptMeshKit.cylinder(0.2, 0.23, 0.06, dark_m, Vector3(0.05, 0.26, len1 + 0.02), Vector3(90, 0, 0), 10))
	for k in 3:
		root.add_child(CryptMeshKit.cone(0.08, 0.42, wood_m, Vector3(0.05 + (float(k) - 1.0) * 0.14, 0.34, len1 + 0.2), Vector3(78 + rng.randf_range(-10.0, 10.0), 0, rng.randf_range(-20.0, 20.0)), 5))
	root.add_child(CryptMeshKit.cylinder(0.28, 0.36, 0.55, bark, Vector3(-0.5, 0.27, -len1 - 0.45), Vector3(0, 20, 4), 10))
	root.add_child(CryptMeshKit.cylinder(0.24, 0.26, 0.05, wood_m, Vector3(-0.5, 0.55, -len1 - 0.45), Vector3(4, 20, 0), 10))
	for _k in 4:
		var z: float = rng.randf_range(-len1 * 0.7, len1 * 0.7)
		root.add_child(CryptMeshKit.sphere(0.2, moss_m, Vector3(rng.randf_range(-0.06, 0.1), 0.57, z), Vector3.ZERO, Vector3(1.0, 0.28, 1.3)))
	for _k in 3:
		var z2: float = rng.randf_range(-len1, len1)
		var mx: float = 0.34 + rng.randf_range(0.0, 0.2)
		root.add_child(CryptMeshKit.cylinder(0.03, 0.04, 0.16, CryptMatLib.detail("bone", Color(0.85, 0.8, 0.7), 0.9, 0.0, 1.0), Vector3(mx, 0.08, z2), Vector3.ZERO, 6))
		root.add_child(CryptMeshKit.sphere(0.1, CryptMatLib.solid(Color(0.6, 0.16, 0.08), 0.6), Vector3(mx, 0.17, z2), Vector3.ZERO, Vector3(1.0, 0.55, 1.0)))
	_merge_prop(root)
	return root

static func _gold() -> StandardMaterial3D:
	return CryptMatLib.detail("gold", Color(0.86, 0.68, 0.3), 0.35, 0.85, 2.0)

static func _grave_cluster(rng: RandomNumberGenerator) -> Node3D:
	var root := Node3D.new()
	var stone: Material = CryptMatLib.pbr("stone_floor", 0.9, Color(0.62, 0.62, 0.66), 0.92, 0.0, 1.3)
	var soil: Material = CryptMatLib.pbr("dirt", 1.2, Color(0.4, 0.34, 0.28), 0.95, 0.0, 1.2)
	var iron := _iron()
	for k in 4:
		var a: float = float(k) * TAU / 4.0 + rng.randf_range(-0.3, 0.3)
		var r: float = rng.randf_range(0.75, 1.2)
		var px: float = cos(a) * r
		var pz: float = sin(a) * r * 0.8
		var yaw_deg: float = rng.randf_range(-20.0, 20.0)
		if k == 3:
			root.add_child(CryptMeshKit.box(Vector3(0.1, 1.5, 0.1), iron, Vector3(px, 0.77, pz), Vector3(0, yaw_deg, 0)))
			root.add_child(CryptMeshKit.box(Vector3(0.7, 0.1, 0.12), iron, Vector3(px, 1.15, pz + 0.02), Vector3(0, yaw_deg, 0)))
			root.add_child(CryptMeshKit.box(Vector3(0.56, 0.22, 0.56), soil, Vector3(px, 0.11, pz)))
		else:
			var hh: float = rng.randf_range(0.75, 1.1)
			root.add_child(CryptMeshKit.box(Vector3(0.52, hh, 0.16), stone, Vector3(px, hh * 0.5, pz), Vector3(rng.randf_range(-6.0, 6.0), yaw_deg, rng.randf_range(-5.0, 5.0))))
			root.add_child(CryptMeshKit.cylinder(0.26, 0.26, 0.18, stone, Vector3(px, hh, pz), Vector3(90, yaw_deg, 0), 12))
			root.add_child(CryptMeshKit.sphere(0.42, soil, Vector3(px + 0.3, 0.04, pz + 0.35), Vector3.ZERO, Vector3(1.0, 0.25, 1.3)))
	_merge_prop(root)
	return root

static func _iron() -> StandardMaterial3D:
	return CryptMatLib.detail("metal", Color(0.3, 0.32, 0.36), 0.5, 0.7, 2.0)

## Merge every MeshInstance3D under root by material -> a handful of draw calls per tree.
static func _merge_prop(root: Node3D) -> void:
	var groups: Dictionary = {}
	var tops: Array = []
	for ch in root.get_children():
		if ch is MeshInstance3D and (ch as MeshInstance3D).mesh != null and (ch as MeshInstance3D).material_override != null:
			tops.append(ch)
			_collect_prop_mi(ch, (ch as MeshInstance3D).transform, groups)
	if groups.is_empty():
		return
	for mat_id in groups.keys():
		var g: Dictionary = groups[mat_id]
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		var items: Array = g["items"]
		for it in items:
			var mi: MeshInstance3D = it["mi"]
			var xf: Transform3D = it["xf"]
			var mesh: Mesh = mi.mesh
			if mesh == null:
				continue
			for s in mesh.get_surface_count():
				st.append_from(mesh, s, xf)
		var am: ArrayMesh = st.commit()
		if am == null or am.get_surface_count() == 0:
			continue
		var out := MeshInstance3D.new()
		out.mesh = am
		out.material_override = g["mat"]
		root.add_child(out)
	for t in tops:
		root.remove_child(t)
		t.free()

static func _mushrooms(rng: RandomNumberGenerator) -> Node3D:
	var root := Node3D.new()
	var placed: Array = []
	for k in 3:
		var x := 0.0; var z := 0.0
		for _try in 10:
			x = rng.randf_range(-0.3, 0.3); z = rng.randf_range(-0.3, 0.3)
			var clear := true
			for q in placed:
				if Vector2(x - q.x, z - q.y).length() < 0.3:
					clear = false; break
			if clear: break
		placed.append(Vector2(x, z))
		var h := rng.randf_range(0.18, 0.36)
		root.add_child(CryptMeshKit.cylinder(0.035, 0.05, h, CryptMatLib.detail("bone", Color(0.85, 0.8, 0.7), 0.9, 0.0, 1.0), Vector3(x, h * 0.5, z), Vector3.ZERO, 7))
		var cap_col := Color(0.6, 0.14, 0.08) if k != 1 else Color(0.35, 0.25, 0.55)
		root.add_child(CryptMeshKit.sphere(0.14, CryptMatLib.solid(cap_col, 0.5, 0.0, 0.15), Vector3(x, h + 0.02, z), Vector3.ZERO, Vector3(1.0, 0.6, 1.0)))
	return root

static func _obelisk(_rng: RandomNumberGenerator) -> Node3D:
	var root := Node3D.new()
	var stone: Material = CryptMatLib.pbr("brick_sand", 0.55, Color(0.92, 0.84, 0.7), 0.92, 0.0, 1.4)
	var stone_d: Material = CryptMatLib.pbr("brick_sand", 0.8, Color(0.74, 0.64, 0.48), 0.94, 0.0, 1.2)
	var rune_m: Material = CryptMatLib.glow(Color(1.0, 0.72, 0.3), 1.8)
	root.add_child(CryptMeshKit.box(Vector3(1.1, 0.24, 1.1), stone_d, Vector3(0, 0.12, 0)))
	root.add_child(CryptMeshKit.box(Vector3(0.86, 0.24, 0.86), stone, Vector3(0, 0.36, 0)))
	root.add_child(CryptMeshKit.loft([{"y": 0.46, "rx": 0.34, "rz": 0.34}, {"y": 1.6, "rx": 0.27, "rz": 0.27}, {"y": 2.8, "rx": 0.2, "rz": 0.2}, {"y": 3.0, "rx": 0.13, "rz": 0.13}], stone, Vector3.ZERO, Vector3.ZERO, 4, true, true, 1.0, 1.0))
	root.add_child(CryptMeshKit.cone(0.16, 0.34, stone_d, Vector3(0, 3.15, 0), Vector3.ZERO, 4))
	for k in 3:
		root.add_child(CryptMeshKit.box(Vector3(0.06, 0.3, 0.03), rune_m, Vector3(0, 0.85 + k * 0.6, 0.31 - k * 0.025)))
	CryptFx.add_light(root, Color(1.0, 0.7, 0.35), 0.6, 4.0, Vector3(0, 1.7, 0.3), 0.2)
	_merge_prop(root)
	return root

static func _pillar(rng: RandomNumberGenerator, broken: bool) -> Node3D:
	var root := Node3D.new()
	var sm := _stone(Color(0.84, 0.85, 0.9))
	root.add_child(CryptMeshKit.box(Vector3(1.0, 0.3, 1.0), sm, Vector3(0, 0.15, 0)))
	var h := 1.5 if broken else 3.4
	root.add_child(CryptMeshKit.cylinder(0.33, 0.38, h, sm, Vector3(0, 0.3 + h * 0.5, 0), Vector3.ZERO, 16))
	if not broken:
		root.add_child(CryptMeshKit.box(Vector3(0.95, 0.26, 0.95), sm, Vector3(0, 0.3 + h + 0.13, 0)))
		root.add_child(CryptMeshKit.torus(0.34, 0.46, sm, Vector3(0, 0.3 + h + 0.28, 0)))
		var top := CryptMeshKit.capsule(0.44, 1.9, sm, Vector3(0, 0.3 + h + 1.1, 0))
		root.add_child(top)
	else:
		root.add_child(CryptMeshKit.cylinder(0.2, 0.33, 0.4, sm, Vector3(0.05, 0.3 + h + 0.18, 0.02), Vector3(15, 0, 25), 8))
	root.rotation_degrees = Vector3(0, rng.randf_range(0, 360), 0)
	return root

static func _rock_mat(tint: Color = Color(0.82, 0.82, 0.84)) -> StandardMaterial3D:
	return CryptMatLib.pbr("rock", 0.42, tint, 0.92, 0.0, 1.5)

static func _rubble(rng: RandomNumberGenerator) -> Node3D:
	var root := Node3D.new()
	var sm := _stone(Color(0.78, 0.79, 0.84))
	for _k in 5:
		var s := rng.randf_range(0.2, 0.55)
		root.add_child(CryptMeshKit.box(Vector3(s, s * 0.6, s * 0.8), sm, Vector3(rng.randf_range(-0.8, 0.8), s * 0.25, rng.randf_range(-0.6, 0.6)), Vector3(rng.randf_range(-30, 30), rng.randf_range(0, 360), rng.randf_range(-30, 30))))
	return root

static func _ruin_arch(rng: RandomNumberGenerator) -> Node3D:
	var root := Node3D.new()
	var stone: Material = CryptMatLib.pbr("brick_crypt", 0.6, Color(0.72, 0.7, 0.68), 0.93, 0.0, 1.4)
	var stone_l: Material = CryptMatLib.pbr("stone_floor", 0.6, Color(0.66, 0.64, 0.6), 0.9, 0.0, 1.2)
	for sx in [-1, 1]:
		root.add_child(CryptMeshKit.box(Vector3(0.52, 2.7, 0.6), stone, Vector3(sx * 1.05, 1.36, 0)))
		root.add_child(CryptMeshKit.box(Vector3(0.68, 0.22, 0.74), stone_l, Vector3(sx * 1.05, 0.11, 0)))
		root.add_child(CryptMeshKit.box(Vector3(0.64, 0.2, 0.7), stone_l, Vector3(sx * 1.05, 2.78, 0)))
	root.add_child(CryptMeshKit.box(Vector3(1.1, 0.34, 0.56), stone, Vector3(-0.42, 3.0, 0), Vector3(0, 0, -22)))
	root.add_child(CryptMeshKit.box(Vector3(1.1, 0.34, 0.58), stone, Vector3(0.42, 3.0, 0), Vector3(0, 0, 22)))
	root.add_child(CryptMeshKit.box(Vector3(0.5, 0.46, 0.60), stone_l, Vector3(0, 3.2, 0)))
	if rng.randf() < 0.7:
		root.add_child(CryptMeshKit.box(Vector3(0.7, 0.34, 0.5), stone, Vector3(1.5, 0.17, 0.35), Vector3(0, 20, 8)))
		root.add_child(CryptMeshKit.rock(rng.randi(), Vector3(0.42, 0.32, 0.46), stone_l, Vector3(-1.45, 0.16, 0.35)))
	_merge_prop(root)
	return root

# ===========================================================================
# ENVIRONMENT VIGNETTES & WALL DECOR
# ===========================================================================
static func _ruin_wall(rng: RandomNumberGenerator) -> Node3D:
	var root := Node3D.new()
	var stone: Material = CryptMatLib.pbr("brick_crypt", 0.6, Color(0.74, 0.72, 0.7), 0.93, 0.0, 1.4)
	var stone_l: Material = CryptMatLib.pbr("stone_floor", 0.6, Color(0.68, 0.66, 0.62), 0.9, 0.0, 1.2)
	var moss_m: Material = CryptMatLib.detail("cloth", Color(0.3, 0.4, 0.24), 0.96, 0.0, 2.6, 1.6)
	var hs: Array = [1.9, 1.35, 0.7, 1.55]
	for k in 4:
		var x: float = -1.3 + float(k) * 0.86
		var hh: float = float(hs[k]) * rng.randf_range(0.9, 1.1)
		root.add_child(CryptMeshKit.box(Vector3(0.8, hh, 0.52), stone, Vector3(x, hh * 0.5, rng.randf_range(-0.06, 0.06)), Vector3(rng.randf_range(-3.0, 3.0), rng.randf_range(-6.0, 6.0), 0)))
		root.add_child(CryptMeshKit.box(Vector3(0.86, 0.14, 0.58), stone_l, Vector3(x, hh + 0.02, 0), Vector3(rng.randf_range(-6.0, 6.0), 0, rng.randf_range(-8.0, 8.0))))
		if k % 2 == 0:
			root.add_child(CryptMeshKit.sphere(0.24, moss_m, Vector3(x + 0.1, hh + 0.12, 0.05), Vector3.ZERO, Vector3(1.2, 0.3, 0.8)))
	root.add_child(CryptMeshKit.rock(rng.randi(), Vector3(0.5, 0.4, 0.55), stone_l, Vector3(1.25, 0.2, 0.5)))
	root.add_child(CryptMeshKit.rock(rng.randi(), Vector3(0.35, 0.3, 0.4), stone_l, Vector3(-1.5, 0.15, 0.45)))
	root.add_child(CryptMeshKit.rock(rng.randi(), Vector3(0.28, 0.22, 0.3), stone_l, Vector3(0.2, 0.1, 0.55)))
	_merge_prop(root)
	return root

static func _sarcophagus() -> Node3D:
	var root := Node3D.new()
	var sm := _stone(Color(0.82, 0.8, 0.82))
	root.add_child(CryptMeshKit.box(Vector3(2.3, 0.85, 1.05), sm, Vector3(0, 0.45, 0)))
	root.add_child(CryptMeshKit.box(Vector3(2.5, 0.16, 1.22), sm, Vector3(0, 0.96, 0)))
	root.add_child(CryptMeshKit.box(Vector3(0.5, 0.12, 1.26), _gold(), Vector3(0, 1.0, 0)))
	root.add_child(CryptMeshKit.box(Vector3(0.9, 0.18, 0.4), _stone(Color(0.92, 0.9, 0.88)), Vector3(0, 1.12, 0)))
	root.add_child(CryptMeshKit.sphere(0.2, _stone(Color(0.92, 0.9, 0.88)), Vector3(0.82, 1.12, 0), Vector3.ZERO, Vector3(1.0, 0.9, 0.8)))
	return root

static func _skull(_rng: RandomNumberGenerator) -> Node3D:
	var root := Node3D.new()
	var bm := CryptMatLib.detail("bone", Color(0.86, 0.82, 0.72), 0.8, 0.0, 1.5)
	root.add_child(CryptMeshKit.sphere(0.17, bm, Vector3(0, 0.17, 0), Vector3.ZERO, Vector3(0.95, 1.0, 1.05)))
	root.add_child(CryptMeshKit.box(Vector3(0.15, 0.1, 0.14), bm, Vector3(0, 0.05, 0.06)))
	var dark := CryptMatLib.solid(Color(0.02, 0.015, 0.015), 1.0)
	root.add_child(CryptMeshKit.sphere(0.045, dark, Vector3(-0.06, 0.17, 0.14)))
	root.add_child(CryptMeshKit.sphere(0.045, dark, Vector3(0.06, 0.17, 0.14)))
	return root

static func _standing_stones(rng: RandomNumberGenerator) -> Node3D:
	var root := Node3D.new()
	var rock_m: Material = CryptMatLib.pbr("brick_crypt", 0.7, Color(0.62, 0.64, 0.68), 0.94, 0.0, 1.5)
	var rune_m: Material = CryptMatLib.glow(Color(0.5, 0.85, 1.0), 1.6)
	var n: int = 5
	for k in n:
		var a: float = float(k) * TAU / float(n) + rng.randf_range(-0.15, 0.15)
		var rr: float = 1.15
		var hh: float = rng.randf_range(1.4, 2.1)
		var px: float = cos(a) * rr
		var pz: float = sin(a) * rr
		root.add_child(CryptMeshKit.box(Vector3(0.62, hh, 0.42), rock_m, Vector3(px, hh * 0.5, pz), Vector3(rng.randf_range(-5.0, 5.0), -rad_to_deg(a) + 90.0, rng.randf_range(-4.0, 4.0))))
		root.add_child(CryptMeshKit.box(Vector3(0.68, 0.16, 0.5), rock_m, Vector3(px, hh + 0.04, pz), Vector3(0, -rad_to_deg(a) + 90.0, 0)))
		root.add_child(CryptMeshKit.box(Vector3(0.1, 0.5, 0.04), rune_m, Vector3(px * 0.86, hh * 0.55, pz * 0.86), Vector3(0, -rad_to_deg(a) + 90.0, 0)))
	root.add_child(CryptMeshKit.cylinder(0.62, 0.72, 0.22, rock_m, Vector3(0, 0.11, 0), Vector3.ZERO, 12))
	root.add_child(CryptMeshKit.cylinder(0.16, 0.2, 0.24, CryptMatLib.solid(Color(1.0, 0.5, 0.2), 0.5, 0.0, 1.8), Vector3(0, 0.34, 0), Vector3.ZERO, 10))
	CryptFx.add_light(root, Color(0.55, 0.8, 1.0), 0.8, 4.5, Vector3(0, 1.0, 0), 0.2)
	_merge_prop(root)
	return root

static func _stone(tint: Color = Color(0.85, 0.86, 0.9)) -> StandardMaterial3D:
	return CryptMatLib.pbr("stone_floor", 0.42, tint, 0.9, 0.0, 1.3)

static func _tombstone(rng: RandomNumberGenerator) -> Node3D:
	var root := Node3D.new()
	var sm := CryptMatLib.pbr("rock", 0.8, Color(0.78, 0.8, 0.86), 0.9, 0.0, 1.2)
	var tilt := Vector3(rng.randf_range(-6, 6), rng.randf_range(0, 360), rng.randf_range(-8, 8))
	var pv := Node3D.new()
	pv.rotation_degrees = tilt
	root.add_child(pv)
	pv.add_child(CryptMeshKit.box(Vector3(0.95, 1.25, 0.22), sm, Vector3(0, 0.65, 0)))
	pv.add_child(CryptMeshKit.cylinder(0.475, 0.475, 0.24, sm, Vector3(0, 1.27, 0), Vector3(90, 0, 0), 16))
	pv.add_child(CryptMeshKit.box(Vector3(0.5, 0.08, 0.24), CryptMatLib.solid(Color(0.25, 0.25, 0.28), 0.9), Vector3(0, 0.95, 0.017)))
	pv.add_child(CryptMeshKit.box(Vector3(0.08, 0.5, 0.24), CryptMatLib.solid(Color(0.25, 0.25, 0.28), 0.9), Vector3(0, 0.95, 0.023)))
	root.add_child(CryptMeshKit.rock(rng.randi(), Vector3(1.25, 0.22, 0.6), _rock_mat(Color(0.7, 0.7, 0.72)), Vector3(0, 0.02, 0)))
	return root

static func _torch(_rng: RandomNumberGenerator) -> Node3D:
	var root := Node3D.new()
	root.add_child(CryptMeshKit.cylinder(0.045, 0.065, 1.7, _wood(), Vector3(0, 0.85, 0), Vector3.ZERO, 8))
	root.add_child(CryptMeshKit.cylinder(0.17, 0.1, 0.22, _iron(), Vector3(0, 1.78, 0), Vector3.ZERO, 10))
	root.add_child(CryptMeshKit.torus(0.15, 0.19, _iron(), Vector3(0, 1.88, 0)))
	var fire := CryptFx.make_fire(0.42, true, 2.0, 8.0, false)
	fire.position = Vector3(0, 1.82, 0)
	root.add_child(fire)
	return root

static func _wall_drape(rng: RandomNumberGenerator) -> Node3D:
	var root := Node3D.new()
	var cloth: Material = CryptMatLib.detail("cloth", Color(0.34, 0.1, 0.1), 0.94, 0.0, 2.4, 1.4)
	var cloth2: Material = CryptMatLib.detail("cloth", Color(0.4, 0.34, 0.24), 0.94, 0.0, 2.4, 1.4)
	var iron := _iron()
	root.add_child(CryptMeshKit.box(Vector3(1.24, 0.08, 0.08), iron, Vector3(0, 2.32, -0.1)))
	for sx in [-1, 1]:
		root.add_child(CryptMeshKit.box(Vector3(0.1, 0.16, 0.18), iron, Vector3(sx * 0.58, 2.32, -0.17)))
	for k in 3:
		var x: float = -0.38 + float(k) * 0.38
		var hh: float = rng.randf_range(1.0, 1.34)
		root.add_child(CryptMeshKit.box(Vector3(0.34, hh, 0.035), cloth if k != 1 else cloth2, Vector3(x, 2.26 - hh * 0.5, -0.06 + rng.randf_range(-0.01, 0.01)), Vector3(rng.randf_range(-2.0, 2.0), 0, rng.randf_range(-3.0, 3.0))))
	root.add_child(CryptMeshKit.box(Vector3(0.9, 0.09, 0.04), cloth2, Vector3(0, 1.92, -0.03)))
	root.add_child(CryptMeshKit.box(Vector3(0.09, 0.62, 0.05), cloth2, Vector3(0, 1.92, -0.03)))
	_merge_prop(root)
	return root

static func _wall_skull(_rng: RandomNumberGenerator) -> Node3D:
	var root := Node3D.new()
	var iron := _iron()
	var bone: Material = CryptMatLib.detail("bone", Color(0.82, 0.78, 0.68), 0.6, 0.0, 2.0, 1.1)
	var dark: Material = CryptMatLib.solid(Color(0.03, 0.025, 0.02), 0.7)
	root.add_child(CryptMeshKit.box(Vector3(0.4, 0.5, 0.06), iron, Vector3(0, 1.92, -0.14)))
	root.add_child(CryptMeshKit.box(Vector3(0.1, 0.24, 0.2), iron, Vector3(0, 1.86, 0.0)))
	root.add_child(CryptMeshKit.sphere(0.17, bone, Vector3(0, 2.0, 0.12), Vector3.ZERO, Vector3(0.92, 1.05, 0.95)))
	root.add_child(CryptMeshKit.box(Vector3(0.16, 0.1, 0.12), bone, Vector3(0, 1.86, 0.17)))
	for sx in [-1, 1]:
		root.add_child(CryptMeshKit.sphere(0.045, dark, Vector3(sx * 0.065, 2.02, 0.26), Vector3.ZERO, Vector3(1.0, 1.1, 0.7)))
		root.add_child(CryptMeshKit.cone(0.05, 0.26, bone, Vector3(sx * 0.15, 2.18, 0.08), Vector3(0, 0, sx * -55.0), 6))
	root.add_child(CryptMeshKit.sphere(0.022, dark, Vector3(0, 1.95, 0.275)))
	_merge_prop(root)
	return root

static func _walltorch(_rng: RandomNumberGenerator) -> Node3D:
	var root := Node3D.new()
	var iron := _iron()
	# back plate on the wall (local -Z points into the wall)
	root.add_child(CryptMeshKit.box(Vector3(0.24, 0.40, 0.06), iron, Vector3(0, 2.02, -0.15)))
	root.add_child(CryptMeshKit.box(Vector3(0.3, 0.08, 0.08), iron, Vector3(0, 2.2, -0.13)))
	root.add_child(CryptMeshKit.box(Vector3(0.3, 0.08, 0.08), iron, Vector3(0, 1.84, -0.13)))
	# bracket arm
	root.add_child(CryptMeshKit.sweep([Vector3(0, 1.86, -0.13), Vector3(0, 1.98, 0.02), Vector3(0, 2.2, 0.2)], [0.035, 0.032, 0.028], iron, 7, true))
	# torch handle + bowl
	root.add_child(CryptMeshKit.cylinder(0.042, 0.05, 0.55, _wood(), Vector3(0, 2.28, 0.26), Vector3(-18, 0, 0), 8))
	root.add_child(CryptMeshKit.cylinder(0.15, 0.09, 0.2, iron, Vector3(0, 2.55, 0.34), Vector3(-18, 0, 0), 10))
	root.add_child(CryptMeshKit.torus(0.13, 0.17, iron, Vector3(0, 2.65, 0.37), Vector3(72, 0, 0)))
	var fire := CryptFx.make_fire(0.42, true, 2.4, 9.0, false)
	fire.position = Vector3(0, 2.62, 0.38)
	root.add_child(fire)
	return root

static func _waypoint() -> Node3D:
	var root := Node3D.new()
	var sm := _stone(Color(0.7, 0.74, 0.86))
	root.add_child(CryptMeshKit.cylinder(2.3, 2.5, 0.16, sm, Vector3(0, 0.08, 0), Vector3.ZERO, 24))
	root.add_child(CryptMeshKit.cylinder(1.85, 1.85, 0.06, CryptMatLib.pbr("stone_floor", 0.7, Color(0.5, 0.58, 0.8)), Vector3(0, 0.19, 0), Vector3.ZERO, 24))
	var glow := CryptMatLib.glow(Color(0.35, 0.65, 1.0), 3.5)
	root.add_child(CryptMeshKit.torus(1.55, 1.66, glow, Vector3(0, 0.25, 0)))
	root.add_child(CryptMeshKit.torus(0.85, 0.93, glow, Vector3(0, 0.25, 0)))
	for k in 4:
		var a := k * TAU / 4.0 + 0.78
		var p := Vector3(cos(a) * 2.1, 0, sin(a) * 2.1)
		root.add_child(CryptMeshKit.cylinder(0.14, 0.2, 1.0, sm, p + Vector3(0, 0.52, 0), Vector3.ZERO, 8))
		root.add_child(CryptMeshKit.sphere(0.11, glow, p + Vector3(0, 1.08, 0)))
	CryptFx.add_light(root, Color(0.4, 0.65, 1.0), 1.2, 8.0, Vector3(0, 1.2, 0), 0.2)
	var beam_m := CryptMatLib.additive(Color(0.25, 0.5, 1.0, 0.5), 0.9)
	var beam := CryptMeshKit.cylinder(0.35, 0.8, 5.0, beam_m, Vector3(0, 2.7, 0), Vector3.ZERO, 16)
	beam.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(beam)
	var ramp := CryptFx.gradient_ramp([Color(0.4, 0.7, 1.0, 0.0), Color(0.45, 0.75, 1.0, 0.8), Color(0.3, 0.5, 1.0, 0.0)], [0.0, 0.4, 1.0])
	var p2 := CryptFx.make_particles("p_glow_blue.png", 24, 2.6, 0.4, 1.4, 0.08, 0.2, ramp, 35.0, Vector3(0, 1.0, 0), true, 1.2)
	p2.position = Vector3(0, 0.4, 0)
	root.add_child(p2)
	return root

static func _wood() -> StandardMaterial3D:
	return CryptMatLib.pbr("wood", 0.55, Color(0.92, 0.86, 0.8), 0.86)
