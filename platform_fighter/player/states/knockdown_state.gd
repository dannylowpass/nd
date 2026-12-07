class_name KnockdownState
extends State

## Lying on the floor, invincible, then getting up. If entered in the air
## (for example, after a dodged attack), falls first.

var _frames_left: int = 0


func enter(_msg: Dictionary = {}) -> void:
	_frames_left = stats().knockdown_frames
	player.hurtbox.knockdown_invuln = true
	player.hitbox_manager.deactivate()


func exit() -> void:
	player.hurtbox.knockdown_invuln = false


func physics_update(delta: float) -> void:
	if not player.is_on_floor():
		return
	movement().apply_traction(stats().traction, delta)
	_frames_left -= 1
	if _frames_left <= 0:
		state_machine.transition_to("IdleState")
