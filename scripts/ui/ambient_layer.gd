class_name AmbientLayer
extends Control
## Configurable firelight and smoke for an illustrated plate. Not tied to dialogue or blinks.


const _HEARTH := {
	"firelight": {
		"enabled": true,
		"position": Vector2(0.52, 0.48),
		"radius": 0.46,
		"core": 0.13,
		"opacity": 0.32,
		"speed": 0.7,
	},
	"smoke": [
		{
			"enabled": true,
			"position": Vector2(0.515, 0.43),
			"scale": 1.15,
			"opacity": 0.48,
			"speed": 0.8,
			"amount": 5,
			"rise": 18.0,
			"life": 8.0,
			"spread": 16.0,
			"drift": -0.08,
		},
		{
			"enabled": true,
			"position": Vector2(0.368, 0.158),
			"scale": 0.46,
			"opacity": 0.28,
			"speed": 0.75,
			"amount": 3,
			"rise": 12.0,
			"life": 4.6,
			"spread": 8.0,
			"drift": 0.05,
		},
	],
}

const _SCENES := {
	"hearth": _HEARTH,
}

static var _wisp: Texture2D

var _scene_id := ""
var _image_size := Vector2(1672, 941)
var _token := 0


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_preset(Control.PRESET_FULL_RECT)


func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED and _scene_id != "":
		_layout()


func scene_id() -> String:
	return _scene_id


func effect_token() -> int:
	return _token if _scene_id != "" else 0


func show_scene(id: String, image_size: Vector2) -> void:
	if id == _scene_id:
		if image_size.x > 1.0:
			_image_size = image_size
		_layout()
		return
	clear()
	if not _SCENES.has(id):
		return
	_scene_id = id
	if image_size.x > 1.0:
		_image_size = image_size
	var setup: Dictionary = _SCENES[id]
	var light: Dictionary = setup.get("firelight", {})
	if bool(light.get("enabled", false)):
		_add_firelight(light)
	for raw in setup.get("smoke", []):
		if typeof(raw) != TYPE_DICTIONARY:
			continue
		var smoke: Dictionary = raw
		if bool(smoke.get("enabled", false)):
			_add_smoke(smoke)
	if get_child_count() > 0:
		_token = get_child(0).get_instance_id()
	_layout()


func clear() -> void:
	_scene_id = ""
	_token = 0
	for child in get_children():
		if child is GPUParticles2D:
			(child as GPUParticles2D).emitting = false
		child.free()


func _add_firelight(spec: Dictionary) -> void:
	var rect := ColorRect.new()
	rect.name = "Firelight"
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rect.color = Color(1, 1, 1, 1)
	rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	var material := ShaderMaterial.new()
	material.shader = load("res://scripts/ui/ambient_firelight.gdshader")
	rect.material = material
	rect.set_meta("spec", spec)
	add_child(rect)


func _add_smoke(spec: Dictionary) -> void:
	var particles := GPUParticles2D.new()
	particles.name = "Smoke"
	particles.texture = _wisp_texture()
	particles.amount = maxi(1, int(spec.get("amount", 4)))
	particles.lifetime = float(spec.get("life", 6.0))
	particles.preprocess = particles.lifetime * 0.65
	particles.explosiveness = 0.0
	particles.randomness = 0.35
	particles.speed_scale = float(spec.get("speed", 1.0))
	particles.local_coords = true
	particles.visibility_rect = Rect2(-120, -260, 240, 300)
	var material := ParticleProcessMaterial.new()
	material.particle_flag_disable_z = true
	material.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
	material.emission_sphere_radius = 10.0 * float(spec.get("scale", 1.0))
	var drift := float(spec.get("drift", 0.0))
	material.direction = Vector3(drift, -1.0, 0.0)
	material.spread = float(spec.get("spread", 10.0))
	var rise := float(spec.get("rise", 14.0)) * float(spec.get("speed", 1.0))
	material.initial_velocity_min = rise * 0.75
	material.initial_velocity_max = rise * 1.25
	material.gravity = Vector3(drift * 4.0, -3.0, 0.0)
	material.angular_velocity_min = -6.0
	material.angular_velocity_max = 6.0
	var scale := float(spec.get("scale", 1.0))
	material.scale_min = 0.35 * scale
	material.scale_max = 0.85 * scale
	material.scale_curve = _curve_texture(0.7, 1.0, 0.8)
	var ink := Color(0.82, 0.8, 0.76, float(spec.get("opacity", 0.12)))
	material.color = ink
	material.alpha_curve = _curve_texture(0.0, 1.0, 0.0)
	particles.process_material = material
	particles.set_meta("spec", spec)
	add_child(particles)


func _layout() -> void:
	if size.x < 2.0 or size.y < 2.0:
		return
	for child in get_children():
		var spec: Variant = child.get_meta("spec", {})
		if typeof(spec) != TYPE_DICTIONARY:
			continue
		var image_uv: Vector2 = spec.get("position", Vector2(0.5, 0.5))
		var point := _covered_point(image_uv)
		if child is ColorRect:
			var material := (child as ColorRect).material as ShaderMaterial
			if material == null:
				continue
			material.set_shader_parameter("origin", Vector2(point.x / size.x, point.y / size.y))
			material.set_shader_parameter("stretch", size)
			material.set_shader_parameter("radius", float(spec.get("radius", 0.34)))
			material.set_shader_parameter("core", float(spec.get("core", 0.09)))
			material.set_shader_parameter("strength", float(spec.get("opacity", 0.045)))
			material.set_shader_parameter("speed", float(spec.get("speed", 0.42)))
		else:
			child.position = point


func _covered_point(image_uv: Vector2) -> Vector2:
	var scale := maxf(size.x / _image_size.x, size.y / _image_size.y)
	var shown := _image_size * scale
	var offset := (size - shown) * 0.5
	return offset + image_uv * shown


static func _wisp_texture() -> Texture2D:
	if _wisp != null:
		return _wisp
	var image := Image.create(64, 96, false, Image.FORMAT_RGBA8)
	for y in image.get_height():
		for x in image.get_width():
			var nx := (float(x) - 31.5) / 22.0
			var ny := (float(y) - 47.5) / 40.0
			var dist := sqrt(nx * nx + ny * ny)
			var alpha := clampf(1.0 - dist, 0.0, 1.0)
			alpha = alpha * alpha
			image.set_pixel(x, y, Color(1, 1, 1, alpha))
	_wisp = ImageTexture.create_from_image(image)
	return _wisp


static func _curve_texture(start: float, mid: float, finish: float) -> CurveTexture:
	var curve := Curve.new()
	curve.add_point(Vector2(0.0, start))
	curve.add_point(Vector2(0.22, mid))
	curve.add_point(Vector2(1.0, finish))
	var texture := CurveTexture.new()
	texture.curve = curve
	return texture
