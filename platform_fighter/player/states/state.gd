class_name State
extends Node

## Base class for character states. States read input and set velocity and
## intent; they never call move_and_slide() (MovementController does that once
## per frame).

var state_machine: StateMachine
var player: Player

## Attack buttons in priority order when several are buffered at once.
const ATTACK_BUTTONS: Array[String] = ["super", "signature", "special", "heavy", "medium", "light"]
const BUTTON_LETTER: Dictionary = {
	"light": "L", "medium": "M", "heavy": "H",
	"special": "S", "signature": "G", "super": "U",
}


func enter(_msg: Dictionary = {}) -> void:
	pass


func physics_update(_delta: float) -> void:
	pass


func exit() -> void:
	pass


# ─── Shortcuts ────────────────────────────────────────────────────────────────

func input() -> InputBuffer:
	return player.input_buffer


func movement() -> MovementController:
	return player.movement_controller


func stats() -> CharacterStats:
	return player.character_stats


# ─── Move lookup ──────────────────────────────────────────────────────────────

## Picks the move for a button from the direction held when it was pressed:
## "2X" when holding down (falls back to "5X"), "j.X" in the air. See DESIGN.md for the notation.
func resolve_move(button: String, grounded: bool) -> MoveData:
	var letter: String = BUTTON_LETTER.get(button, "")
	var moves: Dictionary = stats().move_list
	if not grounded:
		return moves.get("j." + letter)
	if input().press_direction(button).y > 0.0 and moves.has("2" + letter):
		return moves["2" + letter]
	return moves.get("5" + letter)


## The first buffered attack button that maps to a usable move, or null.
## Returns [button, move].
func find_buffered_attack(grounded: bool) -> Array:
	for b in ATTACK_BUTTONS:
		if not input().was_pressed_within(b):
			continue
		var m := resolve_move(b, grounded)
		if m == null:
			continue
		if grounded and not m.usable_on_ground:
			continue
		if not grounded and not m.usable_in_air:
			continue
		return [b, m]
	return []


func start_attack(button: String, move: MoveData) -> bool:
	if move.meter_cost > 0.0 and not player.gauge_manager.spend_meter(move.meter_cost):
		return false
	input().consume(button)
	state_machine.transition_to("AttackState", { "move": move })
	return true


# ─── Common actions (each returns true if it changed state) ───────────────────

func try_attack(grounded: bool) -> bool:
	var found := find_buffered_attack(grounded)
	if found.is_empty():
		return false
	return start_attack(found[0], found[1])


func try_jump() -> bool:
	if not input().was_pressed_within("jump"):
		return false
	input().consume("jump")
	state_machine.transition_to("JumpSquatState")
	return true


func try_air_jump() -> bool:
	if not input().was_pressed_within("jump") or movement().air_jumps_left <= 0:
		return false
	input().consume("jump")
	movement().air_jumps_left -= 1
	movement().jump(stats().double_jump_force)
	var dir := input().get_direction()
	player.velocity.x = dir.x * stats().air_speed
	movement().face(dir.x)
	return true


func try_dodge() -> bool:
	if not input().was_pressed_within("dodge"):
		return false
	input().consume("dodge")
	state_machine.transition_to("DodgeState")
	return true


## Dash is aimed with the stick. Ground + horizontal/neutral = ground dash.
## Ground + up = airdash takeoff. Ground + down-diagonal = instant wavedash.
## Air = airdash in any of 8 directions. Neutral = forward.
func try_dash(grounded: bool) -> bool:
	if not input().was_pressed_within("dash") or not player.gauge_manager.can_dash():
		return false
	input().consume("dash")
	player.gauge_manager.spend_dash()
	var dir := input().get_direction()
	if grounded:
		var to_air := dir.y < 0.0 or (dir.y > 0.0 and dir.x != 0.0)
		if not to_air:
			var dx: float = dir.x if dir.x != 0.0 else float(movement().facing)
			state_machine.transition_to("DashState", { "dir": dx })
			return true
	if dir == Vector2.ZERO:
		dir = Vector2(movement().facing, 0.0)
	state_machine.transition_to("AirDashState", { "dir": dir.normalized() })
	return true


## On a one-way platform: double-tap down to drop through.
func try_drop_through() -> bool:
	if not input().double_tapped("move_down") or not movement().is_on_platform():
		return false
	movement().drop_through()
	state_machine.transition_to("AirState")
	return true


## Standard grounded options, in priority order.
func try_ground_actions() -> bool:
	return try_dodge() or try_dash(true) or try_jump() or try_attack(true)


## Standard airborne options, in priority order.
func try_air_actions() -> bool:
	return try_dodge() or try_dash(false) or try_attack(false) or try_air_jump()
