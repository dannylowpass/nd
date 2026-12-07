class_name TrainingSettings
extends Resource

# ─── Dummy behavior ───────────────────────────────────────────────────────────
enum DummyAction { STAND, CROUCH, JUMP, CPU, PLAYBACK }
enum BlockMode { NONE, ALL, AUTO_AFTER_FIRST_HIT, RANDOM }

@export var dummy_action: DummyAction = DummyAction.STAND
@export var block_mode: BlockMode = BlockMode.NONE

## When block_mode is RANDOM, chance per hit that the dummy blocks (0..1)
@export var random_block_chance: float = 0.5

## Dummy holds crouch — affects which guard heights connect
@export var dummy_crouches: bool = false

# ─── Reset behavior ───────────────────────────────────────────────────────────
## Automatically reset to the snapshot when the combo drops
@export var auto_reset_on_combo_drop: bool = false
@export var auto_reset_delay: float = 1.5

# ─── Gauge overrides ──────────────────────────────────────────────────────────
@export var infinite_meter_p1: bool = false
@export var infinite_meter_p2: bool = false
@export var infinite_health_p1: bool = false
@export var infinite_health_p2: bool = true
@export var refill_health_on_idle: bool = true

# ─── Display toggles ──────────────────────────────────────────────────────────
@export var show_hitboxes: bool = true
@export var show_frame_data: bool = true
@export var show_damage: bool = true
@export var show_input_display: bool = true

# ─── Recording ────────────────────────────────────────────────────────────────
@export var playback_loop: bool = true
@export var playback_loop_delay: float = 1.0   # seconds between loops
