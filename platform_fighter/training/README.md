# Training mode

A removable layer over `player/`. Nothing in `player/` depends on it. `TrainingMode` builds and wires the components at runtime. The training stage scene places three things by hand: `TrainingMode`, a `HitboxVisualizer` (`Node2D`) and the `TrainingHUD` (`CanvasLayer`).

| Component | Responsibility |
|---|---|
| `training_mode.gd` | Builds the components, routes the hotkeys, and handles record/playback toggles. |
| `components/dummy_controller.gd` | Sets P2's `InputBuffer.source` for each dummy mode (stand, crouch, jump, controlled, playback). While recording, P1's device drives P2. Sets `Hurtbox.force_block` for the block modes. |
| `components/action_recorder.gd` | Records P2's held buttons per frame and plays them back, looping, via `virtual_input`. |
| `components/state_resetter.gd` | Snapshot and restore. Auto-reset after a dropped combo (optional). Resets when anyone falls off. |
| `components/frame_data_display.gd` | Startup, active and recovery, plus advantage on hit and block if the hit lands on the first active frame. |
| `components/damage_display.gd` | Live combo hits, damage, next-hit scaling, last combo and session best. |
| `components/input_display.gd` | P1 input history in numpad notation, relative to facing. |
| `components/gauge_controller.gd` | Infinite meter, health or dash. Refills health after 1.5 s out of combo. |
| `components/hitbox_visualizer.gd` | Hurtboxes in green (faded while invincible) and live hitboxes in red. |
| `hud/training_hud.gd` | Draws all of the above, the bars for both players, and the hotkey help. |
| `resources/training_settings.gd` | Every toggle, as a Resource. |

The hotkeys are listed in the project `README.md`.
