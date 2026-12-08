# Project New Dawn: art brief for Nano Banana Pro

How to use this:
1. Paste **Part 1** once at the start of a Nano Banana Pro chat.
2. Run the prompts in **Part 2** in order.
3. For every pose, attach `art/raw/fighter/idle.png` and ask for an **edit** of it. Editing keeps the size and canvas; generating from scratch does not (Nano Banana scales every new figure to fill the frame, which is why crouch and jump came out 22% bigger).
4. Before saving, check the result is a new image and the head looks the same size as in idle.

Fill in each `[[ ... ]]` before pasting. Those are art decisions only you can make.

---

## Part 1: context (paste once)

```
I'm making art for "Project New Dawn", an original 2D side-view fighting game.
It plays like a fast platform fighter (Super Smash Bros. Melee) with the combo
system of an anime tag fighter (Dragon Ball FighterZ): airdashes, launchers,
juggles, big readable hit effects. Characters are anime-style martial artists
with energy powers.

ART STYLE (keep this for every image):
- Original characters only. Don't copy existing franchise characters, costumes or logos.
- Bold 2D anime cel-shading: clean, confident black lineart; 2-3 tone flat shading;
  a strong rim light; saturated colours.
- Dynamic, exaggerated poses that read clearly as silhouettes at small sizes.
  Fighting-game key-pose energy, not illustration-style stillness.
- [[ mood / setting, e.g. "near-future city with ancient martial-arts temples" ]]

TECHNICAL RULES FOR CHARACTER IMAGES (every image, no exceptions):
- Make each pose by EDITING the attached idle image: same canvas, same character,
  same size; only the pose changes.
- PNG, 1376 x 768. Flat solid green background (the same green as idle): no floor,
  shadow, gradient, vignette or checkerboard. No green anywhere on the character.
- SIZE IS SET BY THE HEAD, NOT THE BODY: the head (top of hair to chin) is 190 px
  tall in every image, whatever the pose. Do not scale the figure to fill the
  frame: a crouch is shorter than standing, a curled roll is smaller still.
- Ground poses: soles of the feet on the same line as idle (y = 700, 68 px above
  the bottom edge).
- The torso stays where it is in idle (horizontal centre about x = 670). Attacks
  reach into the empty space on the right; don't re-centre the character.
- Pure side view facing RIGHT (no three-quarter turn). Whole body visible, at
  least 40 px of green on every side, nothing cropped.
- No effects in character images: no speed lines, dust, sparks, auras or
  afterimages (those are separate images). A short motion smear on the striking
  limb is OK.
- Same outfit, colours and line weight as idle. One pose per image.

GAME FEEL TO CONVEY: very fast, snappy, aggressive. Dashes leave speed lines and
afterimages, hits have big sparks and impact frames, launchers send people flying
straight up.
```

---

## Part 2: prompts, in order

### Step 1: character design sheet (do this first; iterate until you love it)

```
Create a character design sheet for the first playable fighter.

Character: [[ name, role and look, e.g. "Kai, a young street martial artist with
a cropped jacket, wrapped forearms, spiky hair, and a cyan energy aura" ]]
Body type: athletic, about 6.5 heads tall; slim enough that the silhouette is
readable at small sizes.
Signature colour: [[ e.g. cyan and white ]].

Show on #00FF00: a front view, a right-facing side view and a back view, all
standing neutral at the same scale; three facial expressions (neutral, fierce,
hurt); and a colour palette strip with 6-8 swatches.
```

When you have a version you like, save it. It's the reference for everything after this.

### Step 2: player 2 colour swap

```
Using the attached character sheet, show the same character in an alternate
colour palette for player 2: [[ e.g. "crimson and black, gold accents" ]].
Same design, only the colours change. Right-facing side view, #00FF00 background.
```

### Step 3: core movement poses (one prompt per row; attach the sheet each time)

Use this template:

```
Edit the attached idle image: change ONLY the pose to <POSE>. Keep the canvas,
background, character, head size (190 px) and foot line exactly the same. This
must be a new pose, different from the attached image.
```

| File name | `<POSE>` |
|---|---|
| `idle_1`, `idle_2` | Fighting stance, weight low, fists up, breathing in / out (two subtle variants) |
| `walk_1` … `walk_4` | Stalking walk forward, guard up; 4 phases of the cycle |
| `crouch` | Low crouch, guard up, ready to spring |
| `jump_squat` | Knees bent deep, about to leap |
| `jump_rise` | Leaping upward, knees tucked, arms swept back |
| `jump_fall` | Falling, body opening up, looking down |
| `double_jump` | Mid-air front flip, tucked |
| `dash` | Explosive forward dash, body leaning almost horizontal, low to the ground |
| `airdash` | Mid-air horizontal dash, body like an arrow, fist leading |
| `wavedash` | Sliding along the ground on one knee and foot, leaning back, dust spraying |
| `dodge` | Twisting sidestep, body semi-transparent with a white outline flash |
| `landing` | Landing crouch absorbing impact |
| `block_stand` | Standing guard, forearms crossed in front, braced |
| `block_crouch` | Crouching guard, low, forearms crossed |
| `hitstun` | Recoiling from a heavy hit to the face, head snapped back |
| `launched` | Flung straight up, limp, arching backward |
| `knockdown` | Lying flat on the back on the ground |
| `getup` | Kip-up / rising from the ground into stance |

### Step 4: attacks (key poses that match the hitboxes in the game)

`H` = the character's standing height. The "reach" tells the artist where the striking limb must end up, so the art lines up with the hitbox. Draw the **active** pose (the moment of impact) first. Add startup and recovery poses later if you want smoother animation.

| File name | Move | Active pose (what Nano Banana should draw) |
|---|---|---|
| `5L` | Standing light | Quick straight jab at chest height; fist reaches about 1×H in front of the body |
| `2L` | Crouching light (low) | Crouching quick kick at ankle height; foot reaches about 1×H forward, flat to the floor |
| `5M` | Standing medium | Stepping hook or palm strike at stomach-chest height; reaches about 1.2×H forward |
| `2M` | Crouching medium (low) | Long low sliding sweep kick, almost lying down; foot reaches about 1.35×H forward at floor level |
| `5H` | Standing heavy | Big lunging straight punch with a forward step, whole body behind it; reaches about 1.45×H forward at chest height |
| `2H` | Launcher | Rising uppercut / flip kick in front of the body, arc from waist height to well above the head (about 1.75×H high); energy trail sweeping up |
| `5S` | Special | Close-range energy palm blast or beam burst; the energy effect reaches about 1.9×H forward at chest height |
| `j.L` | Air light | Quick mid-air knee strike forward |
| `j.M` | Air medium | Mid-air horizontal roundhouse kick; reaches about 1.1×H forward |
| `j.H` | Air heavy (overhead spike) | Mid-air double-fist hammer or axe kick swinging DOWN, below the feet and forward |

Prompt template for attacks:

```
Edit the attached idle image: change ONLY the pose to the moment of impact of
<ACTIVE POSE>. Exaggerated anime fighting-game key frame; a short motion smear on
the striking limb is fine, no other effects. Keep the canvas, background,
character, head size (190 px), foot line and torso position exactly the same;
the attack reaches into the empty space on the right.
```

Optional, for smoother animation: ask for the **windup** ("the instant before the strike, coiled") and the **recovery** ("pulling back into stance") of the same move.

### Step 5: effects (separate images, #00FF00 background, no character)

```
Draw a single hit-effect sprite on #00FF00, no character: <EFFECT>. Anime
fighting-game style, bold shapes, readable at small size, white-hot centre.
```

- `spark_light`: small white and yellow star-burst hit spark
- `spark_heavy`: big explosive hit spark with radial speed lines
- `spark_block`: blue hexagonal shield flash
- `launch_burst`: vertical upward shockwave for the launcher
- `dash_dust`: ground dust puff kicked backward
- `airdash_trail`: horizontal speed-line streak with an afterimage silhouette
- `dodge_flash`: white outline afterimage flash
- `[[ energy colour ]]_aura`: idle energy aura flicker

### Step 6: training-room stage

```
Wide side-view 2D fighting-game stage background, 16:9, for a training room.
A futuristic dojo / training facility: a clean floor line across the lower third,
three floating translucent platforms (one left, one right, one higher in the
middle), a tall pillar wall on the far right, holographic grid lines,
[[ colour mood ]]. Leave the middle open and uncluttered so fighters read clearly.
No characters, no text.
```

### Step 7: battle stage concept (giant stage)

```
Concept art for a huge side-view platform-fighter battle stage, 21:9 panorama:
[[ setting idea, e.g. "a floating temple island above a neon city at dusk" ]].
A long main ground with ledges that drop off into the sky at both ends, several
floating platforms at different heights, dramatic depth in the background.
No characters, no text.
```

### Step 8 (optional): HUD

```
Fighting-game HUD element sheet on a dark background, anime style, bold and
clean: a long health bar with a portrait frame; a 3-segment super meter labelled
1/2/3; a slim purple energy bar; three diamond-shaped dash charge pips (full and
empty); a big combo counter "23 HITS" in dynamic lettering. [[ colour accents ]].
```

---

## Part 3: getting the art into the game

Save each image as a PNG with the file names above. Put them in `platform_fighter/art/raw/<character>/`, for example `art/raw/kai/5L.png`. Then ask Claude Code to "integrate the art in art/raw/kai". It will:

1. Key out the #00FF00 background.
2. Align every pose to the same feet position and scale.
3. Hook the poses up to the game's states and moves.

Reference numbers, so the art lines up with the game:
- **Character body:** 28 × 56 game units (width × height). Feet are the origin, facing right.
- **Hitbox reach** for each move: see the table in Step 4. The exact data is in `player/moves/*.tres` (`hitbox_offset` and `hitbox_size`).
- **Timing at 60 fps**, so you know how many drawings each move is worth:

| Move | Startup | Active | Recovery | Frames |
|---|---|---|---|---|
| `5L` | 4 | 3 | 9 | 16 |
| `2L` | 5 | 2 | 10 | 17 |
| `5M` | 7 | 3 | 15 | 25 |
| `2M` | 8 | 3 | 16 | 27 |
| `5H` | 11 | 4 | 20 | 35 |
| `2H` | 10 | 4 | 24 | 38 |
| `5S` | 14 | 4 | 22 | 40 |
| `j.L` | 4 | 4 | 8 | 16 |
| `j.M` | 7 | 4 | 14 | 25 |
| `j.H` | 10 | 4 | 18 | 32 |

Other actions: dash 10 frames, airdash 12, jump squat 4, dodge 26, knockdown 34.

Three drawings per attack (windup, impact, recovery) is plenty for the first pass.
