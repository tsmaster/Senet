class_name SenetSettingsScreen
extends SenetScreen
## Edits the shared SenetSettings in place.

signal back_requested

enum Item { EASY, NORMAL, HARD, LIGHT, DARK, RANDOM, FAST, BACK }
enum Group { LEVEL, FIRST }

var _settings: SenetSettings
var _menu: RetroMenu


func bind_dependencies(settings: SenetSettings) -> void:
	_settings = settings


func build() -> void:
	super.build()
	add_heading("SETTINGS", 48, 32)
	_menu = add_menu(Vector2(316, 120))
	_menu.item_toggled.connect(_on_item_toggled)
	_menu.item_activated.connect(
		func(_item: RetroMenuItem) -> void: back_requested.emit()
	)
	_menu.closed.connect(func() -> void: back_requested.emit())


func setup() -> void:
	var items := RetroMenuItem.new("settings")
	var level := items.add_submenu("Computer level")
	for entry: Array in [
		["Easy", SenetSettings.Level.EASY, Item.EASY],
		["Normal", SenetSettings.Level.NORMAL, Item.NORMAL],
		["Hard", SenetSettings.Level.HARD, Item.HARD],
	]:
		level.add_radio(
			entry[0], Group.LEVEL, _settings.level == entry[1], entry[2]
		)
	var first := items.add_submenu("First move")
	for entry: Array in [
		["Light", SenetSettings.First.LIGHT, Item.LIGHT],
		["Dark", SenetSettings.First.DARK, Item.DARK],
		["Random", SenetSettings.First.RANDOM, Item.RANDOM],
	]:
		first.add_radio(
			entry[0], Group.FIRST, _settings.first == entry[1], entry[2]
		)
	items.add_checkbox("Fast play", _settings.fast, Item.FAST)
	items.add_item("Back", Item.BACK)
	_menu.open(items)


func _on_item_toggled(item: RetroMenuItem) -> void:
	match item.id:
		Item.EASY:
			_settings.level = SenetSettings.Level.EASY
		Item.NORMAL:
			_settings.level = SenetSettings.Level.NORMAL
		Item.HARD:
			_settings.level = SenetSettings.Level.HARD
		Item.LIGHT:
			_settings.first = SenetSettings.First.LIGHT
		Item.DARK:
			_settings.first = SenetSettings.First.DARK
		Item.RANDOM:
			_settings.first = SenetSettings.First.RANDOM
		Item.FAST:
			_settings.fast = item.checked
