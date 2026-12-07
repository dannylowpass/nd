class_name Player
extends CharacterBody2D

# Root player controller. Initializes all components at startup and wires
# cross-component references. Also routes _physics_process to the components.

# ─── Character data (assign in the inspector) ─────────────────────────────────
@export var character_stats: CharacterStats

# ─── Component refs (cached for faster access) ────────────────────────────────
var state_machine: StateMachine
var input_buffer: InputBuffer
var movement_controller: MovementController
var combo_manager: ComboManager
var cancel_system: CancelSystem
var hitbox_manager: HitboxManager
var hurtbox: Hurtbox
var gauge_manager: GaugeManager


func _ready() -> void:
	if character_stats == null:
		push_error("Player: no CharacterStats resource assigned! Create one and assign it in the inspector.")
		return

	_cache_components()
	_initialize_components()
	_wire_signals()


func _cache_components() -> void:
	state_machine = get_node("StateMachine")
	input_buffer = get_node("InputBuffer")
	movement_controller = get_node("MovementController")
	combo_manager = get_node("ComboManager")
	cancel_system = get_node("CancelSystem")
	hitbox_manager = get_node("HitboxManager")
	hurtbox = get_node("Hurtbox")
	gauge_manager = get_node("GaugeManager")


func _initialize_components() -> void:
	# StateMachine
	state_machine.player = self

	# MovementController
	movement_controller.player = self
	movement_controller.stats = character_stats
	movement_controller.input_buffer = input_buffer

	# ComboManager
	combo_manager.player = self
	combo_manager.stats = character_stats
	combo_manager.cancel_system = cancel_system

	# CancelSystem
	cancel_system.player = self

	# HitboxManager
	hitbox_manager.player = self
	hitbox_manager.combo_manager = combo_manager

	# Hurtbox
	hurtbox.player = self
	hurtbox.state_machine = state_machine
	hurtbox.movement_controller = movement_controller
	hurtbox.gauge_manager = gauge_manager
	hurtbox.stats = character_stats

	# GaugeManager
	gauge_manager.stats = character_stats
	gauge_manager.initialize()

	# Initialize the state machine and start in IdleState
	state_machine.initialize("IdleState")


func _wire_signals() -> void:
	# When combo ends, reset auto-combo indices
	combo_manager.combo_ended.connect(func(_c, _d):
		for move_type in [MoveData.MoveType.LIGHT, MoveData.MoveType.MEDIUM]:
			combo_manager.reset_auto_combo(move_type)
	)


func _physics_process(delta: float) -> void:
	# Route physics tick to movement controller (applies gravity, moves player)
	movement_controller.physics_tick(delta)

	# Let the current state update physics
	state_machine._physics_process(delta)


func _process(delta: float) -> void:
	# Let the current state update
	state_machine._process(delta)
