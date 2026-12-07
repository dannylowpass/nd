# Project New Dawn: design decisions

The owner's answers so far. Code should follow these. When something here is marked **open**, ask the owner before building it.

## Core identity

A Melee-style platform fighter with a DBFZ-style combo system. It should be fast like Melee and DBFZ, have an airdash like an anime fighter, and use simple Smash-like inputs: every input is a button or a button plus a direction.

## Win condition and stages

- **Health bars.** A character is KO'd when their health reaches 0.
- **Gigantic stages.** Characters are usually far from the blast zones.
- **Instant KO** when a character:
  - is knocked off a ledge (off the stage),
  - passes a blast zone, or
  - takes a very high fall while in knockdown.
- Open: what counts as "very high"; whether a character who walks off on purpose is KO'd, or only one who is knocked off.

## Facing and blocking

- **Facing follows movement (Smash).** A character turns toward the direction it walks or dashes.
- **Blocking is hold-away (DBFZ),** relative to where the opponent is, not to facing. Hold down-away to crouch-block lows. Overheads must be blocked standing.
- A character in hitstun can never block. Combos are true combos.

## Tag mechanics

- None for now. The prototype is 1v1 with one character each.

## Movement: the two-button system

### Dash (aimable, 8 directions)

- On the ground it's a ground dash. In the air it's an **airdash**.
- An airdash into a **floor, ledge or wall** becomes a **wavedash**.
- No invincibility. It **can be chained into itself**.
- Uses the **dash meter:** 3 charges at max, which refill over time.

### Dodge (no direction)

- Has **invincibility frames**.
- If the invincibility window absorbs an opponent's hit, it's a **successful dodge**. The dodger then gets either:
  - a free **knockdown** on the attacker, leading into okizeme, or
  - by spending **energy**, a full combo into supers.
- Open: how the player chooses between the two rewards (for example, by pressing super during a window).

## The three bars

| Bar | Used for |
|---|---|
| **Dash** | Dashes and airdashes. 3 charges, regenerates over time. |
| **Energy** | Enhanced versions of dashes (an invincible dash), the 3 normals and any special/signature, plus the dodge-success combo route. Input: **super + dash**, **super + normal** or **super + signature**. |
| **Super** | Supers. There are **3 levels**. Each character has at least **4 supers**: super alone, back + super, down + super and forward + super. |

- Open: how a super's level is chosen (by bars of meter spent, by button, or fixed per super).

## Attack inputs

- **Directional normals:** light, medium and heavy each have neutral, down and air versions.
- **DBFZ golden sequence:** light > medium > heavy > special. Cancels go up the chain on hit or block.
- **Signature moves** have their own button, plus a direction. They replace DBFZ's motion-input specials.
- **Super** has its own button, plus a direction.
- **Down-back + special:** a universal **invincible reversal**.
- **Down-forward + special:** a universal **grab**.
- Combos can't be infinite because of **hitstun decay** (DBFZ-like). Each hit in a combo has less hitstun than the last.

## Notation used in code

Move keys use numpad notation relative to facing:
- `5` is neutral and `2` is down.
- `j.` means airborne.
- Button letters: `L`, `M`, `H`, `S` (special), `G` (signature), `U` (super).

For example: `5L`, `2H` (launcher), `j.M`, `5S`.

## Defaults chosen in code, pending the owner's say

These were filled in to make the training room playable. Change any of them freely.

- **Dash cancels:** dashes cancel only into dashes, jump, dodge and attacks (from frame 3). Attacks can't be dash-cancelled.
- **Ground dash aiming:** up or up-diagonal takes off into an airdash. Down-diagonal is an instant wavedash. Neutral dashes forward.
- **Wall wavedash:** the airdash's speed redirects along the wall (up or down, following the dash's vertical direction), then you're airborne.
- **Dodge:** usable on the ground and in the air; in the air it stalls in place during the invincibility. It's free (no meter). The reward is automatic: the attacker is knocked down. The energy route isn't built.
- **Dash meter:** 3 charges, 50 frames per charge.
- **Hitstun decay:** -6% per hit, down to a 30% floor. **Damage scaling:** x0.9 per hit, down to a 20% floor.
- **Blocking in the air** blocks everything. Lows only need crouch-blocking on the ground.
- **Drop through platforms** by double-tapping down.
- **Health:** 10,000 HP. Super meter: 3 bars of 100.
