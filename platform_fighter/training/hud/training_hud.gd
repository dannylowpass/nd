class_name TrainingHUD
extends CanvasLayer

## Training-room HUD, built in code so there's no layout file to keep in sync.
## Shows both characters' bars, P1's combo, frame data and input history, and
## the dummy settings and hotkeys. Reads state each frame.

@export var training_mode_path: NodePath

var tm: TrainingMode
var _bars := {}          # player index -> { health, meter, energy, dash }
var _combo: Label
var _frames: Label
var _inputs: Label
var _status: Label


func _ready() -> void:
	tm = get_node(training_mode_path)
	var root := Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)

	root.add_child(_player_panel(1, Vector2(16, 12), HORIZONTAL_ALIGNMENT_LEFT))
	root.add_child(_player_panel(2, Vector2(-336, 12), HORIZONTAL_ALIGNMENT_RIGHT))

	_combo = _label(root, Vector2(-120, 12), 22)
	_combo.anchor_left = 0.5
	_combo.anchor_right = 0.5
	_combo.size = Vector2(240, 80)
	_combo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER

	_frames = _label(root, Vector2(16, 150), 14)
	_inputs = _label(root, Vector2(16, 300), 14)
	_status = _label(root, Vector2(16, -120), 13)
	_status.anchor_top = 1.0
	_status.anchor_bottom = 1.0


func _label(parent: Control, pos: Vector2, font_size: int) -> Label:
	var l := Label.new()
	l.position = pos
	l.add_theme_font_size_override("font_size", font_size)
	l.add_theme_color_override("font_outline_color", Color.BLACK)
	l.add_theme_constant_override("outline_size", 4)
	parent.add_child(l)
	return l


func _bar(parent: Control, color: Color, height: float) -> ProgressBar:
	var b := ProgressBar.new()
	b.custom_minimum_size = Vector2(320, height)
	b.show_percentage = false
	var fill := StyleBoxFlat.new()
	fill.bg_color = color
	var bg := StyleBoxFlat.new()
	bg.bg_color = Color(0, 0, 0, 0.55)
	b.add_theme_stylebox_override("fill", fill)
	b.add_theme_stylebox_override("background", bg)
	parent.add_child(b)
	return b


func _player_panel(index: int, pos: Vector2, align: HorizontalAlignment) -> Control:
	var box := VBoxContainer.new()
	box.position = pos
	if index == 2:
		box.anchor_left = 1.0
		box.anchor_right = 1.0
	box.add_theme_constant_override("separation", 3)
	var name_label := Label.new()
	name_label.text = "P%d" % index
	name_label.horizontal_alignment = align
	box.add_child(name_label)
	var health := _bar(box, Color(0.95, 0.8, 0.2), 18)
	var meter := _bar(box, Color(0.25, 0.6, 1.0), 8)
	var energy := _bar(box, Color(0.75, 0.35, 1.0), 6)
	var dash := Label.new()
	dash.horizontal_alignment = align
	box.add_child(dash)
	if index == 2:
		health.fill_mode = ProgressBar.FILL_END_TO_BEGIN
		meter.fill_mode = ProgressBar.FILL_END_TO_BEGIN
		energy.fill_mode = ProgressBar.FILL_END_TO_BEGIN
	_bars[index] = { "health": health, "meter": meter, "energy": energy, "dash": dash }
	return box


func _process(_delta: float) -> void:
	if tm == null or tm.player_one == null:
		return
	_update_player(1, tm.player_one)
	_update_player(2, tm.player_two)
	_update_combo()
	_update_frames()
	_update_inputs()
	_update_status()


func _update_player(index: int, p: Player) -> void:
	var b: Dictionary = _bars[index]
	var g := p.gauge_manager
	var s := p.character_stats
	b["health"].max_value = s.max_health
	b["health"].value = g.current_health
	b["meter"].max_value = s.max_meter
	b["meter"].value = g.current_meter
	b["energy"].max_value = s.max_energy
	b["energy"].value = g.current_energy
	var full := int(floor(g.dash_charges))
	var pips := ""
	for i in s.dash_charges_max:
		pips += "■" if i < full else "□"
	b["dash"].text = "Dash %s   Super %.1f/3   %s" % [pips, g.current_meter / 100.0, p.state_machine.current_state_name()]


func _update_combo() -> void:
	var dd := tm.damage_display
	if not tm.settings.show_damage:
		_combo.text = ""
	elif not dd.current.is_empty():
		_combo.text = "%d HITS\n%d dmg  (next x%.2f dmg, x%.2f stun)" % [
			dd.current["hits"], dd.current["damage"], dd.current["next_scaling"], dd.current["next_hitstun"]]
	elif not dd.last_finished.is_empty():
		_combo.text = "last: %d hits, %d dmg\nbest: %d dmg" % [
			dd.last_finished["hits"], dd.last_finished["damage"], roundi(dd.best_damage)]
	else:
		_combo.text = ""


func _update_frames() -> void:
	var d := tm.frame_data_display.get_last_data()
	if not tm.settings.show_frame_data or d.is_empty():
		_frames.text = ""
		return
	_frames.text = "%s\nstartup %d  active %d  recovery %d  (total %d)\non hit %s  on block %s  (if hit on 1st active frame)\ncancel from frame %d" % [
		d["name"], d["startup"], d["active"], d["recovery"], d["total"],
		FrameDataDisplay.format_advantage(d["on_hit"]), FrameDataDisplay.format_advantage(d["on_block"]),
		d["cancel_from"]]


func _update_inputs() -> void:
	if not tm.settings.show_input_display:
		_inputs.text = ""
		return
	var lines: PackedStringArray = []
	var hist := tm.input_display.get_history()
	for i in range(hist.size() - 1, -1, -1):
		var e: Dictionary = hist[i]
		lines.append("%3d  %d %s" % [mini(e["frames"], 999), e["direction"], "+".join(e["buttons"])])
	_inputs.text = "\n".join(lines)


func _update_status() -> void:
	var s := tm.settings
	var rec := "RECORDING (your keys drive P2)" if tm.action_recorder.is_recording() else \
		("playing back" if tm.action_recorder.is_playing() else "")
	_status.text = "Dummy: %s   Block: %s   %s\nF2 dummy  F3 block  F6 record  F7 playback  R reset  F5 save position  V hitboxes  H health  M meter" % [
		TrainingSettings.DummyAction.keys()[s.dummy_action],
		TrainingSettings.BlockMode.keys()[s.block_mode], rec]
