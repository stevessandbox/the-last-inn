extends Node
## Roster, relationship stats, and what each person is doing on their own.


var definitions: Dictionary = {}
var order: Array[String] = []
var roster: Dictionary = {}
## True while that person is following their own routine. The player does not set this.
var routines: Dictionary = {}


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
	routines.clear()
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


func routine_of(id: String) -> Dictionary:
	var data := definition(id)
	var routine: Variant = data.get("routine", {})
	if typeof(routine) != TYPE_DICTIONARY:
		return {}
	return routine


func is_on_routine(id: String) -> bool:
	return bool(routines.get(id, false))


func begin_routines() -> void:
	for id in order:
		if routine_of(id).is_empty():
			continue
		routines[id] = true


func clear_routines() -> void:
	routines.clear()


## Anyone in the roster can be approached, including someone already occupied.
func is_available(id: String) -> bool:
	return roster.has(id)


func in_common_room(id: String) -> bool:
	if not roster.has(id):
		return false
	if not is_on_routine(id):
		return true
	if GameManager.phase == GameManager.Phase.AFTERNOON:
		return false
	if id == "vesper" and InnManager.vesper_locked:
		return false
	return true


func situation(id: String) -> String:
	var routine := routine_of(id)
	if id == "vesper" and InnManager.vesper_locked and is_on_routine(id):
		return str(routine.get("committed", "Still away, finishing the trade."))
	if not is_on_routine(id):
		return str(routine.get("morning", "In the common room."))
	if in_common_room(id):
		return str(routine.get("evening_status", routine.get("status", "Here.")))
	return str(routine.get("status", "Occupied."))


func encounter_line(id: String) -> String:
	var routine := routine_of(id)
	if id == "vesper" and InnManager.vesper_locked and is_on_routine(id):
		return str(routine.get("committed_encounter", routine.get("encounter", "")))
	if is_on_routine(id) and in_common_room(id):
		return str(routine.get("evening_encounter", ""))
	if is_on_routine(id):
		return str(routine.get("encounter", ""))
	return ""


func routine_ids() -> Array:
	var ids: Array = []
	for id in order:
		if is_on_routine(id):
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
		"routines": routines.duplicate(true),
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
	routines.clear()
	var saved_routines: Variant = data.get("routines", data.get("assignments", {}))
	if typeof(saved_routines) != TYPE_DICTIONARY:
		return
	for id in order:
		routines[id] = bool((saved_routines as Dictionary).get(id, false))


func _stat_cap() -> int:
	return int(InnManager.balance.get("caps", {}).get("relationship", 100))
