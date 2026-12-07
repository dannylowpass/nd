class_name AttackState
extends State

# Attack state: executing a move. Plays the animation, enables hitboxes at the
# right frame, and handles cancels when the move reaches its cancel window.

var _current_move: MoveData
var _frame: int = 0
var _animation_player: AnimationPlayer


func enter(msg: Dictionary = {}) -> void:
	_current_move = msg.get("move")
	if _current_move == null:
		push_error("AttackState: no move data provided!")
		state_machine.transition_to("IdleState")
		return

	_frame = 0
	_animation_player = get_animation_player()

	if _animation_player and _current_move.animation_name != "":
		_animation_player.play(_current_move.animation_name)

	if _current_move.locks_movement:
		player.velocity = Vector2.ZERO


func physics_update(_delta: float) -> void:
	var input_buf := get_input_buffer()
	var cancel := get_cancel_system()
	var movement := get_movement()

	_frame += 1

	# Apply gravity during the move (allows aerial moves to fall)
	if not player.is_on_floor():
		movement.physics_tick(_delta)

	if _frame > _current_move.total_frames():
		state_machine.transition_to("IdleState")
		return

	if _frame >= _current_move.cancel_window_start:
		# Special cancel
		if input_buf.was_pressed_within("special", 5):
			_try_cancel("special")
			return

		# Chain cancel (light into light)
		if input_buf.was_pressed_within("light", 5):
			if cancel.can_chain_cancel(_current_move):
				var stats: CharacterStats = player.character_stats
				var next_move: MoveData = stats.move_list.get("light")
				if next_move:
					cancel.consume_cancel(next_move)
					state_machine.transition_to("AttackState", { "move": next_move })
					input_buf.consume("light")
					return


func exit() -> void:
	_current_move = null
	get_hitbox_manager().deactivate_all()
	player.remove_meta("current_move")


func _try_cancel(button: String) -> void:
	var stats: CharacterStats = player.character_stats
	var move: MoveData = stats.move_list.get(button)
	if move == null:
		return

	var cancel := get_cancel_system()
	if not cancel.can_cancel_into(move):
		return

	if move.meter_cost > 0:
		if not get_gauge_manager().spend_meter(move.meter_cost):
			return

	cancel.consume_cancel(move)
	state_machine.transition_to("AttackState", { "move": move })
	get_input_buffer().consume(button)
