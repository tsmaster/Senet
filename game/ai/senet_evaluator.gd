class_name SenetEvaluator
extends RefCounted
## Estimates who is ahead in an unfinished game, for tree search. Each side
## scores the squares its pieces have covered, adjusted by the terms below. The
## weights are variables so that tools/senet_tournament.gd can compare them.

## Extra for a piece that has left the board.
var off_bonus := 6.0
## Extra for a piece on a square nobody can swap it off.
var safe_bonus := 2.0
## Extra for a piece beside a friend, which protects both.
var protected_bonus := 1.5
## Value of being the player about to throw.
var tempo := 2.0
## Score difference that counts as a clear lead.
var scale := 40.0


## From `player`'s view, strictly between -1 and 1 unless the game is over.
func evaluate(state: SenetState, player: int) -> float:
	if state.winner != SenetState.NOBODY:
		return 1.0 if state.winner == player else -1.0
	return tanh(lead(state, player) / scale)


## How much further ahead `player` is than the other side.
func lead(state: SenetState, player: int) -> float:
	return (
		side_score(state, player)
		- side_score(state, SenetState.other(player))
	)


func side_score(state: SenetState, player: int) -> float:
	var score := tempo if state.current == player else 0.0
	score += state.off_count(player) * (SenetState.OFF + off_bonus)
	for square in range(1, SenetState.SQUARES + 1):
		if state.owner_of(square) != player:
			continue
		score += square
		if square in SenetState.SAFE:
			score += safe_bonus
		elif state.is_protected(square):
			score += protected_bonus
	return score
