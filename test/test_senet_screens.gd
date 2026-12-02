extends GdUnitTestSuite
## Screen routing and a full computer match played through the real screen.

var root: QuietRoot


## The root context without its automatic start.
class QuietRoot:
	extends SenetRoot

	func _ready() -> void:
		pass


func before_test() -> void:
	root = auto_free(QuietRoot.new())
	add_child(root)
	await root.start()


func after_test() -> void:
	# Let queue_free() of removed contexts finish before orphans are counted.
	await get_tree().process_frame


func _press(action: StringName) -> void:
	var event := InputEventAction.new()
	event.action = action
	event.pressed = true
	get_viewport().push_input(event)


func test_menu_starts_a_match_against_the_computer() -> void:
	await root.mount_main_menu()
	_press(&"ui_accept")
	assert_object(root.get_child_context()).is_instanceof(SenetMatchScreen)


func test_accept_throws_the_sticks() -> void:
	await root.mount_match(SenetMainMenu.Choice.TWO_PLAYERS)
	var screen: SenetMatchScreen = root.get_child_context()
	_press(&"ui_accept")
	assert_array(screen.get_match().sticks).has_size(SenetSticks.COUNT)


func test_cancel_pauses_and_resign_reaches_results() -> void:
	await root.mount_match(SenetMainMenu.Choice.VS_COMPUTER)
	_press(&"ui_cancel")
	_press(&"ui_down")
	_press(&"ui_down")
	_press(&"ui_accept")
	_press(&"ui_down")
	_press(&"ui_accept")
	assert_object(root.get_child_context()).is_instanceof(SenetResults)


func test_watched_match_plays_to_the_results_screen() -> void:
	root.settings.fast = true
	Engine.time_scale = 40.0
	await root.mount_match(SenetMainMenu.Choice.WATCH)
	var deadline := Time.get_ticks_msec() + 90000
	while (
		not root.get_child_context() is SenetResults
		and Time.get_ticks_msec() < deadline
	):
		await get_tree().process_frame
	Engine.time_scale = 1.0
	assert_object(root.get_child_context()).is_instanceof(SenetResults)


func test_clicking_throws_then_moves_the_clicked_piece() -> void:
	await root.mount_match(SenetMainMenu.Choice.TWO_PLAYERS)
	var screen: SenetMatchScreen = root.get_child_context()
	var game := screen.get_match()
	game.phase = SenetMatch.Phase.THROW
	screen._timer.stop()
	game.throw_sticks([1, 1, 0, 0] as Array[int])
	screen._begin_phase()
	var click := InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_LEFT
	click.pressed = true
	click.position = SenetBoardView.square_center(9)
	click.global_position = click.position
	get_viewport().push_input(click, true)
	await await_millis(800)
	assert_int(game.state.owner_of(11)).is_equal(SenetState.Player.LIGHT)


func test_hard_computer_moves_on_its_turn() -> void:
	root.settings.level = SenetSettings.Level.HARD
	root.settings.first = SenetSettings.First.DARK
	root.settings.fast = true
	await root.mount_match(SenetMainMenu.Choice.VS_COMPUTER)
	var screen: SenetMatchScreen = root.get_child_context()
	var game := screen.get_match()
	var deadline := Time.get_ticks_msec() + 20000
	while (
		game.state.current != SenetState.Player.LIGHT
		and Time.get_ticks_msec() < deadline
	):
		await get_tree().process_frame
	assert_int(game.state.current).is_equal(SenetState.Player.LIGHT)


func test_leaving_while_the_computer_thinks_is_safe() -> void:
	root.settings.level = SenetSettings.Level.HARD
	await root.mount_match(SenetMainMenu.Choice.WATCH)
	var screen: SenetMatchScreen = root.get_child_context()
	screen._timer.stop()
	screen.get_match().throw_sticks([1, 1, 0, 0] as Array[int])
	screen._begin_phase()
	await root.mount_main_menu()
	assert_object(root.get_child_context()).is_instanceof(SenetMainMenu)
