class_name DamageDisplay
extends Node

# Listens to the attacker's ComboManager and reports live combo stats. Keeps
# the last completed combo on screen until a new one begins. Also tracks the
# highest-damage combo of the session.

# ─── Signals ──────────────────────────────────────────────────────────────────
signal combo_stats_updated(data: Dictionary)
signal combo_finished(data: Dictionary)

# ─── Node refs (set by TrainingMode) ─────────────────────────────────────────
var combo_manager: ComboManager
var settings: TrainingSettings

# ─── State ────────────────────────────────────────────────────────────────────
var current_hits: int = 0
var current_damage: float = 0.0
var highest_damage: float = 0.0
var highest_hits: int = 0
var _last_finished: Dictionary = {}


func setup(p_combo_manager: ComboManager, p_settings: TrainingSettings) -> void:
	combo_manager = p_combo_manager
	settings = p_settings
	if not combo_manager.combo_updated.is_connected(_on_combo_updated):
		combo_manager.combo_updated.connect(_on_combo_updated)
	if not combo_manager.combo_ended.is_connected(_on_combo_ended):
		combo_manager.combo_ended.connect(_on_combo_ended)


func _on_combo_updated(count: int, damage: float) -> void:
	if not settings.show_damage:
		return
	current_hits = count
	current_damage = damage
	combo_stats_updated.emit({
		"hits": current_hits,
		"damage": snappedf(current_damage, 0.1),
		"scaling": combo_manager.current_scaling(),
		"highest_damage": snappedf(highest_damage, 0.1),
	})


func _on_combo_ended(final_count: int, total_damage: float) -> void:
	if total_damage > highest_damage:
		highest_damage = total_damage
		highest_hits = final_count

	_last_finished = {
		"hits": final_count,
		"damage": snappedf(total_damage, 0.1),
		"highest_damage": snappedf(highest_damage, 0.1),
		"highest_hits": highest_hits,
	}
	combo_finished.emit(_last_finished)


func reset_session_records() -> void:
	highest_damage = 0.0
	highest_hits = 0


func get_last_finished() -> Dictionary:
	return _last_finished
