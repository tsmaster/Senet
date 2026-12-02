class_name SenetTheme
extends RefCounted
## The pixel font and the theme shared by every screen.

const FONT_PATH := "res://fonts/PressStart2P-Regular.ttf"
## Press Start 2P is designed at 8px, so use multiples of it.
const SIZE := 16
const SMALL := 8


static func font() -> FontFile:
	var pixel: FontFile = load(FONT_PATH)
	pixel.antialiasing = TextServer.FONT_ANTIALIASING_NONE
	pixel.hinting = TextServer.HINTING_NONE
	pixel.subpixel_positioning = TextServer.SUBPIXEL_POSITIONING_DISABLED
	return pixel


static func create() -> Theme:
	var theme := Theme.new()
	theme.default_font = font()
	theme.default_font_size = SIZE
	theme.set_font(&"font", &"RetroMenu", theme.default_font)
	theme.set_font_size(&"font_size", &"RetroMenu", SIZE)
	theme.set_constant(&"item_padding", &"RetroMenu", 8)
	theme.set_constant(&"panel_offset_x", &"RetroMenu", 32)
	theme.set_constant(&"panel_offset_y", &"RetroMenu", 32)
	# Press Start 2P fills its line height, so wrapped text needs a gap.
	theme.set_constant(&"line_separation", &"RichTextLabel", 6)
	return theme
