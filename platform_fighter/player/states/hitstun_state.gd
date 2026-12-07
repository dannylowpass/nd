class_name HitstunState
extends State

# Hitstun state: recoiling from a hit, can't act. Duration comes from the
# hit's hitstun_frames.

var _hitstun_timer: int = 0


func enter(msg: Dictionary = {}) -> void:
	_hitstun_timer = msg.get("frames", 20)


func physics_update(_delta: float) -> void:
	_hitstun_timer -= 1

	# Knockback velocity carries the player back
	get_movement().physics_tick(get_physics_process_delta_time())

	if _hitstun_timer <= 0:
		if player.is_on_floor():
			state_machine.transition_to("IdleState")
		else:
			state_machine.transition_to("FallState")
		return
