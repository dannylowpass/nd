class_name HitboxManager
extends Node

## Data-driven hitboxes: the active move's MoveData holds the box (offset and
## size). Each frame the box is live, Player calls tick(), which queries the
## physics space directly for opposing hurtboxes. A query is immediate and
## deterministic, unlike Area2D enter signals, which arrive a frame late.

signal hit_connected(hit_data: HitData, move_data: MoveData, target: Node)
signal hit_blocked(hit_data: HitData, move_data: MoveData, target: Node)
signal hit_whiffed(hit_data: HitData, move_data: MoveData, target: Node)

const HURTBOX_LAYER_BIT: int = 3     ## collision layer 3 = hurtboxes

var player: Player
var active_move: MoveData = null
var _hit_targets: Array = []
var _shape := RectangleShape2D.new()


func activate(move: MoveData) -> void:
	active_move = move
	_hit_targets.clear()


func deactivate() -> void:
	active_move = null
	_hit_targets.clear()


func is_active() -> bool:
	return active_move != null


## The live hitbox in global coordinates (for the training overlay).
func get_active_rect() -> Rect2:
	if active_move == null:
		return Rect2()
	var center := _box_center(active_move)
	return Rect2(center - active_move.hitbox_size * 0.5, active_move.hitbox_size)


func _box_center(move: MoveData) -> Vector2:
	var facing: int = player.movement_controller.facing
	return player.global_position + Vector2(move.hitbox_offset.x * facing, move.hitbox_offset.y)


func tick() -> void:
	if active_move == null or active_move.hit_data == null:
		return
	_shape.size = active_move.hitbox_size
	var params := PhysicsShapeQueryParameters2D.new()
	params.shape = _shape
	params.transform = Transform2D(0.0, _box_center(active_move))
	params.collide_with_areas = true
	params.collide_with_bodies = false
	params.collision_mask = 1 << (HURTBOX_LAYER_BIT - 1)
	var results := player.get_world_2d().direct_space_state.intersect_shape(params, 8)
	for r in results:
		var hurtbox := r["collider"] as Hurtbox
		if hurtbox == null or hurtbox.player == player or hurtbox in _hit_targets:
			continue
		_hit_targets.append(hurtbox)
		_resolve(hurtbox)
		if active_move == null:
			return


func _resolve(hurtbox: Hurtbox) -> void:
	var move := active_move
	var hd := move.hit_data
	var combo := player.combo_manager
	var result := hurtbox.receive_hit(hd, player, combo.damage_scale(), combo.hitstun_scale())
	match result:
		Hurtbox.Result.HIT:
			combo.register_hit(hurtbox.last_damage_taken)
			player.cancel_system.notify_hit(move)
			player.gauge_manager.gain_meter(hd.on_hit_meter_gain)
			_apply_hitstop(hurtbox.player, hd.hit_stop_frames)
			hit_connected.emit(hd, move, hurtbox.player)
		Hurtbox.Result.BLOCKED:
			player.cancel_system.notify_blocked(move)
			player.gauge_manager.gain_meter(hd.on_block_meter_gain)
			_apply_hitstop(hurtbox.player, hd.hit_stop_frames)
			hit_blocked.emit(hd, move, hurtbox.player)
		Hurtbox.Result.WHIFFED:
			hit_whiffed.emit(hd, move, hurtbox.player)


func _apply_hitstop(defender: Player, frames: int) -> void:
	player.hitstop_frames = maxi(player.hitstop_frames, frames)
	defender.hitstop_frames = maxi(defender.hitstop_frames, frames)
