extends CharacterBody2D
# A skeleton: wanders, chases the player when close, hurts on touch, drops coins when killed.
# Hit/hover interface matches hittable.gd, so the player's swing treats it like a tree or rock.
@export var hits := 3
var max_hits := 0
## A held tool with this tool_type does its full power here.
@export var weak_to := "sword"
@export var coins_min := 2
@export var coins_max := 4
@export var speed := 24.0
@export var chase_speed := 40.0
## Chases the player inside this distance (px). 5 cells.
@export var sight := 80.0

const COIN := preload("res://scripts/coin.gd")
const DIR_NAMES := ["down", "up", "left", "right"]
const DIR_PATH := "res://Tiny Adventure Pack Plus/Enemies/Skeleton/%s/Skel_%s_%s.png"

var facing := "down"
var _wander := Vector2.ZERO
var _wander_left := 0.0
var _back_left := 0.0
var _knock := Vector2.ZERO
@onready var sprite := AnimatedSprite2D.new()
@onready var player: Node2D = get_tree().get_first_node_in_group("player")

func _ready() -> void:
	add_to_group("mobs")
	var frames := SpriteFrames.new()
	frames.remove_animation("default")
	for kind in ["idle", "walk"]:
		for d in DIR_NAMES:
			var tex: Texture2D = load(DIR_PATH % [kind.capitalize(), kind, d])
			var anim := "%s_%s" % [kind, d]
			frames.add_animation(anim)
			frames.set_animation_speed(anim, 6.0)
			for i in tex.get_width() / 16:
				var f := AtlasTexture.new()
				f.atlas = tex
				f.region = Rect2(i * 16, 0, 16, tex.get_height())
				frames.add_frame(anim, f)
	sprite.sprite_frames = frames
	sprite.centered = false
	sprite.offset = Vector2(-8, -16)
	add_child(sprite)
	sprite.play("idle_down")

# shortcut: no pathfinding, a tree or water between mob and player blocks it, add NavigationAgent2D if that feels bad.
func _physics_process(delta: float) -> void:
	_back_left = maxf(_back_left - delta, 0.0)
	var dir := Vector2.ZERO
	var spd := speed
	var to_player := player.global_position - global_position if player else Vector2.INF
	if _back_left > 0.0:
		dir = -to_player.normalized()  # backing off after a hit
	elif to_player.length() < sight:
		dir = to_player.normalized()
		spd = chase_speed
	else:
		_wander_left -= delta
		if _wander_left <= 0.0:
			_wander_left = randf_range(1.0, 2.5)
			_wander = Vector2.ZERO if randf() < 0.35 else Vector2.from_angle(randf() * TAU)
		dir = _wander
	velocity = dir * spd + _knock
	_knock = _knock.move_toward(Vector2.ZERO, 400.0 * delta)
	move_and_slide()
	if dir != Vector2.ZERO:
		facing = "right" if absf(dir.x) > absf(dir.y) and dir.x > 0 else \
			"left" if absf(dir.x) > absf(dir.y) else "down" if dir.y > 0 else "up"
	sprite.play(("walk_" if dir != Vector2.ZERO else "idle_") + facing)
	if _back_left <= 0.0 and to_player.length() < 11.0 and player.hurt(global_position):
		_back_left = 1.0

func set_hover(on: bool) -> void:
	Highlight.set_on(self, on)

func take_hit(dmg := 1) -> void:
	if hits <= 0:
		return
	if max_hits == 0:
		max_hits = hits
	hits -= dmg
	HealthBar.update(self, hits, max_hits)
	modulate = Color(1, 0.4, 0.4)
	create_tween().tween_property(self, "modulate", Color.WHITE, 0.15)
	if player:
		_knock = (global_position - player.global_position).normalized() * 120.0
	if hits > 0:
		return
	for i in randi_range(coins_min, coins_max):
		COIN.drop(get_parent(), global_position)
	queue_free()
