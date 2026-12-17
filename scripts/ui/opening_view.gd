class_name OpeningView
extends RefCounted
## Presents the snowstorm opening. The legacy week has its own view.


static func render(host: Node, story: VBoxContainer, actions: VBoxContainer) -> void:
	var data := OpeningFlow.beat(GameManager.beat)
	story.add_child(InnTheme.label(GameManager.trait_line(), 14, InnTheme.MUTED))
	if GameManager.hours_budget > 0:
		story.add_child(InnTheme.label("%d of %d hours left. You don't have to use them all." % [GameManager.hours_left, GameManager.hours_budget], 16, InnTheme.GOLD))
	for line in OpeningFlow.visible_lines(GameManager.beat):
		story.add_child(InnTheme.body(line))
	for note in GameManager.activity_notes:
		story.add_child(InnTheme.body(note))
	var around: Array = data.get("around", [])
	if not around.is_empty():
		var box := InnTheme.vbox(4)
		box.add_child(InnTheme.label("Who's around?", 16, InnTheme.GOLD))
		for line in around:
			box.add_child(InnTheme.body(str(line)))
		var panel := InnTheme.card()
		panel.add_child(box)
		story.add_child(panel)
	if not GameManager.clock_open:
		if GameManager.opening_choices_visible():
			_choices(host, actions, data.get("choices", []))
		return
	_activities(host, actions, data.get("activities", []))


static func _choices(host: Node, actions: VBoxContainer, listed: Array) -> void:
	var box := InnTheme.vbox(8)
	var any := false
	for raw in listed:
		if typeof(raw) != TYPE_DICTIONARY:
			continue
		any = true
		var choice: Dictionary = raw
		var button := InnTheme.button(str(choice.get("label", "Continue")))
		button.pressed.connect(host.on_opening_choice.bind(str(choice.get("id", ""))))
		box.add_child(button)
	if not any:
		return
	var panel := InnTheme.card()
	panel.add_child(box)
	actions.add_child(panel)


static func _activities(host: Node, actions: VBoxContainer, listed: Array) -> void:
	if listed.is_empty():
		return
	var box := HFlowContainer.new()
	box.add_theme_constant_override("h_separation", 8)
	box.add_theme_constant_override("v_separation", 8)
	box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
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
	actions.add_child(panel)
