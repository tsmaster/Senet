class_name SenetMainMenu
extends SenetScreen
## Title screen. Emits chosen; the parent decides what to mount.

signal chosen(choice: int)

enum Choice { VS_COMPUTER, TWO_PLAYERS, WATCH, HOW_TO, SETTINGS, QUIT }

var _menu: RetroMenu
var _items: RetroMenuItem
var _help: RetroTextPanel


func build() -> void:
	super.build()
	add_heading("SENET", 64, 32)
	add_heading("THE GAME OF PASSING", 128, 16)
	_menu = add_menu(Vector2(320, 224))
	_menu.item_activated.connect(_on_item)
	# Backing out of the top level must not leave an empty screen.
	_menu.closed.connect(func() -> void: _menu.open(_items))

	_help = RetroTextPanel.new()
	_help.centered = true
	_help.panel_size = Vector2(800, 560)
	screen.add_child(_help)
	_help.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_help.closed.connect(func() -> void: _menu.open(_items))

	_items = RetroMenuItem.new("main")
	_items.add_item("Play the computer", Choice.VS_COMPUTER)
	_items.add_item("Two players", Choice.TWO_PLAYERS)
	_items.add_item("Watch a match", Choice.WATCH)
	_items.add_item("How to play", Choice.HOW_TO)
	_items.add_item("Settings", Choice.SETTINGS)
	_items.add_item("Quit", Choice.QUIT)


func setup() -> void:
	_menu.open(_items)


func _on_item(item: RetroMenuItem) -> void:
	if item.id == Choice.HOW_TO:
		_menu.visible = false
		_help.open(SenetText.HOW_TO_PLAY, "How to play", true)
	else:
		chosen.emit(item.id)
