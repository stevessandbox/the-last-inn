class_name Conditions
extends RefCounted
## Shared requirement checks for events and dialogue.


static func met(conditions: Dictionary, character_id: String = "") -> bool:
	if conditions.is_empty():
		return true
	if GameManager.day < int(conditions.get("min_day", 1)):
		return false
	if conditions.has("max_day") and GameManager.day > int(conditions["max_day"]):
		return false
	if InnManager.reputation < int(conditions.get("min_reputation", 0)):
		return false
	for flag in conditions.get("required_flags", []):
		if not bool(GameManager.flags.get(str(flag), false)):
			return false
	for flag in conditions.get("forbidden_flags", []):
		if bool(GameManager.flags.get(str(flag), false)):
			return false
	if character_id != "":
		var minimums: Dictionary = conditions.get("min_stats", {})
		for stat in minimums.keys():
			if CharacterManager.get_stat(character_id, str(stat)) < int(minimums[stat]):
				return false
	return true
