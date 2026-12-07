class_name FrameDataDisplay
extends Node

## Frame data for P1's most recent move, plus frame advantage. Advantage is
## computed for a hit on the FIRST active frame (the HUD labels it so). A hit
## on a later active frame is that many frames better. Hit stop freezes both
## characters equally, so it doesn't change advantage.

signal frame_data_updated(data: Dictionary)

var attacker: Player
var settings: TrainingSettings
var _last_move: MoveData = null
var _last_data: Dictionary = {}


func setup(p_attacker: Player, p_settings: TrainingSettings) -> void:
	attacker = p_attacker
	settings = p_settings


func _physics_process(_delta: float) -> void:
	if not settings.show_frame_data:
		return
	var move := attacker.current_move
	if move != null and move != _last_move:
		_last_move = move
		_last_data = compute(move)
		frame_data_updated.emit(_last_data)
	elif move == null:
		_last_move = null


static func compute(move: MoveData) -> Dictionary:
	# Frames the attacker still has to play after the first active frame.
	var remaining: int = move.total_frames() - move.first_active_frame()
	var hitstun: int = move.hit_data.hitstun_frames if move.hit_data else 0
	var blockstun: int = move.hit_data.blockstun_frames if move.hit_data else 0
	return {
		"name": move.move_name,
		"startup": move.first_active_frame(),
		"active": move.active_frames,
		"recovery": move.recovery_frames,
		"total": move.total_frames(),
		"on_hit": hitstun - remaining,
		"on_block": blockstun - remaining,
		"cancel_from": move.cancel_window_start,
	}


func get_last_data() -> Dictionary:
	return _last_data


static func format_advantage(value: int) -> String:
	return "+%d" % value if value > 0 else str(value)
