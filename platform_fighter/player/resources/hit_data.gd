class_name HitData
extends Resource

enum HitType { GROUND, LAUNCHER, KNOCKDOWN }
## HIGH = overhead (must block standing), LOW = must block crouching.
enum GuardType { MID, HIGH, LOW, UNBLOCKABLE }

@export var damage: float = 300.0
@export var chip_damage: float = 0.0

@export var hitstun_frames: int = 20             ## before combo hitstun decay
@export var blockstun_frames: int = 12

## Direction in attacker-facing space: +x pushes away from the attacker.
## y < 0 lifts the defender.
@export var knockback_vector: Vector2 = Vector2(1.0, 0.0)
@export var knockback_base: float = 200.0
@export var knockback_scaling: float = 1.0

@export var hit_type: HitType = HitType.GROUND
@export var guard_type: GuardType = GuardType.MID

@export var on_hit_meter_gain: float = 6.0
@export var on_block_meter_gain: float = 3.0

@export var hit_stop_frames: int = 6             ## both characters freeze
