class_name GaugeManager
extends Node

## The four bars: health, super meter, energy and dash charges. Everything is
## counted per physics frame (Player calls tick()).

signal health_changed(current: float, maximum: float)
signal meter_changed(current: float, maximum: float)
signal energy_changed(current: float, maximum: float)
signal dash_changed(charges: float, maximum: int)
signal died

var stats: CharacterStats

var current_health: float = 0.0
var current_meter: float = 0.0
var current_energy: float = 0.0
var dash_charges: float = 0.0

# Training-mode overrides
var infinite_meter: bool = false
var infinite_health: bool = false
var infinite_dash: bool = false


func initialize() -> void:
	current_health = stats.max_health
	current_meter = 0.0
	current_energy = 0.0
	dash_charges = float(stats.dash_charges_max)
	_emit_all()


func tick() -> void:
	if dash_charges < stats.dash_charges_max:
		dash_charges = minf(dash_charges + 1.0 / stats.dash_recharge_frames, stats.dash_charges_max)
		dash_changed.emit(dash_charges, stats.dash_charges_max)


func _emit_all() -> void:
	health_changed.emit(current_health, stats.max_health)
	meter_changed.emit(current_meter, stats.max_meter)
	energy_changed.emit(current_energy, stats.max_energy)
	dash_changed.emit(dash_charges, stats.dash_charges_max)


# ─── Health ───────────────────────────────────────────────────────────────────

func take_damage(amount: float) -> void:
	if infinite_health:
		return
	current_health = maxf(current_health - amount, 0.0)
	health_changed.emit(current_health, stats.max_health)
	if current_health <= 0.0:
		died.emit()


func set_health(value: float) -> void:
	current_health = clampf(value, 0.0, stats.max_health)
	health_changed.emit(current_health, stats.max_health)


func refill_health() -> void:
	set_health(stats.max_health)


# ─── Super meter ──────────────────────────────────────────────────────────────

func gain_meter(amount: float) -> void:
	set_meter(current_meter + amount)


func spend_meter(amount: float) -> bool:
	if infinite_meter:
		return true
	if current_meter < amount:
		return false
	set_meter(current_meter - amount)
	return true


func set_meter(value: float) -> void:
	current_meter = clampf(value, 0.0, stats.max_meter)
	meter_changed.emit(current_meter, stats.max_meter)


func refill_meter() -> void:
	set_meter(stats.max_meter)
	set_energy(stats.max_energy)


# ─── Energy (spending is not designed yet, see DESIGN.md) ─────────────────────

func set_energy(value: float) -> void:
	current_energy = clampf(value, 0.0, stats.max_energy)
	energy_changed.emit(current_energy, stats.max_energy)


# ─── Dash charges ─────────────────────────────────────────────────────────────

func can_dash() -> bool:
	return infinite_dash or dash_charges >= 1.0


func spend_dash() -> bool:
	if infinite_dash:
		return true
	if dash_charges < 1.0:
		return false
	dash_charges -= 1.0
	dash_changed.emit(dash_charges, stats.dash_charges_max)
	return true


func set_dash_charges(value: float) -> void:
	dash_charges = clampf(value, 0.0, stats.dash_charges_max)
	dash_changed.emit(dash_charges, stats.dash_charges_max)
