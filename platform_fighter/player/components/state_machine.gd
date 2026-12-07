class_name StateMachine
extends Node

## Holds the character's states. Player calls physics_update() once per frame;
## this node does no processing on its own, so tick order stays explicit.

signal state_changed(from_state: String, to_state: String)

var player: CharacterBody2D
var _states: Dictionary = {}
var _current: State = null
var _previous_name: String = ""


func setup(p_player: CharacterBody2D, start_state: String) -> void:
	player = p_player
	for child in get_children():
		if child is State:
			_states[child.name] = child
			child.state_machine = self
			child.player = p_player
	if not _states.has(start_state):
		push_error("StateMachine: start state '%s' not found." % start_state)
		return
	_current = _states[start_state]
	_current.enter({})


func physics_update(delta: float) -> void:
	if _current:
		_current.physics_update(delta)


## Transitioning into the current state re-enters it (exit, then enter).
func transition_to(state_name: String, msg: Dictionary = {}) -> void:
	if not _states.has(state_name):
		push_error("StateMachine: unknown state '%s'" % state_name)
		return
	_previous_name = current_state_name()
	if _current:
		_current.exit()
	_current = _states[state_name]
	_current.enter(msg)
	state_changed.emit(_previous_name, state_name)


func current_state() -> State:
	return _current


func current_state_name() -> String:
	return String(_current.name) if _current else ""


func is_in_state(state_name: String) -> bool:
	return current_state_name() == state_name


func previous_state_name() -> String:
	return _previous_name


func is_attacking() -> bool:
	return is_in_state("AttackState")


func is_stunned() -> bool:
	return current_state_name() in ["HitstunState", "BlockstunState", "KnockdownState"]
