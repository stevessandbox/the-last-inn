class_name OpeningArt
extends Control
## Full-screen plates for the snowstorm. Fades use TIMING. The pictures wait for the player.


const TIMING := {
	"crossfade": 2.6,
	"hold_blizzard": 2.0,
	"hold_fall": 1.4,
	"vignette": 3.6,
	"vignette_amount": 0.72,
	"hold_eyes": 2.0,
	"fade_black": 2.2,
	"wake": 2.4,
	"eyelid": 2.6,
	"eyelid_closed": 0.0,
	"eyelid_open": 1.0,
	"blur_closed": 1.0,
	"blur_open": 0.0,
	"drift_hold": 1.6,
	"drift_close": 4.4,
	"blink_close": 0.32,
	"blink_open": 0.42,
}

const _FIRE_BEATS: PackedStringArray = [
	"day1_hands", "day1_tell", "day1_horses", "day1_bargain", "day1_stay",
]

const _PATHS := {
	"blizzard": "res://assets/images/protagonist_lost_in_the_cold.png",
	"fall": "res://assets/images/protagonist_falls.png",
	"eyes": "res://assets/images/protagonist_sees_eyes.png",
	"hold": "res://assets/images/seren_hand_choice_stay.png",
	"apart": "res://assets/images/seren_hand_choice_pull_away.png",
}

var _front: TextureRect
var _back: TextureRect
var _ambient: Control
var _vignette: ColorRect
var _eyelid: ColorRect
var _black: ColorRect
var _tween: Tween
var _blink_tween: Tween
var _vignette_tween: Tween
var _focus_shader: Shader
var _cache: Dictionary = {}
var _bound := false
var _covering := false
var _cover_swapped := false
var _drifts := 0
var _swaps := 0


func _ready() -> void:
	name = "OpeningArt"
	clip_contents = true
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_back = _plate()
	_front = _plate()
	add_child(_back)
	add_child(_front)
	var ambient_script: Script = load("res://scripts/ui/ambient_layer.gd")
	_ambient = ambient_script.new()
	_ambient.set_anchors_preset(Control.PRESET_FULL_RECT)
	_ambient.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_ambient)
	_vignette = ColorRect.new()
	_vignette.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_vignette.set_anchors_preset(Control.PRESET_FULL_RECT)
	_vignette.color = Color.WHITE
	var shader := load("res://scripts/ui/opening_vignette.gdshader") as Shader
	var material := ShaderMaterial.new()
	material.shader = shader
	_vignette.material = material
	add_child(_vignette)
	_eyelid = ColorRect.new()
	_eyelid.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_eyelid.set_anchors_preset(Control.PRESET_FULL_RECT)
	_eyelid.color = Color(0.0, 0.0, 0.0, 1.0)
	var lid_shader := load("res://scripts/ui/opening_eyelid.gdshader") as Shader
	var lid_material := ShaderMaterial.new()
	lid_material.shader = lid_shader
	_eyelid.material = lid_material
	_eyelid.visible = false
	add_child(_eyelid)
	_focus_shader = load("res://scripts/ui/opening_focus.gdshader")
	_black = ColorRect.new()
	_black.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_black.set_anchors_preset(Control.PRESET_FULL_RECT)
	_black.color = Color(0.01, 0.012, 0.016, 1.0)
	_black.modulate.a = 0.0
	add_child(_black)
	_set_progress(0.0)


func present(opening: bool, beat: String) -> void:
	if not opening:
		if _bound or GameManager.art_shot != "":
			_hide_plates()
		_bound = false
		return
	if GameManager.art_restore or not _bound:
		GameManager.art_restore = false
		_bound = true
		_apply_saved()
		return
	if not _inside_cinematic(beat) and GameManager.art_shot != "":
		_hide_plates()


func begin_fall() -> void:
	if GameManager.art_busy or GameManager.art_shot != "blizzard":
		return
	GameManager.art_busy = true
	GameManager.art_shot = "fall"
	var tw := _motion()
	_prepare_fade("fall")
	tw.tween_property(_front, "modulate:a", 1.0, float(TIMING["crossfade"]))
	tw.parallel().tween_property(_back, "modulate:a", 0.0, float(TIMING["crossfade"]))
	tw.tween_interval(float(TIMING["hold_fall"]))
	tw.tween_callback(_unlock_fall)


func open_eyes() -> void:
	if GameManager.art_busy or GameManager.art_shot != "wake":
		return
	GameManager.art_busy = true
	GameManager.art_shot = "wake_open"
	var tw := _motion()
	tw.tween_method(_set_lid, float(TIMING["eyelid_closed"]), float(TIMING["eyelid_open"]), float(TIMING["eyelid"]))
	tw.parallel().tween_method(_set_blur, float(TIMING["blur_closed"]), float(TIMING["blur_open"]), float(TIMING["eyelid"]))
	tw.tween_callback(_unlock)


func begin_drift() -> void:
	if _covering or GameManager.art_busy:
		return
	if GameManager.art_shot != "wake_room" and GameManager.art_shot != "wake_apart" and GameManager.art_shot != "wake_open":
		return
	_drifts += 1
	_start_cover(float(TIMING["drift_hold"]), float(TIMING["drift_close"]), true)


func begin_blink() -> bool:
	if _covering or GameManager.art_busy:
		return false
	if GameManager.mode != GameManager.Mode.OPENING or not GameManager.can_advance():
		return false
	_start_cover(0.0, float(TIMING["blink_close"]), false)
	return true


func ambient_scene() -> String:
	if _ambient == null:
		return ""
	return str(_ambient.call("scene_id"))


func ambient_token() -> int:
	if _ambient == null:
		return 0
	return int(_ambient.call("effect_token"))


func is_covering() -> bool:
	return _covering


func drift_count() -> int:
	return _drifts


func swap_count() -> int:
	return _swaps


func finish_if_covering() -> bool:
	if not _covering:
		return false
	finish_motion()
	return true


func settle_hands(choice_id: String) -> void:
	if GameManager.art_busy:
		return
	var apart := choice_id == "withdraw"
	GameManager.art_shot = "wake_apart" if apart else "wake_room"
	if not apart:
		_hold_frame()
		return
	_hold_frame()
	_prepare_fade("apart")
	_arm_focus(_front)
	_set_blur(0.0)
	var tw := _motion()
	tw.tween_property(_front, "modulate:a", 1.0, float(TIMING["crossfade"]))
	tw.parallel().tween_property(_back, "modulate:a", 0.0, float(TIMING["crossfade"]))


func plate_file(id: String) -> String:
	return str(_PATHS.get(id, "")).get_file()


func plate_id() -> String:
	for key in _PATHS.keys():
		if _front != null and _front.texture == _texture(str(key)):
			return str(key)
	return ""


func frame_scale() -> Vector2:
	if _front == null:
		return Vector2.ONE
	return _front.scale


func continue_from_fall() -> void:
	if GameManager.art_busy or GameManager.art_shot != "fall":
		return
	GameManager.art_busy = true
	GameManager.art_shot = "eyes"
	var tw := _motion()
	_prepare_fade("eyes")
	tw.tween_property(_front, "modulate:a", 1.0, float(TIMING["crossfade"]))
	tw.parallel().tween_property(_back, "modulate:a", 0.0, float(TIMING["crossfade"]))
	tw.tween_callback(_unlock)


func begin_black() -> void:
	if GameManager.art_busy or GameManager.art_shot != "eyes":
		return
	GameManager.art_busy = true
	GameManager.art_shot = "black"
	var tw := _motion()
	tw.tween_property(_black, "modulate:a", 1.0, float(TIMING["fade_black"]))
	tw.tween_callback(_after_black)


func finish_motion() -> void:
	var guard := 0
	while guard < 80 and _motion_running():
		if _tween != null and _tween.is_valid() and _tween.is_running():
			_tween.custom_step(0.5)
		if _blink_tween != null and _blink_tween.is_valid() and _blink_tween.is_running():
			_blink_tween.custom_step(0.5)
		guard += 1


func finish_vignette() -> void:
	var guard := 0
	while _vignette_tween != null and _vignette_tween.is_valid() and _vignette_tween.is_running() and guard < 80:
		_vignette_tween.custom_step(0.5)
		guard += 1


func _unlock_fall() -> void:
	_start_vignette()
	_unlock()


func _unlock() -> void:
	GameManager.art_busy = false
	GameManager.state_changed.emit()


func _after_black() -> void:
	GameManager.art_busy = true
	if GameManager.beat == "prologue_collapse":
		GameManager.choose_opening("collapse")
	_begin_wake()


func _begin_wake() -> void:
	GameManager.art_busy = true
	GameManager.art_shot = "wake"
	_stop_vignette()
	var tw := _motion()
	tw.tween_callback(_reveal_wake)
	tw.tween_property(_black, "modulate:a", 0.0, float(TIMING["wake"]))
	tw.tween_callback(_unlock)


func _reveal_wake() -> void:
	_show_wake("hold", float(TIMING["eyelid_closed"]), float(TIMING["blur_closed"]))
	_set_progress(0.0)


func _start_vignette() -> void:
	if _vignette_tween != null and _vignette_tween.is_valid():
		_vignette_tween.kill()
	var start := clampf(GameManager.art_vignette, 0.0, float(TIMING["vignette_amount"]))
	var goal := float(TIMING["vignette_amount"])
	if start >= goal - 0.001:
		_set_progress(goal)
		return
	var duration := float(TIMING["vignette"]) * (1.0 - start / goal)
	_vignette_tween = create_tween()
	_vignette_tween.tween_method(_set_progress, start, goal, duration)


func _stop_vignette() -> void:
	if _vignette_tween != null and _vignette_tween.is_valid():
		_vignette_tween.kill()


func _apply_saved() -> void:
	_cancel_cover()
	_stop_vignette()
	if _tween != null and _tween.is_valid():
		_tween.kill()
	GameManager.art_busy = false
	var shot := GameManager.art_shot
	if shot == "blizzard":
		_show_still("blizzard")
		_set_progress(0.0)
		_black.modulate.a = 0.0
	elif shot == "fall":
		_show_still("fall")
		_black.modulate.a = 0.0
		_set_progress(GameManager.art_vignette)
		_start_vignette()
	elif shot == "eyes":
		_show_still("eyes")
		_black.modulate.a = 0.0
		if GameManager.art_vignette <= 0.0:
			GameManager.art_vignette = float(TIMING["vignette_amount"])
		_set_progress(GameManager.art_vignette)
	elif shot == "black":
		_show_still("eyes")
		_set_progress(float(TIMING["vignette_amount"]))
		_black.modulate.a = 1.0
		_after_black()
	elif shot == "wake":
		_show_wake("hold", float(TIMING["eyelid_closed"]), float(TIMING["blur_closed"]))
		_set_progress(0.0)
		_black.modulate.a = 0.0
	elif shot == "wake_open":
		_show_wake("hold", float(TIMING["eyelid_open"]), float(TIMING["blur_open"]))
		_set_progress(0.0)
		_black.modulate.a = 0.0
	elif shot == "wake_face":
		_show_wake("hold", float(TIMING["eyelid_open"]), float(TIMING["blur_open"]))
		_set_progress(0.0)
		_black.modulate.a = 0.0
	elif shot == "wake_room":
		_show_wake("hold", float(TIMING["eyelid_open"]), float(TIMING["blur_open"]))
		_set_progress(0.0)
		_black.modulate.a = 0.0
	elif shot == "wake_apart":
		_show_wake("apart", float(TIMING["eyelid_open"]), float(TIMING["blur_open"]))
		_set_progress(0.0)
		_black.modulate.a = 0.0
	else:
		_hide_plates()


func _inside_cinematic(beat: String) -> bool:
	return beat == "prologue_snow" or beat == "prologue_eyes" or beat == "prologue_collapse" or beat in _FIRE_BEATS


func _plate() -> TextureRect:
	var rect := TextureRect.new()
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	rect.modulate.a = 0.0
	return rect


func _texture(id: String) -> Texture2D:
	if not _cache.has(id):
		_cache[id] = load(str(_PATHS[id]))
	return _cache[id] as Texture2D


func _set_progress(value: float) -> void:
	GameManager.art_vignette = value
	if _vignette == null or _vignette.material == null:
		return
	(_vignette.material as ShaderMaterial).set_shader_parameter("progress", value)


func _motion() -> Tween:
	if _tween != null and _tween.is_valid() and _tween.is_running():
		_tween.kill()
	_tween = create_tween()
	return _tween


func _prepare_fade(id: String) -> void:
	_back.texture = _front.texture
	_back.modulate.a = _front.modulate.a
	_front.texture = _texture(id)
	_front.modulate.a = 0.0


func _show_still(id: String) -> void:
	_front.texture = _texture(id)
	_front.modulate.a = 1.0
	_back.modulate.a = 0.0
	_front.scale = Vector2.ONE
	_back.scale = Vector2.ONE
	_front.material = null
	_back.material = null
	if id != "hold" and id != "apart" and _ambient != null:
		_ambient.call("clear")
	if _eyelid != null:
		_eyelid.visible = false


func _show_wake(id: String, openness: float, blur: float) -> void:
	_show_still(id)
	_arm_focus(_front)
	_arm_focus(_back)
	_set_blur(blur)
	_hold_frame()
	_eyelid.visible = true
	_set_lid(openness)
	if _ambient != null and _front.texture != null:
		_ambient.call("show_scene", "hearth", _front.texture.get_size())


func _hold_frame() -> void:
	_front.scale = Vector2.ONE
	_back.scale = Vector2.ONE
	_front.pivot_offset = Vector2.ZERO
	_back.pivot_offset = Vector2.ZERO


func _arm_focus(rect: TextureRect) -> void:
	var material := ShaderMaterial.new()
	material.shader = _focus_shader
	rect.material = material


func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED:
		_fit_lid()


func _fit_lid() -> void:
	if _eyelid == null or _eyelid.material == null or size.x < 2.0 or size.y < 2.0:
		return
	(_eyelid.material as ShaderMaterial).set_shader_parameter("viewport_size", size)


func _set_lid(value: float) -> void:
	if _eyelid == null or _eyelid.material == null:
		return
	_fit_lid()
	(_eyelid.material as ShaderMaterial).set_shader_parameter("openness", value)


func _start_cover(hold: float, close: float, heavy: bool) -> void:
	_covering = true
	_cover_swapped = false
	GameManager.art_busy = true
	_raise_lids()
	_set_lid(1.0)
	if _blink_tween != null and _blink_tween.is_valid():
		_blink_tween.kill()
	_blink_tween = create_tween()
	if hold > 0.0:
		_blink_tween.tween_interval(hold)
	_blink_tween.tween_method(_set_lid, 1.0, 0.0, close)
	if heavy:
		_blink_tween.parallel().tween_method(_set_blur, 0.0, 1.0, close)
	_blink_tween.tween_callback(_swap_period)
	GameManager.state_changed.emit()


func _raise_lids() -> void:
	z_index = 10
	mouse_filter = Control.MOUSE_FILTER_STOP
	if _eyelid != null:
		_eyelid.visible = true


func _swap_period() -> void:
	if _cover_swapped:
		return
	_cover_swapped = true
	_swaps += 1
	_set_lid(0.0)
	if GameManager.can_advance():
		GameManager.advance()
	_blink_tween = create_tween()
	_blink_tween.tween_method(_set_lid, 0.0, 1.0, float(TIMING["blink_open"]))
	_blink_tween.tween_callback(_finish_cover)


func _finish_cover() -> void:
	_covering = false
	_cover_swapped = false
	z_index = 0
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	if _eyelid != null:
		_eyelid.visible = false
	_set_lid(1.0)
	GameManager.art_busy = false
	GameManager.state_changed.emit()


func _cancel_cover() -> void:
	_covering = false
	_cover_swapped = false
	if _blink_tween != null and _blink_tween.is_valid():
		_blink_tween.kill()
	_blink_tween = null
	z_index = 0
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	if _eyelid != null:
		_eyelid.visible = false


func _motion_running() -> bool:
	if _tween != null and _tween.is_valid() and _tween.is_running():
		return true
	return _blink_tween != null and _blink_tween.is_valid() and _blink_tween.is_running()


func _set_blur(value: float) -> void:
	for rect in [_front, _back]:
		if rect.material is ShaderMaterial:
			(rect.material as ShaderMaterial).set_shader_parameter("blur", value)


func _hide_plates() -> void:
	_stop_vignette()
	if not _covering and _tween != null and _tween.is_valid():
		_tween.kill()
	_front.modulate.a = 0.0
	_back.modulate.a = 0.0
	_front.scale = Vector2.ONE
	_back.scale = Vector2.ONE
	_front.material = null
	_back.material = null
	if _eyelid != null and not _covering:
		_eyelid.visible = false
	_black.modulate.a = 0.0
	_set_progress(0.0)
	GameManager.art_shot = ""
	if _ambient != null:
		_ambient.call("clear")
	if not _covering:
		GameManager.art_busy = false
