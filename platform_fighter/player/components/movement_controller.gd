class_name MovementController
extends Node

# ─── Node refs (set by Player._ready) ────────────────────────────────────────
var player: CharacterBody2D
var stats: CharacterStats
var input_buffer: InputBuffer

# ─── Runtime state ────────────────────────────────────────────────────────────
var jumps_remaining: int = 0
var is_fast_falling: bool = false
var _coyote_timer: int = 0            # frames remaining
var _jump_squat_timer: int = 0        # counts down to actual jump launch
var _is_in_jump_squat: bool = false

# Wave dash
var _wave_dash_timer: int = 0
var _wave_dash_direction: int = 0
var is_wave_dashing: bool = false
var is_wave_landing: bool = false
var _wave_land_timer: int = 0

# Hit-stop freeze (set externally by HitboxManager)
var hit_stop_frames: int = 0

# Facing direction: 1 = right, -1 = left
var facing: int = 1


func _ready() -> void:
	pass


func physics_tick(delta: float) -> void:
	if hit_stop_frames > 0:
		hit_stop_frames -= 1
		return   # freeze everything during hit-stop

	_apply_gravity(delta)
	_handle_coyote()
	_handle_wave_dash_slide()
	_handle_wave_land()

	player.move_and_slide()


# ─── Gravity ──────────────────────────────────────────────────────────────────

func _apply_gravity(delta: float) -> void:
	if player.is_on_floor():
		player.velocity.y = 0.0
		jumps_remaining = stats.jump_count
		is_fast_falling = false
		_coyote_timer = stats.coyote_frames
		return

	var grav: float = stats.fast_fall_gravity if is_fast_falling else stats.gravity
	player.velocity.y = minf(player.velocity.y + grav * delta, stats.max_fall_speed)


func _handle_coyote() -> void:
	if _coyote_timer > 0:
		_coyote_timer -= 1


# ─── Walk / Run ───────────────────────────────────────────────────────────────

func apply_walk(direction: float) -> void:
	if direction != 0.0:
		facing = int(sign(direction))
		player.velocity.x = direction * stats.walk_speed
	else:
		# Decelerate via traction
		player.velocity.x = move_toward(player.velocity.x, 0.0, stats.traction * get_physics_process_delta_time())


func apply_dash(direction: float) -> void:
	facing = int(sign(direction))
	player.velocity.x = direction * stats.dash_speed


# ─── Aerial movement ──────────────────────────────────────────────────────────

func apply_air_drift(direction: float, delta: float) -> void:
	var target_x: float = direction * stats.air_speed
	player.velocity.x = move_toward(player.velocity.x, target_x, stats.air_acceleration * delta)


# ─── Jump ─────────────────────────────────────────────────────────────────────

## Initiates jump squat. Returns true if jump was possible.
func request_jump() -> bool:
	var on_floor := player.is_on_floor()
	var can_coyote := _coyote_timer > 0 and not on_floor

	if on_floor or can_coyote:
		_is_in_jump_squat = true
		_jump_squat_timer = stats.jump_squat_frames
		_coyote_timer = 0
		return true
	elif jumps_remaining > 1:
		_do_jump(stats.double_jump_force)
		jumps_remaining -= 1
		return true
	return false


## Call every frame during jump squat. Returns true when it's time to leave ground.
func tick_jump_squat() -> bool:
	if not _is_in_jump_squat:
		return false
	_jump_squat_timer -= 1
	if _jump_squat_timer <= 0:
		_is_in_jump_squat = false
		_do_jump(stats.jump_force)
		jumps_remaining = stats.jump_count - 1
		return true
	return false


func _do_jump(force: float) -> void:
	player.velocity.y = -force


func request_fast_fall() -> void:
	if not player.is_on_floor() and player.velocity.y > 0:
		is_fast_falling = true


# ─── Wave Dash ────────────────────────────────────────────────────────────────

## Called when a wave dash input is detected while airborne.
## Triggers an angled descent that becomes a slide on landing.
func start_wave_dash(direction: int) -> void:
	_wave_dash_direction = direction
	is_wave_dashing = true
	# Angle velocity downward at ~30° and forward
	player.velocity.x = direction * stats.wave_dash_speed * 0.87   # cos(30°)
	player.velocity.y = stats.wave_dash_speed * 0.50               # sin(30°)
	_wave_dash_timer = 0


func _handle_wave_dash_slide() -> void:
	if not is_wave_dashing:
		return
	if player.is_on_floor():
		# Landed — transition to wave land
		is_wave_dashing = false
		_begin_wave_land()


func _begin_wave_land() -> void:
	is_wave_landing = true
	_wave_land_timer = stats.wave_dash_duration_frames
	player.velocity.y = 0.0
	# Preserve horizontal momentum — apply friction over duration


func _handle_wave_land() -> void:
	if not is_wave_landing:
		return
	_wave_land_timer -= 1
	# Gradually reduce horizontal speed during slide
	player.velocity.x = move_toward(
		player.velocity.x, 0.0,
		stats.traction * 0.6 * get_physics_process_delta_time()
	)
	if _wave_land_timer <= 0:
		is_wave_landing = false


## True from the actionable frame onward during wave land
func is_wave_land_actionable() -> bool:
	return is_wave_landing and \
		(stats.wave_dash_duration_frames - _wave_land_timer) >= stats.wave_dash_actionable_frame


# ─── Knockback ────────────────────────────────────────────────────────────────

func apply_knockback(hit_data: HitData, weight: float) -> void:
	var kb: float = hit_data.knockback_base * hit_data.knockback_scaling / weight
	player.velocity = hit_data.knockback_vector.normalized() * kb


func zero_velocity() -> void:
	player.velocity = Vector2.ZERO
