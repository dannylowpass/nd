extends SceneTree

## Generates the Input Map, the starter move set, the character stats and the
## player and training scenes. Run from the project folder:
##
##   godot --headless --path . --script res://tools/build_project.gd
##   godot --headless --path . --script res://tools/build_project.gd -- --force
##
## Existing .tres/.tscn files are kept unless --force is given, so edits made
## in the editor are not overwritten. The Input Map is always (re)written.

const WORLD_LAYER := 1
const PLAYER_LAYER := 2
const HURTBOX_LAYER := 3
const PLATFORM_LAYER := 4

var force := false


func _initialize() -> void:
	force = "--force" in OS.get_cmdline_user_args()
	_build_input_map()
	_build_moves_and_stats()
	_build_player_scene()
	_build_training_stage()
	print("build_project: done")
	quit()


# ─── Input Map ────────────────────────────────────────────────────────────────

func _key(code: Key) -> InputEventKey:
	var e := InputEventKey.new()
	e.device = -1   # any keyboard, as the editor saves it
	e.physical_keycode = code
	return e


func _pad_button(device: int, button: JoyButton) -> InputEventJoypadButton:
	var e := InputEventJoypadButton.new()
	e.device = device
	e.button_index = button
	return e


func _pad_axis(device: int, axis: JoyAxis, value: float) -> InputEventJoypadMotion:
	var e := InputEventJoypadMotion.new()
	e.device = device
	e.axis = axis
	e.axis_value = value
	return e


func _set_action(action_name: String, events: Array) -> void:
	ProjectSettings.set_setting("input/" + action_name, { "deadzone": 0.5, "events": events })


func _build_input_map() -> void:
	var keys := {
		1: {
			"move_left": KEY_A, "move_right": KEY_D, "move_up": KEY_W, "move_down": KEY_S,
			"jump": KEY_SPACE, "light": KEY_J, "medium": KEY_K, "heavy": KEY_L,
			"special": KEY_U, "signature": KEY_I, "super": KEY_O,
			"dash": KEY_SHIFT, "dodge": KEY_P,
		},
		2: {
			"move_left": KEY_LEFT, "move_right": KEY_RIGHT, "move_up": KEY_UP, "move_down": KEY_DOWN,
			"jump": KEY_KP_0, "light": KEY_KP_1, "medium": KEY_KP_2, "heavy": KEY_KP_3,
			"special": KEY_KP_4, "signature": KEY_KP_5, "super": KEY_KP_6,
			"dash": KEY_KP_ENTER, "dodge": KEY_KP_PERIOD,
		},
	}
	for index in [1, 2]:
		var dev: int = index - 1
		var pad := {
			"move_left": [_pad_axis(dev, JOY_AXIS_LEFT_X, -1.0), _pad_button(dev, JOY_BUTTON_DPAD_LEFT)],
			"move_right": [_pad_axis(dev, JOY_AXIS_LEFT_X, 1.0), _pad_button(dev, JOY_BUTTON_DPAD_RIGHT)],
			"move_up": [_pad_axis(dev, JOY_AXIS_LEFT_Y, -1.0), _pad_button(dev, JOY_BUTTON_DPAD_UP)],
			"move_down": [_pad_axis(dev, JOY_AXIS_LEFT_Y, 1.0), _pad_button(dev, JOY_BUTTON_DPAD_DOWN)],
			"jump": [_pad_button(dev, JOY_BUTTON_A)],
			"light": [_pad_button(dev, JOY_BUTTON_X)],
			"medium": [_pad_button(dev, JOY_BUTTON_Y)],
			"heavy": [_pad_button(dev, JOY_BUTTON_B)],
			"special": [_pad_button(dev, JOY_BUTTON_RIGHT_SHOULDER)],
			"signature": [_pad_button(dev, JOY_BUTTON_LEFT_SHOULDER)],
			"super": [_pad_button(dev, JOY_BUTTON_RIGHT_STICK)],
			"dash": [_pad_axis(dev, JOY_AXIS_TRIGGER_RIGHT, 1.0)],
			"dodge": [_pad_axis(dev, JOY_AXIS_TRIGGER_LEFT, 1.0)],
		}
		for action in keys[index]:
			var events: Array = [_key(keys[index][action])]
			events.append_array(pad[action])
			_set_action("p%d_%s" % [index, action], events)

	var training := {
		"training_reset": KEY_R, "training_snapshot": KEY_F5, "training_record": KEY_F6,
		"training_playback": KEY_F7, "training_cycle_dummy": KEY_F2, "training_cycle_block": KEY_F3,
		"training_refill_health": KEY_H, "training_refill_meter": KEY_M,
		"training_toggle_hitboxes": KEY_V,
	}
	for action in training:
		_set_action(action, [_key(training[action])])

	ProjectSettings.set_setting("application/run/main_scene", "res://scenes/training_stage.tscn")
	ProjectSettings.set_setting("rendering/environment/defaults/default_clear_color", Color(0.09, 0.1, 0.14))
	ProjectSettings.set_setting("display/window/size/viewport_width", 1280)
	ProjectSettings.set_setting("display/window/size/viewport_height", 720)
	ProjectSettings.set_setting("display/window/stretch/mode", "canvas_items")
	ProjectSettings.set_setting("layer_names/2d_physics/layer_1", "world")
	ProjectSettings.set_setting("layer_names/2d_physics/layer_2", "players")
	ProjectSettings.set_setting("layer_names/2d_physics/layer_3", "hurtboxes")
	ProjectSettings.set_setting("layer_names/2d_physics/layer_4", "platforms")
	ProjectSettings.save()


# ─── Moves ────────────────────────────────────────────────────────────────────

func _save(res: Resource, path: String) -> Resource:
	if FileAccess.file_exists(path) and not force:
		return load(path)
	DirAccess.make_dir_recursive_absolute(path.get_base_dir())
	var err := ResourceSaver.save(res, path)
	if err != OK:
		push_error("build_project: could not save %s (%d)" % [path, err])
	return load(path)


func _move(key: String, d: Dictionary) -> MoveData:
	var m := MoveData.new()
	m.move_name = key
	m.move_type = d.get("type", MoveData.MoveType.LIGHT)
	m.startup_frames = d["startup"]
	m.active_frames = d["active"]
	m.recovery_frames = d["recovery"]
	m.cancel_window_start = d.get("cancel_from", m.startup_frames + 1)
	var cancels: Array[MoveData.MoveType] = []
	cancels.assign(d.get("cancels", []))
	m.cancels_into_on_hit = cancels
	m.cancels_into_on_block = cancels.duplicate()
	m.jump_cancel_on_hit = d.get("jump_cancel", false)
	m.hitbox_offset = d["offset"]
	m.hitbox_size = d["size"]
	m.usable_on_ground = not d.get("air", false)
	m.usable_in_air = d.get("air", false)
	m.landing_lag = d.get("landing_lag", 6)
	m.forward_momentum = d.get("momentum", 0.0)

	var h := HitData.new()
	h.damage = d["damage"]
	h.hitstun_frames = d["hitstun"]
	h.blockstun_frames = d.get("blockstun", maxi(d["hitstun"] - 6, 8))
	h.knockback_vector = d.get("kb", Vector2(1, 0))
	h.knockback_base = d.get("kb_base", 150.0)
	h.hit_type = d.get("hit_type", HitData.HitType.GROUND)
	h.guard_type = d.get("guard", HitData.GuardType.MID)
	h.hit_stop_frames = d.get("hitstop", 6)
	h.chip_damage = d.get("chip", 0.0)
	m.hit_data = h
	var file := key.replace(".", "")
	return _save(m, "res://player/moves/%s.tres" % file) as MoveData


func _build_moves_and_stats() -> void:
	var T := MoveData.MoveType
	var L := [T.MEDIUM, T.HEAVY, T.SPECIAL]
	var M := [T.HEAVY, T.SPECIAL]
	var H := [T.SPECIAL]
	var specs := {
		"5L": { "startup": 4, "active": 3, "recovery": 9, "cancels": L, "damage": 400, "hitstun": 17,
			"offset": Vector2(34, -36), "size": Vector2(40, 20), "kb_base": 120.0 },
		"2L": { "startup": 5, "active": 2, "recovery": 10, "cancels": L, "damage": 350, "hitstun": 16,
			"guard": HitData.GuardType.LOW, "offset": Vector2(32, -10), "size": Vector2(44, 16), "kb_base": 100.0 },
		"5M": { "type": T.MEDIUM, "startup": 7, "active": 3, "recovery": 15, "cancels": M, "damage": 600,
			"hitstun": 20, "offset": Vector2(42, -32), "size": Vector2(52, 26), "kb_base": 200.0, "hitstop": 8,
			"momentum": 120.0 },
		"2M": { "type": T.MEDIUM, "startup": 8, "active": 3, "recovery": 16, "cancels": M, "damage": 550,
			"hitstun": 20, "guard": HitData.GuardType.LOW, "offset": Vector2(46, -8), "size": Vector2(60, 16),
			"kb_base": 180.0, "hitstop": 8 },
		"5H": { "type": T.HEAVY, "startup": 11, "active": 4, "recovery": 20, "cancels": H, "damage": 800,
			"hitstun": 24, "offset": Vector2(48, -34), "size": Vector2(64, 34),
			"kb_base": 320.0, "hitstop": 10, "momentum": 200.0 },
		"2H": { "type": T.HEAVY, "startup": 10, "active": 4, "recovery": 24, "cancels": H, "jump_cancel": true,
			"damage": 700, "hitstun": 48, "blockstun": 14, "offset": Vector2(40, -60), "size": Vector2(64, 76),
			"kb": Vector2(0.08, -1), "kb_base": 1150.0, "hit_type": HitData.HitType.LAUNCHER, "hitstop": 10 },
		"5S": { "type": T.SPECIAL, "startup": 14, "active": 4, "recovery": 22, "damage": 700, "hitstun": 30,
			"offset": Vector2(64, -34), "size": Vector2(80, 24), "kb": Vector2(1, -0.5), "kb_base": 650.0,
			"hit_type": HitData.HitType.KNOCKDOWN, "hitstop": 10, "chip": 70.0 },
		"j.L": { "air": true, "startup": 4, "active": 4, "recovery": 8, "cancels": L, "damage": 350, "hitstun": 16,
			"offset": Vector2(30, -30), "size": Vector2(40, 30), "kb": Vector2(1, -0.4), "kb_base": 150.0,
			"landing_lag": 4 },
		"j.M": { "type": T.MEDIUM, "air": true, "startup": 7, "active": 4, "recovery": 14, "cancels": M,
			"damage": 550, "hitstun": 22, "offset": Vector2(38, -34), "size": Vector2(50, 36),
			"kb": Vector2(1, -0.5), "kb_base": 250.0, "landing_lag": 6, "hitstop": 8 },
		"j.H": { "type": T.HEAVY, "air": true, "startup": 10, "active": 4, "recovery": 18, "cancels": H,
			"damage": 750, "hitstun": 28, "offset": Vector2(36, -10), "size": Vector2(56, 40),
			"kb": Vector2(0.6, 1), "kb_base": 700.0, "landing_lag": 10, "hitstop": 10,
			"guard": HitData.GuardType.HIGH },
	}
	var move_list := {}
	for key in specs:
		move_list[key] = _move(key, specs[key])

	var stats := CharacterStats.new()
	stats.move_list = move_list
	_save(stats, "res://player/resources/default_stats.tres")


# ─── Scenes ───────────────────────────────────────────────────────────────────

func _own(node: Node, owner_node: Node) -> Node:
	node.owner = owner_node
	for c in node.get_children():
		_own(c, owner_node)
	return node


func _scripted(base: Node, script_path: String, node_name: String) -> Node:
	base.set_script(load(script_path))
	base.name = node_name
	return base


func _rect_shape(size: Vector2, pos: Vector2) -> CollisionShape2D:
	var cs := CollisionShape2D.new()
	var r := RectangleShape2D.new()
	r.size = size
	cs.shape = r
	cs.position = pos
	return cs


func _poly(points: Array, color: Color, node_name: String) -> Polygon2D:
	var p := Polygon2D.new()
	p.name = node_name
	p.polygon = PackedVector2Array(points)
	p.color = color
	return p


func _save_scene(root: Node, path: String) -> void:
	if FileAccess.file_exists(path) and not force:
		root.free()
		return
	var packed := PackedScene.new()
	var err := packed.pack(root)
	if err == OK:
		err = ResourceSaver.save(packed, path)
	if err != OK:
		push_error("build_project: could not save %s (%d)" % [path, err])
	root.free()


func _build_player_scene() -> void:
	var root := CharacterBody2D.new()
	root.name = "Player"
	root.set_script(load("res://player/player.gd"))
	root.set("character_stats", load("res://player/resources/default_stats.tres"))
	root.collision_layer = 1 << (PLAYER_LAYER - 1)
	root.collision_mask = (1 << (WORLD_LAYER - 1)) | (1 << (PLATFORM_LAYER - 1))
	root.floor_snap_length = 4.0

	var body := _rect_shape(Vector2(28, 56), Vector2(0, -28))
	body.name = "CollisionShape2D"
	root.add_child(body)

	var visual := Node2D.new()
	visual.name = "Visual"
	visual.add_child(_poly([Vector2(-14, -56), Vector2(14, -56), Vector2(14, 0), Vector2(-14, 0)], Color.WHITE, "Body"))
	visual.add_child(_poly([Vector2(14, -46), Vector2(26, -40), Vector2(14, -34)], Color(1, 1, 1, 0.8), "Nose"))
	visual.add_child(_scripted(Sprite2D.new(), "res://player/visual/sprite_animator.gd", "Sprite"))
	root.add_child(visual)

	var sm := _scripted(Node.new(), "res://player/components/state_machine.gd", "StateMachine")
	for s in ["idle", "walk", "crouch", "jump_squat", "air", "dash", "air_dash", "wave_land", "dodge",
			"attack", "landing", "hitstun", "knockdown", "blockstun"]:
		sm.add_child(_scripted(Node.new(), "res://player/states/%s_state.gd" % s, s.to_pascal_case() + "State"))
	root.add_child(sm)

	for c in [["input_buffer", "InputBuffer"], ["movement_controller", "MovementController"],
			["combo_manager", "ComboManager"], ["cancel_system", "CancelSystem"],
			["hitbox_manager", "HitboxManager"], ["gauge_manager", "GaugeManager"]]:
		root.add_child(_scripted(Node.new(), "res://player/components/%s.gd" % c[0], c[1]))

	var hurtbox := _scripted(Area2D.new(), "res://player/components/hurtbox.gd", "Hurtbox") as Area2D
	hurtbox.collision_layer = 1 << (HURTBOX_LAYER - 1)
	hurtbox.collision_mask = 0
	var hs := _rect_shape(Vector2(30, 58), Vector2(0, -29))
	hs.name = "CollisionShape2D"
	hurtbox.add_child(hs)
	root.add_child(hurtbox)

	for c in root.get_children():
		_own(c, root)
	_save_scene(root, "res://player/player.tscn")


func _static_block(node_name: String, rect: Rect2, color: Color, platform: bool) -> StaticBody2D:
	var b := StaticBody2D.new()
	b.name = node_name
	b.position = rect.get_center()
	var cs := _rect_shape(rect.size, Vector2.ZERO)
	cs.name = "CollisionShape2D"
	var h := rect.size * 0.5
	if platform:
		b.collision_layer = 1 << (PLATFORM_LAYER - 1)
		cs.one_way_collision = true
		b.add_to_group("platform", true)
	else:
		b.collision_layer = 1 << (WORLD_LAYER - 1)
	b.collision_mask = 0
	b.add_child(cs)
	b.add_child(_poly([Vector2(-h.x, -h.y), Vector2(h.x, -h.y), Vector2(h.x, h.y), Vector2(-h.x, h.y)], color, "Look"))
	return b


func _build_training_stage() -> void:
	var root := Node2D.new()
	root.name = "TrainingStage"

	var ground := Color(0.28, 0.3, 0.38)
	var plat := Color(0.45, 0.5, 0.62)
	root.add_child(_static_block("Floor", Rect2(-1500, 0, 3000, 220), ground, false))
	root.add_child(_static_block("WallPillar", Rect2(1100, -520, 60, 520), ground, false))
	root.add_child(_static_block("PlatformLeft", Rect2(-480, -190, 260, 14), plat, true))
	root.add_child(_static_block("PlatformRight", Rect2(220, -190, 260, 14), plat, true))
	root.add_child(_static_block("PlatformTop", Rect2(-130, -360, 260, 14), plat, true))

	var player_scene := load("res://player/player.tscn") as PackedScene
	var p1 := player_scene.instantiate(PackedScene.GEN_EDIT_STATE_INSTANCE)
	p1.name = "Player1"
	p1.position = Vector2(-160, 0)
	p1.set("player_index", 1)
	p1.set("initial_facing", 1)
	p1.set("body_color", Color(0.35, 0.65, 1.0))
	root.add_child(p1)
	var p2 := player_scene.instantiate(PackedScene.GEN_EDIT_STATE_INSTANCE)
	p2.name = "Player2"
	p2.position = Vector2(160, 0)
	p2.set("player_index", 2)
	p2.set("initial_facing", -1)
	p2.set("body_color", Color(1.0, 0.45, 0.35))
	root.add_child(p2)

	var viz := _scripted(Node2D.new(), "res://training/components/hitbox_visualizer.gd", "HitboxViz")
	root.add_child(viz)

	var tm := _scripted(Node.new(), "res://training/training_mode.gd", "TrainingMode")
	tm.set("player_one_path", NodePath("../Player1"))
	tm.set("player_two_path", NodePath("../Player2"))
	tm.set("hitbox_visualizer_path", NodePath("../HitboxViz"))
	tm.set("settings", TrainingSettings.new())
	root.add_child(tm)

	var hud := _scripted(CanvasLayer.new(), "res://training/hud/training_hud.gd", "HUD")
	hud.set("training_mode_path", NodePath("../TrainingMode"))
	root.add_child(hud)

	var cam := _scripted(Camera2D.new(), "res://scenes/stage_camera.gd", "Camera2D")
	cam.set("margin", Vector2(320, 220))
	cam.set("max_zoom", 1.7)
	var targets: Array[NodePath] = [NodePath("../Player1"), NodePath("../Player2")]
	cam.set("target_paths", targets)
	root.add_child(cam)

	for c in root.get_children():
		c.owner = root
		if c.scene_file_path == "":
			for gc in c.get_children():
				_own(gc, root)
	_save_scene(root, "res://scenes/training_stage.tscn")
