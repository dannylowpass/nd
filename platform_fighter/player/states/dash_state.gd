class_name DashState
extends State

## Ground dash. No invincibility. Can be chained into another dash (including
## the opposite way, for dash-dancing) while charges last.

var _frame: int = 0
var _dir: float = 1.0


func enter(msg: Dictionary = {}) -> void:
	_frame = 0
	_dir = msg.get("dir", float(movement().facing))
	movement().face(_dir)
	player.velocity.x = _dir * stats().dash_speed


func physics_update(_delta: float) -> void:
	_frame += 1
	if not player.is_on_floor():
		state_machine.transition_to("AirState")
		return
	if try_dodge() or try_dash(true) or try_jump():
		return
	if _frame >= stats().dash_attack_frame and try_attack(true):
		return

	player.velocity.x = _dir * stats().dash_speed
	if _frame >= stats().dash_frames:
		var held := input().get_direction().x
		state_machine.transition_to("WalkState" if held == _dir else "IdleState")
