extends Node
## Plays a week against the data and checks the campaign cannot deadlock.


var _failed := false


func _ready() -> void:
	_test_new_opening()
	_test_opening_and_shelter()
	_test_security()
	_test_routines()
	_test_window()
	_test_full_week()
	if not _failed:
		await _exercise_ui()
	if not _failed:
		await _check_opening_art()
	if _failed:
		print("SMOKE FAILED")
		get_tree().quit(1)
		return
	print("SMOKE OK")
	get_tree().quit(0)


func _exercise_ui() -> void:
	var main: Control = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	add_child(main)
	main.on_legacy_game()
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


func _test_new_opening() -> void:
	GameManager.new_game()
	_expect(GameManager.mode == GameManager.Mode.OPENING, "a new game should be the snowstorm opening")
	_expect(GameManager.phase == GameManager.Phase.PROLOGUE, "the opening starts before the daily clock")
	_expect(GameManager.beat == "prologue_snow", "the first beat is the snow")
	_expect(not GameManager.can_advance(), "the prologue waits for a choice")
	GameManager.choose_opening("walk")
	GameManager.choose_opening("ask")
	_expect(int(GameManager.personality["curiosity"]) == 1, "asking the eyes is curiosity")
	_expect(int(GameManager.personality["defiance"]) == 0, "one choice should not fill the other traits")
	_expect(bool(GameManager.flags.get("eyes_ask", false)), "the eyes choice is stored as a flag")
	_expect(CharacterManager.get_stat("seren", "trust") == 8, "personality should not move Seren's trust")
	var trust_before := CharacterManager.get_stat("seren", "trust")
	GameManager.choose_opening("collapse")
	_expect(GameManager.phase == GameManager.Phase.MORNING, "collapse wakes into day 1 morning")
	_expect(GameManager.day == 1, "the wake is day 1")
	GameManager.choose_opening("withdraw")
	_expect(int(GameManager.personality["independence"]) == 1, "withdrawing the hands is independence")
	_expect(int(GameManager.personality["curiosity"]) == 1, "earlier traits should remain")
	GameManager.choose_opening("companions")
	GameManager.choose_opening("onward")
	GameManager.choose_opening("grateful")
	_expect(int(GameManager.personality["warmth"]) == 1, "taking the bargain with thanks is warmth")
	_expect(bool(GameManager.flags.get("told_companions", false)), "the missing companions are a separate telling")
	GameManager.choose_opening("stay")
	_expect(GameManager.clock_open, "the morning can end after the fireplace")
	var gold_before := InnManager.gold
	GameManager.advance()
	_expect(GameManager.phase == GameManager.Phase.AFTERNOON, "day 1 afternoon is the short board")
	_expect(GameManager.hours_left == 4, "day 1 afternoon has four hours")
	GameManager.do_activity("chickens")
	_expect(GameManager.hours_left == 3, "the chickens spend an hour")
	_expect(not GameManager.done_activities.has("1:horses"), "the horse search is not a day 1 chore")
	GameManager.advance()
	_expect(GameManager.phase == GameManager.Phase.EVENING, "supper follows the afternoon")
	GameManager.choose_opening("promise")
	_expect(bool(GameManager.flags.get("promise_search", false)), "the search can be promised before it is possible")
	GameManager.advance()
	_expect(GameManager.day == 2 and GameManager.phase == GameManager.Phase.MORNING, "day 1 should sleep straight into the next morning")
	_expect(InnManager.gold == gold_before, "the opening should not run the night ledger")
	_expect(CharacterManager.get_stat("seren", "trust") == trust_before, "the opening should not retune relationship stats")
	GameManager.advance()
	GameManager.choose_opening("fire")
	_expect(GameManager.hours_budget == 4, "Mirelle's afternoon still has hours after the greeting")
	_expect(bool(GameManager.flags.get("mirelle_fire", false)), "offering the fire is remembered")
	GameManager.advance()
	GameManager.choose_opening("supper")
	GameManager.advance()
	_expect(GameManager.phase == GameManager.Phase.NIGHT and GameManager.beat == "day2_night", "day 2 night is the footsteps")
	var night_text := "\n".join(OpeningFlow.visible_lines("day2_night"))
	_expect(not night_text.to_lower().contains("vesper"), "the footsteps are not given a name")
	_expect(night_text.contains("do not see who"), "the footsteps stay unidentified")
	GameManager.choose_opening("listen")
	_expect(bool(GameManager.flags.get("heard_footsteps", false)), "listening still counts as having heard them")
	GameManager.advance()
	_expect(GameManager.day == 3 and GameManager.phase == GameManager.Phase.MORNING, "morning follows the footsteps")
	_expect(bool(GameManager.flags.get("yard_open", false)), "the yard can open on day 3 without becoming a day 1 errand")
	GameManager.advance()
	var glimpse := "\n".join(OpeningFlow.visible_lines("day3_afternoon"))
	_expect(not glimpse.to_lower().contains("vesper"), "the first glimpse does not use a name")
	_expect(not OpeningFlow.player_text().to_lower().contains("vesper"), "the opening script does not name her")
	GameManager.do_activity("look_stranger")
	_expect(bool(GameManager.flags.get("missed_stranger", false)), "failing to find them is temporary, and recorded")
	GameManager.advance()
	GameManager.choose_opening("sit")
	GameManager.advance()
	_expect(GameManager.beat == "day3_night", "the travellers arrive at night")
	var trio := "\n".join(OpeningFlow.visible_lines("day3_night"))
	_expect(trio.contains("not your companions"), "the travellers are not the missing party")
	GameManager.choose_opening("ask_party")
	var answer := "\n".join(OpeningFlow.visible_lines("day3_answer"))
	_expect(answer.contains("Not that we could swear to"), "the companions are not confirmed or denied")
	GameManager.choose_opening("end_night")
	var saved_curiosity := int(GameManager.personality["curiosity"])
	var error := SaveManager.save_game()
	_expect(error == "", error)
	GameManager.personality["curiosity"] = 0
	GameManager.flags.erase("eyes_ask")
	error = SaveManager.load_game()
	_expect(error == "", error)
	_expect(GameManager.mode == GameManager.Mode.OPENING, "load should restore the opening")
	_expect(int(GameManager.personality["curiosity"]) == saved_curiosity, "load should restore trait scores")
	_expect(bool(GameManager.flags.get("eyes_ask", false)), "load should restore the eyes choice")
	_expect(InnManager.gold == gold_before, "load should not invent a ledger change")
	GameManager.advance()
	_expect(GameManager.phase == GameManager.Phase.EPILOGUE, "the opening ends after the third night")


func _test_opening_and_shelter() -> void:
	GameManager.new_legacy_game()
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
	GameManager.new_legacy_game()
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
	GameManager.new_legacy_game()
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
	_expect(str(ProjectSettings.get_setting("display/window/stretch/mode")) == "disabled", "the layout should use the window's own pixels")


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


func _check_opening_art() -> void:
	var main: Control = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	add_child(main)
	main.set_anchors_preset(Control.PRESET_TOP_LEFT)
	main.on_new_game()
	await get_tree().process_frame
	var sizes: Array[Vector2] = [Vector2(1280, 720), Vector2(1600, 900), Vector2(1920, 1080)]
	_expect(GameManager.art_shot == "blizzard", "the storm picture waits at the start")
	for size in sizes:
		await _fit_page(main, size)
		_expect_on_screen(main, ["Take a step. You couldn't say which way is forward."], size)
	var storm_text := _shown_text(main)
	_expect(not storm_text.contains("Violet"), "the storm does not name the eyes")
	_expect(not storm_text.to_lower().contains("eyes"), "the storm does not mention eyes")
	_expect(not storm_text.to_lower().contains("knee"), "the storm does not put the snow at his knees")
	_art_call(main, "finish_motion")
	_expect(GameManager.art_shot == "blizzard", "the storm picture does not advance by itself")
	main.on_opening_choice("walk")
	await get_tree().process_frame
	_expect(GameManager.beat == "prologue_eyes", "the first continue still enters the eyes beat")
	_expect(GameManager.art_shot == "fall", "the fall is the picture being revealed")
	_expect(_button_containing(main, "What are you?") == null, "the eyes choice waits until that picture is up")
	_art_call(main, "finish_motion")
	await get_tree().process_frame
	_expect(GameManager.art_shot == "fall", "the fallen picture waits for Continue")
	_expect(not GameManager.art_busy, "the vignette does not lock the Continue")
	for size in sizes:
		await _fit_page(main, size)
		_expect_on_screen(main, ["Continue"], size)
	_art_call(main, "finish_vignette")
	_expect(GameManager.art_shot == "fall", "the vignette does not advance the picture")
	var fallen_text := _shown_text(main)
	_expect(fallen_text.contains("outstretched hand"), "the fall tells him he is down in the snow")
	_expect(not fallen_text.contains("Violet"), "the eyes stay unmentioned while he is down")
	_expect(not fallen_text.to_lower().contains("eyes"), "the fall does not mention eyes")
	_expect(not fallen_text.to_lower().contains("knee"), "the fall does not put the snow at his knees")
	var saved := GameManager.to_state()
	GameManager.art_shot = "blizzard"
	GameManager.art_vignette = 0.0
	GameManager.apply_state(saved)
	await get_tree().process_frame
	_expect(GameManager.art_shot == "fall", "loading restores the fallen picture")
	_expect(GameManager.art_vignette >= 0.7, "loading restores the vignette")
	_expect(GameManager.beat == "prologue_eyes", "loading does not skip the eyes beat")
	main.on_primary()
	_expect(GameManager.art_shot == "eyes", "Continue reveals the eyes")
	_art_call(main, "finish_motion")
	await get_tree().process_frame
	_expect(GameManager.art_shot == "eyes", "the eyes stay until the player continues")
	_expect(_shown_text(main).contains("Violet"), "the eyes are named with the third picture")
	for size in sizes:
		await _fit_page(main, size)
		_expect_on_screen(main, ["What are you?", "Get away from me!", "Is this the end?"], size)
	main.on_opening_choice("ask")
	main.on_opening_choice("away")
	_expect(bool(GameManager.flags.get("eyes_ask", false)), "the eyes choice is still recorded")
	_expect(not bool(GameManager.flags.get("eyes_away", false)), "a second click during the blackout does not take")
	_expect(int(GameManager.personality["defiance"]) == 0, "the skipped choice does not add defiance")
	_expect(GameManager.art_shot == "black", "the eyes choice starts the fade to black")
	_art_call(main, "finish_motion")
	await get_tree().process_frame
	_expect(GameManager.beat == "day1_hands", "black completes into the waking scene")
	_expect(GameManager.art_shot == "wake", "the hearth fades in with his eyes barely open")
	_expect(not GameManager.art_busy, "the first waking continue is ready")
	_expect(_button_containing(main, "Pull your hands back") == null, "the hand choice waits until he can see her")
	_art_call(main, "finish_motion")
	_expect(GameManager.art_shot == "wake", "the closed eyes do not open on their own")
	main.on_primary()
	main.on_primary()
	_expect(GameManager.art_shot == "wake_open", "one continue starts opening his eyes")
	_expect(GameManager.art_busy, "a second click does not skip the reveal")
	_art_call(main, "finish_motion")
	await get_tree().process_frame
	_expect(not GameManager.art_busy, "the opened eyes wait for the next continue")
	_expect(_art_get(main, "plate_id") == "hold", "opening his eyes keeps the same picture")
	_expect(_art_get(main, "frame_scale") == Vector2.ONE, "the eyelid reveal does not zoom")
	_expect(_art_get(main, "ambient_scene") == "hearth", "the hearth keeps its firelight and smoke")
	var ambient_token := int(_art_get(main, "ambient_token"))
	_expect(ambient_token != 0, "the hearth effects are actually running")
	_expect(_button_containing(main, "Pull your hands back") != null, "the hand choice is there once he can see her")
	var spoken := OpeningFlow.player_text()
	_expect(spoken.contains("cold as the snow itself"), "Seren says his hands are cold as the snow")
	_expect(not spoken.contains("colder than the bowl"), "the bowl comparison is gone")
	_expect(spoken.contains("leaves you the fireside"), "asking Seren for quiet has a response")
	_expect(spoken.contains("grows distant"), "the fireside ends when his thoughts drift")
	_expect(not spoken.contains("kneeling beside"), "the waking narration does not place her again")
	_expect(not spoken.contains("voice stays quiet"), "the waking narration does not describe her voice")
	_expect(not spoken.to_lower().contains("knee"), "no line puts the snow at his knees")
	_expect(not spoken.contains("protagonist_wakes_first_time"), "the old hearth crop is not in the narration")
	main.on_primary()
	_expect(GameManager.art_shot == "wake_open", "another continue does not leave the hand-holding picture")
	_expect(_art_get(main, "plate_id") == "hold", "her face stays on the same picture")
	_expect(_art_get(main, "plate_file", ["hold"]) == "seren_hand_choice_stay.png", "staying shows her still holding his hand")
	_expect(_art_get(main, "plate_file", ["apart"]) == "seren_hand_choice_pull_away.png", "pulling away shows his hand drawing back")
	var before_choice := GameManager.to_state()
	main.on_opening_choice("accept")
	await get_tree().process_frame
	_expect(bool(GameManager.flags.get("hands_accept", false)), "leaving his hands is still recorded")
	_expect(int(GameManager.personality["vulnerability"]) == 1, "leaving his hands still adds vulnerability")
	_expect(int(GameManager.personality["independence"]) == 0, "leaving his hands does not add independence")
	_expect(_art_get(main, "plate_id") == "hold", "leaving his hands shows her holding on")
	_expect(_art_get(main, "frame_scale") == Vector2.ONE, "the holding picture stays full frame")
	GameManager.apply_state(before_choice)
	await get_tree().process_frame
	_expect(not bool(GameManager.flags.get("hands_accept", false)), "the stay check does not keep that flag")
	_expect(GameManager.art_shot == "wake_open", "the choice check returns to the open-eyed picture")
	main.on_opening_choice("withdraw")
	main.on_opening_choice("accept")
	_expect(bool(GameManager.flags.get("hands_withdraw", false)), "pulling away is still recorded")
	_expect(not bool(GameManager.flags.get("hands_accept", false)), "a second click does not also leave his hands")
	_expect(int(GameManager.personality["independence"]) == 1, "pulling away still adds independence")
	_expect(int(GameManager.personality["vulnerability"]) == 0, "the skipped hand choice adds nothing")
	_expect(GameManager.art_shot == "wake_apart", "pulling away uses the separated hands")
	_expect(_art_get(main, "plate_id") == "apart", "pulling away shows the drawing-back picture")
	_expect(_art_get(main, "frame_scale") == Vector2.ONE, "the drawing-back picture stays full frame")
	await get_tree().process_frame
	main.on_opening_choice("companions")
	await get_tree().process_frame
	_expect(int(_art_get(main, "ambient_token")) == ambient_token, "dialogue does not restart the hearth effects")
	main.on_opening_choice("onward")
	await get_tree().process_frame
	main.on_opening_choice("grateful")
	await get_tree().process_frame
	_expect(not _shown_text(main).contains("grows distant"), "he does not drift before answering Seren")
	var before_stay := GameManager.to_state()
	main.on_opening_choice("space")
	await get_tree().process_frame
	var quiet := _shown_text(main)
	_expect(quiet.contains("leaves you the fireside"), "asking for quiet still has its answer")
	_expect(quiet.contains("grows distant"), "the quiet branch ends in the same drift")
	_expect(GameManager.phase == GameManager.Phase.MORNING, "the drift starts before the afternoon")
	_expect(bool(_art_get(main, "is_covering")), "asking for quiet closes his eyes")
	_expect(int(_art_get(main, "drift_count")) == 1, "the quiet branch uses the one drift")
	GameManager.apply_state(before_stay)
	await get_tree().process_frame
	_expect(not bool(GameManager.flags.get("seren_gave_space", false)), "the quiet check does not keep that flag")
	main.on_opening_choice("stay")
	await get_tree().process_frame
	var stayed := _shown_text(main)
	_expect(bool(GameManager.flags.get("seren_stayed", false)), "letting her sit is still recorded")
	_expect(not stayed.contains("leaves you the fireside"), "letting her sit does not play the quiet answer")
	_expect(stayed.contains("grows distant"), "letting her sit ends in the same drift")
	_expect(GameManager.phase == GameManager.Phase.MORNING, "letting her sit does not skip the drift")
	_expect(int(_art_get(main, "drift_count")) == 2, "both branches share the drift, one at a time")
	var swaps_before := int(_art_get(main, "swap_count"))
	main.on_advance()
	await get_tree().process_frame
	_expect(GameManager.phase == GameManager.Phase.AFTERNOON, "finishing the drift reveals the afternoon")
	_expect(_art_get(main, "ambient_scene") == "", "leaving the hearth clears the firelight and smoke")
	_expect(int(_art_get(main, "swap_count")) == swaps_before + 1, "the afternoon arrives on one blink")
	for size in sizes:
		await _fit_page(main, size)
		_expect_on_screen(main, ["Feed the chickens", "Replenish their hay", "Sweep the front room", "Sit with Seren"], size)
	main.on_advance()
	_expect(GameManager.phase == GameManager.Phase.AFTERNOON, "a blink does not change the period before the eyes close")
	_expect(bool(_art_get(main, "is_covering")), "afternoon into evening starts a blink")
	main.on_advance()
	await get_tree().process_frame
	_expect(GameManager.phase == GameManager.Phase.EVENING, "the evening blink opens on supper")
	_expect(int(_art_get(main, "swap_count")) == swaps_before + 2, "mashing the blink does not play it twice")
	_expect(not bool(_art_get(main, "is_covering")), "the evening blink finishes clear")
	main.queue_free()


func _fit_page(main: Control, size: Vector2) -> void:
	main.size = size
	await get_tree().process_frame
	await get_tree().process_frame


func _expect_on_screen(main: Control, snippets: Array, size: Vector2) -> void:
	var stage := main.find_child("SceneStage", true, false) as Control
	var panel := main.find_child("DialoguePanel", true, false) as Control
	var scroll := main.find_child("DialogueScroll", true, false) as ScrollContainer
	_expect(stage != null and panel != null and scroll != null, "the scene and the bottom panel should both exist")
	if stage == null or panel == null or scroll == null:
		return
	_expect(stage.size.y >= size.y * 0.25, "the scene should keep at least a quarter of the window at %s, got %.0f" % [size, stage.size.y])
	_expect(panel.size.y <= size.y * 0.62, "the panel should not cover the scene at %s, got %.0f" % [size, panel.size.y])
	_expect(panel.size.x >= size.x * 0.8, "the panel should span the width at %s, got %.0f" % [size, panel.size.x])
	var wide := false
	for label in _rich_labels(scroll):
		if label.is_visible_in_tree() and label.size.x >= 280:
			wide = true
	_expect(wide, "dialogue should keep a readable width at %s" % size)
	for snippet in snippets:
		var button := _button_containing(main, str(snippet))
		if button == null:
			_expect(false, "missing '%s' at %s" % [snippet, size])
			continue
		_expect(button.size.x >= 80 and button.size.y >= 28, "'%s' collapsed at %s" % [snippet, size])
		_expect(_inside(button, scroll), "'%s' sits outside the bottom panel at %s" % [snippet, size])
		_expect(_inside(button, main), "'%s' sits outside the page at %s" % [snippet, size])


func _inside(control: Control, frame: Control) -> bool:
	var rect := control.get_global_rect()
	var bounds := frame.get_global_rect()
	return rect.position.x >= bounds.position.x - 1.0 \
		and rect.position.y >= bounds.position.y - 1.0 \
		and rect.end.x <= bounds.end.x + 1.0 \
		and rect.end.y <= bounds.end.y + 1.0


func _scrolls(node: Node) -> Array[ScrollContainer]:
	var found: Array[ScrollContainer] = []
	if node is ScrollContainer:
		found.append(node)
	for child in node.get_children():
		found.append_array(_scrolls(child))
	return found


func _rich_labels(node: Node) -> Array[RichTextLabel]:
	var found: Array[RichTextLabel] = []
	if node is RichTextLabel:
		found.append(node)
	for child in node.get_children():
		found.append_array(_rich_labels(child))
	return found


func _art_call(main: Node, method: String) -> void:
	var art := main.find_child("OpeningArt", true, false)
	_expect(art != null, "the opening pictures should be on the page")
	if art != null:
		art.call(method)


func _shown_text(main: Node) -> String:
	var parts: PackedStringArray = []
	var labels: Array[Label] = []
	var rich: Array[RichTextLabel] = []
	_collect_text(main, labels, rich)
	for label in labels:
		parts.append(label.text)
	for block in rich:
		parts.append(block.text)
	return "\n".join(parts)


func _collect_text(node: Node, labels: Array[Label], rich: Array[RichTextLabel]) -> void:
	if node is Label:
		labels.append(node)
	elif node is RichTextLabel:
		rich.append(node)
	for child in node.get_children():
		_collect_text(child, labels, rich)


func _art_get(main: Node, method: String, args: Array = []) -> Variant:
	var art := main.find_child("OpeningArt", true, false)
	if art == null:
		return null
	return art.callv(method, args)


func _button_containing(node: Node, snippet: String) -> Button:
	if node is Button and str((node as Button).text).contains(snippet):
		return node
	for child in node.get_children():
		var found := _button_containing(child, snippet)
		if found != null:
			return found
	return null


func _check_page_layout(main: Control) -> void:
	var scroll := main.find_child("DialogueScroll", true, false) as ScrollContainer
	var stage := main.find_child("SceneStage", true, false) as Control
	if scroll == null or stage == null:
		_expect(false, "the page should keep a scene and a bottom panel")
		return
	_expect(scroll.size.y >= 120, "the bottom panel should keep a usable height, got %.0f" % scroll.size.y)
	_expect(stage.size.y >= 120, "the scene should stay visible above the panel, got %.0f" % stage.size.y)
	_expect(stage.global_position.y + 1.0 < scroll.global_position.y, "the scene should sit above the dialogue")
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
