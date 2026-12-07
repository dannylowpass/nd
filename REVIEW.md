# Code review: `platform_fighter/` (Project New Dawn)

Reviewed 2026-12-07 against the design goal: **a Melee-style platform fighter with a DBFZ-style combo and tag system. It should have simple Smash-like inputs, an airdash, and the speed of DBFZ and Melee.**

## Status update (same day, after fixes)

The review below describes the original chat export. Since then:

- **Every P0 and P1 issue below is fixed,** both the handoff list (#1–#16) and N1–N15. Each fix is covered by `platform_fighter/tests/smoke_test.gd`, which passes 50/50 in Godot 4.3.
- **A playable training room now exists:** scenes, Input Map, 10 moves, a HUD and a camera.
- **The owner's design answers are built in** (recorded in `platform_fighter/DESIGN.md`):
  - health bars;
  - facing follows movement;
  - hold-away blocking, with lows and overheads;
  - an aimable dash with 3 regenerating charges, an airdash, chaining, and wavedash into floors and walls;
  - an invincible dodge, where a successful dodge knocks the attacker down;
  - directional normals and the L > M > H > S golden sequence;
  - hitstun decay.
- **Some unused code was removed** because the design doesn't include it: Roman Cancel, the auto-combo, recoverable health, and bounce/OTG counters that were never wired.
- **Bugs found while building:**
  - Presses made during hit stop expired before the freeze ended. The buffer clock now pauses during hit stop.
  - Buffered presses resolved with the direction held later instead of at the press, so a buffered down+heavy came out as 5H.
  - A grounded hit that lifted the defender slightly caused a hard knockdown.
- **Still to build:** signature moves, supers, energy, the reversal and grab, KO rules, a large stage. See `platform_fighter/CLAUDE.md`.

---

The code in `platform_fighter/` was the chat export, committed unchanged in the first commit. The review below is of that version.

## How this was checked

- I read all 37 files.
- I installed **Godot 4.3-stable** and ran `--import` plus `--check-only` on every script.
- I built the documented player node tree in a headless test script and ran it, first unmodified, then with the crash patched in a scratch copy.

Anything marked **(verified)** below was reproduced in Godot. Everything else comes from reading the code.

## What's here

| Area | Files | Status |
|---|---|---|
| Player components | `player/components/*.gd` (8) | Mostly sound design. Wiring and frame-timing bugs. |
| States | `player/states/*.gd` (9 + base) | Idle, Walk, Jump, Fall, WaveDash, WaveLand, Attack, Hitstun, Blockstun |
| Data resources | `CharacterStats`, `MoveData`, `HitData` | Good. Data-driven frame data is the right call. |
| Training mode | `training/` (orchestrator + 8 components + settings) | Most complete part. Nothing draws it on screen. |
| Scenes, Input Map, `.tres` moves, HUD | none | **Do not exist.** `scenes/` is empty. |

**Bottom line:** this is an architecture draft, not a game. There is nothing to open and press Play on: no scene, no floor, no input bindings, no moves. The structure is reasonable (component nodes, a state machine, data-driven moves, a decoupled training layer), so it's worth building on rather than restarting.

## Godot parse check

All scripts parse except one:

- **`training/components/hitbox_visualizer.gd:42`**: `var dimmed := hurtbox.has_method("get") and hurtbox.invincible` is a parse error ("Cannot infer the type"). Because of it, **`training_mode.gd` also fails to compile**, so the whole training layer is dead. **(verified)**
  Fix: `var dimmed: bool = (hurtbox as Hurtbox).invincible`.

## Handoff bug list (`CLAUDE.md`), checked

The chat's own list of 16 bugs is accurate. I confirmed the most important ones:

- **#1, `State.player` never set.** Every frame logs `Cannot call method 'get_node' on a null value` from `IdleState`. **(verified)**
- **#2 and #3, states and physics run several times per frame.** Confirmed by reading the code.
- **#4, ground jump never launches.** Confirmed. It's worse than described; see N2.

Everything else on that list I agree with. #5 (both players share the keyboard), #6 (hitboxes never activate) and #7 (combo scaling never reaches health) are the next blockers after the crash.

## New issues not in the handoff list

### Blocking (P0)

- **N1. Parse error in `hitbox_visualizer.gd`** (above). **(verified)**
- **N2. Jumps are cancelled by gravity code.** `movement_controller.gd:50-51` sets `velocity.y = 0` whenever `is_on_floor()` is true. That runs before `move_and_slide()`, so the `-620` jump velocity is wiped on launch. With #1–#4 patched, the player logs `launched vy=-620` and then stays at y=60 on the floor. **(verified)**
  Fix: only clamp when falling (`if is_on_floor() and velocity.y >= 0`).
- **N3. Cancels skip `CancelSystem.begin_move()`.** Normal attacks start through `_try_attack()`, which calls `begin_move`. The cancel paths (`attack_state.gd:56-57`, `82-83`) call `consume_cancel()`, which runs `end_move()`, then re-enter `AttackState` without `begin_move`. After the first cancel, `CancelSystem._current_move` is null, so:
  - no further cancels work;
  - `notify_hit_landed` is ignored;
  - the `current_move` meta is gone, so frame data stops updating.

  **This breaks every combo past two hits.**
- **N4. Hitstun can be blocked.** `Hurtbox.receive_hit` checks `is_blocking` without checking whether the defender is in hitstun. The dummy's `AUTO_AFTER_FIRST_HIT` mode sets blocking after hit 1, so **hit 2 of every combo gets blocked**. A true combo must be unblockable while the defender is in hitstun.

### Wrong behaviour (P1)

- **N5. Hit stop doesn't freeze moves.** Hit stop only skips `physics_tick`. `AttackState._frame`, `CancelSystem._move_frame` and `HitstunState`'s timer keep counting during the freeze, so frame data and cancel windows shift by the hit-stop length.
- **N6. There are two move-frame counters.** `AttackState._frame` and `CancelSystem._move_frame` are separate, and they can differ by one depending on node process order. Keep one.
- **N7. Combos end on a 2.5-second clock.** The attacker's `ComboManager` uses a wall-clock timer in `_process`, not "the defender left hitstun". The combo counter and damage display will count dropped combos as combos.
- **N8. Walking off a ledge never enters FallState.** Idle and Walk never check `is_on_floor()`, so you "walk" through the air and coyote time can't happen.
- **N9. No double jump after the apex.** Only `JumpState` handles jump, and it hands off to `FallState` once you start falling.
- **N10. Aerials that end in the air go to `IdleState`** (`attack_state.gd:41`). There's also no landing lag or landing cancel (L-cancel / auto-cancel).
- **N11. Facing never flips anything.** `facing` changes, but the sprite and hitboxes don't mirror. Every attack hits to the right.
- **N12. The training dummy's STAND mode forces `IdleState` every frame,** including mid-air after a launcher. Juggles will look wrong.
- **N13. Wavedash is blocked out of jump squat.** `JumpState` requires more than 5 airborne frames before it accepts a wavedash, but the Melee input is jump, then airdodge on the first airborne frames. Separately, a grounded dodge plus a direction wavedashes from Idle (handoff #12).
- **N14. Light chains are unlimited.** `can_chain_cancel` doesn't need a hit, and there's no hitstun decay or juggle gravity scaling. Light into light loops forever, which is an infinite combo.
- **N15. Timers mix seconds and frames.** The combo timer, recoverable health, auto-reset and playback loop delay run on `_process` seconds. Everything that affects gameplay should be counted in physics frames. That also matters for rollback netcode later.

### Written but never used

These are stored or computed but nothing applies them:

- `on_hit_meter_gain` (meter is never gained on hit)
- `grants_invincibility_frames`
- `forward_momentum`
- `knockback_scaling`
- ground bounce, wall bounce and OTG (counters drop, nothing bounces)
- `get_auto_combo_move()`
- Roman Cancel
- `apply_dash()`
- `PUSHBOX_COLOR`

Medium, heavy, special and super can only be reached as cancels. No neutral state reads those buttons.

## Gaps against the design goal

| Goal | In the code? |
|---|---|
| Airdash (DBFZ) | **No.** Only the Melee wavedash (an angled airdodge into the ground). |
| Tag system: team, assists, tag-in | **No.** One character per player, with no team concept. |
| Ground dash, run, dash dance (Melee feel) | **No.** Walk only. `apply_dash` is never called. |
| Simple Smash-style inputs (direction + button picks the move) | **No.** `move_list` is keyed by button only. |
| DBFZ combo depth: auto-combos, cancels, scaling, launchers | Partly. The data model is there, but most of it is unwired (above). |
| Defence: block, shield, airdodge, tech, grab | Only a blocking flag that the dummy sets. |
| Stage: platforms, ledges, blast zones | None. |

## Where this stands against a playable prototype

1. **Runs at all:** fix N1, N2 and handoff #1–#6. This is mechanical work.
2. **Training room you can play:** build the scenes, Input Map, 4–5 moves as `.tres` and a HUD. Then fix N3, N4, N8, N9, N11 and handoff #7–#8. After this you can jump, wavedash, chain lights into a launcher on a dummy, and see damage and frame data.
3. **Feels like the target:** add the airdash, ground dash and dash dance, real blocking, Smash-style move selection, hitstun decay, and tuning.
4. **The "tag" part:** add the team model, assists, tag-ins and the second-character lifecycle. This is new design and new code.

Stages 1 and 2 can be built on this codebase without design input. Stages 3 and 4 depend on the open questions below.

## Open design questions

These change the code, so they need the owner's answer before stage 3:

1. **Win condition:** health bars that deplete (DBFZ), or percent and knockback with blast zones (Smash)? The code assumes health bars.
2. **Facing:** always face the opponent on the ground (DBFZ, which enables hold-back blocking and cross-ups), or face where you move (Smash)?
3. **Blocking:** hold back (DBFZ) or a shield button (Smash)?
4. **Tag scope:** 2v2 or 3v3? Are assists in the first prototype, or do we prove 1v1 feel first?
5. **Airdash and wavedash:** 8-way airdash plus Melee wavedash, or does the airdash replace wavedash (for example, airdash into the ground slides)?
6. **Move inputs:** Smash-style direction plus attack (tilts and directional aerials), with DBFZ auto-combos on repeated presses? Or keep four buttons (L/M/H/S)?
