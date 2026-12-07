class_name TrainingMode
extends Node

## Builds and wires the training components and handles the training hotkeys.
## Nothing in player/ depends on this, so the training layer stays removable.

@export var player_one_path: NodePath
@export var player_two_path: NodePath
@export var hitbox_visualizer_path: NodePath
@export var settings: TrainingSettings

var player_one: Player
var player_two: Player

var dummy_controller: DummyController
var action_recorder: ActionRecorder
var state_resetter: StateResetter
var frame_data_display: FrameDataDisplay
var damage_display: DamageDisplay
var input_display: InputDisplay
var gauge_controller: GaugeController
var hitbox_visualizer: HitboxVisualizer


func _ready() -> void:
	if settings == null:
		settings = TrainingSettings.new()
	player_one = get_node(player_one_path)
	player_two = get_node(player_two_path)
	_build_components()
	player_one.combo_manager.combo_ended.connect(state_resetter.on_combo_ended)
	player_one.combo_manager.combo_ended.connect(func(_c, _d): dummy_controller.reset_block_string())


func _add(node: Node, node_name: String) -> Node:
	node.name = node_name
	add_child(node)
	return node


func _build_components() -> void:
	action_recorder = _add(ActionRecorder.new(), "ActionRecorder")
	action_recorder.dummy = player_two
	action_recorder.settings = settings

	dummy_controller = _add(DummyController.new(), "DummyController")
	dummy_controller.setup(player_two, player_one, settings)
	dummy_controller.action_recorder = action_recorder

	state_resetter = _add(StateResetter.new(), "StateResetter")
	state_resetter.setup(player_one, player_two, settings)

	frame_data_display = _add(FrameDataDisplay.new(), "FrameDataDisplay")
	frame_data_display.setup(player_one, settings)

	damage_display = _add(DamageDisplay.new(), "DamageDisplay")
	damage_display.setup(player_one.combo_manager, settings)

	input_display = _add(InputDisplay.new(), "InputDisplay")
	input_display.setup(player_one, settings)

	gauge_controller = _add(GaugeController.new(), "GaugeController")
	gauge_controller.setup(player_one, player_two, settings)

	if not hitbox_visualizer_path.is_empty():
		hitbox_visualizer = get_node(hitbox_visualizer_path)
		var arr: Array[Player] = [player_one, player_two]
		hitbox_visualizer.setup(arr, settings)


# ─── Hotkeys ──────────────────────────────────────────────────────────────────

func _unhandled_input(event: InputEvent) -> void:
	if event.is_echo():
		return
	if event.is_action_pressed("training_reset"):
		state_resetter.reset_state()
		input_display.clear_history()
	elif event.is_action_pressed("training_snapshot"):
		state_resetter.take_snapshot()
	elif event.is_action_pressed("training_record"):
		toggle_recording()
	elif event.is_action_pressed("training_playback"):
		toggle_playback()
	elif event.is_action_pressed("training_cycle_dummy"):
		cycle_dummy_action()
	elif event.is_action_pressed("training_cycle_block"):
		settings.block_mode = (settings.block_mode + 1) % TrainingSettings.BlockMode.size() as TrainingSettings.BlockMode
		dummy_controller.reset_block_string()
	elif event.is_action_pressed("training_refill_health"):
		gauge_controller.refill_all_health()
	elif event.is_action_pressed("training_refill_meter"):
		gauge_controller.refill_all_meter()
	elif event.is_action_pressed("training_toggle_hitboxes"):
		settings.show_hitboxes = not settings.show_hitboxes


func cycle_dummy_action() -> void:
	if action_recorder.is_recording():
		return
	action_recorder.stop_playback()
	var next: int = (settings.dummy_action + 1) % TrainingSettings.DummyAction.size()
	if next == TrainingSettings.DummyAction.PLAYBACK and not action_recorder.slot_has_data(0):
		next = TrainingSettings.DummyAction.STAND
	settings.dummy_action = next as TrainingSettings.DummyAction
	if settings.dummy_action == TrainingSettings.DummyAction.PLAYBACK:
		action_recorder.start_playback(0)


## Record: P1's controls drive the dummy until you press record again, then
## the dummy switches to playing the recording back on a loop.
func toggle_recording() -> void:
	if action_recorder.is_recording():
		action_recorder.stop_recording()
		dummy_controller.recording = false
		settings.dummy_action = TrainingSettings.DummyAction.PLAYBACK
		action_recorder.start_playback(0)
	else:
		action_recorder.stop_playback()
		dummy_controller.recording = true
		action_recorder.start_recording(0)


func toggle_playback() -> void:
	if action_recorder.is_playing():
		action_recorder.stop_playback()
		settings.dummy_action = TrainingSettings.DummyAction.STAND
	elif action_recorder.slot_has_data(0):
		settings.dummy_action = TrainingSettings.DummyAction.PLAYBACK
		action_recorder.start_playback(0)
