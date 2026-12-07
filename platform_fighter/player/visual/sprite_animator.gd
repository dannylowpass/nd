class_name SpriteAnimator
extends Sprite2D

## Picks the character's pose from its state each frame. This is purely
## visual: it reads gameplay state and never changes it.
##
## Poses are PNGs in `sprite_folder`, all on the same canvas with the feet at
## FEET (see tools/process_sprites.py). Missing poses fall back to "idle".
## Attacks, hitstun and knockdown use stand-in poses until their art exists.

const FEET := Vector2(128, 248)

@export var sprite_folder: String = "res://art/sprites/fighter"
## Game units per sprite pixel. The idle figure is 192 px tall, so 0.31
## makes him about 60 units tall (the hurtbox is 58).
@export var pixel_scale: float = 0.31

var player: Player
var current_pose: String = ""
var _textures: Dictionary = {}
var _walk_timer: int = 0
var _double_jump_frames: int = 0
var _last_air_jumps: int = 0
var _hit_flash: int = 0


## Loads the poses. Returns false (and draws nothing) if there is no art, so
## the player keeps its placeholder shapes. `alt_palette` turns on the
## colour swap used for player 2.
func setup(p: Player, alt_palette: bool) -> bool:
	player = p
	for pose in ["idle", "walk", "crouch", "dash", "jump", "double_jump", "run"]:
		var path := "%s/%s.png" % [sprite_folder, pose]
		if ResourceLoader.exists(path):
			_textures[pose] = load(path)
	if not _textures.has("idle"):
		return false
	centered = false
	offset = -FEET
	scale = Vector2(pixel_scale, pixel_scale)
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	# A material per character, so player 2's swap doesn't recolour player 1.
	var mat := ShaderMaterial.new()
	mat.shader = load("res://player/visual/palette_swap.gdshader")
	mat.set_shader_parameter("swap", alt_palette)
	material = mat
	player.hurtbox.hit_received.connect(func(_hd, _a): _hit_flash = 8)
	_set_pose("idle")
	return true


func _set_pose(pose: String) -> void:
	if not _textures.has(pose):
		pose = "idle"
	if pose != current_pose:
		current_pose = pose
		texture = _textures[pose]


func _physics_process(_delta: float) -> void:
	if player == null:
		return
	var state := player.state_machine.current_state_name()
	var mc := player.movement_controller
	var airborne := not player.is_on_floor()

	if airborne and mc.air_jumps_left < _last_air_jumps:
		_double_jump_frames = 16
	_last_air_jumps = mc.air_jumps_left
	if _double_jump_frames > 0:
		_double_jump_frames -= 1

	rotation = 0.0
	position = Vector2.ZERO
	var tint := Color.WHITE

	match state:
		"IdleState":
			_set_pose("idle")
		"WalkState":
			_walk_timer += 1
			_set_pose("walk" if (_walk_timer / 9) % 2 == 0 else "idle")
		"CrouchState", "JumpSquatState", "LandingState", "WaveLandState":
			_set_pose("crouch")
		"AirState":
			_set_pose("double_jump" if _double_jump_frames > 0 else "jump")
		"DashState":
			_set_pose("dash")
		"AirDashState":
			_set_pose("dash")
			var dir: Vector2 = player.state_machine.current_state().get("dir")
			rotation = atan2(dir.y, absf(dir.x))
		"DodgeState":
			_set_pose("idle")
			tint = Color(0.75, 0.9, 1.0, 0.35) if player.hurtbox.dodge_invuln else Color.WHITE
		"AttackState":
			# Stand-in until attack art exists: lunge pose on the ground, jump pose in the air.
			_set_pose("jump" if airborne else "run")
		"HitstunState":
			_set_pose("jump" if airborne else "idle")
			rotation = -0.25
		"KnockdownState":
			_set_pose("idle")
			rotation = -PI / 2.0 if player.is_on_floor() else -0.6
			position = Vector2(-18, -4) if player.is_on_floor() else Vector2.ZERO
		"BlockstunState":
			_set_pose("crouch" if player.input_buffer.get_direction().y > 0.0 else "idle")
			tint = Color(0.7, 0.85, 1.0)
		_:
			_set_pose("idle")

	if state != "WalkState":
		_walk_timer = 0
	if _hit_flash > 0:
		_hit_flash -= 1
		tint = Color(1.0, 0.55, 0.55)
	modulate = tint
