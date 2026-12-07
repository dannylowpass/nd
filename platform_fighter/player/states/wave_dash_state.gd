class_name WaveDashState
extends State

# Wave dash state: the angled descent phase of a wave dash.
# On landing, transitions to WaveLandState for the slide.


func physics_update(_delta: float) -> void:
	var movement := get_movement()
	movement.physics_tick(get_physics_process_delta_time())

	if player.is_on_floor():
		state_machine.transition_to("WaveLandState")
		return
