class_name StateMachine
extends Node

# ─── Signals ──────────────────────────────────────────────────────────────────
signal state_changed(from_state: String, to_state: String)

# ─── State registry ───────────────────────────────────────────────────────────
var _states: Dictionary = {}          # name -> State node
var _current_state: State = null
var _previous_state_name: String = ""

# Reference back to the player (set by Player on _ready)
var player: CharacterBody2D


func _ready() -> void:
	# Auto-register all State children
	for child in get_children():
		if child is State:
			_states[child.name] = child
			child.state_machine = self


## Must be called by Player._ready() after all nodes are available
func initialize(start_state: String) -> void:
	if _states.has(start_state):
		_current_state = _states[start_state]
		_current_state.enter()
	else:
		push_error("StateMachine: start state '%s' not found." % start_state)


func _process(delta: float) -> void:
	if _current_state:
		_current_state.update(delta)


func _physics_process(delta: float) -> void:
	if _current_state:
		_current_state.physics_update(delta)


# ─── Public API ───────────────────────────────────────────────────────────────

func transition_to(state_name: String, msg: Dictionary = {}) -> void:
	if not _states.has(state_name):
		push_error("StateMachine: unknown state '%s'" % state_name)
		return

	_previous_state_name = current_state_name()
	if _current_state:
		_current_state.exit()

	state_changed.emit(_previous_state_name, state_name)
	_current_state = _states[state_name]
	_current_state.enter(msg)


func current_state_name() -> String:
	return _current_state.name if _current_state else ""


func is_in_state(state_name: String) -> bool:
	return current_state_name() == state_name


func previous_state_name() -> String:
	return _previous_state_name


## Convenience: is the player currently in any attack-related state?
func is_attacking() -> bool:
	return is_in_state("AttackState")


## Convenience: is the player currently in hitstun or blockstun?
func is_stunned() -> bool:
	return is_in_state("HitstunState") or is_in_state("BlockstunState")
