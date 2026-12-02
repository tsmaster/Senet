class_name SenetSearchAgent
extends SenetAgent
## Looks ahead with expectiminimax from bdg_board_game_ai. Depth counts
## decisions: at 3, its own move, the opponent's reply to each throw, and its own
## answer to each throw after that.

const DEFAULT_DEPTH := 3

var evaluator: SenetEvaluator
var _search: BDGMinimaxAI


func _init(
	rng: RandomNumberGenerator = null,
	depth := DEFAULT_DEPTH,
	p_evaluator: SenetEvaluator = null
) -> void:
	_search = BDGMinimaxAI.new(depth)
	if rng != null:
		_search.set_seed(rng.randi())
	evaluator = p_evaluator if p_evaluator != null else SenetEvaluator.new()


func choose_move(state: SenetState, moves: Array[SenetMove]) -> SenetMove:
	if moves.size() == 1:
		return moves[0]
	var throw := moves[0].to - moves[0].from
	var root := SenetGameState.new(state.clone(), throw, evaluator)
	var found: SenetMove = _search.choose_move(root)
	# The search returns its own copy of the move, so match it to the caller's.
	for move in moves:
		if move.from == found.from:
			return move
	return moves[0]
