extends GdUnitTestSuite
## The tree search adapter, evaluation and the computer players.

const L := SenetState.Player.LIGHT
const D := SenetState.Player.DARK


func _rng(seed_value: int) -> RandomNumberGenerator:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	return rng


func test_throwing_is_a_chance_node_with_five_outcomes() -> void:
	var game := SenetGameState.new(SenetState.new())
	assert_bool(game.is_chance_node()).is_true()
	assert_array(game.get_legal_moves()).is_empty()
	var sum := 0.0
	for pair: Array in game.get_chance_outcomes():
		sum += pair[1]
	assert_int(game.get_chance_outcomes().size()).is_equal(5)
	assert_float(sum).is_equal_approx(1.0, 0.0001)


func test_no_move_only_allows_a_pass() -> void:
	var senet := SenetState.new()
	senet.clear()
	senet.place(L, 30)
	var game := SenetGameState.new(senet)
	game.apply_move(2)
	assert_array(game.get_legal_moves()).is_equal([SenetGameState.PASS])
	game.apply_move(SenetGameState.PASS)
	assert_int(game.get_current_player()).is_equal(D)
	assert_bool(game.is_chance_node()).is_true()


func test_evaluation_favors_the_leader() -> void:
	var senet := SenetState.new()
	senet.clear()
	senet.place(L, 20)
	senet.place(D, 5)
	var evaluator := SenetEvaluator.new()
	assert_float(evaluator.evaluate(senet, L)).is_greater(0.0)
	assert_float(evaluator.evaluate(senet, D)).is_less(0.0)
	senet.winner = D
	assert_float(evaluator.evaluate(senet, D)).is_equal(1.0)


func test_hard_agent_takes_the_winning_move() -> void:
	var senet := SenetState.new()
	senet.clear()
	senet.set_off_count(L, 4)
	senet.place(L, 30)
	senet.place(L, 29)
	senet.place(D, 20)
	senet.set_off_count(L, 3)
	var agent := SenetSearchAgent.new(_rng(1), 2)
	var moves := senet.legal_moves(2)
	assert_int(agent.choose_move(senet, moves).from).is_equal(29)


func test_every_agent_returns_a_legal_move() -> void:
	var rng := _rng(3)
	var agents: Array[SenetAgent] = [
		SenetRandomAgent.new(rng),
		SenetGreedyAgent.new(),
		SenetSearchAgent.new(rng, 2),
	]
	var senet := SenetState.new()
	for agent in agents:
		var moves := senet.legal_moves(2)
		assert_bool(agent.choose_move(senet, moves) in moves).is_true()


func test_computer_games_finish() -> void:
	var rng := _rng(7)
	var agents: Array[SenetAgent] = [
		SenetGreedyAgent.new(), SenetRandomAgent.new(rng)
	]
	var game := SenetMatch.new(rng)
	var turns := 0
	while game.phase != SenetMatch.Phase.OVER and turns < 5000:
		game.throw_sticks()
		if game.phase == SenetMatch.Phase.PASS:
			game.pass_turn()
		else:
			game.play(agents[game.state.current].choose_move(game.state, game.moves))
		turns += 1
	assert_int(game.phase).is_equal(SenetMatch.Phase.OVER)
