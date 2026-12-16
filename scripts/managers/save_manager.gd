extends Node
## Reads and writes the campaign ledger to user://save.json.


const SAVE_PATH := "user://save.json"
const SAVE_VERSION := 1


func has_save() -> bool:
	return FileAccess.file_exists(SAVE_PATH)


func save_game() -> String:
	if GameManager.phase == GameManager.Phase.TITLE:
		return "There is no day to record yet."
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file == null:
		return "The ledger could not be opened."
	file.store_string(JSON.stringify(GameManager.to_state(), "\t"))
	return ""


func load_game() -> String:
	if not has_save():
		return "No saved ledger was found."
	var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file == null:
		return "The ledger could not be opened."
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	if typeof(parsed) != TYPE_DICTIONARY:
		return "The ledger is unreadable."
	var data: Dictionary = parsed
	if int(data.get("version", 0)) != SAVE_VERSION:
		return "This ledger belongs to a different version of the inn."
	GameManager.apply_state(data)
	return ""
