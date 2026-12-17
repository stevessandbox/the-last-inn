class_name OpeningView
extends RefCounted
## Presents the snowstorm opening. The legacy week has its own view.


static func render(host: Node, content: VBoxContainer) -> void:
	var data := OpeningFlow.beat(GameManager.beat)
	content.add_child(InnTheme.label(str(data.get("title", "The Last Inn")), 28, InnTheme.CREAM))
	content.add_child(InnTheme.label(GameManager.trait_line(), 14, InnTheme.MUTED))
	if GameManager.hours_budget > 0:
		content.add_child(InnTheme.label("Hours left %d of %d. You do not have to spend them." % [GameManager.hours_left, GameManager.hours_budget], 16, InnTheme.GOLD))
	for line in OpeningFlow.visible_lines(GameManager.beat):
		content.add_child(InnTheme.body(line))
	for note in GameManager.activity_notes:
		content.add_child(InnTheme.body(note))
	var around: Array = data.get("around", [])
	if not around.is_empty():
		var box := InnTheme.vbox(6)
		box.add_child(InnTheme.label("Who's around?", 22, InnTheme.GOLD))
		for line in around:
			box.add_child(InnTheme.body(str(line)))
		var panel := InnTheme.card()
		panel.add_child(box)
		content.add_child(panel)
	if not GameManager.clock_open:
		for raw in data.get("choices", []):
			if typeof(raw) != TYPE_DICTIONARY:
				continue
			var choice: Dictionary = raw
			var button := InnTheme.button(str(choice.get("label", "Continue")))
			button.pressed.connect(host.on_opening_choice.bind(str(choice.get("id", ""))))
			content.add_child(button)
		return
	_activities(host, content, data.get("activities", []))


static func _activities(host: Node, content: VBoxContainer, listed: Array) -> void:
	if listed.is_empty():
		return
	var box := InnTheme.vbox(8)
	box.add_child(InnTheme.label("What you can do", 22, InnTheme.GOLD))
	var any := false
	for activity_id in listed:
		var spec := OpeningFlow.activity(str(activity_id))
		if spec.is_empty():
			continue
		var requires := str(spec.get("requires", ""))
		if requires != "" and not bool(GameManager.flags.get(requires, false)):
			continue
		any = true
		var key := "%d:%s" % [GameManager.day, str(activity_id)]
		var done := GameManager.done_activities.has(key)
		var cost := int(spec.get("hours", 0))
		var suffix := "Done" if done else ("%d hour" % cost if cost == 1 else ("%d hours" % cost if cost > 0 else "Talk"))
		var button := InnTheme.button("%s  ·  %s" % [spec.get("label", activity_id), suffix])
		button.disabled = done or cost > GameManager.hours_left
		button.pressed.connect(host.on_opening_activity.bind(str(activity_id)))
		box.add_child(button)
	if not any:
		return
	var panel := InnTheme.card()
	panel.add_child(box)
	content.add_child(panel)
