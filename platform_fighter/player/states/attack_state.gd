class_name AttackState
extends State

## Performing a move. Owns the move's frame counter: turns the hitbox on and
## off by frame, handles golden-sequence and jump cancels, and landing lag for
## aerials.

var move: MoveData
var frame: int = 0
var _started_grounded: bool = true


func enter(msg: Dictionary = {}) -> void:
	move = msg.get("move")
	frame = 0
	_started_grounded = player.is_on_floor()
	player.current_move = move
	player.cancel_system.begin_move(move)

	var anim := player.get_node_or_null("AnimationPlayer") as AnimationPlayer
	if anim and move.animation_name != "" and anim.has_animation(move.animation_name):
		anim.play(move.animation_name)

	if _started_grounded:
		if move.locks_movement:
			player.velocity.x = 0.0
		if move.forward_momentum != 0.0:
			player.velocity.x = movement().facing * move.forward_momentum
	if move.grants_invincibility_frames > 0:
		player.hurtbox.set_invincible(move.grants_invincibility_frames)


func exit() -> void:
	player.hitbox_manager.deactivate()
	player.cancel_system.end_move()
	player.current_move = null


func physics_update(delta: float) -> void:
	frame += 1

	if frame == move.first_active_frame():
		player.hitbox_manager.activate(move)
	elif frame == move.last_active_frame() + 1:
		player.hitbox_manager.deactivate()

	var grounded := player.is_on_floor()
	if not _started_grounded and grounded:
		state_machine.transition_to("LandingState", { "frames": move.landing_lag })
		return

	if _try_cancel(grounded):
		return

	if grounded:
		movement().apply_traction(stats().traction, delta)
	else:
		if input().just_pressed("move_down"):
			movement().try_fast_fall()
		movement().apply_air_drift(input().get_direction().x, delta)

	if frame >= move.total_frames():
		state_machine.transition_to("IdleState" if grounded else "AirState")


func _try_cancel(grounded: bool) -> bool:
	var cs := player.cancel_system
	if not cs.has_connected():
		return false
	if grounded and cs.can_jump_cancel(frame) and input().was_pressed_within("jump"):
		input().consume("jump")
		state_machine.transition_to("JumpSquatState")
		return true
	for b in ATTACK_BUTTONS:
		if not input().was_pressed_within(b):
			continue
		var target := resolve_move(b, grounded)
		if target and cs.can_cancel_into(target, frame):
			cs.record_cancel(target)
			return start_attack(b, target)
	return false
