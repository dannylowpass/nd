class_name StateResetter
extends Node

## Snapshots both characters (position, facing, bars) and restores them.
## Also resets after a dropped combo (optional) and when anyone falls off.

signal snapshot_taken
signal state_reset

var player_one: Player
var player_two: Player
var settings: TrainingSettings

var _snapshot: Dictionary = {}
var _auto_reset_in: int = -1


func setup(p1: Player, p2: Player, p_settings: TrainingSettings) -> void:
	player_one = p1
	player_two = p2
	settings = p_settings
	take_snapshot()


func take_snapshot() -> void:
	_snapshot = { "p1": _capture(player_one), "p2": _capture(player_two) }
	snapshot_taken.emit()


func _capture(p: Player) -> Dictionary:
	var g := p.gauge_manager
	return {
		"position": p.global_position,
		"facing": p.movement_controller.facing,
		"health": g.current_health,
		"meter": g.current_meter,
		"energy": g.current_energy,
		"dash": g.dash_charges,
	}


func reset_state() -> void:
	_auto_reset_in = -1
	_restore(player_one, _snapshot["p1"])
	_restore(player_two, _snapshot["p2"])
	state_reset.emit()


func _restore(p: Player, data: Dictionary) -> void:
	p.reset_to(data["position"], data["facing"])
	var g := p.gauge_manager
	g.set_health(data["health"])
	g.set_meter(data["meter"])
	g.set_energy(data["energy"])
	g.set_dash_charges(data["dash"])


func on_combo_ended(_count: int, _damage: float) -> void:
	if settings.auto_reset_on_combo_drop:
		_auto_reset_in = settings.auto_reset_delay_frames


func _physics_process(_delta: float) -> void:
	if player_one.global_position.y > settings.fall_reset_y \
			or player_two.global_position.y > settings.fall_reset_y:
		reset_state()
		return
	if _auto_reset_in > 0:
		_auto_reset_in -= 1
		if _auto_reset_in == 0:
			reset_state()
