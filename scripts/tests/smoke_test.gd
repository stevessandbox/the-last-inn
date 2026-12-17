extends Node
## Plays a week against the data and checks the campaign cannot deadlock.


var _failed := false


func _ready() -> void:
	_test_opening_and_shelter()
	_test_security()
	_test_routines()
	_test_window()
	_test_full_week()
	if not _failed:
		await _exercise_ui()
	if _failed:
		print("SMOKE FAILED")
		get_tree().quit(1)
		return
	print("SMOKE OK")
	get_tree().quit(0)


func _exercise_ui() -> void:
	var main: Control = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	add_child(main)
	main.on_new_game()
	await get_tree().process_frame
	main.on_advance()
	await get_tree().process_frame
	main.set_anchors_preset(Control.PRESET_TOP_LEFT)
	main.size = Vector2(1280, 720)
	await get_tree().process_frame
	await get_tree().process_frame
	_check_page_layout(main)
	_expect(CharacterManager.is_on_routine("vesper"), "Vesper should already be arranging her own trade")
	main.on_purchase("food_crate")
	await get_tree().process_frame
	_expect(InnManager.vesper_locked, "buying at Vesper's price should commit her")
	_expect(InnManager.gold < 46, "the crate should cost gold")
	main.on_advance()
	await get_tree().process_frame
	_expect(str(GameManager.pending_event.get("id", "")) == "wanted_traveller", "evening UI reaches the traveller")
	main.on_event_choice("turn_away")
	await get_tree().process_frame
	_expect(GameManager.pending_event.is_empty(), "the UI choice should resolve the event")
	main.on_talk("seren")
	await get_tree().process_frame
	_expect(str(GameManager.active_dialogue.get("id", "")) == "seren_watch", "Seren should offer her watch")
	main.on_dialogue_choice("safer")
	await get_tree().process_frame
	_expect(GameManager.active_dialogue.is_empty(), "the conversation should close")
	_expect(CharacterManager.get_stat("seren", "trust") > 8, "the conversation should change trust")
	main.queue_free()


func _test_opening_and_shelter() -> void:
	GameManager.new_game()
	_expect(GameManager.phase == GameManager.Phase.MORNING, "new game should open on morning")
	_expect(InnManager.gold == 46, "starting gold, got %d" % InnManager.gold)
	_expect(CharacterManager.get_stat("seren", "trust") == 8, "Seren starting trust")
	GameManager.advance()
	GameManager.advance()
	_expect(str(GameManager.pending_event.get("id", "")) == "wanted_traveller", "day 1 event")
	GameManager.choose_event("shelter")
	_expect(bool(GameManager.flags.get("sheltered_wanted", false)), "shelter flag")
	_expect(CharacterManager.get_stat("vesper", "trust") == 10, "Vesper trust after shelter, got %d" % CharacterManager.get_stat("vesper", "trust"))
	_expect(InnManager.gold == 42, "meal cost, got %d" % InnManager.gold)
	_expect(InnManager.reputation == 20, "reputation cost, got %d" % InnManager.reputation)
	_expect(GameManager.pending_event.is_empty(), "event clears after a choice")


func _test_security() -> void:
	GameManager.new_game()
	_expect(InnManager.security_triggers(1), "day 1 is a dangerous night")
	_expect(not InnManager.security_triggers(2), "day 2 is quiet")
	var breached: Dictionary = InnManager.resolve_night([], 1)
	_expect(_joined(breached).contains("strongbox"), "an unwatched dangerous night hits the strongbox")
	GameManager.new_game()
	var watched: Dictionary = InnManager.resolve_night(["seren"], 1)
	_expect(not _joined(watched).contains("strongbox"), "Seren's watch keeps the strongbox")


func _test_full_week() -> void:
	GameManager.new_game()
	var guard := 0
	while GameManager.phase != GameManager.Phase.EPILOGUE and guard < 120:
		guard += 1
		if _failed:
			return
		_prepare_afternoon()
		if not GameManager.pending_event.is_empty():
			if not _choose_first(GameManager.pending_event.get("choices", []), GameManager.choose_event):
				return
			continue
		if GameManager.phase == GameManager.Phase.EVENING and GameManager.active_dialogue.is_empty():
			if _open_next_story():
				if not _choose_first(GameManager.active_dialogue.get("choices", []), GameManager.choose_dialogue):
					return
				continue
		if not GameManager.can_advance():
			_expect(false, "stuck on day %d (%s)" % [GameManager.day, GameManager.phase_name()])
			return
		var before := GameManager.day
		var before_phase := GameManager.phase
		GameManager.advance()
		if GameManager.day == before and GameManager.phase == before_phase:
			_expect(false, "advance did not move the clock")
			return
	_expect(GameManager.phase == GameManager.Phase.EPILOGUE, "campaign should reach the epilogue")
	_expect(GameManager.day == 7, "epilogue stays on day 7, got %d" % GameManager.day)
	for event_id in ["wanted_traveller", "leaking_roof", "cut_grain", "lights_on_the_road", "the_banner", "the_road_closes"]:
		_expect(GameManager.seen_events.has(event_id), "missing event %s" % event_id)
	_expect(bool(GameManager.flags.get("mirelle_notes", false)), "Mirelle's notes should exist after her own investigation")
	_expect(CharacterManager.get_stat("seren", "quest") >= 1, "Seren's quest should move")
	_expect(CharacterManager.get_stat("mirelle", "quest") >= 1, "Mirelle's quest should move")
	_expect(CharacterManager.get_stat("vesper", "quest") >= 1, "Vesper's quest should move")
	for character_id in CharacterManager.order:
		for stat in ["affection", "trust", "loyalty", "quest"]:
			var value := CharacterManager.get_stat(character_id, stat)
			_expect(value >= 0 and value <= 100, "%s %s out of range (%d)" % [character_id, stat, value])
	_expect(InnManager.gold >= 0 and InnManager.food >= 0 and InnManager.supplies >= 0, "resources went negative")
	var saved_gold := InnManager.gold
	var error := SaveManager.save_game()
	_expect(error == "", error)
	InnManager.gold = 1
	GameManager.day = 3
	error = SaveManager.load_game()
	_expect(error == "", error)
	_expect(InnManager.gold == saved_gold, "load should restore gold")
	_expect(GameManager.day == 7, "load should restore the day")
	_expect(GameManager.phase == GameManager.Phase.EPILOGUE, "load should restore the epilogue")


func _test_routines() -> void:
	GameManager.new_game()
	_expect(not CharacterManager.is_on_routine("seren"), "morning should not start anyone's routine")
	_expect(CharacterManager.in_common_room("mirelle"), "the morning common room should hold Mirelle")
	_expect(PhaseView.common_room_notice() == "", "a populated common room should not use the quiet line")
	GameManager.advance()
	for character_id in CharacterManager.order:
		_expect(CharacterManager.is_on_routine(character_id), "%s should take up her own routine" % character_id)
		_expect(not CharacterManager.in_common_room(character_id), "%s should be occupied away from the common room" % character_id)
	var notice := PhaseView.common_room_notice()
	_expect(notice.contains("common room is quiet"), "an empty common room should say so")
	_expect(not notice.contains("at work"), "the common room should not talk like a duty roster")
	_expect(CharacterManager.situation("seren") == "Looking after the inn.", "Seren's situation, got %s" % CharacterManager.situation("seren"))
	_expect(CharacterManager.situation("mirelle").contains("investigating"), "Mirelle should be out after rumours")
	_expect(CharacterManager.situation("vesper").contains("trade"), "Vesper should be away arranging a trade")
	GameManager.open_dialogue("mirelle")
	_expect(not GameManager.active_dialogue.is_empty(), "an occupied character can still be approached")
	_expect(CharacterManager.is_on_routine("mirelle"), "approaching Mirelle should not cancel her routine")
	GameManager.dismiss_dialogue()
	GameManager.advance()
	_expect(GameManager.phase == GameManager.Phase.EVENING, "afternoon should still reach evening")
	_expect(CharacterManager.in_common_room("seren"), "Seren should be back in the evening")
	_expect(CharacterManager.in_common_room("mirelle"), "Mirelle should be back in the evening")
	_expect(CharacterManager.is_on_routine("seren"), "coming back should not erase the day's routine")
	_expect(PhaseView.common_room_notice() == "", "the evening room should not claim to be empty")
	_expect(bool(GameManager.flags.get("mirelle_notes", false)), "Mirelle's investigation should land without a player assignment")


func _test_window() -> void:
	var viewport_width := int(ProjectSettings.get_setting("display/window/size/viewport_width"))
	var viewport_height := int(ProjectSettings.get_setting("display/window/size/viewport_height"))
	var window_width := int(ProjectSettings.get_setting("display/window/size/window_width_override"))
	var window_height := int(ProjectSettings.get_setting("display/window/size/window_height_override"))
	_expect(viewport_width * 9 == viewport_height * 16, "design viewport should stay 16:9")
	_expect(window_width >= 1600 and window_height >= 900, "development window should open substantially larger than 1280×720")
	_expect(window_width * 9 == window_height * 16, "development window should stay 16:9")
	_expect(int(ProjectSettings.get_setting("display/window/size/mode")) == 0, "development window should stay windowed")
	_expect(bool(ProjectSettings.get_setting("display/window/size/resizable")), "development window should be resizable")
	_expect(str(ProjectSettings.get_setting("display/window/stretch/mode")) == "canvas_items", "the whole interface should scale with the window")


func _prepare_afternoon() -> void:
	if GameManager.phase != GameManager.Phase.AFTERNOON:
		return
	var day := GameManager.day
	_expect(CharacterManager.is_on_routine("seren"), "Seren should be on her routine without being assigned")
	_expect(CharacterManager.is_on_routine("mirelle"), "Mirelle should be on her routine without being assigned")
	_expect(CharacterManager.is_on_routine("vesper"), "Vesper should be on her routine without being assigned")
	if not _afternoon_stocked.has(day) and InnManager.can_purchase("food_crate"):
		InnManager.purchase("food_crate")
		_afternoon_stocked.append(day)


var _afternoon_stocked: Array = []


func _open_next_story() -> bool:
	for character_id in CharacterManager.available_ids():
		var node := DialogueManager.pick(character_id)
		if node.is_empty() or not bool(node.get("once", true)) or int(node.get("priority", 0)) < 0:
			continue
		GameManager.open_dialogue(character_id)
		return not GameManager.active_dialogue.is_empty()
	return false


func _choose_first(choices: Array, choose: Callable) -> bool:
	for raw in choices:
		if typeof(raw) != TYPE_DICTIONARY:
			continue
		var choice: Dictionary = raw
		if GameEffects.can_apply(choice.get("effects", [])):
			choose.call(str(choice.get("id", "")))
			return true
	_expect(false, "no affordable choice on day %d" % GameManager.day)
	return false


func _joined(report: Dictionary) -> String:
	var lines: PackedStringArray = []
	for line in report.get("lines", []):
		lines.append(str(line))
	return "\n".join(lines)


func _check_page_layout(main: Control) -> void:
	var scroll := _find_class(main, "ScrollContainer") as ScrollContainer
	var footer := _find_footer(main)
	if scroll == null or footer == null:
		_expect(false, "the page should have a scrolling body and a footer")
		return
	var scroll_bottom := scroll.global_position.y + scroll.size.y
	var footer_top := footer.global_position.y
	_expect(scroll.size.y >= 160, "the scrolling area should keep a usable height, got %.0f" % scroll.size.y)
	_expect(footer_top + 1.0 >= scroll_bottom, "the footer should sit below the scrolling page")
	var labels := ""
	for button in _buttons(main):
		labels += button.text + "\n"
		_expect(not button.text.contains("Assign"), "a button still assigns work: %s" % button.text)
	_expect(labels.contains("Go and find Seren"), "afternoon should offer a way to find Seren, got:\n%s" % labels)
	_expect(labels.contains("Go and find Mirelle"), "afternoon should offer a way to find Mirelle")
	_expect(labels.contains("Go and find Vesper"), "afternoon should offer a way to find Vesper")


func _find_footer(root: Node) -> HBoxContainer:
	var boxes: Array[HBoxContainer] = []
	_collect_footers(root, boxes)
	if boxes.is_empty():
		return null
	return boxes[boxes.size() - 1]


func _collect_footers(node: Node, boxes: Array[HBoxContainer]) -> void:
	if node is HBoxContainer:
		boxes.append(node)
	for child in node.get_children():
		_collect_footers(child, boxes)


func _buttons(node: Node) -> Array[Button]:
	var found: Array[Button] = []
	if node is Button:
		found.append(node)
	for child in node.get_children():
		found.append_array(_buttons(child))
	return found


func _find_class(node: Node, native_class: String) -> Node:
	if node.get_class() == native_class:
		return node
	for child in node.get_children():
		var found := _find_class(child, native_class)
		if found != null:
			return found
	return null


func _expect(condition: bool, message: String) -> void:
	if condition:
		return
	_failed = true
	push_error(message)
	print("FAIL: ", message)
