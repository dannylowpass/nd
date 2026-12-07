class_name Player
extends CharacterBody2D

## Root of a character. Wires the components together and owns the per-frame
## tick order, so every system runs exactly once per physics frame:
##
##   1. input         sample this frame's buttons (buffered even in hit stop)
##   2. gauges        dash recharge
##   3. hit stop      if frozen, stop here
##   4. state         the current state reads input and sets velocity
##   5. movement      gravity + move_and_slide(), once
##   6. hitboxes      query for hurtboxes with the live hitbox, if any

signal knocked_out

@export var character_stats: CharacterStats
@export_range(1, 2) var player_index: int = 1
@export var initial_facing: int = 1
## Tint for the placeholder shapes, used only when there is no sprite art.
@export var body_color: Color = Color(0.3, 0.6, 1.0)

@onready var state_machine: StateMachine = $StateMachine
@onready var input_buffer: InputBuffer = $InputBuffer
@onready var movement_controller: MovementController = $MovementController
@onready var combo_manager: ComboManager = $ComboManager
@onready var cancel_system: CancelSystem = $CancelSystem
@onready var hitbox_manager: HitboxManager = $HitboxManager
@onready var hurtbox: Hurtbox = $Hurtbox
@onready var gauge_manager: GaugeManager = $GaugeManager
@onready var visual: Node2D = get_node_or_null("Visual")

## Frames left of hit stop. Set on both characters when a hit or block connects.
var hitstop_frames: int = 0
## The move being performed (read by the training overlay).
var current_move: MoveData = null


func _ready() -> void:
	if character_stats == null:
		push_error("Player: no CharacterStats assigned.")
		set_physics_process(false)
		return

	input_buffer.action_prefix = "p%d_" % player_index
	movement_controller.player = self
	movement_controller.stats = character_stats
	movement_controller.facing = initial_facing
	movement_controller.air_jumps_left = character_stats.air_jumps
	combo_manager.stats = character_stats
	hitbox_manager.player = self
	hurtbox.player = self
	gauge_manager.stats = character_stats
	gauge_manager.initialize()

	state_machine.state_changed.connect(_on_state_changed)
	hurtbox.dodge_succeeded.connect(_on_dodge_succeeded)
	state_machine.setup(self, "IdleState")

	_setup_visual()


func _physics_process(delta: float) -> void:
	input_buffer.tick(hitstop_frames > 0)
	gauge_manager.tick()
	if hitstop_frames > 0:
		hitstop_frames -= 1
		return
	hurtbox.tick()
	state_machine.physics_update(delta)
	movement_controller.physics_tick(delta)
	hitbox_manager.tick()
	if visual:
		visual.scale.x = movement_controller.facing


## Uses the sprite art if it exists (player 2 gets the alternate palette);
## otherwise falls back to the tinted placeholder shapes.
func _setup_visual() -> void:
	if visual == null:
		return
	var sprite := visual.get_node_or_null("Sprite") as SpriteAnimator
	if sprite and sprite.setup(self, player_index == 2):
		for n in ["Body", "Nose"]:
			var shape := visual.get_node_or_null(n) as CanvasItem
			if shape:
				shape.visible = false
	else:
		if sprite:
			sprite.visible = false
		visual.modulate = body_color


## Puts the character back to a neutral standing state (used by resets).
func reset_to(pos: Vector2, facing: int) -> void:
	global_position = pos
	velocity = Vector2.ZERO
	hitstop_frames = 0
	movement_controller.facing = facing
	movement_controller.is_fast_falling = false
	movement_controller.gravity_enabled = true
	movement_controller.air_jumps_left = character_stats.air_jumps
	hitbox_manager.deactivate()
	hurtbox.clear()
	input_buffer.clear()
	combo_manager.end_combo()
	state_machine.transition_to("IdleState")


# ─── Combo bookkeeping ────────────────────────────────────────────────────────

const _COMBO_STATES: Array[String] = ["HitstunState", "KnockdownState"]

## A combo ends when the defender gets out of hitstun or knockdown.
func _on_state_changed(from_state: String, to_state: String) -> void:
	if from_state in _COMBO_STATES and not (to_state in _COMBO_STATES):
		if hurtbox.last_attacker:
			hurtbox.last_attacker.combo_manager.end_combo()


# ─── Dodge reward ─────────────────────────────────────────────────────────────

## Default dodge reward: the attacker is knocked down, so the dodger gets
## okizeme. The energy route (a full combo into supers) is not designed yet.
func _on_dodge_succeeded(attacker: Node) -> void:
	var other := attacker as Player
	if other == null:
		return
	other.state_machine.transition_to("KnockdownState", { "from_dodge": true })
	other.hitstop_frames = 10
	hitstop_frames = 10
