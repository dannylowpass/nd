class_name MoveData
extends Resource

enum MoveType { LIGHT, MEDIUM, HEAVY, SPECIAL, SUPER, COMMAND_NORMAL }

@export var move_name: String = "unnamed_move"
@export var animation_name: String = ""
@export var move_type: MoveType = MoveType.LIGHT

# ─── Frame Data ───────────────────────────────────────────────────────────────
@export var startup_frames: int = 5
@export var active_frames: int = 3
@export var recovery_frames: int = 10

## First frame on which a cancel is allowed (0-indexed from move start)
@export var cancel_window_start: int = 6

## Which move types this move can cancel into (on hit)
@export var cancels_into_on_hit: Array[MoveType] = []

## Which move types this move can cancel into (on block)
@export var cancels_into_on_block: Array[MoveType] = []

# ─── Hitbox Reference ─────────────────────────────────────────────────────────
## NodePath to the hitbox Area2D inside HitboxManager (relative to player root)
@export var hitbox_path: NodePath

@export var hit_data: HitData

# ─── Movement During Move ─────────────────────────────────────────────────────
@export var grants_invincibility_frames: int = 0     # e.g. supers
@export var locks_movement: bool = true              # false for moves with drift
@export var forward_momentum: float = 0.0            # applied on startup

# ─── Meter Cost ───────────────────────────────────────────────────────────────
@export var meter_cost: float = 0.0

# ─── Air / Ground Restrictions ────────────────────────────────────────────────
@export var usable_on_ground: bool = true
@export var usable_in_air: bool = false

# Helper: total move duration in frames
func total_frames() -> int:
	return startup_frames + active_frames + recovery_frames
