class_name ComboManager
extends Node

# ─── Signals ──────────────────────────────────────────────────────────────────
signal combo_updated(count: int, damage: float)
signal combo_ended(final_count: int, total_damage: float)

# ─── Node refs (set by Player._ready) ────────────────────────────────────────
var player: CharacterBody2D
var stats: CharacterStats
var cancel_system: CancelSystem

# ─── Combo state ──────────────────────────────────────────────────────────────
var combo_count: int = 0
var total_damage: float = 0.0
var _scaling: float = 1.0              # current damage scale multiplier
var _combo_timer: float = 0.0          # resets between hits; combo ends when it expires
var _combo_timeout: float = 2.5        # seconds before combo "drops"

var is_in_combo: bool = false
var is_juggling: bool = false          # opponent is airborne and hittable
var _otg_used: bool = false            # only one OTG per combo

# Auto-combo tracking (same button pressed repeatedly)
var _auto_combo_index: Dictionary = {}  # move_type -> step index in the chain

# Ground/wall bounce tracking
var _ground_bounces_remaining: int = 1
var _wall_bounces_remaining: int = 1


func _process(delta: float) -> void:
	if is_in_combo:
		_combo_timer -= delta
		if _combo_timer <= 0.0:
			end_combo()


# ─── Called when a hit lands ─────────────────────────────────────────────────

## Call this when a hitbox successfully connects. Returns damage after scaling.
func register_hit(hit_data: HitData, move_data: MoveData) -> float:
	if not is_in_combo:
		_start_combo()

	combo_count += 1
	_combo_timer = _combo_timeout

	# Compute scaled damage
	var actual_damage: float = hit_data.damage * _scaling
	total_damage += actual_damage

	# Decay scaling for next hit
	_scaling = maxf(_scaling * stats.damage_scaling_factor, stats.minimum_scaling)

	# Handle special hit types
	_process_hit_type(hit_data)

	# Notify cancel system that a hit has landed (enables cancel windows)
	cancel_system.notify_hit_landed(move_data)

	combo_updated.emit(combo_count, total_damage)
	return actual_damage


func _start_combo() -> void:
	is_in_combo = true
	combo_count = 0
	total_damage = 0.0
	_scaling = 1.0
	_combo_timer = _combo_timeout
	is_juggling = false
	_otg_used = false
	_ground_bounces_remaining = 1
	_wall_bounces_remaining = 1
	_auto_combo_index.clear()


func end_combo() -> void:
	if not is_in_combo:
		return
	combo_ended.emit(combo_count, total_damage)
	is_in_combo = false
	is_juggling = false
	_auto_combo_index.clear()


func _process_hit_type(hit_data: HitData) -> void:
	match hit_data.hit_type:
		HitData.HitType.LAUNCHER:
			is_juggling = true
		HitData.HitType.SWEEP:
			is_juggling = false   # opponent is on the ground
		_:
			pass

	if hit_data.ground_bounce and _ground_bounces_remaining > 0:
		_ground_bounces_remaining -= 1
		# Signal to opponent's movement controller to trigger bounce
		# (handled via opponent's hurtbox -> player signal chain)

	if hit_data.wall_bounce and _wall_bounces_remaining > 0:
		_wall_bounces_remaining -= 1

	if hit_data.otg and not _otg_used:
		_otg_used = true


# ─── Auto-Combo ───────────────────────────────────────────────────────────────

## Returns the next MoveData in an auto-combo chain for the given move type.
func get_auto_combo_move(move_type: MoveData.MoveType, chain: Array) -> MoveData:
	if chain.is_empty():
		return null

	var idx: int = _auto_combo_index.get(move_type, 0)

	# Loop at the end of the chain
	if idx >= chain.size():
		idx = chain.size() - 1

	var move: MoveData = chain[idx]
	_auto_combo_index[move_type] = idx + 1
	return move


## Reset auto-combo index for a specific move type (called when combo drops)
func reset_auto_combo(move_type: MoveData.MoveType) -> void:
	_auto_combo_index.erase(move_type)


# ─── Queries ─────────────────────────────────────────────────────────────────

func can_otg() -> bool:
	return not _otg_used

func can_ground_bounce() -> bool:
	return _ground_bounces_remaining > 0

func can_wall_bounce() -> bool:
	return _wall_bounces_remaining > 0

func current_scaling() -> float:
	return _scaling
