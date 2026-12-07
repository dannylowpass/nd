class_name CharacterStats
extends Resource

## Per-character tuning. Speeds are pixels per second; anything named
## *_frames is physics frames at 60 ticks/s.

# ─── Ground ───────────────────────────────────────────────────────────────────
@export var walk_speed: float = 240.0
@export var traction: float = 2400.0            ## ground deceleration (px/s²)

# ─── Dash (aimable, uses the dash meter) ──────────────────────────────────────
@export var dash_speed: float = 560.0           ## ground dash
@export var dash_frames: int = 10
@export var airdash_speed: float = 640.0
@export var airdash_frames: int = 12
@export var airdash_end_speed_factor: float = 0.55   ## momentum kept when an airdash ends
@export var dash_attack_frame: int = 3          ## first dash frame you can attack out of
@export var dash_charges_max: int = 3
@export var dash_recharge_frames: int = 50      ## frames to refill one charge

# ─── Wavedash (airdash into floor) ────────────────────────────────────────────
@export var wavedash_traction: float = 1100.0   ## lower than traction, so it slides
@export var wave_land_actionable_frame: int = 6
@export var wall_wavedash_speed_factor: float = 1.1

# ─── Air ──────────────────────────────────────────────────────────────────────
@export var air_speed: float = 260.0
@export var air_acceleration: float = 1600.0
@export var gravity: float = 2600.0
@export var fast_fall_gravity: float = 4200.0
@export var max_fall_speed: float = 1100.0
@export var fast_fall_speed: float = 1500.0

# ─── Jump ─────────────────────────────────────────────────────────────────────
@export var jump_squat_frames: int = 4
@export var jump_force: float = 900.0           ## full hop (jump held through squat)
@export var short_hop_force: float = 560.0      ## jump released during squat
@export var double_jump_force: float = 820.0
@export var air_jumps: int = 1

# ─── Dodge (no direction, invincible) ─────────────────────────────────────────
@export var dodge_frames: int = 26
@export var dodge_invuln_start: int = 2
@export var dodge_invuln_end: int = 14

# ─── Defence ──────────────────────────────────────────────────────────────────
@export var weight: float = 1.0                 ## divides knockback received
@export var knockdown_frames: int = 34
@export var blockstun_pushback: float = 260.0

# ─── Bars ─────────────────────────────────────────────────────────────────────
@export var max_health: float = 10000.0
@export var max_meter: float = 300.0            ## super meter: 3 bars of 100
@export var max_energy: float = 100.0

# ─── Combo scaling (applied by the attacker) ──────────────────────────────────
@export var damage_scaling_factor: float = 0.9  ## multiplied per hit
@export var minimum_scaling: float = 0.2
@export var hitstun_decay_per_hit: float = 0.06 ## hitstun shrinks per hit (anti-infinite)
@export var minimum_hitstun_scale: float = 0.3

# ─── Moves ────────────────────────────────────────────────────────────────────
## Keyed by notation: "5L", "2L", "j.L", "5M", "2M", "j.M", "5H", "2H", "j.H", "5S"...
## See DESIGN.md for the notation.
@export var move_list: Dictionary = {}
