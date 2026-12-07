class_name WaveLandState
extends State

## The slide after an airdash meets the floor. Low traction, actionable after
## a few frames. Sliding off a ledge keeps the momentum into the air.

var _frame: int = 0


func enter(msg: Dictionary = {}) -> void:
	_frame = 0
	player.velocity.y = 0.0
	if msg.has("speed_x"):
		player.velocity.x = msg["speed_x"]


func physics_update(delta: float) -> void:
	_frame += 1
	if not player.is_on_floor():
		state_machine.transition_to("AirState")
		return

	if _frame >= stats().wave_land_actionable_frame:
		if try_ground_actions():
			return

	movement().apply_traction(stats().wavedash_traction, delta)
	if absf(player.velocity.x) < 20.0 and _frame >= stats().wave_land_actionable_frame:
		state_machine.transition_to("IdleState")
