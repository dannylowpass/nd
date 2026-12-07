class_name ActionRecorder
extends Node

# Records a sequence of inputs (per physics frame) into a slot, then replays
# them by injecting into the dummy's virtual input each frame. Supports
# multiple slots and looping playback.

# ─── Signals ──────────────────────────────────────────────────────────────────
signal recording_started(slot: int)
signal recording_stopped(slot: int, frame_count: int)
signal playback_started(slot: int)
signal playback_stopped(slot: int)

# ─── Config ───────────────────────────────────────────────────────────────────
const MAX_SLOTS: int = 3

# ─── Node refs ────────────────────────────────────────────────────────────────
var dummy: CharacterBody2D
var input_buffer: InputBuffer    # the dummy's own input buffer (source while recording)
var settings: TrainingSettings

# ─── State ────────────────────────────────────────────────────────────────────
# A recording is an Array of frames; each frame is a Dictionary of
# action_name -> bool (held this frame).
var _slots: Dictionary = {}      # slot_index -> Array[Dictionary]

var _is_recording: bool = false
var _is_playing: bool = false
var _active_slot: int = 0
var _record_buffer: Array = []
var _playback_index: int = 0
var _loop_delay_timer: float = 0.0

# Actions we capture
const CAPTURED_ACTIONS: Array[String] = [
	"move_left", "move_right", "move_up", "move_down",
	"jump", "light", "medium", "heavy", "special", "super", "dodge"
]

# Virtual input the dummy reads during playback: action -> bool
var virtual_input: Dictionary = {}


func _ready() -> void:
	for i in range(MAX_SLOTS):
		_slots[i] = []
	for action in CAPTURED_ACTIONS:
		virtual_input[action] = false


# ─── Recording ────────────────────────────────────────────────────────────────

func start_recording(slot: int) -> void:
	if slot < 0 or slot >= MAX_SLOTS:
		push_error("ActionRecorder: invalid slot %d" % slot)
		return
	_active_slot = slot
	_record_buffer = []
	_is_recording = true
	_is_playing = false
	recording_started.emit(slot)


func stop_recording() -> void:
	if not _is_recording:
		return
	_is_recording = false
	_slots[_active_slot] = _record_buffer.duplicate(true)
	recording_stopped.emit(_active_slot, _record_buffer.size())


func _physics_process(_delta: float) -> void:
	if _is_recording:
		_capture_frame()


func _capture_frame() -> void:
	var frame: Dictionary = {}
	for action in CAPTURED_ACTIONS:
		frame[action] = Input.is_action_pressed(action)
	_record_buffer.append(frame)


# ─── Playback ─────────────────────────────────────────────────────────────────

func start_playback(slot: int) -> void:
	if slot < 0 or slot >= MAX_SLOTS:
		return
	if _slots[slot].is_empty():
		push_warning("ActionRecorder: slot %d is empty, nothing to play." % slot)
		return
	_active_slot = slot
	_playback_index = 0
	_is_playing = true
	_is_recording = false
	_loop_delay_timer = 0.0
	playback_started.emit(slot)


func stop_playback() -> void:
	if not _is_playing:
		return
	_is_playing = false
	_clear_virtual_input()
	playback_stopped.emit(_active_slot)


## Called by DummyController each physics frame when in PLAYBACK mode.
func tick_playback() -> void:
	if not _is_playing:
		return

	var recording: Array = _slots[_active_slot]
	if recording.is_empty():
		stop_playback()
		return

	# Handle inter-loop delay
	if _playback_index >= recording.size():
		if settings.playback_loop:
			_loop_delay_timer += get_physics_process_delta_time()
			_clear_virtual_input()
			if _loop_delay_timer >= settings.playback_loop_delay:
				_playback_index = 0
				_loop_delay_timer = 0.0
			return
		else:
			stop_playback()
			return

	# Apply this frame's recorded input to the virtual input
	var frame: Dictionary = recording[_playback_index]
	for action in CAPTURED_ACTIONS:
		virtual_input[action] = frame.get(action, false)
	_playback_index += 1


func _clear_virtual_input() -> void:
	for action in CAPTURED_ACTIONS:
		virtual_input[action] = false


# ─── Queries ─────────────────────────────────────────────────────────────────

func is_recording() -> bool:
	return _is_recording

func is_playing() -> bool:
	return _is_playing

func slot_has_data(slot: int) -> bool:
	return slot >= 0 and slot < MAX_SLOTS and not _slots[slot].is_empty()

func get_slot_length(slot: int) -> int:
	if slot < 0 or slot >= MAX_SLOTS:
		return 0
	return _slots[slot].size()

func clear_slot(slot: int) -> void:
	if slot >= 0 and slot < MAX_SLOTS:
		_slots[slot] = []
