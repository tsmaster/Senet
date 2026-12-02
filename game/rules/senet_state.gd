class_name SenetState
extends RefCounted
## The position in a game of Senet, with Kendall's rules. Independent of the
## scene tree, and cheap to clone for tree search. The throw is not part of the
## state: it is passed to legal_moves().
##
## Squares are numbered 1 to 30 along the snake of the board: the top row left
## to right, the middle row right to left, the bottom row left to right. Both
## players move toward square 30 and then off the board (OFF).
##
## Rules in brief:
##   - A piece moves the throw forward to an empty square, or onto a single
##     opposing piece that is not protected, which swaps places with it.
##   - Two or more pieces of one player side by side protect each other.
##     Squares 26, 28, 29 and 30 are always safe.
##   - Three opposing pieces side by side cannot be passed.
##   - A piece must stop on 26 (House of Happiness) before going further.
##   - Landing on 27 (House of Water) sends a piece back to 15 (House of
##     Rebirth), or the nearest empty square before it.
##   - Leaving the board needs the exact throw: 5 from 26, 3 from 28, 2 from 29
##     and 1 from 30.
##   - Throws of 1, 4 and 5 give another turn.

enum Player { LIGHT, DARK }

const PIECES := 5
const SQUARES := 30
const OFF := 31
const REBIRTH := 15
const HAPPINESS := 26
const WATER := 27
const TRUTHS := 28
const RE_ATOUM := 29
const HORUS := 30
const SAFE: Array[int] = [26, 28, 29, 30]
const EXTRA_THROWS: Array[int] = [1, 4, 5]
const EMPTY := -1
const NOBODY := -1

## Whose turn it is.
var current := Player.LIGHT
var winner := NOBODY

## Owner of each square, indexed 1 to SQUARES (index 0 is unused).
var _board := PackedInt32Array()
## Pieces borne off, per player.
var _off := PackedInt32Array([0, 0])


## Sets up the pieces alternately on squares 1 to 10, Light on the odd ones.
func _init(first := Player.LIGHT) -> void:
	current = first
	_board.resize(SQUARES + 1)
	_board.fill(EMPTY)
	for i in PIECES * 2:
		_board[i + 1] = i % 2


static func other(player: int) -> Player:
	return Player.DARK if player == Player.LIGHT else Player.LIGHT


func clone() -> SenetState:
	var copy := SenetState.new(current)
	copy.winner = winner
	copy._board = _board.duplicate()
	copy._off = _off.duplicate()
	return copy


## The player whose piece is on a square, or EMPTY.
func owner_of(square: int) -> int:
	return _board[square]


func off_count(player: int) -> int:
	return _off[player]


## Pieces of `player` still on the board.
func pieces_on_board(player: int) -> int:
	return PIECES - _off[player]


## Empties the board and the off counts, for setting up positions in tests and
## tools. Then use place() and set_off_count().
func clear() -> void:
	_board.fill(EMPTY)
	_off = PackedInt32Array([0, 0])


## Puts a piece on a square, ignoring the rules.
func place(player: int, square: int) -> void:
	_board[square] = player


func set_off_count(player: int, count: int) -> void:
	_off[player] = count


## True if the piece on `square` cannot be swapped away: it stands on a safe
## square or next to a piece of its owner.
func is_protected(square: int) -> bool:
	var piece_owner := _board[square]
	if piece_owner == EMPTY:
		return false
	if square in SAFE:
		return true
	if square > 1 and _board[square - 1] == piece_owner:
		return true
	return square < SQUARES and _board[square + 1] == piece_owner


## The square a piece goes to after the water: 15, or the nearest empty square
## before it.
func rebirth_square() -> int:
	for square in range(REBIRTH, 0, -1):
		if _board[square] == EMPTY:
			return square
	return 1


## True if three pieces of `player` stand side by side between `from` and `to`
## (exclusive), which a piece of the other player cannot pass.
func has_blockade_between(player: int, from: int, to: int) -> bool:
	for start in range(from + 1, to - 2):
		if (
			_board[start] == player
			and _board[start + 1] == player
			and _board[start + 2] == player
		):
			return true
	return false


## The current player's moves for a throw, ordered by starting square. Empty if
## nothing can move or the game is over.
func legal_moves(throw: int) -> Array[SenetMove]:
	var moves: Array[SenetMove] = []
	if throw < 1 or throw > SenetSticks.MAX_THROW or winner != NOBODY:
		return moves
	for from in range(1, SQUARES + 1):
		if _board[from] != current:
			continue
		var move := _move_from(from, throw)
		if move != null:
			moves.append(move)
	return moves


## The move of the piece on `from` for a throw, or null if it cannot move.
func _move_from(from: int, throw: int) -> SenetMove:
	var to := from + throw
	# Leaving the board needs the exact throw.
	if to > OFF:
		return null
	# Every piece stops on the House of Happiness.
	if from < HAPPINESS and to > HAPPINESS:
		return null
	if has_blockade_between(other(current), from, to):
		return null
	var move := SenetMove.new(from, to)
	move.extra_turn = throw in EXTRA_THROWS
	if to == OFF:
		return move
	var occupant := _board[to]
	if occupant == current:
		return null
	if occupant != EMPTY:
		if is_protected(to):
			return null
		move.swaps = true
	if to == WATER:
		move.drowns = true
		move.lands = rebirth_square()
	return move


## Plays a move returned by legal_moves() and passes the turn, unless it earns
## another throw or won the game.
func apply(move: SenetMove) -> void:
	_board[move.from] = EMPTY
	if move.bears_off():
		_off[current] += 1
	else:
		if move.swaps:
			_board[move.from] = other(current)
		_board[move.lands] = current
	if _off[current] == PIECES:
		winner = current
	elif not move.extra_turn:
		pass_turn()


func pass_turn() -> void:
	current = other(current)
