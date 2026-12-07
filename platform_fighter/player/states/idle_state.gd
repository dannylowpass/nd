class_name IdleState
extends State

# Idle state: player stands still. Transitions to walk, jump, or attack.


func enter(_msg: Dictionary = {}) -> void:
	get_movement().zero_velocity()


func physics_update(_delta: float) -> void:
	var input_buf := get_input_buffer()
	var movement := get_movement()

	# Jump (including jump squat)
	if input_buf.was_pressed_within("jump", 5):
		if movement.request_jump():
			state_machine.transition_to("JumpState")
			return
		input_buf.consume("jump")

	# Wave dash input
	if input_buf.is_wave_dash_input():
		var dir := input_buf.get_wave_dash_direction()
		if dir != 0:
			movement.start_wave_dash(dir)
			state_machine.transition_to("WaveDashState")
			return

	# Directional input -> walk
	var direction := input_buf.get_direction()
	if direction.x != 0:
		movement.apply_walk(direction.x)
		state_machine.transition_to("WalkState")
		return

	# Attacks
	if input_buf.was_pressed_within("light", 5):
		_try_attack("light")
		return

	movement.apply_walk(0.0)
	movement.physics_tick(get_physics_process_delta_time())


func _try_attack(button: String) -> void:
	var stats: CharacterStats = player.character_stats
	var move: MoveData = stats.move_list.get(button)
	if move == null or not move.usable_on_ground:
		return

	get_cancel_system().begin_move(move)
	player.set_meta("current_move", move)   # read by FrameDataDisplay

	state_machine.transition_to("AttackState", { "move": move })
	get_input_buffer().consume(button)
