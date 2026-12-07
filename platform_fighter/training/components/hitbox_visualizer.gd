class_name HitboxVisualizer
extends Node2D

## Draws hurtboxes (green, faded while invincible) and live hitboxes (red).

const HITBOX_FILL := Color(1.0, 0.2, 0.2, 0.35)
const HITBOX_EDGE := Color(1.0, 0.2, 0.2, 0.9)
const HURTBOX_FILL := Color(0.2, 1.0, 0.3, 0.22)
const HURTBOX_EDGE := Color(0.2, 1.0, 0.3, 0.8)

var players: Array[Player] = []
var settings: TrainingSettings


func setup(p_players: Array[Player], p_settings: TrainingSettings) -> void:
	players = p_players
	settings = p_settings
	z_index = 100


func _process(_delta: float) -> void:
	queue_redraw()


func _draw() -> void:
	if settings == null or not settings.show_hitboxes:
		return
	for p in players:
		var faded: bool = p.hurtbox.is_invincible()
		for child in p.hurtbox.get_children():
			var cs := child as CollisionShape2D
			if cs and cs.shape is RectangleShape2D:
				var fill := HURTBOX_FILL
				if faded:
					fill.a *= 0.3
				var size: Vector2 = (cs.shape as RectangleShape2D).size
				var center: Vector2 = to_local(cs.global_position)
				_box(Rect2(center - size * 0.5, size), fill, HURTBOX_EDGE)
		if p.hitbox_manager.is_active():
			var r := p.hitbox_manager.get_active_rect()
			_box(Rect2(to_local(r.position), r.size), HITBOX_FILL, HITBOX_EDGE)


func _box(r: Rect2, fill: Color, edge: Color) -> void:
	draw_rect(r, fill, true)
	draw_rect(r, edge, false, 1.5)
