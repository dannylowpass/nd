class_name InputDisplay
extends Node

# Maintains a scrolling history of inputs for on-screen display, using numpad
# notation for directions (1-9) plus button labels. Reads from the player's
# InputBuffer each frame and collapses repeated identical entries into a held
# count.

# ─── Signals ──────────────────────────────────────────────────────────────────
signal history_updated(entries: Array)

# ─── Config ───────────────────────────────────────────────────────────────────
const MAX_ENTRIES: int = 20

# ─── Node refs (set by TrainingMode) ─────────────────────────────────────────
var input_buffer: InputBuffer
var settings: TrainingSettings

# ─── State ────────────────────────────────────────────────────────────────────
# Each entry: { direction: int (1-9), buttons: Array[String], hold_frames: int }
var _history: Array = []
var _last_signature: String = ""


func setup(p_input_buffer: InputBuffer, p_settings: TrainingSettings) -> void:
	input_buffer = p_input_buffer
	settings = p_settings


func _process(_delta: float) -> void:
	if not settings.show_input_display:
		return
	_sample()


func _sample() -> void:
	var dir: int = _numpad_direction(input_buffer.get_direction())
	var buttons: Array[String] = []
	for b in ["light", "medium", "heavy", "special", "super", "jump", "dodge"]:
		if input_buffer.is_held(b):
			buttons.append(_button_symbol(b))

	var signature: String = "%d|%s" % [dir, ",".join(buttons)]

	if signature == _last_signature and not _history.is_empty():
		# Same input still held — increment hold counter
		_history[-1]["hold_frames"] += 1
	else:
		_history.append({
			"direction": dir,
			"buttons": buttons,
			"hold_frames": 1,
		})
		if _history.size() > MAX_ENTRIES:
			_history.pop_front()
		_last_signature = signature

	history_updated.emit(_history)


# ─── Notation helpers ─────────────────────────────────────────────────────────

## Convert a direction vector into fighting-game numpad notation:
##   7 8 9
##   4 5 6
##   1 2 3
## (5 = neutral). Note: y is screen-space (down = +1), so we invert.
func _numpad_direction(v: Vector2) -> int:
	var x: int = int(sign(v.x))
	var y: int = int(sign(v.y))   # down = +1 on screen
	# Map to numpad: up is high numbers
	if x == 0 and y == 0: return 5
	if x == 0 and y < 0:  return 8   # up
	if x == 0 and y > 0:  return 2   # down
	if x < 0 and y == 0:  return 4   # left
	if x > 0 and y == 0:  return 6   # right
	if x < 0 and y < 0:   return 7   # up-left
	if x > 0 and y < 0:   return 9   # up-right
	if x < 0 and y > 0:   return 1   # down-left
	if x > 0 and y > 0:   return 3   # down-right
	return 5


func _button_symbol(action: String) -> String:
	match action:
		"light":   return "L"
		"medium":  return "M"
		"heavy":   return "H"
		"special": return "S"
		"super":   return "U"
		"jump":    return "J"
		"dodge":   return "D"
		_:         return "?"


func clear_history() -> void:
	_history.clear()
	_last_signature = ""
	history_updated.emit(_history)


func get_history() -> Array:
	return _history
