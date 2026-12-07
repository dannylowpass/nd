class_name BlockstunState
extends State

## Blocking a hit. Pushed back, can keep blocking follow-ups by holding away.

var _frames_left: int = 0


func enter(msg: Dictionary = {}) -> void:
	_frames_left = msg.get("frames", 12)
	var push: float = msg.get("push_dir", 0.0)
	player.velocity.x = push * stats().blockstun_pushback


func physics_update(delta: float) -> void:
	_frames_left -= 1
	if player.is_on_floor():
		movement().apply_traction(stats().traction * 0.5, delta)
	if _frames_left <= 0:
		state_machine.transition_to("IdleState" if player.is_on_floor() else "AirState")
