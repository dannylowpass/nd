class_name InputBuffer
extends Node

## Per-player input, sampled once per physics tick by Player.
##
## Where the input comes from is pluggable: by default it reads this player's
## Input Map actions (prefix "p1_", "p2_"). Set `source` to any
## Callable(action: String) -> bool to drive the character from something else
## (a training dummy, a replay, an AI, rollback netcode).

const ACTIONS: Array[String] = [
	"move_left", "move_right", "move_up", "move_down",
	"jump", "light", "medium", "heavy", "special", "signature", "super",
	"dash", "dodge",
]
const DEFAULT_BUFFER: int = 5          ## frames a press stays usable
const NEVER: int = -1000000

var action_prefix: String = "p1_"
var source: Callable = Callable()      ## empty = live device input

## Advances every tick except during hit stop, so a press made during the
## freeze is still fresh when the freeze ends. Buffer windows use this clock.
var frame: int = 0

var _held: Dictionary = {}
var _just: Dictionary = {}
var _press_frame: Dictionary = {}
var _prev_press_frame: Dictionary = {}
var _press_dir: Dictionary = {}        ## stick direction when each button was pressed


func _ready() -> void:
	clear()


## Called by Player at the start of every physics tick, including during hit
## stop (frozen = true) so presses made in the freeze are still recorded.
func tick(frozen: bool = false) -> void:
	if not frozen:
		frame += 1
	var pressed_now: Array[String] = []
	for a in ACTIONS:
		var down: bool = _read(a)
		var pressed: bool = down and not _held[a]
		if pressed:
			_prev_press_frame[a] = _press_frame[a]
			_press_frame[a] = frame
			pressed_now.append(a)
		# A press during hit stop counts as "just pressed" on the first frame after it.
		_just[a] = pressed or (_just[a] and frozen)
		_held[a] = down
	var dir := get_direction()
	for a in pressed_now:
		_press_dir[a] = dir


func _read(action: String) -> bool:
	if source.is_valid():
		return source.call(action)
	return read_live(action)


## This player's physical device, ignoring `source`.
func read_live(action: String) -> bool:
	return Input.is_action_pressed(action_prefix + action)


# ─── Queries ──────────────────────────────────────────────────────────────────

func is_held(action: String) -> bool:
	return _held.get(action, false)


func was_pressed_within(action: String, frames: int = DEFAULT_BUFFER) -> bool:
	return frame - int(_press_frame.get(action, NEVER)) < frames


func just_pressed(action: String) -> bool:
	return _just.get(action, false)


## Pressed this frame, and also pressed within `window` frames before that.
func double_tapped(action: String, window: int = 12) -> bool:
	return just_pressed(action) and frame - int(_prev_press_frame[action]) <= window


## The stick direction at the moment `action` was last pressed. Moves resolve
## from this, so a buffered down+heavy is still 2H a few frames later.
func press_direction(action: String) -> Vector2:
	return _press_dir.get(action, Vector2.ZERO)


func press_frame(action: String) -> int:
	return _press_frame.get(action, NEVER)


## Use up a buffered press so it can't trigger a second action.
func consume(action: String) -> void:
	_press_frame[action] = NEVER
	_just[action] = false


func clear() -> void:
	for a in ACTIONS:
		_held[a] = false
		_just[a] = false
		_press_frame[a] = NEVER
		_prev_press_frame[a] = NEVER
		_press_dir[a] = Vector2.ZERO


## Screen-space direction: x -1/0/1, y -1 (up) / 0 / 1 (down).
func get_direction() -> Vector2:
	var x: float = 0.0
	var y: float = 0.0
	if _held["move_right"]: x += 1.0
	if _held["move_left"]: x -= 1.0
	if _held["move_down"]: y += 1.0
	if _held["move_up"]: y -= 1.0
	return Vector2(x, y)


## Snapshot of held buttons this frame (for the recorder and input display).
func held_state() -> Dictionary:
	return _held.duplicate()
