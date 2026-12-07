class_name WalkState
extends State

## Walking. Facing follows the walk direction (Smash style). Walking away from
## the opponent also blocks (see Hurtbox).


func physics_update(_delta: float) -> void:
	if not player.is_on_floor():
		state_machine.transition_to("AirState")
		return
	if try_drop_through() or try_ground_actions():
		return

	var dir := input().get_direction()
	if dir.y > 0.0:
		state_machine.transition_to("CrouchState")
		return
	if dir.x == 0.0:
		state_machine.transition_to("IdleState")
		return

	movement().face(dir.x)
	player.velocity.x = dir.x * stats().walk_speed
