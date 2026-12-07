class_name GaugeManager
extends Node

# ─── Signals ──────────────────────────────────────────────────────────────────
signal health_changed(current: float, maximum: float)
signal recoverable_changed(current: float)
signal meter_changed(current: float, maximum: float)
signal died

# ─── Node refs (set by Player._ready) ────────────────────────────────────────
var stats: CharacterStats

# ─── State ────────────────────────────────────────────────────────────────────
var current_health: float = 1000.0
var recoverable_health: float = 0.0   # "red" portion that refills if not hit again
var current_meter: float = 0.0

# Training-mode overrides
var infinite_meter: bool = false
var infinite_health: bool = false
var _time_since_hit: float = 0.0
const RECOVER_DELAY: float = 1.0      # seconds before red health starts refilling


func initialize() -> void:
	current_health = stats.max_health
	current_meter = 0.0
	recoverable_health = 0.0
	health_changed.emit(current_health, stats.max_health)
	meter_changed.emit(current_meter, stats.max_meter)


func _process(delta: float) -> void:
	if stats == null:
		return
	_time_since_hit += delta
	if recoverable_health > 0.0 and _time_since_hit >= RECOVER_DELAY:
		var amount: float = stats.recoverable_health_rate * delta
		var restore: float = minf(amount, recoverable_health)
		recoverable_health -= restore
		current_health = minf(current_health + restore, stats.max_health)
		health_changed.emit(current_health, stats.max_health)
		recoverable_changed.emit(recoverable_health)


# ─── Health ───────────────────────────────────────────────────────────────────

func take_damage(amount: float) -> void:
	_time_since_hit = 0.0
	if infinite_health:
		return
	current_health = maxf(current_health - amount, 0.0)
	# A portion becomes recoverable rather than instantly lost
	recoverable_health = minf(recoverable_health + amount * 0.3, stats.max_health - current_health)
	health_changed.emit(current_health, stats.max_health)
	recoverable_changed.emit(recoverable_health)
	if current_health <= 0.0:
		died.emit()


func heal(amount: float) -> void:
	current_health = minf(current_health + amount, stats.max_health)
	health_changed.emit(current_health, stats.max_health)


func set_health(value: float) -> void:
	current_health = clampf(value, 0.0, stats.max_health)
	health_changed.emit(current_health, stats.max_health)


func refill_health() -> void:
	current_health = stats.max_health
	recoverable_health = 0.0
	health_changed.emit(current_health, stats.max_health)
	recoverable_changed.emit(recoverable_health)


# ─── Meter ────────────────────────────────────────────────────────────────────

func gain_meter(amount: float) -> void:
	current_meter = minf(current_meter + amount, stats.max_meter)
	meter_changed.emit(current_meter, stats.max_meter)


func spend_meter(amount: float) -> bool:
	if infinite_meter:
		return true
	if current_meter < amount:
		return false
	current_meter -= amount
	meter_changed.emit(current_meter, stats.max_meter)
	return true


func set_meter(value: float) -> void:
	current_meter = clampf(value, 0.0, stats.max_meter)
	meter_changed.emit(current_meter, stats.max_meter)


func refill_meter() -> void:
	set_meter(stats.max_meter)
