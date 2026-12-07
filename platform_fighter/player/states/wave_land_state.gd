class_name WaveLandState
extends State

# Wave land state: the slide after a wave dash lands. Player can attack once
# they reach the actionable frame.


func physics_update(_delta: float) -> void:
	var input_buf := get_input_buffer()
	var movement := get_movement()

	movement.physics_tick(get_physics_process_delta_time())

	if movement.is_wave_land_actionable():
		if input_buf.was_pressed_within("light", 5):
			_try_attack("light")
			return

	# Slide ends when velocity is near zero
	if absf(player.velocity.x) < 10.0:
		state_machine.transition_to("IdleState")
		return


func _try_attack(button: String) -> void:
	var stats: CharacterStats = player.character_stats
	var move: MoveData = stats.move_list.get(button)
	if move == null or not move.usable_on_ground:
		return

	get_cancel_system().begin_move(move)
	player.set_meta("current_move", move)

	state_machine.transition_to("AttackState", { "move": move })
	get_input_buffer().consume(button)
