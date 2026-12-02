class_name SenetResults
extends SenetScreen
## Shows how a match ended.

signal rematch_requested
signal menu_requested

enum Item { REMATCH, MENU }

var _headline := ""
var _details := ""
var _menu: RetroMenu
var _items: RetroMenuItem


func bind_dependencies(headline: String, details: String) -> void:
	_headline = headline
	_details = details


func build() -> void:
	super.build()
	_menu = add_menu(Vector2(380, 320))
	_menu.item_activated.connect(
		func(item: RetroMenuItem) -> void:
			if item.id == Item.REMATCH:
				rematch_requested.emit()
			else:
				menu_requested.emit()
	)
	_menu.closed.connect(func() -> void: menu_requested.emit())
	_items = RetroMenuItem.new("results")
	_items.add_item("Play again", Item.REMATCH)
	_items.add_item("Main menu", Item.MENU)


func setup() -> void:
	add_heading(_headline, 144, 32)
	add_heading(_details, 224)
	_menu.open(_items)
