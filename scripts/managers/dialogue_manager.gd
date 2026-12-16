extends Node
## Picks the earliest unseen dialogue beat a character is willing to give.


var dialogues: Dictionary = {}


func _ready() -> void:
	var data := JsonFiles.load_dict("res://data/dialogue.json")
	var raw: Variant = data.get("dialogues", {})
	if typeof(raw) == TYPE_DICTIONARY:
		dialogues = raw


func pick(character_id: String) -> Dictionary:
	var nodes: Array = dialogues.get(character_id, [])
	var best: Dictionary = {}
	var best_priority := 999999
	var fallback: Dictionary = {}
	for raw in nodes:
		if typeof(raw) != TYPE_DICTIONARY:
			continue
		var node: Dictionary = raw
		var node_id := str(node.get("id", ""))
		if bool(node.get("once", true)) and GameManager.seen_dialogues.has(node_id):
			continue
		var conditions: Dictionary = node.get("conditions", {})
		if not Conditions.met(conditions, character_id):
			continue
		var priority := int(node.get("priority", 0))
		if priority < 0:
			fallback = node
			continue
		if priority < best_priority:
			best = node
			best_priority = priority
	if not best.is_empty():
		return best.duplicate(true)
	if fallback.is_empty():
		return {}
	return fallback.duplicate(true)
