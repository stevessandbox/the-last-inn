extends Node
## Records the screen the player is looking at.
## Gameplay code does not build controls. The main scene asks for a transition.


signal screen_changed(screen_id: String)

var screen_id: String = "title"


func show(next_id: String) -> void:
	if screen_id == next_id:
		return
	screen_id = next_id
	screen_changed.emit(screen_id)
