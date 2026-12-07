class_name InputBuffer
extends Node

# ─── Constants ────────────────────────────────────────────────────────────────
const BUFFER_SIZE: int = 60          # frames of history kept
const DEFAULT_LENIENCY: int = 10     # default window for was_pressed_within()

# ─── Actions to track ─────────────────────────────────────────────────────────
const TRACKED_ACTIONS: Array[String] = [
	"move_left", "move_right", "move_up", "move_down",
	"jump", "light", "medium", "heavy", "special", "super", "dodge"
]

# ─── Internal ring buffer ─────────────────────────────────────────────────────
# Each entry: { frame: int, action: String, event: "press" | "release" | "hold" }
var _buffer: Array = []
var _current_frame: int = 0

# Cached hold state this frame
var _held: Dictionary = {}

# ─── Signals ──────────────────────────────────────────────────────────────────
signal action_pressed(action: String)
signal action_released(action: String)


func _ready() -> void:
	for action in TRACKED_ACTIONS:
		_held[action] = false


func _process(_delta: float) -> void:
	_current_frame += 1
	_poll_inputs()
	_trim_buffer()


func _poll_inputs() -> void:
	for action in TRACKED_ACTIONS:
		if Input.is_action_just_pressed(action):
			_push_event(action, "press")
			_held[action] = true
			action_pressed.emit(action)
		elif Input.is_action_just_released(action):
			_push_event(action, "release")
			_held[action] = false
			action_released.emit(action)
		elif Input.is_action_pressed(action):
			_push_event(action, "hold")


func _push_event(action: String, event: String) -> void:
	_buffer.append({ "frame": _current_frame, "action": action, "event": event })


func _trim_buffer() -> void:
	var cutoff: int = _current_frame - BUFFER_SIZE
	_buffer = _buffer.filter(func(e): return e.frame >= cutoff)


# ─── Public API ───────────────────────────────────────────────────────────────

## Returns true if action was pressed within the last `frames` frames
func was_pressed_within(action: String, frames: int = DEFAULT_LENIENCY) -> bool:
	var cutoff: int = _current_frame - frames
	for entry in _buffer:
		if entry.frame >= cutoff and entry.action == action and entry.event == "press":
			return true
	return false


## Returns true if action is currently held
func is_held(action: String) -> bool:
	return _held.get(action, false)


## Returns the most recent press frame for an action (-1 if not found)
func last_press_frame(action: String) -> int:
	for i in range(_buffer.size() - 1, -1, -1):
		var entry = _buffer[i]
		if entry.action == action and entry.event == "press":
			return entry.frame
	return -1


## Returns directional input as a Vector2 (-1/0/1 on each axis)
func get_direction() -> Vector2:
	var x: float = 0.0
	var y: float = 0.0
	if is_held("move_right"): x += 1.0
	if is_held("move_left"):  x -= 1.0
	if is_held("move_down"):  y += 1.0
	if is_held("move_up"):    y -= 1.0
	return Vector2(x, y)


## Consume a buffered press so it won't fire again (call after acting on it)
func consume(action: String) -> void:
	_buffer = _buffer.filter(func(e): return not (e.action == action and e.event == "press"))


## True if both dodge and a horizontal direction were pressed within `frames` of each other
func is_wave_dash_input(frames: int = 8) -> bool:
	var dodge_frame := last_press_frame("dodge")
	if dodge_frame < 0:
		return false
	var cutoff := dodge_frame - frames
	for entry in _buffer:
		if entry.frame >= cutoff and entry.frame <= dodge_frame + frames:
			if entry.action in ["move_left", "move_right"] and entry.event == "press":
				return true
	return false


## Direction of the wave dash (-1 left, 1 right, 0 ambiguous)
func get_wave_dash_direction() -> int:
	if was_pressed_within("move_right", 8): return 1
	if was_pressed_within("move_left", 8):  return -1
	return 0
