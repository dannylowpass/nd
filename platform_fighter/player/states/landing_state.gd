class_name LandingState
extends State

## Landing lag after an aerial that was still going when you touched down.

var _frames_left: int = 0


func enter(msg: Dictionary = {}) -> void:
	_frames_left = msg.get("frames", 4)
	player.velocity.y = 0.0


func physics_update(delta: float) -> void:
	movement().apply_traction(stats().traction, delta)
	_frames_left -= 1
	if _frames_left <= 0:
		state_machine.transition_to("IdleState")
