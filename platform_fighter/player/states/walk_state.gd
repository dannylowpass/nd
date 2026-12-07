class_name WalkState
extends State

# Walk state: player moves left/right on the ground.


func physics_update(_delta: float) -> void:
	var input_buf := get_input_buffer()
	var movement := get_movement()

	var direction := input_buf.get_direction()

	if direction.x == 0:
		state_machine.transition_to("IdleState")
		return

	if input_buf.was_pressed_within("jump", 5):
		if movement.request_jump():
			state_machine.transition_to("JumpState")
			input_buf.consume("jump")
			return

	if input_buf.was_pressed_within("light", 5):
		_try_attack("light")
		return

	movement.apply_walk(direction.x)
	movement.physics_tick(get_physics_process_delta_time())


func _try_attack(button: String) -> void:
	var stats: CharacterStats = player.character_stats
	var move: MoveData = stats.move_list.get(button)
	if move == null or not move.usable_on_ground:
		return

	get_cancel_system().begin_move(move)
	player.set_meta("current_move", move)

	state_machine.transition_to("AttackState", { "move": move })
	get_input_buffer().consume(button)
