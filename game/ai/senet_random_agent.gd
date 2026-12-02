class_name SenetRandomAgent
extends SenetAgent
## Picks any legal move.

var _rng: RandomNumberGenerator


func _init(rng: RandomNumberGenerator) -> void:
	_rng = rng


func choose_move(_state: SenetState, moves: Array[SenetMove]) -> SenetMove:
	return moves[_rng.randi_range(0, moves.size() - 1)]
