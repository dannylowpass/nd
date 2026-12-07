# Training Mode

A modular training-mode layer for the platform fighter. Sits on top of the
existing `player/` components. `TrainingMode` is the only node you place in the
scene by hand (plus a `HitboxVisualizer` Node2D so it has a canvas to draw on);
it instantiates and wires the other eight components at runtime.

## Components

| Component | File | Responsibility |
|---|---|---|
| **TrainingMode** | `training_mode.gd` | Root orchestrator. Builds components, wires signals, routes hotkeys. |
| **DummyController** | `components/dummy_controller.gd` | Drives P2: stand / crouch / jump / CPU / playback, and block modes. |
| **ActionRecorder** | `components/action_recorder.gd` | Records P2 inputs to a slot, replays on a loop. 3 slots. |
| **StateResetter** | `components/state_resetter.gd` | Snapshots & restores position/health/meter. Optional auto-reset. |
| **FrameDataDisplay** | `components/frame_data_display.gd` | Reports startup/active/recovery + on-hit / on-block advantage. |
| **HitboxVisualizer** | `components/hitbox_visualizer.gd` | Draws hitboxes (red) and hurtboxes (green) overlays. |
| **DamageDisplay** | `components/damage_display.gd` | Live combo damage + hit count, session max, persists after combo. |
| **InputDisplay** | `components/input_display.gd` | Scrolling input history in numpad notation. |
| **GaugeController** | `components/gauge_controller.gd` | Infinite meter/health, idle health refill. |
| **TrainingSettings** | `resources/training_settings.gd` | Resource holding every toggle. Assign one in the inspector. |

## Setup

1. Build a scene with your two player instances and a `Node2D` with
   `hitbox_visualizer.gd` attached.
2. Add a `Node` with `training_mode.gd` attached as the scene root (or a child).
3. In the inspector, assign `player_one_path`, `player_two_path`,
   `hitbox_visualizer_path`, and a `TrainingSettings` resource.
4. Add the Input Map actions listed below.

## Required Input Map actions

Gameplay (read by `InputBuffer`):
`move_left`, `move_right`, `move_up`, `move_down`, `jump`, `light`, `medium`,
`heavy`, `special`, `super`, `dodge`

Training hotkeys (read by `TrainingMode`):
`training_reset`, `training_snapshot`, `training_record`, `training_playback`,
`training_refill_health`, `training_refill_meter`, `training_toggle_hitboxes`

## Integration contract

Two pieces of data are passed between systems via node metadata rather than
hard references, to keep the training layer decoupled from your state code.
Your gameplay code must set these:

- **`current_move`** — `AttackState` should call
  `player.set_meta("current_move", move_data)` when a move starts and
  `player.remove_meta("current_move")` (or set null) when it ends.
  `FrameDataDisplay` reads this.
- **`holding_crouch`** — `DummyController` sets this on the dummy in CROUCH
  mode; your `MovementController`/crouch logic should read
  `dummy.get_meta("holding_crouch", false)`.

Everything else is wired through real signals and typed method calls
(`ComboManager.combo_ended`, `Hurtbox.hit_received`, `GaugeManager.set_meter`,
etc.), which are verified to exist in the current `player/` components.

## Note on the dummy's input source

`ActionRecorder` captures live `Input.is_action_pressed(...)`, so recording
captures whichever device is driving P2. During playback it writes to
`virtual_input`; for a full integration your dummy's `InputBuffer` (or movement
code) should read `action_recorder.virtual_input` instead of the global `Input`
singleton while `dummy_action == PLAYBACK`. That swap is the one wiring step
left to you, since it depends on how you want P2 to normally receive input.
