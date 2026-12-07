class_name AirState
extends State

## Airborne and actionable: drift, double jump, fast fall, airdash, dodge and
## aerials. Facing does not change in the air (only a double jump turns you).


func physics_update(delta: float) -> void:
	if player.is_on_floor() and player.velocity.y >= 0.0:
		state_machine.transition_to("IdleState")
		return
	if try_air_actions():
		return

	var dir := input().get_direction()
	if input().just_pressed("move_down"):
		movement().try_fast_fall()
	movement().apply_air_drift(dir.x, delta)
