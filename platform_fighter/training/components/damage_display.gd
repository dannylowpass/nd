class_name DamageDisplay
extends Node

## Live combo stats for P1 (hits, damage, current scaling), the last finished
## combo, and the session best.

signal combo_stats_updated(data: Dictionary)
signal combo_finished(data: Dictionary)

var combo_manager: ComboManager
var settings: TrainingSettings

var current: Dictionary = {}
var last_finished: Dictionary = {}
var best_damage: float = 0.0
var best_hits: int = 0


func setup(p_combo_manager: ComboManager, p_settings: TrainingSettings) -> void:
	combo_manager = p_combo_manager
	settings = p_settings
	combo_manager.combo_updated.connect(_on_combo_updated)
	combo_manager.combo_ended.connect(_on_combo_ended)


func _on_combo_updated(count: int, damage: float) -> void:
	current = {
		"hits": count,
		"damage": roundi(damage),
		"next_scaling": combo_manager.damage_scale(),
		"next_hitstun": combo_manager.hitstun_scale(),
	}
	combo_stats_updated.emit(current)


func _on_combo_ended(count: int, damage: float) -> void:
	if damage > best_damage:
		best_damage = damage
		best_hits = count
	last_finished = { "hits": count, "damage": roundi(damage) }
	current = {}
	combo_finished.emit(last_finished)


func reset_session_records() -> void:
	best_damage = 0.0
	best_hits = 0
