class_name SenetBoardView
extends Control
## Draws a SenetMatch and reports mouse use. It never changes the match.
## Laid out for the project's 960x640 viewport.

## The mouse is over the square belonging to choices[index].
signal move_pointed(index: int)
signal move_clicked(index: int)
## A click that is not on a choice, used to throw the sticks.
signal confirm_clicked
signal menu_clicked

const COLUMNS := 10
const CELL := 80.0
const BOARD_ORIGIN := Vector2(80, 160)
const PIECE_RADIUS := 25.0
const TRAY_RADIUS := 12.0
const TRAY_STEP := 30.0
## Heights of each player's name and of the tray of pieces that have left.
const NAME_Y: Array[float] = [470.0, 76.0]
const TRAY_Y: Array[float] = [430.0, 124.0]
const TRAY_X := 480.0
const STICKS_Y := 548.0

const STONE := Color(0.76, 0.66, 0.47)
const STONE_SPECIAL := Color(0.69, 0.58, 0.40)
const STONE_EDGE := Color(0.30, 0.22, 0.14)
const LAPIS := Color(0.13, 0.25, 0.55)
const CARNELIAN := Color(0.66, 0.22, 0.14)
const PIECE_FILL: Array[Color] = [
	Color(0.95, 0.92, 0.84), Color(0.12, 0.13, 0.17)
]
const PIECE_MARK: Array[Color] = [
	Color(0.12, 0.13, 0.17), Color(0.95, 0.92, 0.84)
]
const TEXT := Color(0.95, 0.92, 0.84)
const SELECT := Color(1.0, 0.9, 0.2)
const CHOICE := Color(0.3, 0.9, 0.9)

var game: SenetMatch
var names: Array = ["Light", "Dark"]
var prompt := ""
## Moves that can be picked or are about to be played.
var choices: Array[SenetMove] = []
var selected := -1

var _tween: Tween
var _moving_player := 0
var _moving_move: SenetMove
## How many squares the moving piece has covered.
var _moving_steps := 0.0


## Center of a square (1 to 30). The path snakes: the middle row runs backward.
static func square_center(square: int) -> Vector2:
	var row := (square - 1) / COLUMNS
	var column := (square - 1) % COLUMNS
	if row == 1:
		column = COLUMNS - 1 - column
	return BOARD_ORIGIN + (Vector2(column, row) + Vector2(0.5, 0.5)) * CELL


## Where a piece that has left the board is drawn, for `slot` in the tray.
static func tray_spot(player: int, slot: int) -> Vector2:
	var left := TRAY_X - (SenetState.PIECES - 1) * TRAY_STEP * 0.5
	return Vector2(left + slot * TRAY_STEP, TRAY_Y[player])


## Where a piece is drawn: a square, or the tray for OFF.
static func spot(player: int, square: int) -> Vector2:
	if square == SenetState.OFF:
		return tray_spot(player, 0)
	return square_center(square)


## Slides a piece along its path, then calls `done`.
func animate(
	player: int, move: SenetMove, seconds_per_step: float, done: Callable
) -> void:
	stop_animation()
	_moving_player = player
	_moving_move = move
	_moving_steps = 0.0
	var steps := move.to - move.from
	_tween = create_tween()
	_tween.tween_method(_set_steps, 0.0, float(steps), seconds_per_step * steps)
	_tween.tween_callback(
		func() -> void:
			_moving_move = null
			done.call()
	)


func stop_animation() -> void:
	if _tween != null:
		_tween.kill()
	_moving_move = null


func set_paused(paused: bool) -> void:
	if _tween != null and _tween.is_valid():
		if paused:
			_tween.pause()
		else:
			_tween.play()


func _set_steps(steps: float) -> void:
	_moving_steps = steps
	queue_redraw()


## Index of the choice at a point, preferring the piece that would move over
## the square it would move to. Returns -1 if neither.
func choice_at(point: Vector2) -> int:
	for i in choices.size():
		if _square_rect(choices[i].from).has_point(point):
			return i
	for i in choices.size():
		if (
			not choices[i].bears_off()
			and _square_rect(choices[i].lands).has_point(point)
		):
			return i
	return -1


func _square_rect(square: int) -> Rect2:
	var center := square_center(square)
	return Rect2(center - Vector2(CELL, CELL) * 0.5, Vector2(CELL, CELL))


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		var index := choice_at(event.position)
		if index >= 0:
			move_pointed.emit(index)
	elif event is InputEventMouseButton and event.pressed:
		var viewport := get_viewport()
		if event.button_index == MOUSE_BUTTON_LEFT:
			var index := choice_at(event.position)
			if index >= 0:
				move_clicked.emit(index)
			elif choices.is_empty():
				confirm_clicked.emit()
		elif event.button_index == MOUSE_BUTTON_RIGHT:
			menu_clicked.emit()
		else:
			return
		viewport.set_input_as_handled()


# --- drawing -------------------------------------------------------------


func _draw() -> void:
	if game == null:
		return
	_draw_board()
	_draw_trays()
	_draw_pieces()
	_draw_choices()
	_draw_moving_piece()
	_draw_sticks()
	_text(prompt, Vector2(size.x * 0.5, 36), SenetTheme.SIZE, TEXT)
	_text("Esc / B: menu", Vector2(size.x - 64, 624), SenetTheme.SMALL, STONE)


func _draw_board() -> void:
	for square in range(1, SenetState.SQUARES + 1):
		var center := square_center(square)
		var rect := _square_rect(square).grow(-2)
		var special := square == SenetState.REBIRTH or square >= SenetState.HAPPINESS
		draw_rect(rect, STONE_SPECIAL if special else STONE)
		draw_rect(rect, STONE_EDGE, false, 3.0)
		_text(str(square), center + Vector2(-26, -28), SenetTheme.SMALL, STONE_EDGE)
		match square:
			SenetState.REBIRTH:
				_draw_ankh(center)
			SenetState.HAPPINESS:
				_draw_rosette(center)
			SenetState.WATER:
				_draw_water(center)
			SenetState.TRUTHS, SenetState.RE_ATOUM, SenetState.HORUS:
				_draw_exit_marks(center, SenetState.OFF - square)


func _draw_rosette(center: Vector2) -> void:
	for i in 8:
		var direction := Vector2.from_angle(TAU * i / 8.0)
		draw_circle(
			center + direction * 21.0, 9.0, LAPIS if i % 2 == 0 else CARNELIAN
		)
	draw_circle(center, 12.0, TEXT)
	draw_circle(center, 5.0, CARNELIAN)


## The House of Rebirth, marked with an ankh.
func _draw_ankh(center: Vector2) -> void:
	draw_arc(center + Vector2(0, -12), 10.0, 0, TAU, 20, CARNELIAN, 4.0)
	draw_line(center + Vector2(0, -2), center + Vector2(0, 26), CARNELIAN, 4.0)
	draw_line(center + Vector2(-14, 8), center + Vector2(14, 8), CARNELIAN, 4.0)


func _draw_water(center: Vector2) -> void:
	for row in 3:
		var y := center.y - 14.0 + row * 14.0
		var points := PackedVector2Array()
		for i in 9:
			var x := center.x - 28.0 + i * 7.0
			points.append(Vector2(x, y + (4.0 if i % 2 == 0 else -4.0)))
		draw_polyline(points, LAPIS, 3.0)


## Dots showing the throw that takes a piece off from this square.
func _draw_exit_marks(center: Vector2, throw: int) -> void:
	var start := center.x - (throw - 1) * 9.0
	for i in throw:
		var dot := Vector2(start + i * 18.0, center.y + 10.0)
		draw_circle(dot, 7.0, LAPIS)
		draw_circle(dot, 2.5, TEXT)


func _draw_trays() -> void:
	for player in 2:
		var turn := game.state.current == player
		var title: String = names[player]
		if turn:
			title = "> %s <" % title
		_text(title, Vector2(size.x * 0.5, NAME_Y[player]), SenetTheme.SIZE, TEXT)
		_text("off", Vector2(TRAY_X - 200, TRAY_Y[player]), SenetTheme.SMALL, STONE)
		for slot in SenetState.PIECES:
			draw_arc(
				tray_spot(player, slot), TRAY_RADIUS, 0, TAU, 24, STONE_EDGE, 2.0
			)


func _draw_pieces() -> void:
	for square in range(1, SenetState.SQUARES + 1):
		var piece_owner := game.state.owner_of(square)
		if piece_owner == SenetState.EMPTY:
			continue
		if _is_moving(piece_owner, square):
			continue
		_draw_piece(piece_owner, square_center(square), PIECE_RADIUS)
	for player in 2:
		for slot in game.state.off_count(player):
			_draw_piece(player, tray_spot(player, slot), TRAY_RADIUS)


func _is_moving(player: int, square: int) -> bool:
	return (
		_moving_move != null
		and player == _moving_player
		and square == _moving_move.from
	)


func _draw_piece(player: int, center: Vector2, radius: float) -> void:
	draw_circle(center + Vector2(2, 3), radius, Color(0, 0, 0, 0.4))
	draw_circle(center, radius, PIECE_FILL[player])
	draw_arc(center, radius, 0, TAU, 32, STONE_EDGE, 2.0)
	# Light pieces have a dot, dark pieces a ring, so they differ without color.
	if player == SenetState.Player.LIGHT:
		draw_circle(center, radius * 0.25, PIECE_MARK[player])
	else:
		draw_arc(center, radius * 0.5, 0, TAU, 24, PIECE_MARK[player], 2.0)


func _draw_choices() -> void:
	if choices.is_empty():
		return
	var player := game.state.current
	for i in choices.size():
		if i != selected:
			_outline(choices[i].from, CHOICE, 2.0)
	if selected < 0 or selected >= choices.size():
		return
	var move := choices[selected]
	_outline(move.from, SELECT, 5.0)
	if move.bears_off():
		return
	_outline(move.to, SELECT, 5.0)
	var ghost := square_center(move.to)
	draw_circle(ghost, PIECE_RADIUS, Color(PIECE_FILL[player], 0.55))
	draw_arc(ghost, PIECE_RADIUS, 0, TAU, 32, SELECT, 2.0)


func _outline(square: int, color: Color, width: float) -> void:
	draw_rect(_square_rect(square).grow(-5), color, false, width)


func _draw_moving_piece() -> void:
	if _moving_move == null:
		return
	var last := _moving_move.to - _moving_move.from - 1
	var step := mini(floori(_moving_steps), last)
	var a := _moving_move.from + step
	var start := spot(_moving_player, a)
	var end := spot(_moving_player, a + 1)
	var weight := clampf(_moving_steps - step, 0.0, 1.0)
	var hop := Vector2(0, -sin(weight * PI) * 18.0)
	_draw_piece(_moving_player, start.lerp(end, weight) + hop, PIECE_RADIUS)


## Each throwing stick is a flat bar, with its marked side up or not.
func _draw_sticks() -> void:
	if game.sticks.is_empty():
		return
	for i in game.sticks.size():
		var center := Vector2(380 + i * 56, STICKS_Y)
		var rect := Rect2(center - Vector2(16, 34), Vector2(32, 68))
		var marked := game.sticks[i] == 1
		draw_rect(rect, LAPIS if marked else STONE)
		draw_rect(rect, STONE_EDGE, false, 3.0)
		if marked:
			draw_circle(center, 8.0, TEXT)
	_text("= %d" % game.throw_total(), Vector2(640, STICKS_Y), 32, TEXT)


## Draws text centered on a point.
func _text(text: String, center: Vector2, font_size: int, color: Color) -> void:
	var font := get_theme_default_font()
	var extent := font.get_string_size(
		text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size
	)
	var baseline := Vector2(
		center.x - extent.x * 0.5,
		center.y - extent.y * 0.5 + font.get_ascent(font_size)
	)
	draw_string(
		font,
		baseline.floor(),
		text,
		HORIZONTAL_ALIGNMENT_LEFT,
		-1,
		font_size,
		color
	)
