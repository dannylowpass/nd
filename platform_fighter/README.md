# Project New Dawn

A 2D platform fighter in Godot 4.3+: Melee-style movement with a DBFZ-style combo system. The design decisions are in [`DESIGN.md`](DESIGN.md).

**Status:** a playable training room with one placeholder character (a coloured box). You can walk, dash, jump, airdash, wavedash and dodge. You can block by holding away, and the golden-sequence combos work, with damage scaling and hitstun decay. Signature moves, supers, energy, the reversal, the grab, KOs and real art are not built yet.

![Training room](docs/training_room.png)

## Run it

1. Install [Godot 4.3](https://godotengine.org/download) (standard build, not .NET).
2. In Godot, choose **Import** and pick this folder's `project.godot`.
3. Press **F5** (Run Project). The training room is the main scene.

## Controls

Facing follows movement. Block by holding **away** from the opponent; hold **down-away** to block lows.

| | P1 keyboard | P2 keyboard | Gamepad (P1 = pad 1, P2 = pad 2) |
|---|---|---|---|
| Move | WASD | Arrow keys | Left stick / D-pad |
| Jump (hold = full hop, tap = short hop) | Space | Numpad 0 | A |
| Light / Medium / Heavy | J / K / L | Numpad 1 / 2 / 3 | X / Y / B |
| Special | U | Numpad 4 | RB |
| Signature *(no moves yet)* | I | Numpad 5 | LB |
| Super *(no moves yet)* | O | Numpad 6 | R3 |
| Dash (aim with the stick) | Shift | Numpad Enter | RT |
| Dodge | P | Numpad . | LT |

The gamepad layout is a placeholder. Rebind anything in **Project → Project Settings → Input Map**.

### Movement

- **Dash** on the ground is a ground dash. Dashes chain into each other, including the opposite way (dash dance).
- **Dash in the air** is an 8-way airdash.
- **Airdash into the floor** is a wavedash. The fastest version is jump, then dash down-forward straight away.
- **Airdash into a wall** slides along it. This is a first pass.
- Dashes cost one charge from the **dash meter**. It holds 3 charges and refills over time.
- **Dodge** is invincible from frame 2 to frame 14. If it absorbs a hit, the attacker is knocked down.
- **Down (in the air)** fast-falls.
- **Double-tap down** on a platform drops through it.

### Moves

| Grounded | Air |
|---|---|
| `5L` `2L` (low) · `5M` `2M` (low) · `5H` `2H` (launcher, jump-cancel on hit) · `5S` | `j.L` `j.M` `j.H` (overhead) |

The golden sequence is **L > M > H > S**. A move can cancel up the chain once it has hit or been blocked.

### Training hotkeys

| Key | |
|---|---|
| F2 | Cycle dummy: stand, crouch, jump, controlled by P2, playback |
| F3 | Cycle dummy block: none, all, after first hit, random |
| F6 | Record. Your controls drive the dummy; press F6 again to stop, and it loops the recording. |
| F7 | Playback on or off |
| R / F5 | Reset to the saved position / save the current position |
| V / H / M | Hitboxes on or off / refill health / refill meter |

## Develop

- `player/`: the character. `player.gd` owns the per-frame order; there are components and one script per state.
- `player/moves/*.tres`: move data (frame data, hitbox, cancels). Edit these in the inspector.
- `art/`: `raw/` holds the original green-screen images (Godot ignores it); `sprites/` holds the processed, game-ready poses. `ART_BRIEF.md` is the brief for generating art.
- `player/visual/`: `sprite_animator.gd` picks a pose from the character's state; `palette_swap.gdshader` recolours player 2 (navy gi to crimson, red sash to navy).
- `tools/process_sprites.py`: keys out the green, matches every pose's size to idle and puts the feet in the same spot (`python3 tools/process_sprites.py art/raw/fighter art/sprites/fighter`; needs Pillow and numpy).
- `training/`: the training room layer. Nothing in `player/` depends on it.
- `tools/build_project.gd`: regenerates the Input Map, moves and scenes.
- `tests/smoke_test.gd`: a headless test that plays scripted inputs and checks 55 behaviours.

To run the tests from the command line:

```sh
godot --headless --path . --import
godot --headless --path . --fixed-fps 60 --script res://tests/smoke_test.gd
```

`CLAUDE.md` has the details for continuing development.
