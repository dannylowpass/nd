class_name MoveData
extends Resource

## Strength order matters: the golden sequence cancels upward
## (LIGHT > MEDIUM > HEAVY > SPECIAL).
enum MoveType { LIGHT, MEDIUM, HEAVY, SPECIAL, SIGNATURE, SUPER }

@export var move_name: String = "unnamed_move"
@export var animation_name: String = ""
@export var move_type: MoveType = MoveType.LIGHT

# ─── Frame data ───────────────────────────────────────────────────────────────
## Frames before the hitbox appears. The hitbox is live on frames
## startup_frames + 1 .. startup_frames + active_frames.
@export var startup_frames: int = 5
@export var active_frames: int = 3
@export var recovery_frames: int = 10
## Aerials only: frames of landing lag if the move is still going when you land.
@export var landing_lag: int = 6

## First frame on which this move may be cancelled, once it has hit or been blocked.
@export var cancel_window_start: int = 6
@export var cancels_into_on_hit: Array[MoveType] = []
@export var cancels_into_on_block: Array[MoveType] = []
## On hit, jump can cancel the move (for launchers, DBFZ super jump style).
@export var jump_cancel_on_hit: bool = false

# ─── Hitbox (relative to the character's feet, for facing right) ──────────────
@export var hitbox_offset: Vector2 = Vector2(36, -32)
@export var hitbox_size: Vector2 = Vector2(44, 24)

@export var hit_data: HitData

# ─── Movement during the move ─────────────────────────────────────────────────
@export var grants_invincibility_frames: int = 0
@export var locks_movement: bool = true          ## grounded: stop on startup
@export var forward_momentum: float = 0.0        ## grounded: push forward on startup

# ─── Cost ─────────────────────────────────────────────────────────────────────
@export var meter_cost: float = 0.0

@export var usable_on_ground: bool = true
@export var usable_in_air: bool = false


func total_frames() -> int:
	return startup_frames + active_frames + recovery_frames


func first_active_frame() -> int:
	return startup_frames + 1


func last_active_frame() -> int:
	return startup_frames + active_frames
