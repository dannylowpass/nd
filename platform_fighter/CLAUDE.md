# Platform Fighter — Claude Code handoff

A 2D platform fighter in **Godot 4.3+ (GDScript)** with Melee-style wave dashing and Dragon Ball FighterZ-style combos (auto-combos, chain cancels, damage scaling), plus a training mode.

## Current state — read this first

The GDScript was written in a chat session **without Godot available. None of it has been run or parsed.** There are no `.tscn` scenes, no `.tres` resources, no Input Map, and no floor to stand on. Treat the code as a strong first draft of the architecture, not working software.

- `player/` — the character: 8 components, a `State` base class plus 9 states, 3 Resource classes, and `player.gd` (root).
- `training/` — training mode: `training_mode.gd` (orchestrator), 8 components, and a `TrainingSettings` resource. See `training/README.md`.

## Your job, in order

1. **Install a Godot 4.3+ binary** so you can verify your work. Run `godot --headless --path . --import`, then `godot --headless --path . --check-only --script <file>` or a headless smoke-test scene. Don't claim anything works until Godot has parsed it.
2. **Fix the blocking bugs** (list below, P0 first).
3. **Build the scenes and data** (spec below): `player.tscn`, a stage with a floor, the training scene, an Input Map in `project.godot`, and at least a few moves as `.tres`.
4. **Add a training HUD.** The training components emit signals (`frame_data_updated`, `combo_stats_updated`, `history_updated`, gauge signals), but nothing draws them yet. Add a `CanvasLayer` with Labels and health/meter bars.
5. **Smoke test** headlessly: both players spawn, P1 walks, jumps and lands, a light attack hits P2, combo damage scales, and reset restores positions.
6. Commit in small steps with clear messages.

## Known bugs (found by reading the code)

### P0 — the game will not run

1. **`State.player` is never set.** `StateMachine._ready()` sets `child.state_machine` but not `child.player`. `Player._ready()` sets `state_machine.player` later. Every state calls `player.get_node(...)` on null and crashes. Fix: in `StateMachine.initialize()`, set `state.player = player` for every registered state.
2. **States run twice per frame.** `player.gd` calls `state_machine._physics_process()` and `_process()` by hand, but `StateMachine` is a `Node` and Godot already calls these. Remove the forwarding from `player.gd`.
3. **Physics runs several times per frame.** `player.gd` calls `movement_controller.physics_tick()`, and so do Idle, Walk, Jump, Fall, WaveDash, WaveLand, Hitstun and (airborne) Attack. That applies gravity and `move_and_slide()` 2–3 times. Pick one owner: either `player.gd` ticks once after the state updates velocity, or each state does. Recommended: states only set intent and velocity, and `player.gd` calls `physics_tick` once at the end of `_physics_process`. That needs explicit ordering, so call `state_machine.physics_update(delta)` from `player.gd` and disable StateMachine's own `_physics_process`. Either way, exactly one call per frame.
4. **Ground jumps never leave the ground.** `request_jump()` on the floor starts jump squat, but nothing calls `tick_jump_squat()`. JumpState then sees `is_on_floor()` and goes straight back to Idle. Add a `JumpSquatState`, or tick it in JumpState until it launches.
5. **Both players read the same keyboard.** `InputBuffer` polls global `Input` actions with no player index, so P2 copies every P1 input. Add `@export var player_index` and prefixed actions (`p1_light`, `p2_light`…), or device-filtered events.
6. **Hitboxes never turn on.** Nothing calls `HitboxManager.activate_hitbox()`. Drive it from `AttackState` by frame: activate `move.hitbox_path` on frame `startup_frames + 1`, deactivate after `active_frames`. AnimationPlayer method tracks are the alternative.

### P1 — wrong behaviour

7. **Combo scaling never reaches health.** `Hurtbox._apply_hitstun` deals the raw `hit_data.damage`. `ComboManager.register_hit` computes scaled damage but nothing applies it. Route damage through the attacker's scaling, e.g. pass a scale factor into `receive_hit`.
8. **Knockback ignores which side the attacker is on.** `Hurtbox` computes `kb_vec` with the direction sign, then calls `apply_knockback(hit_data, …)`, which uses the unsigned vector. Pass `kb_vec` through.
9. **Hit stop only freezes the attacker.** It should freeze both players (defender too).
10. **No one can block on purpose.** `Hurtbox.is_blocking` is only set by the training dummy and BlockstunState. Add a block/shield input or hold-back blocking.
11. **Chain cancel checks the wrong move.** `AttackState` calls `cancel.can_chain_cancel(_current_move)` instead of the next move. It passes only because both are lights.
12. **Wave dash input is never consumed.** `is_wave_dash_input()` keeps returning true for up to 8 frames after landing and can retrigger. Consume `dodge` once it's used. Also decide whether a grounded dodge+direction should wave dash at all; in Melee it's jump → airdodge diagonally into the ground.
13. **Input is polled on the render frame.** `InputBuffer` polls in `_process` but states read it in `_physics_process`, so frame counts drift with framerate. Poll in `_physics_process` for frame-exact buffers.
14. **Training playback does nothing.** `ActionRecorder.virtual_input` is written, but the dummy's `InputBuffer` never reads it. Give `InputBuffer` a pluggable source: live `Input`, or a recorder's virtual input.
15. **Dummy crouch does nothing.** `DummyController` sets `holding_crouch` meta and nothing reads it. There's no crouch state.
16. **Frame advantage is best case only.** `FrameDataDisplay` assumes the hit lands on the first active frame. Show a range, or the first-active-frame value labelled as such.

## Scene spec

`player/player.tscn` — root `CharacterBody2D` named `Player` with `player.gd`; export `character_stats`. Node names must match exactly; the code uses `get_node("Name")`.

```
Player (CharacterBody2D)            player.gd
├── CollisionShape2D                RectangleShape2D ~20×40
├── Sprite2D                        placeholder (a ColorRect is fine)
├── AnimationPlayer
├── StateMachine (Node)             components/state_machine.gd
│   ├── IdleState                   states/idle_state.gd
│   ├── WalkState                   states/walk_state.gd
│   ├── JumpState                   states/jump_state.gd
│   ├── FallState                   states/fall_state.gd
│   ├── WaveDashState               states/wave_dash_state.gd
│   ├── WaveLandState               states/wave_land_state.gd
│   ├── AttackState                 states/attack_state.gd
│   ├── HitstunState                states/hitstun_state.gd
│   └── BlockstunState              states/blockstun_state.gd
├── InputBuffer (Node)              components/input_buffer.gd
├── MovementController (Node)       components/movement_controller.gd
├── ComboManager (Node)             components/combo_manager.gd
├── CancelSystem (Node)             components/cancel_system.gd
├── HitboxManager (Node)            components/hitbox_manager.gd
│   ├── Hitbox_Light (Area2D)       + CollisionShape2D, offset in front of the player
│   ├── Hitbox_Medium (Area2D)
│   └── Hitbox_Heavy (Area2D)
├── Hurtbox (Area2D)                components/hurtbox.gd  + CollisionShape2D
└── GaugeManager (Node)             components/gauge_manager.gd
```

Hitboxes must flip with `MovementController.facing`. Set collision layers so hitboxes only detect the other player's hurtbox.

`scenes/training_stage.tscn` (set as the main scene):

```
TrainingStage (Node2D)
├── Floor (StaticBody2D + CollisionShape2D)   wide platform
├── Player1   (player.tscn, player_index 1)
├── Player2   (player.tscn, player_index 2, ~300px right of P1)
├── HitboxViz (Node2D)          training/components/hitbox_visualizer.gd
├── TrainingMode (Node)         training/training_mode.gd
│     player_one_path=../Player1  player_two_path=../Player2
│     hitbox_visualizer_path=../HitboxViz  settings=new TrainingSettings
├── HUD (CanvasLayer)           new: health/meter bars, combo, frame data, input history
└── Camera2D
```

## Data to create

- `player/resources/default_stats.tres` (CharacterStats). Its `move_list` needs at least `"light"`, `"medium"`, `"heavy"`, `"special"` and `"air_light"`.
- One `MoveData` + `HitData` `.tres` per move. Suggested light: 5 startup / 3 active / 10 recovery, cancel from frame 6, cancels into MEDIUM/HEAVY/SPECIAL on hit; HitData damage 40, hitstun 18, blockstun 12.
- Give `special` a LAUNCHER hit type so juggles can be tested.

## Input Map (`project.godot`)

Gameplay, per player (prefix `p1_` / `p2_` once bug 5 is fixed): `move_left`, `move_right`, `move_up`, `move_down`, `jump`, `light`, `medium`, `heavy`, `special`, `super`, `dodge`.
Suggested P1: WASD, Space jump, J/K/L light/medium/heavy, U special, I super, Shift dodge. P2: arrow keys and numpad.

Training: `training_reset` (R), `training_snapshot` (F5), `training_record` (F6), `training_playback` (F7), `training_refill_health` (H), `training_refill_meter` (M), `training_toggle_hitboxes` (V).

## Conventions

- Godot 4.3+ syntax, static typing where practical, tabs for indentation.
- Keep data in Resources (`CharacterStats`, `MoveData`, `HitData`, `TrainingSettings`). No frame data hard-coded in states.
- Physics runs at 60 ticks/s and frame data is counted in physics frames. Set `physics/common/physics_ticks_per_second=60`.
- Training mode must stay removable: nothing in `player/` may depend on `training/`.
