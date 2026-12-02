class_name SenetScreen
extends Context
## Base for the game's screens: a context that owns one full-screen Control.
## Subclasses call super.build() and add their widgets to `screen`.

var screen: Control


func build() -> void:
	screen = Control.new()
	screen.theme = SenetTheme.create()
	screen.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(screen)
	screen.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)


## Adds a line of text centered across the screen at height `y`.
func add_heading(text: String, y: float, size := SenetTheme.SIZE) -> Label:
	var label := Label.new()
	label.text = text
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override(&"font_size", size)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	screen.add_child(label)
	label.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	label.offset_top = y
	label.offset_bottom = y + size * 2
	return label


## Adds a full-screen retro menu that stays open when an item is chosen.
func add_menu(origin: Vector2) -> RetroMenu:
	var menu := RetroMenu.new()
	menu.panel_origin = origin
	menu.close_on_activate = false
	screen.add_child(menu)
	menu.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	return menu
