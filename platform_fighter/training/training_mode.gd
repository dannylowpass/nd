class_name TrainingMode
extends Node

# Top-level training mode controller. Instantiates and wires every training
# component, connects cross-component signals, and routes hotkeys. Attach this
# to the root of your training scene and assign the two player nodes plus a
# TrainingSettings resource in the inspector.

# ─── Exports (assign in the editor) ──────────────────────────────────────────
@export var player_one_path: NodePath
@export var player_two_path: NodePath
@export var settings: TrainingSettings
@export var hitbox_visualizer_path: NodePath   # a HitboxVisualizer (Node2D) in the scene

# ─── Resolved player refs ─────────────────────────────────────────────────────
var player_one: CharacterBody2D
var player_two: CharacterBody2D

# ─── Owned components ─────────────────────────────────────────────────────────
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
	_wire_signals()


func _build_components() -> void:
	# DummyController
	dummy_controller = DummyController.new()
	dummy_controller.name = "DummyController"
	add_child(dummy_controller)
	dummy_controller.setup(player_two, settings)

	# ActionRecorder (records the dummy)
	action_recorder = ActionRecorder.new()
	action_recorder.name = "ActionRecorder"
	add_child(action_recorder)
	action_recorder.dummy = player_two
	action_recorder.input_buffer = player_two.get_node("InputBuffer")
	action_recorder.settings = settings
	dummy_controller.action_recorder = action_recorder

	# StateResetter
	state_resetter = StateResetter.new()
	state_resetter.name = "StateResetter"
	add_child(state_resetter)
	state_resetter.setup(player_one, player_two, settings)

	# FrameDataDisplay (P1 attacks, P2 defends)
	frame_data_display = FrameDataDisplay.new()
	frame_data_display.name = "FrameDataDisplay"
	add_child(frame_data_display)
	frame_data_display.setup(player_one, player_two, settings)

	# DamageDisplay (P1's combos)
	damage_display = DamageDisplay.new()
	damage_display.name = "DamageDisplay"
	add_child(damage_display)
	damage_display.setup(player_one.get_node("ComboManager"), settings)

	# InputDisplay (P1's inputs)
	input_display = InputDisplay.new()
	input_display.name = "InputDisplay"
	add_child(input_display)
	input_display.setup(player_one.get_node("InputBuffer"), settings)

	# GaugeController (both players)
	gauge_controller = GaugeController.new()
	gauge_controller.name = "GaugeController"
	add_child(gauge_controller)
	gauge_controller.setup(player_one, player_two, settings)

	# HitboxVisualizer (already in scene as a Node2D so it can draw)
	if hitbox_visualizer_path:
		hitbox_visualizer = get_node(hitbox_visualizer_path)
		var arr: Array[CharacterBody2D] = [player_one, player_two]
		hitbox_visualizer.setup(arr, settings)


func _wire_signals() -> void:
	# When P1's combo ends: reset dummy block string + trigger optional auto-reset
	var p1_combo: ComboManager = player_one.get_node("ComboManager")
	p1_combo.combo_ended.connect(state_resetter.on_combo_ended)
	p1_combo.combo_ended.connect(func(_c, _d): dummy_controller.reset_block_string())


# ─── Hotkeys ──────────────────────────────────────────────────────────────────
# Define these actions in the Input Map:
#   training_reset, training_record, training_playback, training_snapshot,
#   training_refill_health, training_refill_meter, training_toggle_hitboxes

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("training_reset"):
		state_resetter.reset_state()
		input_display.clear_history()

	elif event.is_action_pressed("training_snapshot"):
		state_resetter.take_snapshot()

	elif event.is_action_pressed("training_record"):
		_toggle_recording()

	elif event.is_action_pressed("training_playback"):
		_toggle_playback()

	elif event.is_action_pressed("training_refill_health"):
		gauge_controller.refill_all_health()

	elif event.is_action_pressed("training_refill_meter"):
		gauge_controller.refill_all_meter()

	elif event.is_action_pressed("training_toggle_hitboxes"):
		settings.show_hitboxes = not settings.show_hitboxes


func _toggle_recording() -> void:
	if action_recorder.is_recording():
		action_recorder.stop_recording()
		# After recording, switch the dummy into playback mode automatically
		settings.dummy_action = TrainingSettings.DummyAction.PLAYBACK
	else:
		# Switch dummy to a recordable (player-controlled) state and record slot 0
		settings.dummy_action = TrainingSettings.DummyAction.CPU
		action_recorder.start_recording(0)


func _toggle_playback() -> void:
	if action_recorder.is_playing():
		action_recorder.stop_playback()
		settings.dummy_action = TrainingSettings.DummyAction.STAND
	elif action_recorder.slot_has_data(0):
		settings.dummy_action = TrainingSettings.DummyAction.PLAYBACK
		action_recorder.start_playback(0)
