class_name SenetMatch
extends RefCounted
## Turn sequence of one game: throw, then move or pass, until somebody wins or
## resigns. No timing or input, so it can be tested directly.

enum Phase { THROW, MOVE, PASS, OVER }

var state: SenetState
var phase := Phase.THROW
## The last throw's individual sticks, empty before the first throw.
var sticks: Array[int] = []
## Legal moves for the current throw, while in the MOVE phase.
var moves: Array[SenetMove] = []
var resigned := false

var _rng: RandomNumberGenerator


func _init(rng: RandomNumberGenerator, first := SenetState.Player.LIGHT) -> void:
	_rng = rng
	state = SenetState.new(first)


func throw_total() -> int:
	return SenetSticks.total(sticks)


## Throws for the current player. `forced` supplies the sticks instead, for
## tests.
func throw_sticks(forced: Array[int] = []) -> void:
	if phase != Phase.THROW:
		return
	sticks = (
		forced.duplicate() if not forced.is_empty() else SenetSticks.throw_sticks(_rng)
	)
	moves = state.legal_moves(throw_total())
	phase = Phase.PASS if moves.is_empty() else Phase.MOVE


func play(move: SenetMove) -> void:
	if phase != Phase.MOVE or not move in moves:
		return
	state.apply(move)
	moves = []
	phase = Phase.THROW if state.winner == SenetState.NOBODY else Phase.OVER


## Ends a turn in which nothing could move.
func pass_turn() -> void:
	if phase != Phase.PASS:
		return
	state.pass_turn()
	phase = Phase.THROW


func resign(player: int) -> void:
	if phase == Phase.OVER:
		return
	resigned = true
	state.winner = SenetState.other(player)
	moves = []
	phase = Phase.OVER
