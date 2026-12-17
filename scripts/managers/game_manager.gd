extends Node
## Campaign clock, phase changes, and the glue between data systems.


signal state_changed

enum Phase { TITLE, MORNING, AFTERNOON, EVENING, NIGHT, EPILOGUE }

var phase: Phase = Phase.TITLE
var day: int = 1
var campaign_days: int = 7
var flags: Dictionary = {}
var seen_events: Array = []
var seen_dialogues: Array = []
var resolved_slots: Array = []
var pending_event: Dictionary = {}
var active_dialogue: Dictionary = {}
var active_speaker: String = ""
var last_report: Dictionary = {}


func new_game() -> void:
	InnManager.reset_from_balance()
	CharacterManager.reset()
	day = 1
	campaign_days = InnManager.campaign_days()
	flags = {}
	seen_events = []
	seen_dialogues = []
	resolved_slots = []
	pending_event = {}
	active_dialogue = {}
	active_speaker = ""
	last_report = {}
	_set_phase(Phase.MORNING)


func advance() -> void:
	if not can_advance():
		return
	match phase:
		Phase.MORNING:
			_set_phase(Phase.AFTERNOON)
		Phase.AFTERNOON:
			_commit_afternoon()
			_set_phase(Phase.EVENING)
		Phase.EVENING:
			_resolve_night()
			_set_phase(Phase.NIGHT)
		Phase.NIGHT:
			if day >= campaign_days:
				_set_phase(Phase.EPILOGUE)
			else:
				day += 1
				CharacterManager.clear_routines()
				InnManager.vesper_locked = false
				_set_phase(Phase.MORNING)
		Phase.EPILOGUE:
			_set_phase(Phase.TITLE)
		_:
			pass


func can_advance() -> bool:
	if phase == Phase.TITLE:
		return false
	if phase == Phase.EVENING and not pending_event.is_empty():
		return false
	if not active_dialogue.is_empty():
		return false
	return true


func primary_action_label() -> String:
	match phase:
		Phase.MORNING:
			return "Open the doors"
		Phase.AFTERNOON:
			return "Move into the evening"
		Phase.EVENING:
			if not pending_event.is_empty():
				return "The evening still needs an answer"
			return "End the night's business"
		Phase.NIGHT:
			if day >= campaign_days:
				return "Close the books"
			return "Begin the next morning"
		Phase.EPILOGUE:
			return "Return to the door"
		_:
			return "Continue"


func choose_event(choice_id: String) -> void:
	if pending_event.is_empty():
		return
	for raw in pending_event.get("choices", []):
		if typeof(raw) != TYPE_DICTIONARY:
			continue
		var choice: Dictionary = raw
		if str(choice.get("id", "")) != choice_id:
			continue
		if not GameEffects.apply(choice.get("effects", [])):
			return
		var event_id := str(pending_event.get("id", ""))
		if event_id != "" and not seen_events.has(event_id):
			seen_events.append(event_id)
		var key := _slot_key()
		if not resolved_slots.has(key):
			resolved_slots.append(key)
		pending_event = {}
		state_changed.emit()
		return


func open_dialogue(character_id: String) -> void:
	if not CharacterManager.is_available(character_id):
		return
	var node := DialogueManager.pick(character_id)
	if node.is_empty():
		var line := CharacterManager.encounter_line(character_id)
		if line == "":
			return
		node = {"id": "", "once": false, "lines": [line], "choices": []}
	active_dialogue = node
	active_speaker = character_id
	state_changed.emit()


func choose_dialogue(choice_id: String) -> void:
	if active_dialogue.is_empty():
		return
	for raw in active_dialogue.get("choices", []):
		if typeof(raw) != TYPE_DICTIONARY:
			continue
		var choice: Dictionary = raw
		if str(choice.get("id", "")) != choice_id:
			continue
		if not GameEffects.apply(choice.get("effects", [])):
			return
		_mark_dialogue_seen()
		active_dialogue = {}
		active_speaker = ""
		state_changed.emit()
		return


func dismiss_dialogue() -> void:
	active_dialogue = {}
	active_speaker = ""
	state_changed.emit()


func phase_name() -> String:
	match phase:
		Phase.TITLE:
			return "title"
		Phase.MORNING:
			return "morning"
		Phase.AFTERNOON:
			return "afternoon"
		Phase.EVENING:
			return "evening"
		Phase.NIGHT:
			return "night"
		Phase.EPILOGUE:
			return "epilogue"
		_:
			return "title"


func phase_title() -> String:
	match phase:
		Phase.TITLE:
			return "The Last Inn"
		Phase.MORNING:
			return "Morning"
		Phase.AFTERNOON:
			return "Afternoon"
		Phase.EVENING:
			return "Evening"
		Phase.NIGHT:
			return "Night"
		Phase.EPILOGUE:
			return "Epilogue"
		_:
			return "The Last Inn"


func header_status() -> String:
	if phase == Phase.TITLE:
		return "A door in the storm"
	if phase == Phase.EPILOGUE:
		return "After %d nights" % day
	return "Day %d   ·   %s" % [day, phase_title()]


func epilogue_lines() -> PackedStringArray:
	var lines: PackedStringArray = []
	lines.append("%d nights on the frontier. The door still opens." % campaign_days)
	if InnManager.reputation >= 61:
		lines.append("Travellers speak of the inn as if it were a promise.")
	elif InnManager.reputation <= 15:
		lines.append("The villages have begun to forget the road to your door.")
	else:
		lines.append("You are a rumour with a warm hearth. For now, that is enough.")
	if bool(flags.get("sold_wanted", false)):
		lines.append("You sold a man's name. The coin remains. The taste of it does not.")
	elif bool(flags.get("sheltered_wanted", false)):
		lines.append("A hunted man slept under your roof. That story will travel without you.")
	elif bool(flags.get("turned_away_wanted", false)):
		lines.append("Calder Venn was turned back into the rain. The magistrate, if he heard, heard a version that favours you.")
	if bool(flags.get("followed_the_name", false)) or bool(flags.get("heard_the_name", false)):
		lines.append("Mirelle has a name from the foundation, and she will not be finished with it when the week is.")
	elif bool(flags.get("buried_the_name", false)):
		lines.append("The name in the stone stays buried. Mirelle knows where, which is not the same as forgetting.")
	for character_id in CharacterManager.order:
		var definition := CharacterManager.definition(character_id)
		lines.append("%s — affection %d, trust %d, loyalty %d, quest %d. %s" % [
			definition.get("name", character_id),
			CharacterManager.get_stat(character_id, "affection"),
			CharacterManager.get_stat(character_id, "trust"),
			CharacterManager.get_stat(character_id, "loyalty"),
			CharacterManager.get_stat(character_id, "quest"),
			_bond_phrase(character_id),
		])
	lines.append("This week is a beginning, not a finished fate. The larger routes are still unwritten.")
	return lines


func to_state() -> Dictionary:
	return {
		"version": SaveManager.SAVE_VERSION,
		"day": day,
		"phase": phase,
		"campaign_days": campaign_days,
		"flags": flags.duplicate(true),
		"seen_events": seen_events.duplicate(),
		"seen_dialogues": seen_dialogues.duplicate(),
		"resolved_slots": resolved_slots.duplicate(),
		"resources": InnManager.to_dict(),
		"characters": CharacterManager.to_dict(),
		"last_report": last_report.duplicate(true),
	}


func apply_state(data: Dictionary) -> void:
	day = maxi(1, int(data.get("day", 1)))
	campaign_days = maxi(1, int(data.get("campaign_days", InnManager.campaign_days())))
	var loaded_phase := int(data.get("phase", Phase.TITLE))
	if loaded_phase < Phase.TITLE or loaded_phase > Phase.EPILOGUE:
		loaded_phase = Phase.TITLE
	phase = loaded_phase as Phase
	flags = {}
	var raw_flags: Variant = data.get("flags", {})
	if typeof(raw_flags) == TYPE_DICTIONARY:
		for key in (raw_flags as Dictionary).keys():
			flags[str(key)] = bool(raw_flags[key])
	seen_events = _string_list(data.get("seen_events", []))
	seen_dialogues = _string_list(data.get("seen_dialogues", []))
	resolved_slots = _string_list(data.get("resolved_slots", []))
	var resources: Variant = data.get("resources", {})
	if typeof(resources) == TYPE_DICTIONARY:
		InnManager.from_dict(resources)
	var characters: Variant = data.get("characters", {})
	if typeof(characters) == TYPE_DICTIONARY:
		CharacterManager.from_dict(characters)
	var report: Variant = data.get("last_report", {})
	last_report = report.duplicate(true) if typeof(report) == TYPE_DICTIONARY else {}
	active_dialogue = {}
	active_speaker = ""
	pending_event = {}
	_refresh_event()
	state_changed.emit()


func _commit_afternoon() -> void:
	if CharacterManager.is_on_routine("mirelle"):
		flags["mirelle_notes"] = true


func _resolve_night() -> void:
	last_report = InnManager.resolve_night(CharacterManager.routine_ids(), day)
	var story: Dictionary = last_report.get("story", {})
	if bool(story.get("mirelle_notes", false)):
		flags["mirelle_notes"] = true
	if bool(story.get("vesper_traded", false)):
		flags["vesper_traded"] = true
	if bool(story.get("seren_watched", false)):
		flags["seren_watched"] = true


func _set_phase(next: Phase) -> void:
	phase = next
	active_dialogue = {}
	active_speaker = ""
	if next == Phase.AFTERNOON:
		CharacterManager.begin_routines()
	_refresh_event()
	state_changed.emit()


func _refresh_event() -> void:
	pending_event = {}
	if phase != Phase.AFTERNOON and phase != Phase.EVENING:
		return
	if resolved_slots.has(_slot_key()):
		return
	pending_event = EventManager.pick_for_phase(phase_name())


func _slot_key() -> String:
	return "%d:%s" % [day, phase_name()]


func _mark_dialogue_seen() -> void:
	if not bool(active_dialogue.get("once", true)):
		return
	var node_id := str(active_dialogue.get("id", ""))
	if node_id != "" and not seen_dialogues.has(node_id):
		seen_dialogues.append(node_id)


func _bond_phrase(character_id: String) -> String:
	var trust := CharacterManager.get_stat(character_id, "trust")
	var affection := CharacterManager.get_stat(character_id, "affection")
	var loyalty := CharacterManager.get_stat(character_id, "loyalty")
	var name := str(CharacterManager.definition(character_id).get("name", "They"))
	if loyalty >= 12 and trust >= 12:
		return "%s has a reason to remain." % name
	if trust <= 4:
		return "Trust between you is thin."
	if affection >= 12:
		return "There is warmth there, carefully held."
	return "What you are to each other is unfinished."


func _string_list(raw: Variant) -> Array:
	var values: Array = []
	if typeof(raw) != TYPE_ARRAY:
		return values
	for item in raw:
		values.append(str(item))
	return values
