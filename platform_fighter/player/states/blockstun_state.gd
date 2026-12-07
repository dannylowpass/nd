class_name BlockstunState
extends State

# Blockstun state: frozen after blocking. Follow-up hits stay blocked.

var _blockstun_timer: int = 0


func enter(msg: Dictionary = {}) -> void:
	_blockstun_timer = msg.get("frames", 12)
	get_hurtbox().is_blocking = true


func physics_update(_delta: float) -> void:
	_blockstun_timer -= 1
	player.velocity = Vector2.ZERO

	if _blockstun_timer <= 0:
		state_machine.transition_to("IdleState")
		return


func exit() -> void:
	get_hurtbox().is_blocking = false
