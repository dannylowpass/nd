class_name JumpSquatState
extends State

## The few grounded frames before leaving the ground. Holding jump through
## the squat gives a full hop; releasing it gives a short hop. Dash during the
## squat goes straight to the airdash (down-diagonal = Melee-style wavedash).

var _frame: int = 0


func enter(_msg: Dictionary = {}) -> void:
	_frame = 0


func physics_update(delta: float) -> void:
	_frame += 1
	if try_dash(true):
		return
	movement().apply_traction(stats().traction, delta)
	if _frame < stats().jump_squat_frames:
		return

	var full := input().is_held("jump")
	movement().jump(stats().jump_force if full else stats().short_hop_force)
	var dir := input().get_direction()
	if dir.x != 0.0:
		player.velocity.x = dir.x * maxf(absf(player.velocity.x), stats().air_speed)
		movement().face(dir.x)
	state_machine.transition_to("AirState")
