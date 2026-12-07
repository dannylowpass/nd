class_name StateResetter
extends Node

# Snapshots both players' positions, velocities, health, and meter, and
# restores them on demand. Enables instant combo retries.

# ─── Signals ──────────────────────────────────────────────────────────────────
signal snapshot_taken
signal state_reset

# ─── Node refs (set by TrainingMode) ─────────────────────────────────────────
var player_one: CharacterBody2D
var player_two: CharacterBody2D
var settings: TrainingSettings

# ─── Stored snapshot ──────────────────────────────────────────────────────────
var _snapshot: Dictionary = {}
var _has_snapshot: bool = false

# Auto-reset timing
var _auto_reset_timer: float = 0.0
var _auto_reset_pending: bool = false


func setup(p1: CharacterBody2D, p2: CharacterBody2D, p_settings: TrainingSettings) -> void:
	player_one = p1
	player_two = p2
	settings = p_settings
	# Take an initial snapshot at the starting positions
	take_snapshot()


# ─── Snapshot ─────────────────────────────────────────────────────────────────

func take_snapshot() -> void:
	_snapshot = {
		"p1": _capture(player_one),
		"p2": _capture(player_two),
	}
	_has_snapshot = true
	snapshot_taken.emit()


func _capture(p: CharacterBody2D) -> Dictionary:
	var gauge: GaugeManager = p.get_node("GaugeManager")
	var movement: MovementController = p.get_node("MovementController")
	return {
		"position": p.global_position,
		"velocity": p.velocity,
		"facing": movement.facing,
		"health": gauge.current_health,
		"recoverable": gauge.recoverable_health,
		"meter": gauge.current_meter,
	}


# ─── Reset ────────────────────────────────────────────────────────────────────

func reset_state() -> void:
	if not _has_snapshot:
		push_warning("StateResetter: no snapshot to restore.")
		return
	_restore(player_one, _snapshot["p1"])
	_restore(player_two, _snapshot["p2"])
	state_reset.emit()


func _restore(p: CharacterBody2D, data: Dictionary) -> void:
	p.global_position = data["position"]
	p.velocity = data["velocity"]

	var movement: MovementController = p.get_node("MovementController")
	movement.facing = data["facing"]
	movement.hit_stop_frames = 0
	movement.is_wave_dashing = false
	movement.is_wave_landing = false

	var gauge: GaugeManager = p.get_node("GaugeManager")
	gauge.set_health(data["health"])
	gauge.recoverable_health = data["recoverable"]
	gauge.set_meter(data["meter"])

	var sm: StateMachine = p.get_node("StateMachine")
	sm.transition_to("IdleState")

	# Clear any active hitboxes
	var hbm: HitboxManager = p.get_node("HitboxManager")
	hbm.deactivate_all()


# ─── Auto-reset on combo drop ────────────────────────────────────────────────

## Wire this to ComboManager.combo_ended
func on_combo_ended(_count: int, _damage: float) -> void:
	if settings.auto_reset_on_combo_drop:
		_auto_reset_pending = true
		_auto_reset_timer = settings.auto_reset_delay


func _process(delta: float) -> void:
	if _auto_reset_pending:
		_auto_reset_timer -= delta
		if _auto_reset_timer <= 0.0:
			_auto_reset_pending = false
			reset_state()


func has_snapshot() -> bool:
	return _has_snapshot
