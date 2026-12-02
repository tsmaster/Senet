class_name SenetGameState
extends BDGGameState
## Presents a SenetState to the bdg_board_game_ai searches. Throwing the sticks
## is a chance node, whose outcomes are the throws 1 to 5. Moves are SenetMove
## objects, or PASS when the throw allows none.

const NO_THROW := -1
const PASS := "pass"

var senet: SenetState
## The throw waiting to be used, or NO_THROW when the sticks are about to be
## thrown.
var throw := NO_THROW
var evaluator: SenetEvaluator


## Takes ownership of `p_senet`, so pass a clone if the original must not
## change.
func _init(
	p_senet: SenetState, p_throw := NO_THROW, p_evaluator: SenetEvaluator = null
) -> void:
	senet = p_senet
	throw = p_throw
	evaluator = p_evaluator if p_evaluator != null else SenetEvaluator.new()


func clone() -> BDGGameState:
	return SenetGameState.new(senet.clone(), throw, evaluator)


func get_current_player() -> int:
	return senet.current


func is_chance_node() -> bool:
	return throw == NO_THROW and not is_terminal()


func get_chance_outcomes() -> Array:
	var outcomes := []
	if is_chance_node():
		for value in range(1, SenetSticks.MAX_THROW + 1):
			outcomes.append([value, SenetSticks.PROBABILITY[value]])
	return outcomes


func get_legal_moves() -> Array:
	if is_terminal() or is_chance_node():
		return []
	var moves: Array = senet.legal_moves(throw)
	return moves if not moves.is_empty() else [PASS]


## Takes a throw at a chance node, otherwise a move.
func apply_move(move: Variant) -> void:
	if is_chance_node():
		throw = move
		return
	if move is SenetMove:
		senet.apply(move)
	else:
		senet.pass_turn()
	throw = NO_THROW


func is_terminal() -> bool:
	return senet.winner != SenetState.NOBODY


func get_terminal_value(player: int) -> float:
	return 1.0 if senet.winner == player else -1.0


func evaluate(player: int) -> float:
	return evaluator.evaluate(senet, player)
