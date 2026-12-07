class_name GaugeController
extends Node

# Applies training overrides to both players' GaugeManagers: infinite meter,
# infinite health, and idle health refill. Reapplies each frame so values stay
# pinned even as normal gameplay tries to change them.

# ─── Node refs (set by TrainingMode) ─────────────────────────────────────────
var gauge_p1: GaugeManager
var gauge_p2: GaugeManager
var settings: TrainingSettings
var state_p1: StateMachine
var state_p2: StateMachine

# Idle-refill bookkeeping
var _p1_idle_time: float = 0.0
var _p2_idle_time: float = 0.0
const IDLE_REFILL_DELAY: float = 2.0   # seconds of idle before refilling


func setup(p1: CharacterBody2D, p2: CharacterBody2D, p_settings: TrainingSettings) -> void:
	gauge_p1 = p1.get_node("GaugeManager")
	gauge_p2 = p2.get_node("GaugeManager")
	state_p1 = p1.get_node("StateMachine")
	state_p2 = p2.get_node("StateMachine")
	settings = p_settings
	_apply_flags()


func _apply_flags() -> void:
	gauge_p1.infinite_meter = settings.infinite_meter_p1
	gauge_p2.infinite_meter = settings.infinite_meter_p2
	gauge_p1.infinite_health = settings.infinite_health_p1
	gauge_p2.infinite_health = settings.infinite_health_p2


func _process(delta: float) -> void:
	# Keep flags in sync in case settings changed via a menu mid-session
	_apply_flags()

	# Pin meter to full when infinite meter is on (so the bar reads full)
	if settings.infinite_meter_p1:
		gauge_p1.set_meter(gauge_p1.stats.max_meter)
	if settings.infinite_meter_p2:
		gauge_p2.set_meter(gauge_p2.stats.max_meter)

	if settings.refill_health_on_idle:
		_handle_idle_refill(delta)


func _handle_idle_refill(delta: float) -> void:
	# P1
	if state_p1.is_in_state("IdleState"):
		_p1_idle_time += delta
		if _p1_idle_time >= IDLE_REFILL_DELAY:
			gauge_p1.refill_health()
	else:
		_p1_idle_time = 0.0

	# P2 (the dummy) — refill when not being comboed
	if state_p2.is_in_state("IdleState"):
		_p2_idle_time += delta
		if _p2_idle_time >= IDLE_REFILL_DELAY:
			gauge_p2.refill_health()
	else:
		_p2_idle_time = 0.0


# ─── Manual controls (wire to hotkeys/menu) ──────────────────────────────────

func refill_all_health() -> void:
	gauge_p1.refill_health()
	gauge_p2.refill_health()


func refill_all_meter() -> void:
	gauge_p1.refill_meter()
	gauge_p2.refill_meter()


func empty_all_meter() -> void:
	gauge_p1.set_meter(0.0)
	gauge_p2.set_meter(0.0)
