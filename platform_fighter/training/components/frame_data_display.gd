class_name FrameDataDisplay
extends Node

# Reads the attacking player's current MoveData and reports startup / active /
# recovery, plus frame advantage on hit and on block. Emits a data dictionary
# that a UI node renders.

# ─── Signals ──────────────────────────────────────────────────────────────────
signal frame_data_updated(data: Dictionary)

# ─── Node refs (set by TrainingMode) ─────────────────────────────────────────
var attacker: CharacterBody2D
var defender: CharacterBody2D
var settings: TrainingSettings

# ─── State ────────────────────────────────────────────────────────────────────
var _last_move: MoveData = null
var _last_data: Dictionary = {}


func setup(p_attacker: CharacterBody2D, p_defender: CharacterBody2D, p_settings: TrainingSettings) -> void:
	attacker = p_attacker
	defender = p_defender
	settings = p_settings


func _process(_delta: float) -> void:
	if not settings.show_frame_data:
		return
	var move: MoveData = _get_current_move()
	if move != null and move != _last_move:
		_last_move = move
		_compute_and_emit(move)


func _get_current_move() -> MoveData:
	# The AttackState exposes the active move via the cancel system.
	var cancel: CancelSystem = attacker.get_node_or_null("CancelSystem")
	if cancel == null:
		return null
	# Access through a getter if you expose one; fall back to meta.
	if attacker.has_meta("current_move"):
		return attacker.get_meta("current_move")
	return null


func _compute_and_emit(move: MoveData) -> void:
	# Frame advantage = (defender's stun) - (attacker's remaining recovery
	# after the move connects). A positive number means the attacker recovers
	# first and is "plus".
	var active_end: int = move.startup_frames + move.active_frames
	# Assume the hit lands on the first active frame (best case)
	var attacker_recovery_after_hit: int = move.total_frames() - move.startup_frames - 1

	var hit_stun: int = move.hit_data.hitstun_frames if move.hit_data else 0
	var block_stun: int = move.hit_data.blockstun_frames if move.hit_data else 0

	var on_hit_adv: int = hit_stun - attacker_recovery_after_hit
	var on_block_adv: int = block_stun - attacker_recovery_after_hit

	_last_data = {
		"name": move.move_name,
		"startup": move.startup_frames,
		"active": move.active_frames,
		"recovery": move.recovery_frames,
		"total": move.total_frames(),
		"on_hit": on_hit_adv,
		"on_block": on_block_adv,
		"cancel_window_start": move.cancel_window_start,
	}
	frame_data_updated.emit(_last_data)


## Returns the last computed frame data (for polling-style UIs)
func get_last_data() -> Dictionary:
	return _last_data


## Format advantage as a string with sign: "+3", "-2", "0"
static func format_advantage(value: int) -> String:
	if value > 0:
		return "+%d" % value
	return str(value)
