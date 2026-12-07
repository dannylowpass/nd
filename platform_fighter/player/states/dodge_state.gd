class_name DodgeState
extends State

## Dodge: no direction, invincible from dodge_invuln_start to dodge_invuln_end.
## In the air it stalls in place during the invincibility. If a hit lands in
## the window, Hurtbox emits dodge_succeeded and Player grants the reward.

var _frame: int = 0
var _airborne: bool = false


func enter(_msg: Dictionary = {}) -> void:
	_frame = 0
	_airborne = not player.is_on_floor()
	player.velocity = Vector2.ZERO
	if _airborne:
		movement().gravity_enabled = false


func exit() -> void:
	player.hurtbox.dodge_invuln = false
	movement().gravity_enabled = true


func physics_update(delta: float) -> void:
	_frame += 1
	var s := stats()
	player.hurtbox.dodge_invuln = _frame >= s.dodge_invuln_start and _frame <= s.dodge_invuln_end
	if _airborne and _frame > s.dodge_invuln_end:
		movement().gravity_enabled = true
	if not _airborne:
		movement().apply_traction(s.traction, delta)

	if _frame >= s.dodge_frames:
		state_machine.transition_to("IdleState" if player.is_on_floor() else "AirState")
