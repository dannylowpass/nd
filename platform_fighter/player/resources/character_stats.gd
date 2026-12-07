class_name CharacterStats
extends Resource

# ─── Movement ─────────────────────────────────────────────────────────────────
@export var walk_speed: float = 180.0
@export var dash_speed: float = 340.0
@export var air_speed: float = 200.0
@export var air_acceleration: float = 800.0   # how fast you reach air_speed

@export var gravity: float = 1400.0
@export var fast_fall_gravity: float = 2400.0
@export var max_fall_speed: float = 900.0

# ─── Jump ─────────────────────────────────────────────────────────────────────
@export var jump_force: float = 620.0
@export var double_jump_force: float = 560.0
@export var jump_squat_frames: int = 4        # startup delay before leaving ground
@export var coyote_frames: int = 5            # grace frames after walking off ledge
@export var jump_count: int = 2               # total jumps (1 = no double jump)

# ─── Wave Dash ────────────────────────────────────────────────────────────────
@export var wave_dash_speed: float = 380.0
@export var wave_dash_duration_frames: int = 18   # slide duration
@export var wave_dash_actionable_frame: int = 8   # can act from this frame on

# ─── Defense ──────────────────────────────────────────────────────────────────
@export var weight: float = 1.0               # scales knockback received (higher = heavier)
@export var traction: float = 900.0           # ground deceleration

# ─── Gauge / HP ───────────────────────────────────────────────────────────────
@export var max_health: float = 1000.0
@export var max_meter: float = 100.0
@export var recoverable_health_rate: float = 5.0   # HP/s that red bar refills

# ─── Move List ────────────────────────────────────────────────────────────────
## Keyed by input string e.g. "light", "medium", "heavy",
## "special", "super", "air_light", etc.
@export var move_list: Dictionary = {}

# ─── Combo Scaling ────────────────────────────────────────────────────────────
@export var damage_scaling_factor: float = 0.85  # multiplied per hit in a combo
@export var minimum_scaling: float = 0.1          # floor on damage scaling
