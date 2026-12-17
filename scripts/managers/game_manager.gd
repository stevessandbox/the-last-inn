extends Node
## Campaign clock, phase changes, and the glue between data systems.


signal state_changed

enum Phase { TITLE, MORNING, AFTERNOON, EVENING, NIGHT, EPILOGUE, PROLOGUE }
enum Mode { LEGACY, OPENING }

const TRAITS: PackedStringArray = ["curiosity", "defiance", "vulnerability", "independence", "warmth"]

var phase: Phase = Phase.TITLE
var mode: Mode = Mode.LEGACY
var day: int = 1
var campaign_days: int = 7
var flags: Dictionary = {}
var beat: String = ""
var clock_open: bool = false
var hours_left: int = 0
var hours_budget: int = 0
var personality: Dictionary = {}
var activity_notes: PackedStringArray = []
var done_activities: Array = []
var art_shot: String = ""
var art_vignette: float = 0.0
var art_busy: bool = false
var art_restore: bool = false
var seen_events: Array = []
var seen_dialogues: Array = []
var resolved_slots: Array = []
var pending_event: Dictionary = {}
var active_dialogue: Dictionary = {}
var active_speaker: String = ""
var last_report: Dictionary = {}


func new_game() -> void:
	_blank_campaign()
	mode = Mode.OPENING
	art_shot = "blizzard"
	art_vignette = 0.0
	art_busy = false
	art_restore = true
	_reset_personality()
	_enter_beat("prologue_snow")
	_set_phase(Phase.PROLOGUE)


func new_legacy_game() -> void:
	_blank_campaign()
	mode = Mode.LEGACY
	_set_phase(Phase.MORNING)


func _blank_campaign() -> void:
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
	beat = ""
	clock_open = false
	hours_left = 0
	hours_budget = 0
	activity_notes = []
	done_activities = []
	art_shot = ""
	art_vignette = 0.0
	art_busy = false
	art_restore = true
	_reset_personality()


func _reset_personality() -> void:
	personality = {}
	for trait_name in TRAITS:
		personality[trait_name] = 0


func advance() -> void:
	if not can_advance():
		return
	if mode == Mode.OPENING:
		_advance_opening()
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
	if mode == Mode.OPENING:
		return clock_open and active_dialogue.is_empty()
	if phase == Phase.EVENING and not pending_event.is_empty():
		return false
	if not active_dialogue.is_empty():
		return false
	return true


func primary_action_label() -> String:
	if mode == Mode.OPENING:
		return _opening_primary_label()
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
		Phase.PROLOGUE:
			return "prologue"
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
		Phase.PROLOGUE:
			return "The snow"
		_:
			return "The Last Inn"


func header_status() -> String:
	if phase == Phase.TITLE:
		return "A door in the storm"
	if mode == Mode.OPENING and phase == Phase.PROLOGUE:
		return "The snow"
	if mode == Mode.OPENING and phase == Phase.EPILOGUE:
		return "Three nights in"
	if phase == Phase.EPILOGUE:
		return "After %d nights" % day
	return "Day %d   ·   %s" % [day, phase_title()]


func epilogue_lines() -> PackedStringArray:
	if mode == Mode.OPENING:
		var opening: PackedStringArray = []
		opening.append("Three nights on from the snow. Your companions are still missing, and you still hope they found a door of their own.")
		opening.append("The innkeeper still runs the house. You have the bed by the kitchen, and work to do for it.")
		opening.append("Whatever watched you in the storm has not explained itself. You never saw who walked past the locked door. The door is still locked.")
		opening.append("The three who came in from the road are not the people you lost. They could not swear they had seen them.")
		opening.append("This is the beginning of the stay.")
		return opening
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
		"mode": mode,
		"beat": beat,
		"clock_open": clock_open,
		"hours_left": hours_left,
		"hours_budget": hours_budget,
		"personality": personality.duplicate(true),
		"activity_notes": Array(activity_notes),
		"done_activities": done_activities.duplicate(),
		"art_shot": art_shot,
		"art_vignette": art_vignette,
	}


func apply_state(data: Dictionary) -> void:
	day = maxi(1, int(data.get("day", 1)))
	campaign_days = maxi(1, int(data.get("campaign_days", InnManager.campaign_days())))
	var loaded_phase := int(data.get("phase", Phase.TITLE))
	if loaded_phase < Phase.TITLE or loaded_phase > Phase.PROLOGUE:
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
	var loaded_mode := int(data.get("mode", Mode.LEGACY))
	mode = Mode.OPENING if loaded_mode == Mode.OPENING else Mode.LEGACY
	beat = str(data.get("beat", ""))
	clock_open = bool(data.get("clock_open", false))
	hours_left = int(data.get("hours_left", 0))
	hours_budget = int(data.get("hours_budget", 0))
	_reset_personality()
	var saved_traits: Variant = data.get("personality", {})
	if typeof(saved_traits) == TYPE_DICTIONARY:
		for trait_name in TRAITS:
			personality[trait_name] = maxi(0, int((saved_traits as Dictionary).get(trait_name, 0)))
	activity_notes = PackedStringArray()
	for line in _string_list(data.get("activity_notes", [])):
		activity_notes.append(line)
	done_activities = _string_list(data.get("done_activities", []))
	art_shot = str(data.get("art_shot", ""))
	art_vignette = float(data.get("art_vignette", 0.0))
	art_busy = false
	_reconcile_art_shot()
	art_restore = true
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
	if mode == Mode.LEGACY and next == Phase.AFTERNOON:
		CharacterManager.begin_routines()
	_refresh_event()
	state_changed.emit()


func _refresh_event() -> void:
	pending_event = {}
	if mode == Mode.OPENING:
		return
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


func choose_opening(choice_id: String) -> void:
	if mode != Mode.OPENING:
		return
	var chosen := OpeningFlow.choice(beat, choice_id)
	if chosen.is_empty():
		return
	var traits: Dictionary = chosen.get("traits", {})
	for trait_name in traits.keys():
		var name := str(trait_name)
		if not personality.has(name):
			continue
		personality[name] = int(personality[name]) + int(traits[trait_name])
	var flag_id := str(chosen.get("flag", ""))
	if flag_id != "":
		flags[flag_id] = true
	for extra in chosen.get("also", []):
		flags[str(extra)] = true
	var next := str(chosen.get("next", ""))
	if next != "":
		_enter_beat(next)
	if bool(chosen.get("open_clock", false)):
		_open_clock_from_beat()
	var phase_label := str(chosen.get("phase", ""))
	if phase_label != "":
		_set_phase(_phase_from_name(phase_label))
		return
	state_changed.emit()


func do_activity(activity_id: String) -> void:
	if mode != Mode.OPENING or not clock_open:
		return
	var listed: Array = OpeningFlow.beat(beat).get("activities", [])
	if not listed.has(activity_id):
		return
	var spec := OpeningFlow.activity(activity_id)
	if spec.is_empty():
		return
	var requires := str(spec.get("requires", ""))
	if requires != "" and not bool(flags.get(requires, false)):
		return
	var key := "%d:%s" % [day, activity_id]
	if done_activities.has(key):
		return
	var cost := int(spec.get("hours", 0))
	if cost > hours_left:
		return
	hours_left -= cost
	done_activities.append(key)
	var flag_id := str(spec.get("flag", ""))
	if flag_id != "":
		flags[flag_id] = true
	activity_notes.append(str(spec.get("result", "")))
	state_changed.emit()


func opening_choices_visible() -> bool:
	if mode != Mode.OPENING or art_busy:
		return mode != Mode.OPENING
	if beat == "prologue_snow":
		return art_shot == "blizzard"
	if beat == "prologue_eyes":
		return art_shot == "eyes"
	if beat == "prologue_collapse":
		return false
	if art_shot == "black":
		return false
	if beat == "day1_hands":
		return art_shot == "wake_open" or art_shot == "wake_face"
	return true


func opening_wants_continue() -> bool:
	if mode != Mode.OPENING or art_busy:
		return false
	return art_shot == "fall" or art_shot == "wake"


func _reconcile_art_shot() -> void:
	if mode != Mode.OPENING:
		art_shot = ""
		art_vignette = 0.0
		return
	if _art_shot_fits(art_shot, beat):
		return
	var derived := _art_shot_for_beat(beat)
	if art_shot != derived:
		art_vignette = 0.0
	art_shot = derived


func _art_shot_fits(shot: String, id: String) -> bool:
	if id == "prologue_snow":
		return shot == "blizzard"
	if id == "prologue_eyes":
		return shot == "fall" or shot == "eyes"
	if id == "prologue_collapse":
		return shot == "black"
	if id == "day1_hands":
		return shot == "wake" or shot == "wake_open" or shot == "wake_face"
	if id in ["day1_tell", "day1_horses", "day1_bargain", "day1_stay"]:
		return shot == "wake_room" or shot == "wake_apart"
	return shot == ""


func _art_shot_for_beat(id: String) -> String:
	if id == "prologue_snow":
		return "blizzard"
	if id == "prologue_eyes":
		return "eyes"
	if id == "prologue_collapse":
		return "black"
	if id == "day1_hands":
		return "wake"
	if id in ["day1_tell", "day1_horses", "day1_bargain", "day1_stay"]:
		if bool(flags.get("hands_withdraw", false)):
			return "wake_apart"
		return "wake_room"
	return ""


func trait_line() -> String:
	var parts: PackedStringArray = []
	for trait_name in TRAITS:
		parts.append("%s %d" % [trait_name.capitalize(), int(personality.get(trait_name, 0))])
	return "   ".join(parts)


func _advance_opening() -> void:
	match phase:
		Phase.MORNING:
			_enter_beat("day%d_afternoon" % day)
			_set_phase(Phase.AFTERNOON)
		Phase.AFTERNOON:
			_enter_beat("day%d_evening" % day)
			_set_phase(Phase.EVENING)
		Phase.EVENING:
			if day == 1:
				day = 2
				_enter_beat("day2_morning")
				_set_phase(Phase.MORNING)
			else:
				_enter_beat("day%d_night" % day)
				_set_phase(Phase.NIGHT)
		Phase.NIGHT:
			if day >= 3:
				_set_phase(Phase.EPILOGUE)
			else:
				day += 1
				_enter_beat("day%d_morning" % day)
				_set_phase(Phase.MORNING)
		Phase.EPILOGUE:
			_set_phase(Phase.TITLE)
		_:
			pass


func _enter_beat(id: String) -> void:
	beat = id
	var data := OpeningFlow.beat(id)
	for flag_id in data.get("on_enter", []):
		flags[str(flag_id)] = true
	clock_open = bool(data.get("clock", false))
	activity_notes = PackedStringArray()
	var budget := int(data.get("hours", 0))
	hours_budget = budget
	hours_left = budget


func _open_clock_from_beat() -> void:
	clock_open = true
	var data := OpeningFlow.beat(beat)
	if hours_budget == 0 and int(data.get("hours", 0)) > 0:
		hours_budget = int(data.get("hours", 0))
		hours_left = hours_budget


func _opening_primary_label() -> String:
	match phase:
		Phase.MORNING:
			return "Into the afternoon"
		Phase.AFTERNOON:
			return "Into the evening"
		Phase.EVENING:
			if day == 1:
				return "Sleep"
			return "Stay for the night"
		Phase.NIGHT:
			if day >= 3:
				return "End the night"
			return "Morning"
		Phase.EPILOGUE:
			return "Return to the door"
		_:
			return "Continue"


func _phase_from_name(label: String) -> Phase:
	match label:
		"morning":
			return Phase.MORNING
		"afternoon":
			return Phase.AFTERNOON
		"evening":
			return Phase.EVENING
		"night":
			return Phase.NIGHT
		"prologue":
			return Phase.PROLOGUE
		_:
			return phase


func _string_list(raw: Variant) -> Array:
	var values: Array = []
	if typeof(raw) != TYPE_ARRAY:
		return values
	for item in raw:
		values.append(str(item))
	return values
