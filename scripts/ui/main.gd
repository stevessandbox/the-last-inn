extends Control
## Presents the campaign. The scene fills the window. Text sits in a veil along the bottom.


var _status: Label
var _header: Label
var _plate: Label
var _hero: Control
var _stage: Control
var _fade: TextureRect
var _panel: PanelContainer
var _scroll: ScrollContainer
var _stack: VBoxContainer
var _content: VBoxContainer
var _actions: VBoxContainer
var _margin: MarginContainer
var _tools: HBoxContainer
var _primary: Button
var _save: Button
var _load: Button
const _OpeningArt := preload("res://scripts/ui/opening_art.gd")

var _art: Control
var _refresh_queued: bool = false


func _ready() -> void:
	InnTheme.apply(self)
	_build()
	resized.connect(_fit_panel)
	GameManager.state_changed.connect(_refresh)
	InnManager.resources_changed.connect(_refresh_resources)
	_refresh_now()


func on_new_game() -> void:
	GameManager.new_game()
	_set_status("")


func on_legacy_game() -> void:
	GameManager.new_legacy_game()
	_set_status("")


func on_opening_choice(choice_id: String) -> void:
	if GameManager.art_busy:
		return
	if GameManager.beat == "prologue_snow" and choice_id == "walk":
		(_art as Object).call("begin_fall")
		GameManager.choose_opening(choice_id)
		return
	if GameManager.beat == "prologue_eyes" and GameManager.art_shot == "eyes":
		(_art as Object).call("begin_black")
		GameManager.choose_opening(choice_id)
		return
	if GameManager.beat == "prologue_collapse":
		return
	if GameManager.beat == "day1_hands" and GameManager.opening_choices_visible():
		(_art as Object).call("settle_hands", choice_id)
		GameManager.choose_opening(choice_id)
		return
	if GameManager.beat == "day1_stay" and (choice_id == "stay" or choice_id == "space") and GameManager.opening_choices_visible():
		GameManager.choose_opening(choice_id)
		(_art as Object).call("begin_drift")
		return
	if not GameManager.opening_choices_visible():
		return
	GameManager.choose_opening(choice_id)


func on_primary() -> void:
	if GameManager.opening_wants_continue():
		if GameManager.art_shot == "wake":
			(_art as Object).call("open_eyes")
		else:
			(_art as Object).call("continue_from_fall")
		return
	on_advance()


func on_opening_activity(activity_id: String) -> void:
	GameManager.do_activity(activity_id)


func on_advance() -> void:
	if GameManager.mode == GameManager.Mode.OPENING and _art != null:
		if bool((_art as Object).call("finish_if_covering")):
			return
		if GameManager.can_advance() and bool((_art as Object).call("begin_blink")):
			return
	GameManager.advance()


func on_purchase(action_id: String) -> void:
	InnManager.purchase(action_id)
	_refresh()


func on_event_choice(choice_id: String) -> void:
	GameManager.choose_event(choice_id)


func on_talk(character_id: String) -> void:
	GameManager.open_dialogue(character_id)


func on_dialogue_choice(choice_id: String) -> void:
	GameManager.choose_dialogue(choice_id)


func on_dismiss_dialogue() -> void:
	GameManager.dismiss_dialogue()


func on_save() -> void:
	var error := SaveManager.save_game()
	_set_status("Saved." if error == "" else error)


func on_load() -> void:
	var error := SaveManager.load_game()
	_set_status("Restored." if error == "" else error)


func _build() -> void:
	var background := ColorRect.new()
	background.color = Color("100e0c")
	background.set_anchors_preset(Control.PRESET_FULL_RECT)
	background.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(background)

	_art = _OpeningArt.new()
	_art.set_anchors_preset(Control.PRESET_FULL_RECT)
	_art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_art)

	_margin = MarginContainer.new()
	_margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	_margin.add_theme_constant_override("margin_left", 36)
	_margin.add_theme_constant_override("margin_right", 36)
	_margin.add_theme_constant_override("margin_top", 8)
	_margin.add_theme_constant_override("margin_bottom", 16)
	add_child(_margin)

	var column := InnTheme.vbox(0)
	column.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_margin.add_child(column)

	_tools = HBoxContainer.new()
	_tools.add_theme_constant_override("separation", 8)
	_header = InnTheme.label("", 15, InnTheme.MUTED)
	_header.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_header.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_tools.add_child(_header)
	_status = InnTheme.label("", 14, InnTheme.MUTED)
	_status.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_status.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_tools.add_child(_status)
	_save = InnTheme.button("Save", false)
	_save.custom_minimum_size = Vector2(84, 32)
	_save.size_flags_horizontal = Control.SIZE_SHRINK_END
	_save.pressed.connect(on_save)
	_tools.add_child(_save)
	_load = InnTheme.button("Load", false)
	_load.custom_minimum_size = Vector2(84, 32)
	_load.size_flags_horizontal = Control.SIZE_SHRINK_END
	_load.pressed.connect(on_load)
	_tools.add_child(_load)
	column.add_child(_tools)

	_stage = Control.new()
	_stage.name = "SceneStage"
	_stage.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_stage.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_stage.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.add_child(_stage)

	_hero = InnTheme.vbox(8)
	_hero.set_anchors_preset(Control.PRESET_FULL_RECT)
	_hero.alignment = BoxContainer.ALIGNMENT_CENTER
	_hero.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var title := InnTheme.label("The Last Inn", 48, InnTheme.CREAM)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_hero.add_child(title)
	var subtitle := InnTheme.label("Shelter, strangers, and a storm that will not pass.", 20, InnTheme.GOLD)
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_hero.add_child(subtitle)
	_stage.add_child(_hero)

	_fade = TextureRect.new()
	_fade.texture = _edge_fade()
	_fade.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_fade.stretch_mode = TextureRect.STRETCH_SCALE
	_fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fade.custom_minimum_size = Vector2(0, 56)
	_fade.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	column.add_child(_fade)

	_panel = PanelContainer.new()
	_panel.name = "DialoguePanel"
	_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_panel.size_flags_vertical = Control.SIZE_SHRINK_END
	_panel.add_theme_stylebox_override("panel", InnTheme.veil())
	column.add_child(_panel)

	_scroll = ScrollContainer.new()
	_scroll.name = "DialogueScroll"
	_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	_scroll.clip_contents = true
	_panel.add_child(_scroll)

	_stack = InnTheme.vbox(8)
	_stack.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_scroll.add_child(_stack)
	_plate = InnTheme.label("", 20, InnTheme.GOLD)
	_stack.add_child(_plate)
	_content = InnTheme.vbox(6)
	_stack.add_child(_content)
	_actions = InnTheme.vbox(8)
	_stack.add_child(_actions)
	_primary = InnTheme.button("Continue", false)
	_primary.pressed.connect(on_primary)
	_stack.add_child(_primary)


func _edge_fade() -> GradientTexture2D:
	var gradient := Gradient.new()
	gradient.set_color(0, Color(0.055, 0.047, 0.04, 0.0))
	gradient.set_color(1, Color(0.055, 0.047, 0.04, 0.84))
	var texture := GradientTexture2D.new()
	texture.gradient = gradient
	texture.width = 4
	texture.height = 64
	texture.fill_from = Vector2(0, 0)
	texture.fill_to = Vector2(0, 1)
	return texture


func _fit_panel() -> void:
	if _margin == null or size.y <= 0.0:
		return
	var side := clampf(size.x * 0.035, 28.0, 64.0)
	_margin.add_theme_constant_override("margin_left", int(side))
	_margin.add_theme_constant_override("margin_right", int(side))
	var inner_w := maxf(280.0, size.x - side * 2.0 - 44.0)
	_stack.custom_minimum_size.x = inner_w
	call_deferred("_fit_panel_height")


func _fit_panel_height() -> void:
	if _scroll == null or size.y <= 0.0:
		return
	var needed := _stack.get_combined_minimum_size().y
	var top := float(_margin.get_theme_constant("margin_top"))
	var bottom := float(_margin.get_theme_constant("margin_bottom"))
	var pad_y := 26.0
	var style := _panel.get_theme_stylebox("panel")
	if style != null:
		pad_y = style.get_content_margin(SIDE_TOP) + style.get_content_margin(SIDE_BOTTOM)
	var tools_y := maxf(_tools.size.y, _tools.get_combined_minimum_size().y)
	var fade_y := maxf(_fade.size.y, _fade.custom_minimum_size.y)
	var chrome := tools_y + fade_y + top + bottom + pad_y
	var cap := minf(size.y * 0.56, maxf(160.0, size.y - chrome - size.y * 0.25 - 4.0))
	var height := minf(needed, cap)
	var next := Vector2(0, height)
	if _scroll.custom_minimum_size.distance_to(next) > 1.0:
		_scroll.custom_minimum_size = next
	var overflow := needed > cap + 8.0
	var mode := ScrollContainer.SCROLL_MODE_AUTO if overflow else ScrollContainer.SCROLL_MODE_SHOW_NEVER
	if _scroll.vertical_scroll_mode != mode:
		_scroll.vertical_scroll_mode = mode


func _refresh() -> void:
	if _refresh_queued:
		return
	_refresh_queued = true
	call_deferred("_refresh_now")


func _refresh_now() -> void:
	_refresh_queued = false
	UIManager.show(GameManager.phase_name())
	var on_title := GameManager.phase == GameManager.Phase.TITLE
	_hero.visible = on_title
	_header.text = "" if on_title else GameManager.header_status()
	_tools.visible = not on_title
	_plate.text = _plate_text()
	_plate.visible = _plate.text != ""
	_clear(_content)
	_clear(_actions)
	PhaseView.render(self, _content, _actions)
	var show_primary := GameManager.phase != GameManager.Phase.TITLE and GameManager.active_dialogue.is_empty()
	if GameManager.mode == GameManager.Mode.OPENING:
		show_primary = not GameManager.art_busy and (GameManager.opening_wants_continue() or (GameManager.clock_open and GameManager.phase != GameManager.Phase.TITLE))
	_primary.visible = show_primary
	if GameManager.opening_wants_continue():
		_primary.disabled = false
		_primary.text = "Continue"
	else:
		_primary.disabled = not GameManager.can_advance()
		_primary.text = GameManager.primary_action_label()
	_save.disabled = on_title
	_load.disabled = not SaveManager.has_save()
	_fit_panel()
	if _art != null:
		var show_art := GameManager.mode == GameManager.Mode.OPENING and not on_title and GameManager.phase != GameManager.Phase.EPILOGUE
		(_art as Object).call("present", show_art, GameManager.beat)


func _plate_text() -> String:
	if GameManager.phase == GameManager.Phase.TITLE:
		return ""
	if not GameManager.active_dialogue.is_empty():
		var speaker := CharacterManager.definition(GameManager.active_speaker)
		return str(speaker.get("name", ""))
	if GameManager.mode == GameManager.Mode.OPENING:
		if GameManager.beat == "prologue_eyes" and GameManager.art_shot != "eyes":
			return "The snow"
		return str(OpeningFlow.beat(GameManager.beat).get("title", ""))
	return ""


func _refresh_resources() -> void:
	pass


func _set_status(text: String) -> void:
	_status.text = text


func _clear(box: Node) -> void:
	while box.get_child_count() > 0:
		var child := box.get_child(0)
		box.remove_child(child)
		child.free()
