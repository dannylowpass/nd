class_name JumpState
extends State

# Jump state: airborne after jumping. Handles double jump, fast fall,
# aerial attacks, and wave dash input.

var _airborne_frames: int = 0


func enter(_msg: Dictionary = {}) -> void:
	_airborne_frames = 0


func physics_update(_delta: float) -> void:
	var input_buf := get_input_buffer()
	var movement := get_movement()

	_airborne_frames += 1

	# Wave dash input
	if input_buf.is_wave_dash_input() and _airborne_frames > 5:
		var dir := input_buf.get_wave_dash_direction()
		if dir != 0:
			movement.start_wave_dash(dir)
			state_machine.transition_to("WaveDashState")
			return

	# Double jump
	if input_buf.was_pressed_within("jump", 5) and movement.jumps_remaining > 1:
		if movement.request_jump():
			input_buf.consume("jump")
			return

	# Fast fall
	if input_buf.was_pressed_within("move_down", 8):
		movement.request_fast_fall()

	# Air attacks
	if input_buf.was_pressed_within("light", 5):
		_try_air_attack("air_light")
		return

	var direction := input_buf.get_direction()
	movement.apply_air_drift(direction.x, get_physics_process_delta_time())

	movement.physics_tick(get_physics_process_delta_time())

	if player.velocity.y > 0 and not player.is_on_floor():
		state_machine.transition_to("FallState")
		return

	if player.is_on_floor():
		state_machine.transition_to("IdleState")
		return


func _try_air_attack(button: String) -> void:
	var stats: CharacterStats = player.character_stats
	var move: MoveData = stats.move_list.get(button)
	if move == null or not move.usable_in_air:
		return

	get_cancel_system().begin_move(move)
	player.set_meta("current_move", move)

	state_machine.transition_to("AttackState", { "move": move })
	get_input_buffer().consume(button)
