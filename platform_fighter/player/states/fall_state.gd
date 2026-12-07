class_name FallState
extends State

# Fall state: player is descending. Handles landing, air attacks, and wave dash.


func physics_update(_delta: float) -> void:
	var input_buf := get_input_buffer()
	var movement := get_movement()

	if input_buf.is_wave_dash_input():
		var dir := input_buf.get_wave_dash_direction()
		if dir != 0:
			movement.start_wave_dash(dir)
			state_machine.transition_to("WaveDashState")
			return

	if input_buf.was_pressed_within("move_down", 8):
		movement.request_fast_fall()

	if input_buf.was_pressed_within("light", 5):
		_try_air_attack("air_light")
		return

	var direction := input_buf.get_direction()
	movement.apply_air_drift(direction.x, get_physics_process_delta_time())

	movement.physics_tick(get_physics_process_delta_time())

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
