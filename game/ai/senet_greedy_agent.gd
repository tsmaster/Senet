class_name SenetGreedyAgent
extends SenetAgent
## Scores each move by how far ahead it leaves the player, using the evaluator.
## It does not search ahead.

var evaluator: SenetEvaluator


func _init(p_evaluator: SenetEvaluator = null) -> void:
	evaluator = p_evaluator if p_evaluator != null else SenetEvaluator.new()


func choose_move(state: SenetState, moves: Array[SenetMove]) -> SenetMove:
	var best := moves[0]
	var best_score := -INF
	for move in moves:
		var score := score_move(state, move)
		if score > best_score:
			best = move
			best_score = score
	return best


func score_move(state: SenetState, move: SenetMove) -> float:
	var player := state.current
	var next := state.clone()
	next.apply(move)
	return evaluator.lead(next, player)
