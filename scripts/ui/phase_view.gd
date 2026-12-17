class_name PhaseView
extends RefCounted
## Builds the body of the current phase. The host is the main scene.


static func render(host: Node, content: VBoxContainer) -> void:
	if GameManager.mode == GameManager.Mode.OPENING and GameManager.phase != GameManager.Phase.TITLE:
		OpeningView.render(host, content)
		return
	match GameManager.phase:
		GameManager.Phase.TITLE:
			_title(host, content)
		GameManager.Phase.MORNING:
			_morning(content)
		GameManager.Phase.AFTERNOON:
			_afternoon(host, content)
		GameManager.Phase.EVENING:
			_evening(host, content)
		GameManager.Phase.NIGHT:
			_night(content)
		GameManager.Phase.EPILOGUE:
			_epilogue(content)


static func _title(host: Node, content: VBoxContainer) -> void:
	content.add_child(InnTheme.label("The Last Inn", 40, InnTheme.CREAM))
	content.add_child(InnTheme.label("Shelter, strangers, and a storm that will not pass.", 18, InnTheme.GOLD))
	content.add_child(InnTheme.body("The snow took the road, and your companions with it. Half frozen, you find an isolated inn. The innkeeper takes you in. There is a bed, if you will help. The house remains his."))
	content.add_child(InnTheme.body("Others come in out of the same weather. Some are only stranded. Some have reasons of their own. What you learn about them, and what you choose, will matter more than getting through the night. The storm is not finished with any of you."))
	var new_game := InnTheme.button("Begin", false)
	new_game.pressed.connect(host.on_new_game)
	content.add_child(new_game)
	var continue_game := InnTheme.button("Continue", false)
	continue_game.disabled = not SaveManager.has_save()
	continue_game.pressed.connect(host.on_load)
	content.add_child(continue_game)


static func _morning(content: VBoxContainer) -> void:
	content.add_child(InnTheme.body("Morning is for counting. Gold %d. Food %d. Supplies %d. In the villages, the inn is %s." % [
		InnManager.gold,
		InnManager.food,
		InnManager.supplies,
		InnManager.reputation_label().to_lower(),
	]))
	if not GameManager.last_report.is_empty():
		content.add_child(_lines_card("Last night", GameManager.last_report.get("lines", [])))
	content.add_child(InnTheme.body("The house is up. People are seeing to their own morning."))
	content.add_child(_presence_card(null, false))
	content.add_child(_roster_card("The household"))


static func _afternoon(host: Node, content: VBoxContainer) -> void:
	content.add_child(InnTheme.body("The afternoon is yours to spend. The others are already about their own business. The house still needs seeing to."))
	if InnManager.vesper_locked:
		content.add_child(InnTheme.label("Vesper has already dealt for the inn. She will finish that before night.", 16, InnTheme.GOLD))
	content.add_child(_presence_card(host, true))
	content.add_child(_purchase_card(host))
	_add_event(host, content)


static func _evening(host: Node, content: VBoxContainer) -> void:
	if not GameManager.active_dialogue.is_empty():
		_add_dialogue(host, content)
		return
	content.add_child(InnTheme.body("Evening brings people back into the room, when they are coming back."))
	_add_event(host, content)
	content.add_child(_presence_card(host, true))


static func _night(content: VBoxContainer) -> void:
	var lines: Array = GameManager.last_report.get("lines", [])
	if lines.is_empty():
		content.add_child(InnTheme.body("The day closes without a record."))
		return
	content.add_child(_lines_card("The day closes", lines))


static func _epilogue(content: VBoxContainer) -> void:
	content.add_child(InnTheme.label("The books are closed.", 28, InnTheme.CREAM))
	for line in GameManager.epilogue_lines():
		content.add_child(InnTheme.body(line))


static func _add_event(host: Node, content: VBoxContainer) -> void:
	if GameManager.pending_event.is_empty():
		return
	var event := GameManager.pending_event
	var box := InnTheme.vbox(8)
	box.add_child(InnTheme.label(str(event.get("title", "An arrival")), 22, InnTheme.GOLD))
	box.add_child(InnTheme.body(EventManager.present_text(event)))
	for raw in event.get("choices", []):
		if typeof(raw) != TYPE_DICTIONARY:
			continue
		var choice: Dictionary = raw
		var effects: Array = choice.get("effects", [])
		var text := str(choice.get("label", "Choose"))
		if not GameEffects.can_apply(effects):
			text += "\nYou cannot meet the cost."
		var button := InnTheme.button(text)
		button.disabled = not GameEffects.can_apply(effects)
		button.pressed.connect(host.on_event_choice.bind(str(choice.get("id", ""))))
		box.add_child(button)
	var panel := InnTheme.card()
	panel.add_child(box)
	content.add_child(panel)


static func _add_dialogue(host: Node, content: VBoxContainer) -> void:
	var speaker := CharacterManager.definition(GameManager.active_speaker)
	var node := GameManager.active_dialogue
	var box := InnTheme.vbox(8)
	box.add_child(InnTheme.label(str(speaker.get("name", "Conversation")), 22, InnTheme.GOLD))
	box.add_child(InnTheme.label(str(speaker.get("title", "")), 16, InnTheme.MUTED))
	var lead := CharacterManager.encounter_line(GameManager.active_speaker)
	if lead != "" and not _lines_include(node.get("lines", []), lead):
		box.add_child(InnTheme.label(lead, 16, InnTheme.MUTED))
	for line in node.get("lines", []):
		box.add_child(InnTheme.body(str(line)))
	var choices: Array = node.get("choices", [])
	if choices.is_empty():
		var leave := InnTheme.button("Leave it there.")
		leave.pressed.connect(host.on_dismiss_dialogue)
		box.add_child(leave)
	else:
		for raw in choices:
			if typeof(raw) != TYPE_DICTIONARY:
				continue
			var choice: Dictionary = raw
			var effects: Array = choice.get("effects", [])
			var text := str(choice.get("label", "Choose"))
			if not GameEffects.can_apply(effects):
				text += "\nYou cannot meet the cost."
			var button := InnTheme.button(text)
			button.disabled = not GameEffects.can_apply(effects)
			button.pressed.connect(host.on_dialogue_choice.bind(str(choice.get("id", ""))))
			box.add_child(button)
		var unfinished := InnTheme.button("Leave this unfinished.")
		unfinished.pressed.connect(host.on_dismiss_dialogue)
		box.add_child(unfinished)
	var panel := InnTheme.card()
	panel.add_child(box)
	content.add_child(panel)


static func _roster_card(title: String) -> PanelContainer:
	var box := InnTheme.vbox(12)
	box.add_child(InnTheme.label(title, 22, InnTheme.GOLD))
	for character_id in CharacterManager.order:
		box.add_child(_character_block(character_id, false))
	var panel := InnTheme.card()
	panel.add_child(box)
	return panel


static func common_room_notice() -> String:
	for character_id in CharacterManager.order:
		if CharacterManager.in_common_room(character_id):
			return ""
	return "The common room is quiet. Everyone seems to have found something to occupy themselves with."


static func _presence_card(host: Node, offer_approach: bool) -> PanelContainer:
	var box := InnTheme.vbox(8)
	box.add_child(InnTheme.label("Who's around?", 22, InnTheme.GOLD))
	var notice := common_room_notice()
	if notice != "":
		box.add_child(InnTheme.body(notice))
	for character_id in CharacterManager.order:
		var definition := CharacterManager.definition(character_id)
		var name := str(definition.get("name", character_id))
		box.add_child(InnTheme.label("%s — %s" % [name, CharacterManager.situation(character_id)], 18, InnTheme.CREAM))
		if offer_approach:
			box.add_child(InnTheme.label("Affection %d    Trust %d    Loyalty %d" % [
				CharacterManager.get_stat(character_id, "affection"),
				CharacterManager.get_stat(character_id, "trust"),
				CharacterManager.get_stat(character_id, "loyalty"),
			], 15, InnTheme.MUTED))
		if not CharacterManager.in_common_room(character_id):
			var detail := str(CharacterManager.routine_of(character_id).get("detail", ""))
			if detail != "":
				box.add_child(InnTheme.label(detail, 15, InnTheme.MUTED))
		if offer_approach and host != null:
			var verb := "Speak with %s" % name
			if not CharacterManager.in_common_room(character_id):
				verb = "Go and find %s" % name
			var button := InnTheme.button(verb)
			button.pressed.connect(host.on_talk.bind(character_id))
			box.add_child(button)
	var panel := InnTheme.card()
	panel.add_child(box)
	return panel


static func _lines_include(lines: Array, text: String) -> bool:
	for line in lines:
		if str(line) == text:
			return true
	return false


static func _purchase_card(host: Node) -> PanelContainer:
	var box := InnTheme.vbox(8)
	box.add_child(InnTheme.label("The house", 22, InnTheme.GOLD))
	for action_id in InnManager.action_ids():
		var cost: Dictionary = InnManager.action_cost(str(action_id))
		var parts: PackedStringArray = []
		var gold_cost := int(cost.get("gold", 0))
		if gold_cost > 0:
			var price := InnManager.gold_price(gold_cost)
			var gold_text := "%d gold" % price
			if price < gold_cost:
				gold_text += " at Vesper's price"
			parts.append(gold_text)
		if int(cost.get("supplies", 0)) > 0:
			parts.append("%d supplies" % int(cost.get("supplies", 0)))
		if int(cost.get("food", 0)) > 0:
			parts.append("%d food" % int(cost.get("food", 0)))
		var suffix := "" if parts.is_empty() else "  ·  %s" % ", ".join(parts)
		if str(action_id) == "repair" and InnManager.repaired_today:
			suffix = "  ·  already arranged"
		var button := InnTheme.button("%s%s" % [InnManager.action_label(str(action_id)), suffix])
		button.disabled = not InnManager.can_purchase(str(action_id))
		button.pressed.connect(host.on_purchase.bind(str(action_id)))
		box.add_child(button)
	var panel := InnTheme.card()
	panel.add_child(box)
	return panel


static func _character_block(character_id: String, include_summary: bool) -> Control:
	var definition := CharacterManager.definition(character_id)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var strip := ColorRect.new()
	strip.custom_minimum_size = Vector2(6, 0)
	strip.color = Color.html(str(definition.get("accent", "8f3d45")))
	strip.size_flags_vertical = Control.SIZE_EXPAND_FILL
	row.add_child(strip)
	var text := InnTheme.vbox(2)
	text.add_child(InnTheme.label("%s  ·  %s" % [definition.get("name", character_id), definition.get("title", "")], 18, InnTheme.CREAM))
	text.add_child(InnTheme.label("Affection %d    Trust %d    Loyalty %d    Quest %d" % [
		CharacterManager.get_stat(character_id, "affection"),
		CharacterManager.get_stat(character_id, "trust"),
		CharacterManager.get_stat(character_id, "loyalty"),
		CharacterManager.get_stat(character_id, "quest"),
	], 15, InnTheme.MUTED))
	if include_summary:
		text.add_child(InnTheme.label(str(definition.get("summary", "")), 15, InnTheme.MUTED))
	row.add_child(text)
	return row


static func _lines_card(title: String, lines: Array) -> PanelContainer:
	var box := InnTheme.vbox(8)
	box.add_child(InnTheme.label(title, 22, InnTheme.GOLD))
	for line in lines:
		box.add_child(InnTheme.body(str(line)))
	var panel := InnTheme.card()
	panel.add_child(box)
	return panel
