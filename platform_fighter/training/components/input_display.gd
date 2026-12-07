class_name InputDisplay
extends Node

## Scrolling input history for one player in numpad notation, relative to the
## character's facing (6 = forward). Sampled once per physics frame.

signal history_updated(entries: Array)

const MAX_ENTRIES: int = 16
const BUTTONS: Array[String] = ["light", "medium", "heavy", "special", "signature", "super", "jump", "dash", "dodge"]
const SYMBOL := {
	"light": "L", "medium": "M", "heavy": "H", "special": "S", "signature": "G",
	"super": "U", "jump": "J", "dash": "D", "dodge": "Dg",
}

var player: Player
var settings: TrainingSettings
var _history: Array = []
var _last_signature: String = ""


func setup(p_player: Player, p_settings: TrainingSettings) -> void:
	player = p_player
	settings = p_settings


func _physics_process(_delta: float) -> void:
	if not settings.show_input_display:
		return
	var ib := player.input_buffer
	var dir := ib.get_direction()
	dir.x *= player.movement_controller.facing
	var numpad := numpad_direction(dir)
	var buttons: Array[String] = []
	for b in BUTTONS:
		if ib.is_held(b):
			buttons.append(SYMBOL[b])
	var signature := "%d|%s" % [numpad, "+".join(buttons)]
	if signature == _last_signature and not _history.is_empty():
		_history[-1]["frames"] += 1
	else:
		_history.append({ "direction": numpad, "buttons": buttons, "frames": 1 })
		if _history.size() > MAX_ENTRIES:
			_history.pop_front()
		_last_signature = signature
	history_updated.emit(_history)


## 7 8 9 / 4 5 6 / 1 2 3, with x already made relative to facing.
static func numpad_direction(v: Vector2) -> int:
	var x: int = int(signf(v.x))
	var y: int = int(signf(v.y))
	return 5 + x - 3 * y


func clear_history() -> void:
	_history.clear()
	_last_signature = ""
	history_updated.emit(_history)


func get_history() -> Array:
	return _history
