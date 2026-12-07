extends Camera2D

## Keeps both characters in frame: follows their midpoint and zooms out as
## they separate.

@export var target_paths: Array[NodePath] = []
@export var margin: Vector2 = Vector2(320, 220)
@export var min_zoom: float = 0.35
@export var max_zoom: float = 1.7
@export var smoothing: float = 8.0

var _targets: Array[Node2D] = []


func _ready() -> void:
	for p in target_paths:
		var n := get_node_or_null(p) as Node2D
		if n:
			_targets.append(n)


func _process(delta: float) -> void:
	if _targets.is_empty():
		return
	var r := Rect2(_targets[0].global_position, Vector2.ZERO)
	for t in _targets:
		r = r.expand(t.global_position)
	var center := r.get_center() + Vector2(0, -80)
	var view := get_viewport_rect().size
	var need := r.size + margin * 2.0
	var z := clampf(minf(view.x / need.x, view.y / need.y), min_zoom, max_zoom)
	var t := 1.0 - exp(-smoothing * delta)
	global_position = global_position.lerp(center, t)
	zoom = zoom.lerp(Vector2(z, z), t)
