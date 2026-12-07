class_name State
extends Node

# Base class for all player states. The StateMachine calls enter(), update(),
# physics_update(), and exit() at the appropriate times.

# ─── References (set by StateMachine._ready()) ────────────────────────────────
var state_machine: StateMachine
var player: CharacterBody2D


# ─── Lifecycle ────────────────────────────────────────────────────────────────

## Called when entering this state. msg is a Dictionary of optional parameters.
func enter(_msg: Dictionary = {}) -> void:
	pass


## Called every frame (_process).
func update(_delta: float) -> void:
	pass


## Called every physics frame (_physics_process).
func physics_update(_delta: float) -> void:
	pass


## Called when exiting this state.
func exit() -> void:
	pass


# ─── Helpers ──────────────────────────────────────────────────────────────────

func get_movement() -> MovementController:
	return player.get_node("MovementController")

func get_input_buffer() -> InputBuffer:
	return player.get_node("InputBuffer")

func get_combo_manager() -> ComboManager:
	return player.get_node("ComboManager")

func get_cancel_system() -> CancelSystem:
	return player.get_node("CancelSystem")

func get_gauge_manager() -> GaugeManager:
	return player.get_node("GaugeManager")

func get_hitbox_manager() -> HitboxManager:
	return player.get_node("HitboxManager")

func get_hurtbox() -> Hurtbox:
	return player.get_node("Hurtbox")

func get_animation_player() -> AnimationPlayer:
	return player.get_node_or_null("AnimationPlayer")

func get_animation_tree() -> AnimationTree:
	return player.get_node_or_null("AnimationTree")
