class_name GameEffects
extends RefCounted
## Applies data-driven consequences from events and dialogue.
##
## Effect fields:
##   type: gold, food, supplies, reputation,
##         affection, trust, loyalty, quest,
##         affection_all, trust_all, loyalty_all,
##         flag, repair
##   amount, character, id, value


static func can_apply(effects: Array) -> bool:
	var gold := 0
	var food := 0
	var supplies := 0
	for raw in effects:
		if typeof(raw) != TYPE_DICTIONARY:
			continue
		var effect: Dictionary = raw
		var amount := int(effect.get("amount", 0))
		match str(effect.get("type", "")):
			"gold":
				gold += amount
			"food":
				food += amount
			"supplies":
				supplies += amount
	return InnManager.gold + gold >= 0 and InnManager.food + food >= 0 and InnManager.supplies + supplies >= 0


static func apply(effects: Array) -> bool:
	if not can_apply(effects):
		return false
	for raw in effects:
		if typeof(raw) != TYPE_DICTIONARY:
			continue
		_apply_one(raw)
	return true


static func _apply_one(effect: Dictionary) -> void:
	var type := str(effect.get("type", ""))
	var amount := int(effect.get("amount", 0))
	match type:
		"gold":
			InnManager.add_gold(amount)
		"food":
			InnManager.add_food(amount)
		"supplies":
			InnManager.add_supplies(amount)
		"reputation":
			InnManager.add_reputation(amount)
		"affection", "trust", "loyalty", "quest":
			CharacterManager.add_stat(str(effect.get("character", "")), type, amount)
		"affection_all":
			CharacterManager.add_stat_all("affection", amount)
		"trust_all":
			CharacterManager.add_stat_all("trust", amount)
		"loyalty_all":
			CharacterManager.add_stat_all("loyalty", amount)
		"flag":
			var flag_id := str(effect.get("id", ""))
			if flag_id != "":
				GameManager.flags[flag_id] = bool(effect.get("value", true))
		"repair":
			InnManager.repaired_today = true
		_:
			push_warning("Unknown effect type: %s" % type)
