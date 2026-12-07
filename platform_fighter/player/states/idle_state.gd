class_name IdleState
extends State

## Standing still on the ground.


func physics_update(delta: float) -> void:
	if not player.is_on_floor():
		state_machine.transition_to("AirState")
		return
	if try_drop_through() or try_ground_actions():
		return

	var dir := input().get_direction()
	if dir.y > 0.0:
		state_machine.transition_to("CrouchState")
		return
	if dir.x != 0.0:
		state_machine.transition_to("WalkState")
		return

	movement().apply_traction(stats().traction, delta)
