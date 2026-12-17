class_name InnTheme
extends RefCounted
## Palette and controls for the inn's interface.


const CREAM := Color("e6d7c3")
const MUTED := Color("a89888")
const FAINT := Color("6d645c")
const BURGUNDY := Color("8f3d45")
const PANEL := Color("1c1815")
const PANEL_BORDER := Color("3d342e")
const BUTTON := Color("2a2420")
const BUTTON_HOVER := Color("3a312b")
const BUTTON_ON := Color("3a2428")
const GOLD := Color("c2a36b")


static func apply(control: Control) -> void:
	var theme := Theme.new()
	theme.set_color("font_color", "Label", CREAM)
	theme.set_font_size("font_size", "Label", 18)
	theme.set_color("default_color", "RichTextLabel", CREAM)
	theme.set_font_size("normal_font_size", "RichTextLabel", 18)
	theme.set_color("font_color", "Button", CREAM)
	theme.set_font_size("font_size", "Button", 16)
	control.theme = theme


static func button(text: String, align_left: bool = true) -> Button:
	var control := Button.new()
	control.text = text
	control.alignment = HORIZONTAL_ALIGNMENT_LEFT if align_left else HORIZONTAL_ALIGNMENT_CENTER
	control.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	control.clip_text = false
	control.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	control.custom_minimum_size = Vector2(0, 36)
	control.add_theme_font_size_override("font_size", 16)
	control.add_theme_color_override("font_color", CREAM)
	control.add_theme_color_override("font_hover_color", CREAM)
	control.add_theme_color_override("font_pressed_color", CREAM)
	control.add_theme_color_override("font_disabled_color", FAINT)
	control.add_theme_stylebox_override("normal", box(Color(0.11, 0.09, 0.08, 0.28), Color(0.76, 0.64, 0.42, 0.32), 3, 10))
	control.add_theme_stylebox_override("hover", box(Color(0.16, 0.12, 0.11, 0.5), Color(BURGUNDY.r, BURGUNDY.g, BURGUNDY.b, 0.7), 3, 10))
	control.add_theme_stylebox_override("pressed", box(Color(0.22, 0.12, 0.13, 0.62), Color(BURGUNDY.r, BURGUNDY.g, BURGUNDY.b, 0.85), 3, 10))
	control.add_theme_stylebox_override("disabled", box(Color(0.08, 0.07, 0.06, 0.18), Color(0.25, 0.22, 0.2, 0.25), 3, 10))
	control.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	return control


static func label(text: String, size: int = 18, color: Color = CREAM) -> Label:
	var control := Label.new()
	control.text = text
	control.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	control.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	control.add_theme_font_size_override("font_size", size)
	control.add_theme_color_override("font_color", color)
	return control


static func body(text: String) -> RichTextLabel:
	var control := RichTextLabel.new()
	control.bbcode_enabled = false
	control.fit_content = true
	control.scroll_active = false
	control.selection_enabled = false
	control.text = text
	control.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	control.add_theme_color_override("default_color", CREAM)
	control.add_theme_font_size_override("normal_font_size", 18)
	return control


static func vbox(separation: int = 10) -> VBoxContainer:
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", separation)
	box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return box


static func card() -> PanelContainer:
	var panel := PanelContainer.new()
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
	return panel


static func veil() -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.055, 0.047, 0.04, 0.84)
	style.border_color = Color(0.76, 0.64, 0.42, 0.32)
	style.border_width_top = 1
	style.set_content_margin_all(0)
	style.content_margin_left = 22
	style.content_margin_right = 22
	style.content_margin_top = 14
	style.content_margin_bottom = 12
	return style


static func box(fill: Color, border: Color, radius: int = 4, margin: int = 12) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = border
	style.set_border_width_all(1)
	style.set_corner_radius_all(radius)
	style.content_margin_left = margin
	style.content_margin_right = margin
	style.content_margin_top = margin - 4
	style.content_margin_bottom = margin - 4
	return style
