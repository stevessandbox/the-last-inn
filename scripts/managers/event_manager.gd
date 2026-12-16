extends Node
## Selects a single data-driven event for the current day and phase.


var events: Array = []


func _ready() -> void:
	var data := JsonFiles.load_dict("res://data/events.json")
	for raw in data.get("events", []):
		if typeof(raw) == TYPE_DICTIONARY:
			events.append(raw)


func pick_for_phase(phase_id: String) -> Dictionary:
	var candidates: Array = []
	for raw in events:
		var event: Dictionary = raw
		if str(event.get("phase", "")) != phase_id:
			continue
		if bool(event.get("once", true)) and GameManager.seen_events.has(str(event.get("id", ""))):
			continue
		if not Conditions.met(event.get("conditions", {})):
			continue
		candidates.append(event)
	if candidates.is_empty():
		return {}
	candidates.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		var day_a := int(a.get("conditions", {}).get("min_day", 1))
		var day_b := int(b.get("conditions", {}).get("min_day", 1))
		if day_a == day_b:
			return str(a.get("id", "")) < str(b.get("id", ""))
		return day_a < day_b
	)
	return (candidates[0] as Dictionary).duplicate(true)


func present_text(event: Dictionary) -> String:
	for raw in event.get("text_if", []):
		if typeof(raw) != TYPE_DICTIONARY:
			continue
		var variant: Dictionary = raw
		if bool(GameManager.flags.get(str(variant.get("flag", "")), false)):
			return str(variant.get("text", ""))
	return str(event.get("text", ""))
