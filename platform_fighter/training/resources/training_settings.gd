class_name TrainingSettings
extends Resource

## CONTROLLED: P2 is played by the P2 device (or by P1's keys while recording).
enum DummyAction { STAND, CROUCH, JUMP, CONTROLLED, PLAYBACK }
enum BlockMode { NONE, ALL, AFTER_FIRST_HIT, RANDOM }

@export var dummy_action: DummyAction = DummyAction.STAND
@export var block_mode: BlockMode = BlockMode.NONE
@export_range(0.0, 1.0) var random_block_chance: float = 0.5
@export var dummy_jump_interval_frames: int = 45

# ─── Reset ────────────────────────────────────────────────────────────────────
@export var auto_reset_on_combo_drop: bool = false
@export var auto_reset_delay_frames: int = 60
## Falling below this y resets both characters (training only).
@export var fall_reset_y: float = 1600.0

# ─── Gauges ───────────────────────────────────────────────────────────────────
@export var infinite_meter_p1: bool = false
@export var infinite_meter_p2: bool = false
@export var infinite_health_p1: bool = false
@export var infinite_health_p2: bool = false
@export var infinite_dash_p1: bool = false
@export var refill_health_on_idle: bool = true

# ─── Display ──────────────────────────────────────────────────────────────────
@export var show_hitboxes: bool = true
@export var show_frame_data: bool = true
@export var show_damage: bool = true
@export var show_input_display: bool = true

# ─── Recording ────────────────────────────────────────────────────────────────
@export var playback_loop: bool = true
@export var playback_loop_delay_frames: int = 60
