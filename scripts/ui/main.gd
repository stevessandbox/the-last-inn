extends Control
## Presents the campaign. Rules live in the managers; this scene only shows them.


var _status: Label
var _header: Label
var _gold: Label
var _food: Label
var _supplies: Label
var _reputation: Label
var _content: VBoxContainer
var _actions: VBoxContainer
var _rail: PanelContainer
var _margin: MarginContainer
var _resources: HBoxContainer
var _primary: Button
var _save: Button
var _load: Button
var _refresh_queued: bool = false


func _ready() -> void:
	InnTheme.apply(self)
	_build()
	resized.connect(_fit_measure)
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
	GameManager.choose_opening(choice_id)


func on_opening_activity(activity_id: String) -> void:
	GameManager.do_activity(activity_id)


func on_advance() -> void:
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

	_margin = MarginContainer.new()
	_margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	_margin.add_theme_constant_override("margin_left", 28)
	_margin.add_theme_constant_override("margin_right", 28)
	_margin.add_theme_constant_override("margin_top", 16)
	_margin.add_theme_constant_override("margin_bottom", 12)
	add_child(_margin)
	_fit_measure()

	var root := InnTheme.vbox(10)
	root.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root.clip_contents = true
	_margin.add_child(root)

	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 16)
	_header = InnTheme.label("", 22, InnTheme.CREAM)
	_header.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(_header)
	var mark := InnTheme.label("Prototype", 14, InnTheme.BURGUNDY)
	mark.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
	mark.size_flags_horizontal = Control.SIZE_SHRINK_END
	header.add_child(mark)
	root.add_child(header)

	_resources = HBoxContainer.new()
	_resources.add_theme_constant_override("separation", 8)
	_gold = _pill(_resources)
	_food = _pill(_resources)
	_supplies = _pill(_resources)
	_reputation = _pill(_resources)
	root.add_child(_resources)

	var stage := HBoxContainer.new()
	stage.size_flags_vertical = Control.SIZE_EXPAND_FILL
	stage.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	stage.add_theme_constant_override("separation", 16)
	root.add_child(stage)

	var story_scroll := _scroll()
	story_scroll.size_flags_stretch_ratio = 3.0
	stage.add_child(story_scroll)
	_content = InnTheme.vbox(10)
	story_scroll.add_child(_content)

	_rail = InnTheme.card()
	_rail.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_rail.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_rail.size_flags_stretch_ratio = 2.0
	_rail.custom_minimum_size = Vector2(320, 0)
	stage.add_child(_rail)
	var rail_scroll := _scroll()
	_rail.add_child(rail_scroll)
	_actions = InnTheme.vbox(10)
	rail_scroll.add_child(_actions)

	var footer := HBoxContainer.new()
	footer.add_theme_constant_override("separation", 8)
	_save = InnTheme.button("Save", false)
	_save.custom_minimum_size = Vector2(108, 40)
	_save.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_save.pressed.connect(on_save)
	footer.add_child(_save)
	_load = InnTheme.button("Load", false)
	_load.custom_minimum_size = Vector2(108, 40)
	_load.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_load.pressed.connect(on_load)
	footer.add_child(_load)
	_status = InnTheme.label("", 15, InnTheme.MUTED)
	_status.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_status.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	footer.add_child(_status)
	_primary = InnTheme.button("Continue", false)
	_primary.custom_minimum_size = Vector2(240, 40)
	_primary.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_primary.pressed.connect(on_advance)
	footer.add_child(_primary)
	root.add_child(footer)


func _fit_measure() -> void:
	if _margin == null:
		return
	var width := size.x
	if width <= 0.0:
		return
	# Centre a wide column. The window is not a magnified 720p canvas, so extra pixels are layout, not scale.
	var column := mini(int(width) - 48, 1720)
	var side := maxi(24, int(float(int(width) - column) / 2.0))
	_margin.add_theme_constant_override("margin_left", side)
	_margin.add_theme_constant_override("margin_right", side)


func _pill(parent: HBoxContainer) -> Label:
	var panel := PanelContainer.new()
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel.add_theme_stylebox_override("panel", InnTheme.box(Color("1c1815"), Color("3d342e"), 4, 10))
	var text := InnTheme.label("", 16, InnTheme.CREAM)
	text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	panel.add_child(text)
	parent.add_child(panel)
	return text


func _refresh() -> void:
	if _refresh_queued:
		return
	_refresh_queued = true
	call_deferred("_refresh_now")


func _refresh_now() -> void:
	_refresh_queued = false
	UIManager.show(GameManager.phase_name())
	_header.text = GameManager.header_status()
	_refresh_resources()
	_clear(_content)
	_clear(_actions)
	PhaseView.render(self, _content, _actions)
	_rail.visible = _actions.get_child_count() > 0
	var show_primary := GameManager.phase != GameManager.Phase.TITLE and GameManager.active_dialogue.is_empty()
	if GameManager.mode == GameManager.Mode.OPENING:
		show_primary = GameManager.clock_open and GameManager.phase != GameManager.Phase.TITLE
	_primary.visible = show_primary
	_primary.disabled = not GameManager.can_advance()
	_primary.text = GameManager.primary_action_label()
	_save.disabled = GameManager.phase == GameManager.Phase.TITLE
	_load.disabled = not SaveManager.has_save()


func _refresh_resources() -> void:
	if _gold == null:
		return
	var show_stores := GameManager.mode != GameManager.Mode.OPENING
	if _resources != null:
		_resources.visible = show_stores
	_gold.text = "Gold  %d" % InnManager.gold
	_food.text = "Food  %d" % InnManager.food
	_supplies.text = "Supplies  %d" % InnManager.supplies
	_reputation.text = "%s  %d" % [InnManager.reputation_label(), InnManager.reputation]


func _set_status(text: String) -> void:
	_status.text = text


func _scroll() -> ScrollContainer:
	var scroll := BoundedScroll.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.clip_contents = true
	return scroll


func _clear(box: Node) -> void:
	while box.get_child_count() > 0:
		var child := box.get_child(0)
		box.remove_child(child)
		child.free()


class BoundedScroll extends ScrollContainer:
	## The day's text can be longer than the window. The bar must not force that
	## height onto the page, or the last card draws through the footer.
	func _get_minimum_size() -> Vector2:
		return Vector2(0, 160)
