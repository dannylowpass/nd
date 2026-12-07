class_name CancelSystem
extends Node

# ─── Signals ──────────────────────────────────────────────────────────────────
signal cancel_available(from_move: MoveData)
signal cancel_consumed(from_move: MoveData, into_move: MoveData)

# ─── Node refs ────────────────────────────────────────────────────────────────
var player: CharacterBody2D

# ─── Cancel state ─────────────────────────────────────────────────────────────
var _current_move: MoveData = null
var _move_frame: int = 0          # frames elapsed since current move started
var _hit_landed: bool = false     # whether current move has hit yet
var _block_hit: bool = false      # whether current move was blocked

# Roman Cancel (universal cancel) — costs meter
const ROMAN_CANCEL_COST: float = 50.0

# ─── Frame tracking ───────────────────────────────────────────────────────────

func _physics_process(_delta: float) -> void:
	if _current_move:
		_move_frame += 1


# ─── Called by AttackState ────────────────────────────────────────────────────

func begin_move(move: MoveData) -> void:
	_current_move = move
	_move_frame = 0
	_hit_landed = false
	_block_hit = false


func end_move() -> void:
	_current_move = null
	_move_frame = 0
	_hit_landed = false
	_block_hit = false


## Called by ComboManager when a hit connects
func notify_hit_landed(move: MoveData) -> void:
	if move == _current_move:
		_hit_landed = true
		if _is_in_cancel_window():
			cancel_available.emit(_current_move)


## Called externally when an attack is blocked
func notify_hit_blocked(move: MoveData) -> void:
	if move == _current_move:
		_block_hit = true


# ─── Cancel checks ───────────────────────────────────────────────────────────

func can_cancel_into(target_move: MoveData) -> bool:
	if _current_move == null:
		return false
	if not _is_in_cancel_window():
		return false
	return _is_cancel_allowed(target_move.move_type)


func _is_in_cancel_window() -> bool:
	if _current_move == null:
		return false
	return _move_frame >= _current_move.cancel_window_start


func _is_cancel_allowed(target_type: MoveData.MoveType) -> bool:
	if _hit_landed:
		return target_type in _current_move.cancels_into_on_hit
	if _block_hit:
		return target_type in _current_move.cancels_into_on_block
	return false


## Roman Cancel: universal cancel that costs meter. Works any time after
## startup regardless of whether the move hit, at the cost of meter.
func can_roman_cancel(gauge_manager: GaugeManager) -> bool:
	if _current_move == null:
		return false
	if _move_frame < _current_move.startup_frames:
		return false   # can't RC during startup
	return gauge_manager.current_meter >= ROMAN_CANCEL_COST


func execute_roman_cancel(gauge_manager: GaugeManager) -> bool:
	if not can_roman_cancel(gauge_manager):
		return false
	gauge_manager.spend_meter(ROMAN_CANCEL_COST)
	cancel_consumed.emit(_current_move, null)
	end_move()
	return true


## Chain cancel: light into light (DBFZ-style, no hit requirement, just timing)
func can_chain_cancel(target_move: MoveData) -> bool:
	if _current_move == null:
		return false
	# Lights chain into lights freely within the cancel window
	var both_lights := (
		_current_move.move_type == MoveData.MoveType.LIGHT and
		target_move.move_type == MoveData.MoveType.LIGHT
	)
	return both_lights and _is_in_cancel_window()


func consume_cancel(into_move: MoveData) -> void:
	cancel_consumed.emit(_current_move, into_move)
	end_move()
