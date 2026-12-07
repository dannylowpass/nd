class_name HitboxVisualizer
extends Node2D

# Draws all active hitboxes (red) and hurtboxes (green) for both players.
# Attach as a child of the training scene root so it draws on top. Relies on
# CollisionShape2D children of the Area2D hit/hurt boxes.

# ─── Config ───────────────────────────────────────────────────────────────────
const HITBOX_COLOR := Color(1.0, 0.2, 0.2, 0.35)
const HITBOX_BORDER := Color(1.0, 0.2, 0.2, 0.9)
const HURTBOX_COLOR := Color(0.2, 1.0, 0.3, 0.25)
const HURTBOX_BORDER := Color(0.2, 1.0, 0.3, 0.8)
const PUSHBOX_COLOR := Color(1.0, 1.0, 0.2, 0.15)

# ─── Node refs (set by TrainingMode) ─────────────────────────────────────────
var players: Array[CharacterBody2D] = []
var settings: TrainingSettings


func setup(p_players: Array[CharacterBody2D], p_settings: TrainingSettings) -> void:
	players = p_players
	settings = p_settings


func _process(_delta: float) -> void:
	if settings and settings.show_hitboxes:
		queue_redraw()   # force _draw() every frame while enabled


func _draw() -> void:
	if settings == null or not settings.show_hitboxes:
		return
	for p in players:
		_draw_hurtboxes(p)
		_draw_active_hitboxes(p)


func _draw_hurtboxes(p: CharacterBody2D) -> void:
	var hurtbox: Area2D = p.get_node_or_null("Hurtbox")
	if hurtbox == null:
		return
	var dimmed := hurtbox.has_method("get") and hurtbox.invincible
	for shape_node in hurtbox.get_children():
		if shape_node is CollisionShape2D:
			var col := HURTBOX_COLOR
			var border := HURTBOX_BORDER
			if dimmed:
				col.a *= 0.4   # show invincibility by fading the hurtbox
			_draw_shape(shape_node, col, border)


func _draw_active_hitboxes(p: CharacterBody2D) -> void:
	var hbm: Node = p.get_node_or_null("HitboxManager")
	if hbm == null:
		return
	for area in hbm.get_children():
		if area is Area2D and area.monitoring:
			for shape_node in area.get_children():
				if shape_node is CollisionShape2D:
					_draw_shape(shape_node, HITBOX_COLOR, HITBOX_BORDER)


func _draw_shape(shape_node: CollisionShape2D, fill: Color, border: Color) -> void:
	var shape := shape_node.shape
	if shape == null:
		return
	# Convert the shape's global transform into this node's local space
	var xform: Transform2D = get_global_transform().affine_inverse() * shape_node.get_global_transform()

	if shape is RectangleShape2D:
		var ext: Vector2 = (shape as RectangleShape2D).size * 0.5
		var pts := PackedVector2Array([
			xform * Vector2(-ext.x, -ext.y),
			xform * Vector2(ext.x, -ext.y),
			xform * Vector2(ext.x, ext.y),
			xform * Vector2(-ext.x, ext.y),
		])
		draw_colored_polygon(pts, fill)
		draw_polyline(pts + PackedVector2Array([pts[0]]), border, 1.5)
	elif shape is CircleShape2D:
		var r: float = (shape as CircleShape2D).radius
		var center: Vector2 = xform * Vector2.ZERO
		draw_circle(center, r, fill)
		draw_arc(center, r, 0.0, TAU, 32, border, 1.5)
	elif shape is CapsuleShape2D:
		# Approximate the capsule with its bounding rect for the overlay
		var cap := shape as CapsuleShape2D
		var ext := Vector2(cap.radius, cap.height * 0.5)
		var pts := PackedVector2Array([
			xform * Vector2(-ext.x, -ext.y),
			xform * Vector2(ext.x, -ext.y),
			xform * Vector2(ext.x, ext.y),
			xform * Vector2(-ext.x, ext.y),
		])
		draw_colored_polygon(pts, fill)
		draw_polyline(pts + PackedVector2Array([pts[0]]), border, 1.5)
