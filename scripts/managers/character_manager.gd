extends Node
## Roster, relationship stats, and who is free to talk.


var definitions: Dictionary = {}
var order: Array[String] = []
var roster: Dictionary = {}
var assignments: Dictionary = {}


func _ready() -> void:
	var data := JsonFiles.load_dict("res://data/characters.json")
	for raw in data.get("characters", []):
		if typeof(raw) != TYPE_DICTIONARY:
			continue
		var definition: Dictionary = raw
		var id := str(definition.get("id", ""))
		if id == "":
			continue
		definitions[id] = definition
		order.append(id)
	reset()


func reset() -> void:
	roster.clear()
	assignments.clear()
	for id in order:
		var starting: Dictionary = definitions[id].get("starting", {})
		roster[id] = {
			"affection": int(starting.get("affection", 0)),
			"trust": int(starting.get("trust", 0)),
			"loyalty": int(starting.get("loyalty", 0)),
			"quest": int(starting.get("quest", 0)),
		}


func definition(id: String) -> Dictionary:
	var raw: Variant = definitions.get(id, {})
	if typeof(raw) != TYPE_DICTIONARY:
		return {}
	return raw


func get_stat(id: String, stat: String) -> int:
	if not roster.has(id):
		return 0
	return int(roster[id].get(stat, 0))


func add_stat(id: String, stat: String, amount: int) -> void:
	if not roster.has(id):
		return
	roster[id][stat] = clampi(get_stat(id, stat) + amount, 0, _stat_cap())


func add_stat_all(stat: String, amount: int) -> void:
	for id in order:
		add_stat(id, stat, amount)


func is_assigned(id: String) -> bool:
	return bool(assignments.get(id, false))


func is_available(id: String) -> bool:
	return roster.has(id) and not is_assigned(id)


func set_assigned(id: String, assigned: bool) -> bool:
	if not roster.has(id):
		return false
	if not assigned and id == "vesper" and InnManager.vesper_locked:
		return false
	assignments[id] = assigned
	return true


func clear_assignments() -> void:
	assignments.clear()


func assigned_ids() -> Array:
	var ids: Array = []
	for id in order:
		if is_assigned(id):
			ids.append(id)
	return ids


func available_ids() -> Array:
	var ids: Array = []
	for id in order:
		if is_available(id):
			ids.append(id)
	return ids


func to_dict() -> Dictionary:
	return {
		"stats": roster.duplicate(true),
		"assignments": assignments.duplicate(true),
	}


func from_dict(data: Dictionary) -> void:
	reset()
	var stats: Dictionary = data.get("stats", {})
	for id in order:
		if not stats.has(id) or typeof(stats[id]) != TYPE_DICTIONARY:
			continue
		var saved: Dictionary = stats[id]
		roster[id] = {
			"affection": clampi(int(saved.get("affection", 0)), 0, _stat_cap()),
			"trust": clampi(int(saved.get("trust", 0)), 0, _stat_cap()),
			"loyalty": clampi(int(saved.get("loyalty", 0)), 0, _stat_cap()),
			"quest": clampi(int(saved.get("quest", 0)), 0, _stat_cap()),
		}
	assignments.clear()
	var saved_assignments: Dictionary = data.get("assignments", {})
	for id in order:
		assignments[id] = bool(saved_assignments.get(id, false))


func _stat_cap() -> int:
	return int(InnManager.balance.get("caps", {}).get("relationship", 100))
