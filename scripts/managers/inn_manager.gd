extends Node
## Resources, prices, and the night's ledger.


signal resources_changed

var balance: Dictionary = {}
var gold: int = 0
var food: int = 0
var supplies: int = 0
var reputation: int = 0
var repaired_today: bool = false
var vesper_locked: bool = false


func _ready() -> void:
	balance = JsonFiles.load_dict("res://data/balance.json")
	reset_from_balance()


func reset_from_balance() -> void:
	var starting: Dictionary = balance.get("starting", {})
	gold = int(starting.get("gold", 46))
	food = int(starting.get("food", 8))
	supplies = int(starting.get("supplies", 5))
	reputation = int(starting.get("reputation", 28))
	repaired_today = false
	vesper_locked = false
	resources_changed.emit()


func campaign_days() -> int:
	return maxi(1, int(balance.get("campaign_days", 7)))


func reputation_label() -> String:
	if reputation <= 15:
		return "Forgotten"
	if reputation <= 35:
		return "Whispered"
	if reputation <= 60:
		return "Known"
	return "Sought"


func add_gold(amount: int) -> void:
	gold = maxi(0, gold + amount)
	resources_changed.emit()


func add_food(amount: int) -> void:
	food = clampi(food + amount, 0, _cap("food"))
	resources_changed.emit()


func add_supplies(amount: int) -> void:
	supplies = clampi(supplies + amount, 0, _cap("supplies"))
	resources_changed.emit()


func add_reputation(amount: int) -> void:
	reputation = clampi(reputation + amount, 0, _cap("reputation"))
	resources_changed.emit()


func gold_price(base_cost: int) -> int:
	if base_cost <= 0:
		return 0
	if not CharacterManager.is_assigned("vesper"):
		return base_cost
	var percent := int(balance.get("daily", {}).get("vesper_discount_percent", 25))
	var priced := int(base_cost * (100 - percent) / 100)
	return maxi(1, priced)


func can_purchase(action_id: String) -> bool:
	var action := _action(action_id)
	if action.is_empty():
		return false
	if str(action.get("once", "")) == "repaired" and repaired_today:
		return false
	var cost: Dictionary = action.get("cost", {})
	var gain: Dictionary = action.get("gain", {})
	if gold < gold_price(int(cost.get("gold", 0))):
		return false
	if supplies < int(cost.get("supplies", 0)):
		return false
	if food < int(cost.get("food", 0)):
		return false
	if int(gain.get("food", 0)) > 0 and food >= _cap("food"):
		return false
	if int(gain.get("supplies", 0)) > 0 and supplies >= _cap("supplies"):
		return false
	return true


func purchase(action_id: String) -> bool:
	if not can_purchase(action_id):
		return false
	var action := _action(action_id)
	var cost: Dictionary = action.get("cost", {})
	var gain: Dictionary = action.get("gain", {})
	var base_gold := int(cost.get("gold", 0))
	var price := gold_price(base_gold)
	if price < base_gold:
		vesper_locked = true
	gold -= price
	supplies -= int(cost.get("supplies", 0))
	food -= int(cost.get("food", 0))
	food = mini(food + int(gain.get("food", 0)), _cap("food"))
	supplies = mini(supplies + int(gain.get("supplies", 0)), _cap("supplies"))
	if str(action.get("once", "")) == "repaired":
		repaired_today = true
	add_reputation(int(gain.get("reputation", 0)))
	resources_changed.emit()
	return true


func security_triggers(day: int) -> bool:
	var chance := int(balance.get("daily", {}).get("security_chance_percent", 40))
	var roll := (day * 37) % 100
	return roll < chance


func resolve_night(assigned_ids: Array, day: int) -> Dictionary:
	var daily: Dictionary = balance.get("daily", {})
	var lines: PackedStringArray = []
	var upkeep := int(daily.get("food_upkeep", 3))
	var served := mini(food, upkeep)
	var base_income := int(daily.get("base_income", 12))
	var income := base_income if upkeep <= 0 or served >= upkeep else int(float(base_income) * float(served) / float(upkeep))
	food -= served
	if served < upkeep:
		lines.append("The larder runs short. Guests are served what remains, and not all of them are kind about it.")
		add_reputation(int(daily.get("shortage_reputation", -8)))
	else:
		lines.append("The house eats, and so do the guests.")
	gold += income
	lines.append("The evening's custom comes to %d gold." % income)

	var wages := int(daily.get("wages", 6))
	if gold >= wages:
		gold -= wages
		lines.append("Candles, wages and ordinary upkeep take %d gold." % wages)
	else:
		var paid := gold
		gold = 0
		add_reputation(int(daily.get("unpaid_reputation", -5)))
		lines.append("You could pay only %d of %d gold in upkeep. The shortfall is noticed." % [paid, wages])

	var watched := assigned_ids.has("seren")
	var investigated := assigned_ids.has("mirelle")
	var traded := assigned_ids.has("vesper")
	if traded:
		lines.append("Vesper spent the day with her contacts. The purchases that went through her were cheaper.")
	if investigated:
		lines.append("Mirelle leaves a page of notes on the bar. The road is speaking in patterns, not weather.")
		add_reputation(int(daily.get("mirelle_reputation", 2)))
	if watched:
		lines.append("Seren keeps the watch. The yard stays quiet.")
	elif security_triggers(day):
		var loss := mini(gold, int(daily.get("security_loss", 8)))
		gold -= loss
		lines.append("Someone tested the yard. The strongbox is lighter.")
	else:
		lines.append("The yard was unwatched, and the night left it alone.")

	if repaired_today:
		lines.append("The repairs hold. The beam stays where it was put.")
	else:
		lines.append("The west beam takes on a little more water.")
		add_reputation(int(daily.get("decay_reputation", -2)))

	repaired_today = false
	lines.append("Ledger — gold %d, food %d, supplies %d, reputation %d (%s)." % [gold, food, supplies, reputation, reputation_label()])
	resources_changed.emit()
	return {
		"lines": Array(lines),
		"story": {
			"seren_watched": watched,
			"mirelle_notes": investigated,
			"vesper_traded": traded,
		},
	}


func to_dict() -> Dictionary:
	return {
		"gold": gold,
		"food": food,
		"supplies": supplies,
		"reputation": reputation,
		"repaired_today": repaired_today,
		"vesper_locked": vesper_locked,
	}


func from_dict(data: Dictionary) -> void:
	gold = int(data.get("gold", gold))
	food = int(data.get("food", food))
	supplies = int(data.get("supplies", supplies))
	reputation = int(data.get("reputation", reputation))
	repaired_today = bool(data.get("repaired_today", false))
	vesper_locked = bool(data.get("vesper_locked", false))
	resources_changed.emit()


func action_ids() -> Array:
	var actions: Dictionary = balance.get("actions", {})
	return actions.keys()


func action_label(action_id: String) -> String:
	return str(_action(action_id).get("label", action_id))


func action_cost(action_id: String) -> Dictionary:
	var cost: Dictionary = _action(action_id).get("cost", {})
	return cost


func _action(action_id: String) -> Dictionary:
	var actions: Dictionary = balance.get("actions", {})
	var raw: Variant = actions.get(action_id, {})
	if typeof(raw) != TYPE_DICTIONARY:
		return {}
	return raw


func _cap(key: String) -> int:
	return int(balance.get("caps", {}).get(key, 100))
