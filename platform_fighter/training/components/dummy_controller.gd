class_name DummyController
extends Node

## Drives P2 by swapping its InputBuffer source to match the selected dummy
## action, and handles the block settings via Hurtbox.force_block. It never
## forces states, so hitstun, juggles and knockdowns play out normally.

var dummy: Player
var player_one: Player
var settings: TrainingSettings
var action_recorder: ActionRecorder

## While recording, P1's device drives the dummy and P1 stands still.
var recording: bool = false

var _applied_key: String = ""
var _hit_this_string: bool = false
var _random_block: bool = false
var _random := RandomNumberGenerator.new()


func setup(p_dummy: Player, p_one: Player, p_settings: TrainingSettings) -> void:
	dummy = p_dummy
	player_one = p_one
	settings = p_settings
	_random.randomize()
	dummy.hurtbox.hit_received.connect(func(_hd, _a): _hit_this_string = true)


func _physics_process(_delta: float) -> void:
	if dummy == null:
		return
	_apply_source()
	dummy.hurtbox.force_block = _should_block()


## Input sources are only swapped when the mode changes, so anything else that
## drives a character (tests, netcode) isn't overwritten every frame.
func _apply_source() -> void:
	var key := "%s|%s" % [recording, settings.dummy_action]
	if settings.dummy_action == TrainingSettings.DummyAction.PLAYBACK and not recording:
		action_recorder.tick_playback()
	if key == _applied_key:
		return
	var was_recording := _applied_key.begins_with("true")
	_applied_key = key
	if recording:
		var p1_buf := player_one.input_buffer
		dummy.input_buffer.source = func(a: String) -> bool: return p1_buf.read_live(a)
		player_one.input_buffer.source = func(_a: String) -> bool: return false
		return
	if was_recording:
		player_one.input_buffer.source = Callable()
	match settings.dummy_action:
		TrainingSettings.DummyAction.STAND:
			dummy.input_buffer.source = func(_a: String) -> bool: return false
		TrainingSettings.DummyAction.CROUCH:
			dummy.input_buffer.source = func(a: String) -> bool: return a == "move_down"
		TrainingSettings.DummyAction.JUMP:
			var interval: int = maxi(settings.dummy_jump_interval_frames, 2)
			dummy.input_buffer.source = func(a: String) -> bool:
				return a == "jump" and Engine.get_physics_frames() % interval < 2
		TrainingSettings.DummyAction.CONTROLLED:
			dummy.input_buffer.source = Callable()
		TrainingSettings.DummyAction.PLAYBACK:
			var rec := action_recorder
			dummy.input_buffer.source = func(a: String) -> bool: return rec.virtual_input.get(a, false)


func _should_block() -> bool:
	match settings.block_mode:
		TrainingSettings.BlockMode.ALL:
			return true
		TrainingSettings.BlockMode.AFTER_FIRST_HIT:
			return _hit_this_string
		TrainingSettings.BlockMode.RANDOM:
			return _random_block
	return false


## Called when P1's combo ends.
func reset_block_string() -> void:
	_hit_this_string = false
	_random_block = _random.randf() < settings.random_block_chance
