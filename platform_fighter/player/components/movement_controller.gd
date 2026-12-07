class_name MovementController
extends Node

## Owns gravity and move_and_slide(). Player calls physics_tick() exactly once
## per frame, after the current state has set velocity and intent.

const PLATFORM_LAYER_BIT: int = 4   ## collision layer 4 = one-way platforms

var player: CharacterBody2D
var stats: CharacterStats

var facing: int = 1                 ## 1 = right, -1 = left
var gravity_enabled: bool = true
var is_fast_falling: bool = false
var air_jumps_left: int = 0
var _drop_through_frames: int = 0


func physics_tick(delta: float) -> void:
	if _drop_through_frames > 0:
		_drop_through_frames -= 1
		if _drop_through_frames == 0:
			player.set_collision_mask_value(PLATFORM_LAYER_BIT, true)

	if gravity_enabled and not (player.is_on_floor() and player.velocity.y >= 0.0):
		var grav: float = stats.fast_fall_gravity if is_fast_falling else stats.gravity
		var cap: float = stats.fast_fall_speed if is_fast_falling else stats.max_fall_speed
		player.velocity.y = minf(player.velocity.y + grav * delta, cap)

	player.move_and_slide()

	if player.is_on_floor():
		is_fast_falling = false
		air_jumps_left = stats.air_jumps


# ─── Helpers used by states ───────────────────────────────────────────────────

func face(direction: float) -> void:
	if direction > 0.0:
		facing = 1
	elif direction < 0.0:
		facing = -1


func apply_traction(amount: float, delta: float) -> void:
	player.velocity.x = move_toward(player.velocity.x, 0.0, amount * delta)


func apply_air_drift(direction: float, delta: float) -> void:
	var target: float = direction * stats.air_speed
	# Don't brake momentum (from an airdash) that is faster than drift speed
	# when the stick is held the same way.
	if direction != 0.0 and signf(player.velocity.x) == signf(direction) \
			and absf(player.velocity.x) > absf(target):
		return
	player.velocity.x = move_toward(player.velocity.x, target, stats.air_acceleration * delta)


func jump(force: float) -> void:
	player.velocity.y = -force
	is_fast_falling = false


func try_fast_fall() -> void:
	if not player.is_on_floor() and player.velocity.y > 0.0:
		is_fast_falling = true


## Drop through a one-way platform for a few frames.
func drop_through() -> void:
	player.set_collision_mask_value(PLATFORM_LAYER_BIT, false)
	_drop_through_frames = 8
	player.position.y += 2.0


func is_on_platform() -> bool:
	if not player.is_on_floor():
		return false
	for i in player.get_slide_collision_count():
		var c := player.get_slide_collision(i)
		var body := c.get_collider() as Node
		if body and body.is_in_group("platform"):
			return true
	return false
