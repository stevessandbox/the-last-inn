class_name OpeningFlow
extends RefCounted
## Beats for the first three days. The old week does not read this file.


static var _data: Dictionary = {}


static func load_data() -> Dictionary:
	if _data.is_empty():
		_data = JsonFiles.load_dict("res://data/opening.json")
	return _data


static func beat(id: String) -> Dictionary:
	var beats: Dictionary = load_data().get("beats", {})
	var raw: Variant = beats.get(id, {})
	if typeof(raw) != TYPE_DICTIONARY:
		return {}
	return raw


static func activity(id: String) -> Dictionary:
	var activities: Dictionary = load_data().get("activities", {})
	var raw: Variant = activities.get(id, {})
	if typeof(raw) != TYPE_DICTIONARY:
		return {}
	return raw


static func choice(beat_id: String, choice_id: String) -> Dictionary:
	for raw in beat(beat_id).get("choices", []):
		if typeof(raw) != TYPE_DICTIONARY:
			continue
		var item: Dictionary = raw
		if str(item.get("id", "")) == choice_id:
			return item
	return {}


static func visible_lines(beat_id: String) -> PackedStringArray:
	var data := beat(beat_id)
	if beat_id == "prologue_eyes" and GameManager.art_shot != "eyes":
		var fallen: PackedStringArray = []
		for line in data.get("fallen", []):
			fallen.append(str(line))
		if not fallen.is_empty():
			return fallen
	var lines: PackedStringArray = []
	for raw in data.get("extra_if", []):
		if typeof(raw) != TYPE_DICTIONARY:
			continue
		var block: Dictionary = raw
		if not bool(GameManager.flags.get(str(block.get("flag", "")), false)):
			continue
		for line in block.get("lines", []):
			lines.append(str(line))
	for line in data.get("lines", []):
		lines.append(str(line))
	for raw in data.get("after_if", []):
		if typeof(raw) != TYPE_DICTIONARY:
			continue
		var later: Dictionary = raw
		if not bool(GameManager.flags.get(str(later.get("flag", "")), false)):
			continue
		for line in later.get("lines", []):
			lines.append(str(line))
	if GameManager.clock_open:
		for line in data.get("closing", []):
			lines.append(str(line))
	return lines


static func player_text() -> String:
	var parts: PackedStringArray = []
	var beats: Dictionary = load_data().get("beats", {})
	for beat_id in beats.keys():
		var data: Dictionary = beats[beat_id]
		parts.append(str(data.get("title", "")))
		for line in data.get("fallen", []):
			parts.append(str(line))
		for line in data.get("lines", []):
			parts.append(str(line))
		for raw in data.get("after_if", []):
			if typeof(raw) != TYPE_DICTIONARY:
				continue
			for line in raw.get("lines", []):
				parts.append(str(line))
		for line in data.get("closing", []):
			parts.append(str(line))
		for raw in data.get("extra_if", []):
			if typeof(raw) != TYPE_DICTIONARY:
				continue
			for line in raw.get("lines", []):
				parts.append(str(line))
		for raw in data.get("choices", []):
			if typeof(raw) == TYPE_DICTIONARY:
				parts.append(str(raw.get("label", "")))
		for raw in data.get("around", []):
			parts.append(str(raw))
	var activities: Dictionary = load_data().get("activities", {})
	for activity_id in activities.keys():
		var data: Dictionary = activities[activity_id]
		parts.append(str(data.get("label", "")))
		parts.append(str(data.get("result", "")))
	return "\n".join(parts)
