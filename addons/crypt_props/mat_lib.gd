class_name CryptMatLib
extends RefCounted
## Trimmed material factory used by CryptProps. All textures are loaded from
## res://addons/crypt_props/assets/tex/.

const TEX_DIR := "res://addons/crypt_props/assets/tex/"
static var _tex_cache: Dictionary = {}
static var _mat_cache: Dictionary = {}


static func tex(path: String) -> Texture2D:
	if _tex_cache.has(path):
		return _tex_cache[path]
	var full := TEX_DIR + path
	var t: Texture2D = null
	if ResourceLoader.exists(full):
		t = load(full)
	_tex_cache[path] = t
	return t

static func pbr(name: String, uv_scale: float = 0.5, tint: Color = Color.WHITE, rough: float = 0.9, metallic: float = 0.0,
		normal_scale: float = 1.0, emission_energy: float = 0.0, triplanar: bool = false) -> StandardMaterial3D:
	var key := "pbr|%s|%.2f|%s|%.2f|%.2f|%.2f|%.2f|%s" % [name, uv_scale, tint.to_html(), rough, metallic, normal_scale, emission_energy, str(triplanar)]
	if _mat_cache.has(key):
		return _mat_cache[key]
	var m := StandardMaterial3D.new()
	m.albedo_texture = tex(name + "_albedo.png")
	m.albedo_color = tint
	m.normal_enabled = true
	m.normal_texture = tex(name + "_normal.png")
	m.normal_scale = normal_scale
	m.roughness = rough
	m.metallic = metallic
	m.metallic_specular = 0.45
	m.uv1_scale = Vector3(uv_scale, uv_scale, uv_scale)
	if triplanar:
		m.uv1_triplanar = true
		m.uv1_world_triplanar = true
	if emission_energy > 0.0:
		var et := tex(name + "_emit.png")
		m.emission_enabled = true
		m.emission = Color.WHITE
		m.emission_energy_multiplier = emission_energy
		if et != null:
			m.emission_texture = et
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	_mat_cache[key] = m
	return m

static func detail(kind: String, color: Color, rough: float = 0.85, metallic: float = 0.0, uv_scale: float = 1.0, normal_scale: float = 1.0, emission_energy: float = 0.0) -> StandardMaterial3D:
	var key := "detail|%s|%s|%.2f|%.2f|%.2f|%.2f|%.2f" % [kind, color.to_html(), rough, metallic, uv_scale, normal_scale, emission_energy]
	if _mat_cache.has(key):
		return _mat_cache[key]
	var m := pbr("mat_" + kind, uv_scale, color, rough, metallic, normal_scale, emission_energy)
	_mat_cache[key] = m
	return m

static func solid(color: Color, rough: float = 0.8, metallic: float = 0.0, emission_energy: float = 0.0) -> StandardMaterial3D:
	var key := "solid|%s|%.2f|%.2f|%.2f" % [color.to_html(), rough, metallic, emission_energy]
	if _mat_cache.has(key):
		return _mat_cache[key]
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = rough
	m.metallic = metallic
	if emission_energy > 0.0:
		m.emission_enabled = true
		m.emission = Color(color.r, color.g, color.b)
		m.emission_energy_multiplier = emission_energy
	_mat_cache[key] = m
	return m

static func glow(color: Color, energy: float = 3.0) -> StandardMaterial3D:
	var key := "glow|%s|%.2f" % [color.to_html(), energy]
	if _mat_cache.has(key):
		return _mat_cache[key]
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(color.r, color.g, color.b)
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.emission_enabled = true
	m.emission = color
	m.emission_energy_multiplier = energy
	_mat_cache[key] = m
	return m

static func additive(color: Color, energy: float = 2.0, tex_name: String = "") -> StandardMaterial3D:
	var key := "add|%s|%.2f|%s" % [color.to_html(), energy, tex_name]
	if _mat_cache.has(key):
		return _mat_cache[key]
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	m.albedo_color = Color(color.r * energy, color.g * energy, color.b * energy, color.a)
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	if tex_name != "":
		m.albedo_texture = tex(tex_name)
	m.no_depth_test = false
	m.vertex_color_use_as_albedo = true
	_mat_cache[key] = m
	return m


static var _foliage_shader: Shader = null

static func particle(tex_name: String, color: Color = Color.WHITE, additive_blend: bool = true, unshaded: bool = true) -> StandardMaterial3D:
	var key := "particle|%s|%s|%s|%s" % [tex_name, color.to_html(), str(additive_blend), str(unshaded)]
	if _mat_cache.has(key):
		return _mat_cache[key]
	var m := StandardMaterial3D.new()
	m.albedo_texture = tex(tex_name)
	m.albedo_color = color
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	if additive_blend:
		m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	if unshaded:
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	m.billboard_keep_scale = true
	m.vertex_color_use_as_albedo = true
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_mat_cache[key] = m
	return m