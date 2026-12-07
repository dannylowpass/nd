class_name Hurtbox
extends Area2D

# ─── Signals ──────────────────────────────────────────────────────────────────
signal hit_received(hit_data: HitData, attacker: Node)
signal hit_blocked_signal(hit_data: HitData, attacker: Node)

# ─── Node refs (set by Player._ready) ────────────────────────────────────────
var player: CharacterBody2D
var state_machine: StateMachine
var movement_controller: MovementController
var gauge_manager: GaugeManager
var stats: CharacterStats

# ─── Invincibility ────────────────────────────────────────────────────────────
var invincible: bool = false
var _invincibility_timer: int = 0

# ─── Block state ─────────────────────────────────────────────────────────────
## True when the player is actively holding block
var is_blocking: bool = false


func _ready() -> void:
	add_to_group("hurtbox")
	monitoring = false       # hurtbox only reacts, doesn't initiate
	monitorable = true


# ─── Invincibility frames ────────────────────────────────────────────────────

func set_invincible(frames: int) -> void:
	invincible = true
	_invincibility_timer = frames


func _physics_process(_delta: float) -> void:
	if invincible and _invincibility_timer > 0:
		_invincibility_timer -= 1
		if _invincibility_timer <= 0:
			invincible = false


# ─── Hit resolution ──────────────────────────────────────────────────────────

## Called by HitboxManager when this hurtbox is struck.
## Returns true if the hit was blocked, false if it landed.
func receive_hit(hit_data: HitData, attacker: Node) -> bool:
	if invincible:
		return false   # phased through

	if is_blocking and _can_block(hit_data):
		_apply_blockstun(hit_data, attacker)
		return true

	_apply_hitstun(hit_data, attacker)
	return false


func _can_block(hit_data: HitData) -> bool:
	return hit_data.guard_type != HitData.GuardType.UNBLOCKABLE


func _apply_hitstun(hit_data: HitData, attacker: Node) -> void:
	gauge_manager.take_damage(hit_data.damage)

	# Knockback direction away from attacker
	var dir_sign: float = sign(player.global_position.x - attacker.global_position.x)
	var kb_vec: Vector2 = hit_data.knockback_vector
	kb_vec.x = abs(kb_vec.x) * dir_sign
	movement_controller.apply_knockback(hit_data, stats.weight)

	state_machine.transition_to("HitstunState", {
		"frames": hit_data.hitstun_frames,
		"hit_data": hit_data,
		"attacker": attacker
	})

	hit_received.emit(hit_data, attacker)


func _apply_blockstun(hit_data: HitData, attacker: Node) -> void:
	gauge_manager.take_damage(hit_data.chip_damage)
	gauge_manager.gain_meter(hit_data.on_block_meter_gain)

	state_machine.transition_to("BlockstunState", {
		"frames": hit_data.blockstun_frames
	})

	hit_blocked_signal.emit(hit_data, attacker)
