# Project New Dawn: notes for Claude Code

A 2D platform fighter in **Godot 4.3 (GDScript)**. **Read `DESIGN.md` first.** It holds the owner's design decisions; follow them, and ask the owner about anything marked open. `README.md` covers controls and how to run the game.

## Verify everything in Godot

No Godot binary is committed. Download one before changing code:

```sh
curl -sSLO https://github.com/godotengine/godot/releases/download/4.3-stable/Godot_v4.3-stable_linux.x86_64.zip
unzip Godot_v4.3-stable_linux.x86_64.zip
G=./Godot_v4.3-stable_linux.x86_64

$G --headless --path . --import                       # builds the class cache (.godot/)
$G --headless --path . --check-only --script <file>   # parse one script
$G --headless --path . --fixed-fps 60 --script res://tests/smoke_test.gd   # exit code = failures
$G --headless --path . --script res://tools/build_project.gd [-- --force]   # regenerate data and scenes
```

For screenshots, run with `xvfb-run -a -s "-screen 0 1280x720x24"` and `--rendering-driver opengl3`, and save `get_viewport().get_texture().get_image()`.

Don't claim something works until Godot has parsed it and the smoke test passes. Add a smoke-test check for each new mechanic.

## Architecture

**Tick order.** `player/player.gd` owns the per-frame order, and nothing else processes gameplay:

1. `InputBuffer.tick(frozen)`
2. `GaugeManager.tick()`
3. Hit stop: if frozen, return here
4. `Hurtbox.tick()`
5. `StateMachine.physics_update()`
6. `MovementController.physics_tick()`: gravity and `move_and_slide()`, exactly once
7. `HitboxManager.tick()`

**States.** States only read input and set velocity or intent; they never call `move_and_slide()`. The shared helpers in `states/state.gd` are `try_ground_actions`, `try_air_actions`, `try_dash`, `resolve_move` and the rest.

**Input.** `InputBuffer.source` is pluggable. It reads live `p1_`/`p2_` actions by default, or any `Callable(action) -> bool`, which is how the dummy, playback and tests drive characters. The buffer's clock pauses during hit stop. Moves resolve from the stick direction held **when the button was pressed**.

**Hitboxes.** These are data, not nodes: `MoveData.hitbox_offset` and `hitbox_size`, mirrored by facing. `HitboxManager` queries the physics space directly each active frame against layer 3 (hurtboxes).

**Hits.** `Hurtbox.receive_hit()` returns `HIT`, `BLOCKED` or `WHIFFED`.
- Blocking means holding away from the attacker's position, in a block state (Idle, Walk, Crouch, Blockstun, Air), at the right height.
- Hitstun can never block.
- `force_block` is the training override.

**Combos.**
- The attacker's `ComboManager` gives damage scaling and hitstun decay.
- A combo ends when the defender leaves Hitstun or Knockdown, through `Player._on_state_changed`.

**Art.** Visual only; nothing in gameplay reads it.
- `Visual/Sprite` (`player/visual/sprite_animator.gd`) maps the current state to a pose PNG in `art/sprites/<character>/`. Missing poses fall back to idle; with no art at all, the placeholder polygons show instead.
- Attacks, hitstun, knockdown and block reuse stand-in poses until that art exists. When it arrives, add the pose names to the loader and the state match.
- New raw art goes in `art/raw/<character>/` (a `.gdignore` keeps Godot from importing it). Run `tools/process_sprites.py`; if a pose is drawn at a different size, measure it against idle and add a `SCALE_FIX` entry. After importing, set `mipmaps/generate=true` in the new `.import` files.
- Player 2's alternate colours come from `palette_swap.gdshader`, tuned to this character's measured gi colours.

**Collision layers:** 1 world, 2 players, 3 hurtboxes, 4 one-way platforms (group `platform`).

**Move notation.** `move_list` keys are numpad notation: `5L 2L j.L 5M 2M j.M 5H 2H j.H 5S`. `S` = special, `G` = signature, `U` = super.

**Generated files.**
- `tools/build_project.gd` generates `project.godot`'s Input Map, `player/moves/*.tres`, `player/resources/default_stats.tres`, `player/player.tscn` and `scenes/training_stage.tscn`.
- It skips existing files unless you pass `--force`, so editor edits survive. The Input Map is always rewritten.
- If you change node structure or move specs, change the builder and regenerate with `--force`.

## Conventions

- Godot 4.3 syntax with static typing. Tabs for indentation.
- Everything that affects gameplay counts **physics frames** (60/s), never seconds or `_process`.
- Frame data lives in Resources (`CharacterStats`, `MoveData`, `HitData`), not in states.
- Nothing in `player/` may depend on `training/`.

## What's next

See `DESIGN.md` for the full design. Not built yet:

1. **Signature moves** (the signature button plus a direction).
2. **Supers:** 3 levels, with neutral, back, down and forward versions.
3. **Energy:** the empowered dash (invincible), empowered normals and signatures, and the dodge energy route.
4. **Universal moves:** the down-back special reversal (invincible) and the down-forward special grab.
5. **KO rules:** health reaching 0; knocked off a ledge, past a blast zone, or a very high fall in knockdown. Rounds and match flow.
6. **A gigantic stage** with blast zones. The training room only resets when someone falls off.
7. **Feel and tuning,** with the owner. Possible additions: DBFZ-style proximity guard (stop walking back when an attack is coming), a run after a dash, ledge grabs, tech rolls, and pushboxes (characters currently pass through each other).
8. Determinism for rollback: tick both players in a match manager instead of in tree order.

The open design questions are listed in `DESIGN.md`.
