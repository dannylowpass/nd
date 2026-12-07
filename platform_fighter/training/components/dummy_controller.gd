class_name DummyController
extends Node

# Drives the dummy (P2) character. Suppresses real input and injects
# behavior based on TrainingSettings. Works by writing to a virtual input
# dictionary that the dummy's components read instead of the InputBuffer.

# ─── Node refs (set by TrainingMode) ─────────────────────────────────────────
var dummy: CharacterBody2D
var settings: TrainingSettings
var state_machine: StateMachine
var hurtbox: Hurtbox
var action_recorder: ActionRecorder   # set when in PLAYBACK mode

# ─── State ────────────────────────────────────────────────────────────────────
var _has_been_hit_this_string: bool = false
var _block_decision: bool = false   # cached per-string for RANDOM mode
var _random := RandomNumberGenerator.new()


func _ready() -> void:
	_random.randomize()


func setup(p_dummy: CharacterBody2D, p_settings: TrainingSettings) -> void:
	dummy = p_dummy
	settings = p_settings
	state_machine = dummy.get_node("StateMachine")
	hurtbox = dummy.get_node("Hurtbox")
	# Listen for hits so AUTO_AFTER_FIRST_HIT works
	if hurtbox and not hurtbox.hit_received.is_connected(_on_dummy_hit):
		hurtbox.hit_received.connect(_on_dummy_hit)


func _physics_process(_delta: float) -> void:
	if dummy == null or settings == null:
		return
	_apply_block_state()
	_apply_action()


# ─── Blocking ─────────────────────────────────────────────────────────────────

func _apply_block_state() -> void:
	if hurtbox == null:
		return
	hurtbox.is_blocking = _should_block()


func _should_block() -> bool:
	match settings.block_mode:
		TrainingSettings.BlockMode.ALL:
			return true
		TrainingSettings.BlockMode.NONE:
			return false
		TrainingSettings.BlockMode.AUTO_AFTER_FIRST_HIT:
			return _has_been_hit_this_string
		TrainingSettings.BlockMode.RANDOM:
			return _block_decision
		_:
			return false


func _on_dummy_hit(_hit_data: HitData, _attacker: Node) -> void:
	_has_been_hit_this_string = true


## Call when the combo/string ends (wired from ComboManager.combo_ended)
func reset_block_string() -> void:
	_has_been_hit_this_string = false
	_block_decision = _random.randf() < settings.random_block_chance


# ─── Actions ──────────────────────────────────────────────────────────────────

func _apply_action() -> void:
	match settings.dummy_action:
		TrainingSettings.DummyAction.STAND:
			_do_stand()
		TrainingSettings.DummyAction.CROUCH:
			_do_crouch()
		TrainingSettings.DummyAction.JUMP:
			_do_jump_loop()
		TrainingSettings.DummyAction.CPU:
			_do_cpu()
		TrainingSettings.DummyAction.PLAYBACK:
			_do_playback()


func _do_stand() -> void:
	# Only override when not in hitstun/blockstun — let reactions play out
	if state_machine.is_stunned():
		return
	if not state_machine.is_in_state("IdleState"):
		state_machine.transition_to("IdleState")


func _do_crouch() -> void:
	settings.dummy_crouches = true
	if state_machine.is_stunned():
		return
	# Crouch is represented as holding down — handled by movement reading this flag
	dummy.set_meta("holding_crouch", true)


func _do_jump_loop() -> void:
	if state_machine.is_stunned():
		return
	if dummy.is_on_floor() and state_machine.is_in_state("IdleState"):
		var movement: MovementController = dummy.get_node("MovementController")
		movement.request_jump()
		state_machine.transition_to("JumpState")


func _do_cpu() -> void:
	# Hook point for AI. Minimal placeholder: block when attacked, else idle.
	if state_machine.is_stunned():
		return
	hurtbox.is_blocking = _has_been_hit_this_string


func _do_playback() -> void:
	if action_recorder:
		action_recorder.tick_playback()
