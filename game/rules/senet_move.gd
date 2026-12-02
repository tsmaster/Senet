class_name SenetMove
extends RefCounted
## One legal move: a piece advancing along the board.

## Square the piece starts on (1 to 30).
var from := 0
## Square the piece moves to. SenetState.OFF means it leaves the board.
var to := 0
## Where the piece ends up. Differs from `to` only when it falls in the water.
var lands := 0
## The destination holds a single opposing piece, which takes the place the
## moving piece left.
var swaps := false
## The destination is the House of Water, so the piece goes back.
var drowns := false
## The throw lets the same player throw again.
var extra_turn := false


func _init(p_from := 0, p_to := 0) -> void:
	from = p_from
	to = p_to
	lands = p_to


func bears_off() -> bool:
	return to == SenetState.OFF
