extends SceneTree

## Headless smoke test for the training stage. Drives the characters with
## scripted input and checks movement, the combo system and training tools.
##
##   godot --headless --path . --fixed-fps 60 --script res://tests/smoke_test.gd
##
## Exit code = number of failed checks.

var stage: Node
var p1: Player
var p2: Player
var tm: TrainingMode
var held: Dictionary = {}      # P1's scripted buttons
var held2: Dictionary = {}     # P2's scripted buttons (CONTROLLED tests)
var p1_hits: int = 0           # hits P1 has landed (from HitboxManager.hit_connected)
var failures: int = 0
var checks: int = 0


func _initialize() -> void:
	stage = (load("res://scenes/training_stage.tscn") as PackedScene).instantiate()
	root.add_child(stage)
	_run.call_deferred()


func _run() -> void:
	await frames(2)
	p1 = stage.get_node("Player1")
	p2 = stage.get_node("Player2")
	tm = stage.get_node("TrainingMode")
	p1.input_buffer.source = func(a: String) -> bool: return held.get(a, false)
	p1.hitbox_manager.hit_connected.connect(func(_h, _m, _t): p1_hits += 1)

	await test_spawn()
	await test_sprites()
	await test_walk_and_facing()
	await test_jumps()
	await test_airdash()
	await test_wavedash()
	await test_dash_meter()
	await test_hit_and_hitstop()
	await test_golden_sequence()
	await test_blocking()
	await test_lows_and_crouch_block()
	await test_hitstun_unblockable()
	await test_launcher_and_knockdown()
	await test_dodge()
	await test_walk_off_ledge()
	await test_record_playback()

	print("\nSMOKE TEST: %d/%d checks passed" % [checks - failures, checks])
	quit(failures)


# ─── Helpers ──────────────────────────────────────────────────────────────────

func frames(n: int) -> void:
	for i in n:
		await physics_frame


func check(cond: bool, what: String) -> void:
	checks += 1
	if cond:
		print("  ok   ", what)
	else:
		failures += 1
		print("  FAIL ", what, "   [p1 ", p1.state_machine.current_state_name(), " ", p1.global_position,
			" | p2 ", p2.state_machine.current_state_name(), " ", p2.global_position, "]")


## Hold `buttons` on P1 for `n` frames, then release them.
func tap(buttons: Array, n: int = 1) -> void:
	for b in buttons:
		held[b] = true
	await frames(n)
	for b in buttons:
		held[b] = false


func setup_round(p1_x: float = -160.0, p2_x: float = 160.0) -> void:
	held.clear()
	held2.clear()
	tm.settings.dummy_action = TrainingSettings.DummyAction.STAND
	tm.settings.block_mode = TrainingSettings.BlockMode.NONE
	await frames(1)
	p1.reset_to(Vector2(p1_x, 0), 1)
	p2.reset_to(Vector2(p2_x, 0), -1)
	for p in [p1, p2]:
		p.gauge_manager.refill_health()
		p.gauge_manager.set_dash_charges(3)
	await frames(3)


func wait_until(cond: Callable, max_frames: int) -> bool:
	for i in max_frames:
		if cond.call():
			return true
		await frames(1)
	return cond.call()


# ─── Tests ────────────────────────────────────────────────────────────────────

func test_spawn() -> void:
	print("spawn")
	check(p1.is_on_floor() and p2.is_on_floor(), "both characters stand on the floor")
	check(p1.state_machine.is_in_state("IdleState"), "P1 starts idle")
	check(p1.input_buffer.action_prefix == "p1_" and p2.input_buffer.action_prefix == "p2_",
		"each player reads their own input actions")


func test_sprites() -> void:
	print("sprites")
	var s1: SpriteAnimator = p1.get_node("Visual/Sprite")
	var s2: SpriteAnimator = p2.get_node("Visual/Sprite")
	check(s1.visible and s1.texture != null and s2.visible and s2.texture != null,
		"both characters draw the sprite art")
	check(not p1.get_node("Visual/Body").visible, "placeholder shapes are hidden when art exists")
	check(s1.material != s2.material and not s1.material.get_shader_parameter("swap")
		and s2.material.get_shader_parameter("swap"), "P2 alone uses the alternate palette")
	check(s1.current_pose == "idle", "standing still shows the idle pose")


func test_walk_and_facing() -> void:
	print("walk / facing")
	await setup_round()
	var x0 := p1.global_position.x
	await tap(["move_right"], 15)
	check(p1.global_position.x > x0 + 40.0, "walking right moves right (%.0f px)" % (p1.global_position.x - x0))
	await tap(["move_left"], 3)
	check(p1.movement_controller.facing == -1, "walking left turns P1 around (Smash-style facing)")


func test_jumps() -> void:
	print("jumps")
	await setup_round()
	var y0 := p1.global_position.y
	var top := y0
	held["jump"] = true
	for i in 40:
		await frames(1)
		top = minf(top, p1.global_position.y)
	held["jump"] = false
	var full := y0 - top
	check(full > 100.0, "full hop leaves the ground (%.0f px)" % full)
	check(await wait_until(func(): return p1.state_machine.is_in_state("IdleState"), 120), "lands back in Idle")

	top = y0
	await tap(["jump"], 1)
	for i in 40:
		await frames(1)
		top = minf(top, p1.global_position.y)
	var short := y0 - top
	check(short > 20.0 and short < full * 0.8, "short hop is lower than a full hop (%.0f px)" % short)
	await wait_until(func(): return p1.is_on_floor(), 120)

	held["jump"] = true
	await frames(12)
	held["jump"] = false
	await frames(2)
	var vy_before := p1.velocity.y
	await tap(["jump"], 1)
	await frames(1)
	check(p1.velocity.y < vy_before - 200.0, "double jump works in the air")


func test_airdash() -> void:
	print("airdash")
	await setup_round()
	held["jump"] = true
	await frames(10)
	held["jump"] = false
	await tap(["dash", "move_right"], 1)
	await frames(1)
	check(p1.state_machine.is_in_state("AirDashState"), "dash in the air starts an airdash")
	check(p1.get_node("Visual/Sprite").current_pose == "dash", "airdash shows the dash pose")
	var y := p1.global_position.y
	await frames(3)
	check(absf(p1.global_position.y - y) < 1.0 and p1.velocity.x > 500.0, "airdash is straight, fast and ignores gravity")
	check(p1.gauge_manager.dash_charges < 2.2, "airdash spent a dash charge")
	await tap(["dash", "move_right", "move_up"], 1)
	await frames(1)
	check(p1.state_machine.is_in_state("AirDashState") and p1.velocity.y < 0.0, "airdash chains into another airdash")


func test_wavedash() -> void:
	print("wavedash")
	await setup_round()
	await tap(["jump"], 1)
	await tap(["dash", "move_right", "move_down"], 1)
	var slid := await wait_until(func(): return p1.state_machine.is_in_state("WaveLandState"), 10)
	check(slid, "jump + down-forward dash = wavedash")
	check(p1.velocity.x > 250.0 and p1.is_on_floor(), "wavedash slides along the floor (%.0f px/s)" % p1.velocity.x)

	await setup_round()
	held["jump"] = true
	await frames(12)
	held["jump"] = false
	# Airdash down-left from low enough that it reaches the floor before it ends.
	await wait_until(func(): return p1.velocity.y > 0.0 and p1.global_position.y > -60.0, 60)
	await tap(["dash", "move_left", "move_down"], 1)
	check(await wait_until(func(): return p1.state_machine.is_in_state("WaveLandState"), 30),
		"airdash into the floor from a full jump also wavedashes")


func test_dash_meter() -> void:
	print("dash meter")
	await setup_round()
	for i in 3:
		await tap(["dash", "move_right"], 1)
		await frames(1)
	check(p1.gauge_manager.dash_charges < 1.0, "three dashes use all three charges")
	check(p1.state_machine.is_in_state("DashState"), "ground dashes chain into each other")
	await frames(8)
	await tap(["dash", "move_left"], 1)
	await frames(1)
	check(not p1.state_machine.is_in_state("DashState") or p1.movement_controller.facing == 1,
		"a fourth dash with no charges does nothing")
	await frames(60)
	check(p1.gauge_manager.dash_charges >= 1.0, "charges refill over time")


func test_hit_and_hitstop() -> void:
	print("hit / hit stop / frame data")
	await setup_round(100.0, 160.0)
	await tap(["light"], 1)
	var hit := await wait_until(func(): return p2.state_machine.is_in_state("HitstunState"), 15)
	check(hit, "5L hits P2")
	check(p1.hitstop_frames > 0 and p2.hitstop_frames > 0, "hit stop freezes both characters")
	check(p2.gauge_manager.current_health < p2.character_stats.max_health, "P2 lost health")
	check(p1.combo_manager.combo_count == 1, "combo counter is at 1")
	var fd := tm.frame_data_display.get_last_data()
	check(fd.get("name", "") == "5L" and fd.get("startup", 0) == 5, "frame data shows 5L, 5f startup")
	check(await wait_until(func(): return not p1.combo_manager.is_in_combo, 60),
		"combo ends when P2 leaves hitstun")


func test_golden_sequence() -> void:
	print("golden sequence L > M > H > S")
	await setup_round(100.0, 160.0)
	var raw := 0.0
	for b in ["light", "medium", "heavy", "special"]:
		var before := p1_hits
		await tap([b], 1)
		var landed := await wait_until(func(): return p1_hits > before, 40)
		check(landed, "%s connects as part of the combo" % b)
		if not landed:
			return
		raw += p1.current_move.hit_data.damage if p1.current_move else 0.0
	var dealt := p1.combo_manager.total_damage
	check(p1.combo_manager.combo_count == 4, "4-hit combo")
	check(dealt < raw and dealt > 0.0, "damage scaling applied (%.0f of %.0f raw)" % [dealt, raw])
	check(p1.combo_manager.hitstun_scale() < 1.0, "hitstun decays during the combo (next x%.2f)" % p1.combo_manager.hitstun_scale())


func test_blocking() -> void:
	print("blocking")
	await setup_round(100.0, 160.0)
	tm.settings.block_mode = TrainingSettings.BlockMode.ALL
	await frames(1)
	await tap(["light"], 1)
	check(await wait_until(func(): return p2.state_machine.is_in_state("BlockstunState"), 15), "dummy blocks 5L")
	check(p2.gauge_manager.current_health == p2.character_stats.max_health, "blocked hit does no damage")

	# Real hold-away blocking, not the training override. Start close: walking
	# back early enough simply moves out of 5L's range.
	await setup_round(110.0, 150.0)
	tm.settings.dummy_action = TrainingSettings.DummyAction.CONTROLLED
	await frames(2)
	p2.input_buffer.source = func(a: String) -> bool: return held2.get(a, false)
	await tap(["light"], 1)
	held2["move_right"] = true   # start holding away as the attack comes out
	await frames(1)
	check(await wait_until(func(): return p2.state_machine.is_in_state("BlockstunState"), 15), "holding away blocks")
	held2.clear()


func test_lows_and_crouch_block() -> void:
	print("lows")
	await setup_round(100.0, 160.0)
	tm.settings.block_mode = TrainingSettings.BlockMode.ALL
	await frames(1)
	await tap(["move_down", "light"], 1)
	check(await wait_until(func(): return p2.state_machine.is_in_state("HitstunState"), 15), "2L hits a standing blocker")

	await setup_round(100.0, 160.0)
	tm.settings.dummy_action = TrainingSettings.DummyAction.CROUCH
	tm.settings.block_mode = TrainingSettings.BlockMode.ALL
	await frames(3)
	await tap(["move_down", "light"], 1)
	check(await wait_until(func(): return p2.state_machine.is_in_state("BlockstunState"), 15), "crouch-blocking stops 2L")


func test_hitstun_unblockable() -> void:
	print("true combos")
	await setup_round(100.0, 160.0)
	tm.settings.block_mode = TrainingSettings.BlockMode.AFTER_FIRST_HIT
	await frames(1)
	var before := p1_hits
	await tap(["light"], 1)
	await wait_until(func(): return p1_hits == before + 1, 15)
	await tap(["medium"], 1)
	check(await wait_until(func(): return p1_hits == before + 2, 30),
		"a blocking dummy can't block while in hitstun")


func test_launcher_and_knockdown() -> void:
	print("launcher")
	await setup_round(130.0, 160.0)
	await tap(["move_down", "heavy"], 1)
	check(await wait_until(func(): return p2.global_position.y < -60.0, 40), "2H launches P2")
	await tap(["jump"], 2)
	check(await wait_until(func(): return p1.state_machine.is_in_state("JumpSquatState") \
		or p1.state_machine.is_in_state("AirState"), 10), "2H can be jump-cancelled on hit")
	check(await wait_until(func(): return p2.state_machine.is_in_state("KnockdownState"), 120),
		"P2 lands in a knockdown")

	# A down+heavy pressed for one frame and buffered through a cancel is still 2H.
	await setup_round(100.0, 160.0)
	await tap(["light"], 1)
	await wait_until(func(): return p1.cancel_system.hit_landed, 15)
	await tap(["move_down", "heavy"], 1)
	await wait_until(func(): return p1.current_move != null and p1.current_move.move_name != "5L", 30)
	check(p1.current_move != null and p1.current_move.move_name == "2H",
		"buffered down+heavy resolves to 2H even after down is released")


func test_dodge() -> void:
	print("dodge")
	await setup_round(100.0, 160.0)
	tm.settings.dummy_action = TrainingSettings.DummyAction.CONTROLLED
	await frames(2)
	p2.input_buffer.source = func(a: String) -> bool: return held2.get(a, false)
	held2["dodge"] = true
	held["light"] = true
	await frames(1)
	held2["dodge"] = false
	held["light"] = false
	check(await wait_until(func(): return p1.state_machine.is_in_state("KnockdownState"), 20),
		"a dodged attack knocks the attacker down")
	check(p2.gauge_manager.current_health == p2.character_stats.max_health, "the dodger takes no damage")
	held2.clear()


func test_walk_off_ledge() -> void:
	print("ledge")
	await setup_round(1470.0, 160.0)
	await tap(["move_right"], 20)
	check(p1.state_machine.is_in_state("AirState") and not p1.is_on_floor(), "walking off the ledge falls")
	check(await wait_until(func(): return p1.global_position.y < 10.0 and p1.global_position.x < 0.0, 200),
		"falling off resets the training room")


func test_record_playback() -> void:
	print("record / playback")
	await setup_round()
	tm.toggle_recording()
	await frames(2)
	var p1x := p1.global_position.x
	var p2x := p2.global_position.x
	Input.action_press("p1_move_right")
	await frames(20)
	Input.action_release("p1_move_right")
	check(p2.global_position.x > p2x + 40.0, "while recording, P1's controls drive P2")
	check(absf(p1.global_position.x - p1x) < 1.0, "while recording, P1 stands still")
	tm.toggle_recording()
	p2.reset_to(Vector2(160, 0), -1)
	p2x = p2.global_position.x
	await frames(25)
	check(p2.global_position.x > p2x + 40.0, "playback repeats the recording")
	tm.toggle_playback()
