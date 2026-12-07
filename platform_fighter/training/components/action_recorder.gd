class_name ActionRecorder
extends Node

## Records the dummy's held buttons each physics frame into a slot and plays
## them back through `virtual_input`, which DummyController feeds into the
## dummy's InputBuffer.

signal recording_started(slot: int)
signal recording_stopped(slot: int, frame_count: int)
signal playback_started(slot: int)
signal playback_stopped(slot: int)

const MAX_SLOTS: int = 3

var dummy: Player
var settings: TrainingSettings

var virtual_input: Dictionary = {}
var _slots: Dictionary = {}
var _is_recording: bool = false
var _is_playing: bool = false
var _active_slot: int = 0
var _record_buffer: Array = []
var _playback_index: int = 0
var _loop_wait: int = 0


func _ready() -> void:
	for i in MAX_SLOTS:
		_slots[i] = []


func start_recording(slot: int) -> void:
	if slot < 0 or slot >= MAX_SLOTS:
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
	if _is_recording and dummy:
		_record_buffer.append(dummy.input_buffer.held_state())


func start_playback(slot: int) -> void:
	if not slot_has_data(slot):
		return
	_active_slot = slot
	_playback_index = 0
	_loop_wait = 0
	_is_playing = true
	_is_recording = false
	playback_started.emit(slot)


func stop_playback() -> void:
	if not _is_playing:
		return
	_is_playing = false
	virtual_input.clear()
	playback_stopped.emit(_active_slot)


## Called by DummyController once per physics frame in PLAYBACK mode.
func tick_playback() -> void:
	if not _is_playing:
		return
	var rec: Array = _slots[_active_slot]
	if _playback_index >= rec.size():
		virtual_input.clear()
		if not settings.playback_loop:
			stop_playback()
			return
		_loop_wait += 1
		if _loop_wait >= settings.playback_loop_delay_frames:
			_playback_index = 0
			_loop_wait = 0
		return
	virtual_input = rec[_playback_index]
	_playback_index += 1


func is_recording() -> bool:
	return _is_recording


func is_playing() -> bool:
	return _is_playing


func slot_has_data(slot: int) -> bool:
	return slot >= 0 and slot < MAX_SLOTS and not _slots[slot].is_empty()


func get_slot_length(slot: int) -> int:
	return _slots[slot].size() if slot >= 0 and slot < MAX_SLOTS else 0
