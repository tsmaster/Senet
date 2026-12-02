extends GdUnitTestSuite
## Position, moves and sticks.

const L := SenetState.Player.LIGHT
const D := SenetState.Player.DARK


func _empty(first := L) -> SenetState:
	var state := SenetState.new(first)
	state.clear()
	return state


func _froms(moves: Array[SenetMove]) -> Array:
	return moves.map(func(m: SenetMove) -> int: return m.from)


func test_start_alternates_on_the_first_ten_squares() -> void:
	var state := SenetState.new()
	for square in range(1, 11):
		assert_int(state.owner_of(square)).is_equal((square - 1) % 2)
	assert_int(state.owner_of(11)).is_equal(SenetState.EMPTY)
	assert_int(state.pieces_on_board(L)).is_equal(5)


func test_start_position_moves() -> void:
	var state := SenetState.new()
	# Light holds 1, 3, 5, 7, 9; Dark holds 2, 4, 6, 8, 10. Every Dark piece is
	# alone, so a throw of 1 lets each Light piece swap with the one ahead.
	assert_array(_froms(state.legal_moves(1))).is_equal([1, 3, 5, 7, 9])
	assert_bool(state.legal_moves(1)[0].swaps).is_true()
	var moves := state.legal_moves(2)
	assert_array(_froms(moves)).is_equal([9])
	assert_bool(moves[0].swaps).is_false()


func test_a_single_enemy_piece_is_swapped() -> void:
	var state := _empty()
	state.place(L, 5)
	state.place(D, 8)
	var move := state.legal_moves(3)[0]
	assert_bool(move.swaps).is_true()
	state.apply(move)
	assert_int(state.owner_of(8)).is_equal(L)
	assert_int(state.owner_of(5)).is_equal(D)


func test_adjacent_enemy_pieces_are_protected() -> void:
	var state := _empty()
	state.place(L, 5)
	state.place(D, 8)
	state.place(D, 9)
	assert_array(state.legal_moves(3)).is_empty()


func test_safe_squares_protect_a_lone_piece() -> void:
	var state := _empty()
	state.place(L, 26)
	state.place(D, 28)
	assert_array(state.legal_moves(2)).is_empty()
	# A lone piece off the safe squares can be swapped.
	state.place(SenetState.EMPTY, 28)
	state.place(D, 24)
	state.place(L, 22)
	assert_bool(state.legal_moves(2)[0].swaps).is_true()


func test_three_in_a_row_cannot_be_passed() -> void:
	var state := _empty()
	state.place(L, 3)
	state.place(D, 4)
	state.place(D, 5)
	state.place(D, 6)
	assert_array(state.legal_moves(4)).is_empty()
	# Two in a row is not a wall.
	state.place(SenetState.EMPTY, 6)
	assert_int(state.legal_moves(4).size()).is_equal(1)



func test_own_pieces_block_landing() -> void:
	var state := _empty()
	state.place(L, 5)
	state.place(L, 7)
	assert_array(_froms(state.legal_moves(2))).is_equal([7])


func test_pieces_must_stop_on_the_house_of_happiness() -> void:
	var state := _empty()
	state.place(L, 24)
	assert_array(state.legal_moves(3)).is_empty()
	assert_int(state.legal_moves(2)[0].to).is_equal(26)
	var from_26 := _empty()
	from_26.place(L, 26)
	assert_int(from_26.legal_moves(3)[0].to).is_equal(29)


func test_the_water_sends_a_piece_to_rebirth() -> void:
	var state := _empty()
	state.place(L, 26)
	var move := state.legal_moves(1)[0]
	assert_bool(move.drowns).is_true()
	assert_int(move.lands).is_equal(SenetState.REBIRTH)
	state.apply(move)
	assert_int(state.owner_of(15)).is_equal(L)
	assert_int(state.owner_of(27)).is_equal(SenetState.EMPTY)


func test_the_water_falls_to_the_nearest_empty_square_before_rebirth() -> void:
	var state := _empty()
	state.place(L, 26)
	state.place(D, 15)
	state.place(L, 14)
	assert_int(state.legal_moves(1)[1].lands).is_equal(13)


func test_leaving_needs_the_exact_throw() -> void:
	for pair: Array in [[26, 5], [28, 3], [29, 2], [30, 1]]:
		var state := _empty()
		state.place(L, pair[0])
		var moves := state.legal_moves(pair[1])
		assert_int(moves.size()).is_equal(1)
		assert_bool(moves[0].bears_off()).is_true()
	var too_much := _empty()
	too_much.place(L, 30)
	assert_array(too_much.legal_moves(2)).is_empty()


func test_throws_of_one_four_and_five_keep_the_turn() -> void:
	for throw in [1, 4, 5]:
		var state := _empty()
		state.place(L, 2)
		state.apply(state.legal_moves(throw)[0])
		assert_int(state.current).is_equal(L)
	var state := _empty()
	state.place(L, 2)
	state.apply(state.legal_moves(2)[0])
	assert_int(state.current).is_equal(D)


func test_bearing_off_the_last_piece_wins() -> void:
	var state := _empty()
	state.set_off_count(L, 4)
	state.place(L, 30)
	state.apply(state.legal_moves(1)[0])
	assert_int(state.winner).is_equal(L)
	assert_array(state.legal_moves(1)).is_empty()


func test_clone_is_independent() -> void:
	var state := SenetState.new()
	var copy := state.clone()
	copy.apply(copy.legal_moves(2)[0])
	assert_int(state.owner_of(9)).is_equal(L)
	assert_int(state.current).is_equal(L)


func test_sticks_total_counts_marks_and_none_is_five() -> void:
	assert_int(SenetSticks.total([0, 0, 0, 0] as Array[int])).is_equal(5)
	assert_int(SenetSticks.total([1, 0, 0, 0] as Array[int])).is_equal(1)
	assert_int(SenetSticks.total([1, 1, 1, 1] as Array[int])).is_equal(4)
	var sum := 0.0
	for p in SenetSticks.PROBABILITY:
		sum += p
	assert_float(sum).is_equal_approx(1.0, 0.0001)


func test_match_sequence_and_pass() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 1
	var game := SenetMatch.new(rng)
	game.throw_sticks([1, 1, 0, 0] as Array[int])
	assert_int(game.phase).is_equal(SenetMatch.Phase.MOVE)
	game.play(game.moves[0])
	assert_int(game.state.current).is_equal(D)
	# Dark holds 2, 4, 6, 8, 10 and 9 is Light's: a throw of 1 from 10 is free.
	game.state.clear()
	game.state.place(D, 30)
	game.throw_sticks([1, 1, 0, 0] as Array[int])
	assert_int(game.phase).is_equal(SenetMatch.Phase.PASS)
	game.pass_turn()
	assert_int(game.phase).is_equal(SenetMatch.Phase.THROW)
	game.resign(L)
	assert_int(game.state.winner).is_equal(D)
