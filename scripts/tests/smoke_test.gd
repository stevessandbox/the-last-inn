extends Node
## Plays a week against the data and checks the campaign cannot deadlock.


var _failed := false


func _ready() -> void:
	_test_opening_and_shelter()
	_test_security()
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
	main.on_assign(true, "vesper")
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
	_expect(bool(GameManager.flags.get("mirelle_notes", false)), "Mirelle's notes should exist after she is assigned")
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


func _prepare_afternoon() -> void:
	if GameManager.phase != GameManager.Phase.AFTERNOON:
		return
	var day := GameManager.day
	CharacterManager.set_assigned("seren", day == 1 or day == 3 or day == 6)
	CharacterManager.set_assigned("mirelle", day == 1)
	CharacterManager.set_assigned("vesper", day == 2)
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


func _expect(condition: bool, message: String) -> void:
	if condition:
		return
	_failed = true
	push_error(message)
	print("FAIL: ", message)
