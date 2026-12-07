class_name HitData
extends Resource

enum HitType { GROUND, LAUNCHER, SWEEP, GRAB, SUPER }
enum GuardType { HIGH, LOW, MID, UNBLOCKABLE }

@export var damage: float = 10.0
@export var chip_damage: float = 2.0          # damage dealt even on block

@export var hitstun_frames: int = 20
@export var blockstun_frames: int = 12

@export var knockback_vector: Vector2 = Vector2(1.0, -0.5)
@export var knockback_base: float = 200.0
@export var knockback_scaling: float = 1.0    # multiplied by combo scaling

@export var hit_type: HitType = HitType.GROUND
@export var guard_type: GuardType = GuardType.MID

@export var ground_bounce: bool = false
@export var wall_bounce: bool = false
@export var otg: bool = false                  # can hit off-the-ground opponents

@export var on_hit_meter_gain: float = 10.0
@export var on_block_meter_gain: float = 5.0

@export var hit_stop_frames: int = 4           # freeze frames on contact (both players)
@export var camera_shake_strength: float = 0.0
