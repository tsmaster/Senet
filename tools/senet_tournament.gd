extends SceneTree
## Plays the search agent against the Normal (greedy) agent and reports how
## often it wins:
##   godot --headless --path . -s tools/senet_tournament.gd -- depth games [seed]
##       [weight=value ...]
## Weights are the variables of SenetEvaluator.


func _init() -> void:
	var args := OS.get_cmdline_user_args()
	var depth := int(args[0]) if args.size() > 0 else 2
	var games := int(args[1]) if args.size() > 1 else 200
	var seed_value := int(args[2]) if args.size() > 2 else 1
	var evaluator := SenetEvaluator.new()
	for i in range(3, args.size()):
		var pair := args[i].split("=")
		evaluator.set(pair[0], float(pair[1]))

	var dice := RandomNumberGenerator.new()
	dice.seed = seed_value
	var agents: Array[SenetAgent] = [
		SenetSearchAgent.new(dice, depth, evaluator), SenetGreedyAgent.new()
	]
	var wins := 0
	var decisions := 0
	var spent := 0
	var slowest := 0
	for n in games:
		# Alternate which side the search agent plays and who starts.
		var side := n % 2
		var game := SenetMatch.new(dice, (n / 2) % 2 as SenetState.Player)
		var turns := 0
		while game.phase != SenetMatch.Phase.OVER and turns < 5000:
			turns += 1
			game.throw_sticks()
			if game.phase == SenetMatch.Phase.PASS:
				game.pass_turn()
				continue
			var searching := game.state.current == side
			var agent := agents[0] if searching else agents[1]
			var start := Time.get_ticks_usec()
			var move := agent.choose_move(game.state, game.moves)
			if searching and game.moves.size() > 1:
				var taken := Time.get_ticks_usec() - start
				decisions += 1
				spent += taken
				slowest = maxi(slowest, taken)
			game.play(move)
		if game.state.winner == side:
			wins += 1
	print(
		(
			"RESULT depth=%d seed=%d wins=%d games=%d mean_ms=%.1f max_ms=%.1f %s"
			% [
				depth,
				seed_value,
				wins,
				games,
				spent / 1000.0 / maxi(1, decisions),
				slowest / 1000.0,
				" ".join(args.slice(3)),
			]
		)
	)
	quit()
