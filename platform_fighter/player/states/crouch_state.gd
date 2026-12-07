class_name CrouchState
extends State

## Holding down on the ground. Attacks resolve to the "2X" versions, and
## holding down-away blocks lows.


func physics_update(delta: float) -> void:
	if not player.is_on_floor():
		state_machine.transition_to("AirState")
		return
	if try_drop_through() or try_ground_actions():
		return

	if input().get_direction().y <= 0.0:
		state_machine.transition_to("IdleState")
		return

	movement().apply_traction(stats().traction, delta)
