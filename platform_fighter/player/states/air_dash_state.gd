class_name AirDashState
extends State

## 8-way airdash at constant speed with gravity off. No invincibility.
##   - Into the floor (or a ledge/platform top): becomes a wavedash slide.
##   - Into a wall: redirects along the wall (first-pass wall wavedash).
##   - Can be chained into another airdash while charges last.

var _frame: int = 0
var dir: Vector2 = Vector2.RIGHT


func enter(msg: Dictionary = {}) -> void:
	_frame = 0
	dir = msg.get("dir", Vector2(movement().facing, 0.0))
	movement().face(dir.x)
	movement().gravity_enabled = false
	movement().is_fast_falling = false
	player.velocity = dir * stats().airdash_speed


func exit() -> void:
	movement().gravity_enabled = true


func physics_update(_delta: float) -> void:
	_frame += 1

	# Touched the floor while not dashing upward: wavedash.
	if player.is_on_floor() and dir.y >= 0.0:
		state_machine.transition_to("WaveLandState", { "speed_x": dir.x * stats().airdash_speed })
		return
	# Hit a wall: slide along it.
	if player.is_on_wall() and dir.x != 0.0:
		var along: float = dir.y if dir.y != 0.0 else -0.5
		player.velocity = Vector2(0.0, along * stats().airdash_speed * stats().wall_wavedash_speed_factor)
		state_machine.transition_to("AirState")
		return

	if _frame > 1 and (try_dodge() or try_dash(false)):
		return
	if _frame >= stats().dash_attack_frame and try_attack(false):
		return

	player.velocity = dir * stats().airdash_speed
	if _frame >= stats().airdash_frames:
		player.velocity *= stats().airdash_end_speed_factor
		state_machine.transition_to("AirState")
