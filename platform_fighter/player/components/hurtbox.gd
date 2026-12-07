class_name Hurtbox
extends Area2D

## Decides what an incoming hit does: whiff (invincible), blocked (holding
## away, right height, in a state that can block) or hit.

signal hit_received(hit_data: HitData, attacker: Node)
signal hit_blocked_signal(hit_data: HitData, attacker: Node)
## The dodge's invincibility absorbed a hit.
signal dodge_succeeded(attacker: Node)

enum Result { HIT, BLOCKED, WHIFFED }

## States from which holding away blocks.
const BLOCK_STATES: Array[String] = [
	"IdleState", "WalkState", "CrouchState", "BlockstunState", "AirState",
]

var player: Player

var _invincible_frames: int = 0
var dodge_invuln: bool = false     ## set by DodgeState during its window
var knockdown_invuln: bool = false ## set by KnockdownState

## Training override: block whenever blocking is legal, without holding away.
var force_block: bool = false

var last_attacker: Player = null
var last_damage_taken: float = 0.0


func _ready() -> void:
	add_to_group("hurtbox")
	monitoring = false
	monitorable = true


func tick() -> void:
	if _invincible_frames > 0:
		_invincible_frames -= 1


func set_invincible(frames: int) -> void:
	_invincible_frames = maxi(_invincible_frames, frames)


func is_invincible() -> bool:
	return _invincible_frames > 0 or dodge_invuln or knockdown_invuln


func clear() -> void:
	_invincible_frames = 0
	dodge_invuln = false
	knockdown_invuln = false
	last_attacker = null


func receive_hit(hd: HitData, attacker: Player, damage_scale: float, hitstun_scale: float) -> Result:
	if is_invincible():
		if dodge_invuln:
			dodge_succeeded.emit(attacker)
		return Result.WHIFFED
	if _can_block(hd, attacker):
		_apply_block(hd, attacker)
		return Result.BLOCKED
	_apply_hit(hd, attacker, damage_scale, hitstun_scale)
	return Result.HIT


func _can_block(hd: HitData, attacker: Player) -> bool:
	if hd.guard_type == HitData.GuardType.UNBLOCKABLE:
		return false
	# Hitstun, knockdown, attacks, dashes and so on can't block.
	if not (player.state_machine.current_state_name() in BLOCK_STATES):
		return false

	var dir := player.input_buffer.get_direction()
	var away: float = signf(player.global_position.x - attacker.global_position.x)
	if away == 0.0:
		away = float(attacker.movement_controller.facing)
	var holding_away := force_block or dir.x == away
	if not holding_away:
		return false

	if player.is_on_floor():
		var crouching := dir.y > 0.0
		if hd.guard_type == HitData.GuardType.LOW and not crouching:
			return false
		if hd.guard_type == HitData.GuardType.HIGH and crouching:
			return false
	return true


func _apply_hit(hd: HitData, attacker: Player, damage_scale: float, hitstun_scale: float) -> void:
	last_attacker = attacker
	last_damage_taken = hd.damage * damage_scale
	player.gauge_manager.take_damage(last_damage_taken)
	player.gauge_manager.gain_meter(hd.on_hit_meter_gain * 0.5)

	var kb := hd.knockback_vector.normalized() * hd.knockback_base * hd.knockback_scaling \
		/ player.character_stats.weight
	kb.x *= attacker.movement_controller.facing
	player.velocity = kb

	var stun: int = maxi(1, roundi(hd.hitstun_frames * hitstun_scale))
	player.state_machine.transition_to("HitstunState", { "frames": stun, "hit_data": hd })
	hit_received.emit(hd, attacker)


func _apply_block(hd: HitData, attacker: Player) -> void:
	player.gauge_manager.take_damage(hd.chip_damage)
	player.gauge_manager.gain_meter(hd.on_block_meter_gain)
	player.state_machine.transition_to("BlockstunState", {
		"frames": hd.blockstun_frames,
		"push_dir": float(attacker.movement_controller.facing),
	})
	hit_blocked_signal.emit(hd, attacker)
