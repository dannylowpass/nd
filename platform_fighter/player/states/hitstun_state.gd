class_name HitstunState
extends State

## Reeling from a hit. Can't act or block. Knockback was set by Hurtbox.
## Landing while still in hitstun is a hard knockdown, but only after a
## launcher or knockdown move, or a hit taken in the air. A grounded hit that
## lifts you a few pixels does not knock you down.

var _frames_left: int = 0
var _launched: bool = false


func enter(msg: Dictionary = {}) -> void:
	_frames_left = msg.get("frames", 20)
	var hd: HitData = msg.get("hit_data")
	var airborne_hit := not player.is_on_floor()
	var launching := hd != null and hd.hit_type != HitData.HitType.GROUND
	_launched = airborne_hit or launching
	movement().is_fast_falling = false


func physics_update(delta: float) -> void:
	_frames_left -= 1
	var grounded := player.is_on_floor() and player.velocity.y >= 0.0

	if _launched and grounded and _frames_left > 0:
		state_machine.transition_to("KnockdownState")
		return
	if grounded:
		movement().apply_traction(stats().traction * 0.5, delta)

	if _frames_left <= 0:
		state_machine.transition_to("IdleState" if grounded else "AirState")
