class_name GaugeController
extends Node

## Training gauge overrides: infinite meter, health and dash, and refilling
## health once a character has been neutral for a moment.

const IDLE_REFILL_FRAMES: int = 90

var p1: Player
var p2: Player
var settings: TrainingSettings
var _idle := { 1: 0, 2: 0 }


func setup(p_one: Player, p_two: Player, p_settings: TrainingSettings) -> void:
	p1 = p_one
	p2 = p_two
	settings = p_settings


func _physics_process(_delta: float) -> void:
	p1.gauge_manager.infinite_meter = settings.infinite_meter_p1
	p2.gauge_manager.infinite_meter = settings.infinite_meter_p2
	p1.gauge_manager.infinite_health = settings.infinite_health_p1
	p2.gauge_manager.infinite_health = settings.infinite_health_p2
	p1.gauge_manager.infinite_dash = settings.infinite_dash_p1
	if settings.infinite_meter_p1:
		p1.gauge_manager.refill_meter()
	if settings.infinite_meter_p2:
		p2.gauge_manager.refill_meter()
	if settings.refill_health_on_idle:
		_idle_refill(p1, 1)
		_idle_refill(p2, 2)


func _idle_refill(p: Player, key: int) -> void:
	var neutral := not p.state_machine.is_stunned() and not p.combo_manager.is_in_combo \
		and not (p.hurtbox.last_attacker != null and p.hurtbox.last_attacker.combo_manager.is_in_combo)
	_idle[key] = _idle[key] + 1 if neutral else 0
	if _idle[key] >= IDLE_REFILL_FRAMES and p.gauge_manager.current_health < p.character_stats.max_health:
		p.gauge_manager.refill_health()


func refill_all_health() -> void:
	p1.gauge_manager.refill_health()
	p2.gauge_manager.refill_health()


func refill_all_meter() -> void:
	p1.gauge_manager.refill_meter()
	p2.gauge_manager.refill_meter()
