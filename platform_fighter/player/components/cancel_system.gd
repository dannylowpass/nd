class_name CancelSystem
extends Node

## Tracks whether the current move has hit or been blocked, and answers
## "may this move be cancelled into that one?" (the golden sequence).
## AttackState owns the move's frame counter and passes it in.

signal cancel_consumed(from_move: MoveData, into_move: MoveData)

var _current_move: MoveData = null
var hit_landed: bool = false
var was_blocked: bool = false


func begin_move(move: MoveData) -> void:
	_current_move = move
	hit_landed = false
	was_blocked = false


func end_move() -> void:
	_current_move = null
	hit_landed = false
	was_blocked = false


func notify_hit(move: MoveData) -> void:
	if move == _current_move:
		hit_landed = true


func notify_blocked(move: MoveData) -> void:
	if move == _current_move:
		was_blocked = true


func has_connected() -> bool:
	return hit_landed or was_blocked


func can_cancel_into(target: MoveData, move_frame: int) -> bool:
	if _current_move == null or target == null:
		return false
	if move_frame < _current_move.cancel_window_start:
		return false
	if hit_landed:
		return target.move_type in _current_move.cancels_into_on_hit
	if was_blocked:
		return target.move_type in _current_move.cancels_into_on_block
	return false


func can_jump_cancel(move_frame: int) -> bool:
	return _current_move != null and hit_landed and _current_move.jump_cancel_on_hit \
		and move_frame >= _current_move.cancel_window_start


func record_cancel(into: MoveData) -> void:
	cancel_consumed.emit(_current_move, into)
