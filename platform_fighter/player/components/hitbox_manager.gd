class_name HitboxManager
extends Node

# ─── Signals ──────────────────────────────────────────────────────────────────
signal hit_connected(hit_data: HitData, move_data: MoveData, target: Node)
signal hit_blocked(hit_data: HitData, move_data: MoveData, target: Node)

# ─── Node refs ────────────────────────────────────────────────────────────────
var player: CharacterBody2D
var combo_manager: ComboManager

# ─── Active move tracking ─────────────────────────────────────────────────────
var _active_move: MoveData = null

# Pool of all hitboxes under this manager (keyed by node name)
var _hitboxes: Dictionary = {}

# Track which bodies we've already hit this active window (prevent multi-hit)
var _hit_targets: Array = []


func _ready() -> void:
	# Register all Area2D children as hitboxes
	for child in get_children():
		if child is Area2D:
			_hitboxes[child.name] = child
			child.area_entered.connect(_on_hitbox_area_entered.bind(child))
			child.monitoring = false   # disabled by default


# ─── Called by AnimationPlayer tracks / AttackState ──────────────────────────

func activate_hitbox(hitbox_name: String, move: MoveData) -> void:
	_active_move = move
	if _hitboxes.has(hitbox_name):
		var hb: Area2D = _hitboxes[hitbox_name]
		hb.monitoring = true
	else:
		push_warning("HitboxManager: hitbox '%s' not found." % hitbox_name)


func deactivate_hitbox(hitbox_name: String) -> void:
	if _hitboxes.has(hitbox_name):
		_hitboxes[hitbox_name].monitoring = false


func deactivate_all() -> void:
	for hb in _hitboxes.values():
		(hb as Area2D).monitoring = false
	_hit_targets.clear()
	_active_move = null


# ─── Collision ────────────────────────────────────────────────────────────────

func _on_hitbox_area_entered(other_area: Area2D, _hitbox: Area2D) -> void:
	# Only care about hurtboxes on opponents
	var target_root: Node = _get_character_root(other_area)
	if target_root == null or target_root == player:
		return
	if target_root in _hit_targets:
		return   # already hit this target this active window

	if not other_area.is_in_group("hurtbox"):
		return

	var hurtbox: Hurtbox = other_area as Hurtbox
	if hurtbox == null:
		return

	_hit_targets.append(target_root)

	var move: MoveData = _active_move
	if move == null or move.hit_data == null:
		return

	# Apply hit stop to the attacker
	var movement: MovementController = player.get_node_or_null("MovementController")
	if movement:
		movement.hit_stop_frames = move.hit_data.hit_stop_frames

	# Let the hurtbox decide block vs. hit
	var was_blocked: bool = hurtbox.receive_hit(move.hit_data, player)

	if was_blocked:
		hit_blocked.emit(move.hit_data, move, target_root)
	else:
		hit_connected.emit(move.hit_data, move, target_root)
		combo_manager.register_hit(move.hit_data, move)


func _get_character_root(node: Node) -> Node:
	var current: Node = node
	while current != null:
		if current is CharacterBody2D:
			return current
		current = current.get_parent()
	return null
