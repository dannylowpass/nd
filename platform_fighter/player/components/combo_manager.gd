class_name ComboManager
extends Node

## The attacker's view of the current combo: hit count, damage dealt, and the
## scaling applied to the next hit. A combo ends when the defender leaves
## hitstun or knockdown (Player wires that up), not on a timer.

signal combo_updated(count: int, damage: float)
signal combo_ended(final_count: int, total_damage: float)

var stats: CharacterStats

var combo_count: int = 0
var total_damage: float = 0.0
var is_in_combo: bool = false
var _damage_scale: float = 1.0


## Damage multiplier for the next hit.
func damage_scale() -> float:
	return _damage_scale if is_in_combo else 1.0


## Hitstun multiplier for the next hit (hitstun decay: combos can't loop forever).
func hitstun_scale() -> float:
	if not is_in_combo:
		return 1.0
	return maxf(1.0 - stats.hitstun_decay_per_hit * combo_count, stats.minimum_hitstun_scale)


func register_hit(damage_dealt: float) -> void:
	if not is_in_combo:
		is_in_combo = true
		combo_count = 0
		total_damage = 0.0
		_damage_scale = 1.0
	combo_count += 1
	total_damage += damage_dealt
	_damage_scale = maxf(_damage_scale * stats.damage_scaling_factor, stats.minimum_scaling)
	combo_updated.emit(combo_count, total_damage)


func end_combo() -> void:
	if not is_in_combo:
		return
	is_in_combo = false
	combo_ended.emit(combo_count, total_damage)


func current_scaling() -> float:
	return damage_scale()
