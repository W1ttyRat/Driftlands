class_name Golem
extends CharacterBody2D
## The Stone Golem, the boss on island 3. It sleeps until you come close, then walks after you
## and takes turns between two attacks, both shown before they land:
##  - Slam (you are close): it raises its arms, a red circle fills under it for 1 s, then
##    everything inside takes 2 hearts.
##  - Throw (you are further away): it lobs a boulder at where you stand; a shadow on the ground
##    shows where it will land a second later. 1 heart.
## Only the iron sword hurts it (a hit below ARMOR just clinks). At half health it calls 2
## skeletons, once. Beaten, it gives the Golem core and 50 coins and the game is won.
## If you die or run off the island it heals and goes back to sleep where it started, and the
## skeletons it called go away, so failed tries don't pile them up.

signal defeated

enum State { SLEEP, CHASE, SLAM, THROW, DEAD }

@export var hits := 30
@onready var max_hits := hits
## Hits weaker than this do nothing. The iron sword hits for 3, the stone sword for 2.
@export var armor := 3
@export var weak_to := "sword"
@export var speed := 16.0
@export var core: ItemData
@export var coins := 50

const SKELETON := preload("res://scenes/skeleton.tscn")
const BOULDER := preload("res://scripts/boulder.gd")
const WAKE := 100.0          # px: wakes when the player is this close
const LEASH := 170.0         # px from home: past this the player has left, and it resets
const SLAM_RANGE := 34.0     # px: closer than this it slams, further it throws
const SLAM_RADIUS := 30.0
const SLAM_WINDUP := 1.0     # s the red circle fills before the slam lands
const THROW_WINDUP := 0.5
const COOLDOWN := 1.6        # s between attacks
const TOUCH := 13.0          # px: walking into it costs a heart, like a skeleton

var state := State.SLEEP
var summoned := false
var minions: Array = []   # the skeletons it called (untyped: some may be freed), removed again on reset
var _timer := 0.0            # wind-up left, or cooldown left while chasing
var _hint_left := 0.0        # "only an iron sword" message, at most every few seconds
@onready var home := global_position
@onready var player: Node2D = get_tree().get_first_node_in_group("player")
@onready var sprite: AnimatedSprite2D = $Sprite

func _ready() -> void:
	add_to_group("boss")
	PlayerData.died.connect(_on_player_died)
	tree_exiting.connect(func() -> void:
		if PlayerData.died.is_connected(_on_player_died):
			PlayerData.died.disconnect(_on_player_died))
	var tex: Texture2D = load("res://art/units/golem.png")
	var frames := SpriteFrames.new()
	frames.remove_animation("default")
	for anim in ["idle", "raise"]:
		frames.add_animation(anim)
		frames.set_animation_speed(anim, 3.0)
	for i in 3:
		var f := AtlasTexture.new()
		f.atlas = tex
		f.region = Rect2(i * 32, 0, 32, 32)
		frames.add_frame("raise" if i == 2 else "idle", f)
	sprite.sprite_frames = frames
	sprite.play("idle")

func awake() -> bool:
	return state != State.SLEEP and state != State.DEAD

func _physics_process(delta: float) -> void:
	_hint_left = maxf(_hint_left - delta, 0.0)
	if state == State.DEAD or player == null:
		return
	var to_player := player.global_position - global_position
	if state == State.SLEEP:
		if to_player.length() < WAKE:
			state = State.CHASE
			_timer = COOLDOWN * 0.5
		return
	if player.global_position.distance_to(home) > LEASH:
		reset()
		return
	match state:
		State.CHASE:
			_timer -= delta
			var dir := to_player.normalized() if to_player.length() > SLAM_RANGE * 0.6 else Vector2.ZERO
			velocity = dir * speed
			move_and_slide()
			if absf(dir.x) > 0.01:
				sprite.flip_h = dir.x < 0
			if to_player.length() < TOUCH:
				player.hurt(global_position)
			if _timer <= 0.0:
				_start(State.SLAM if to_player.length() < SLAM_RANGE else State.THROW)
		State.SLAM:
			_timer -= delta
			queue_redraw()
			if _timer <= 0.0:
				if global_position.distance_to(player.global_position) <= SLAM_RADIUS:
					player.hurt(global_position, 2)
				_end_attack()
		State.THROW:
			_timer -= delta
			if _timer <= 0.0:
				throw_at(player.global_position)
				_end_attack()

func _start(s: State) -> void:
	state = s
	_timer = SLAM_WINDUP if s == State.SLAM else THROW_WINDUP
	sprite.play("raise")

func _end_attack() -> void:
	state = State.CHASE
	_timer = COOLDOWN
	sprite.play("idle")
	queue_redraw()

## Lobs a boulder that lands on `at` after its flight. Returns it.
func throw_at(at: Vector2) -> Node2D:
	var b := Node2D.new()
	b.set_script(BOULDER)
	get_parent().add_child(b)
	b.launch(global_position + Vector2(0, -24), at)
	return b

func _draw() -> void:
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(1.0, 0.45))
	draw_circle(Vector2.ZERO, 11.0, Color(0, 0, 0, 0.3))  # shadow
	if state == State.SLAM:  # the slam's reach, filling up until it lands
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		var t := clampf(1.0 - _timer / SLAM_WINDUP, 0.0, 1.0)
		draw_circle(Vector2.ZERO, SLAM_RADIUS, Color(1, 0.2, 0.15, 0.12))
		draw_circle(Vector2.ZERO, SLAM_RADIUS * t, Color(1, 0.2, 0.15, 0.3))
		draw_arc(Vector2.ZERO, SLAM_RADIUS, 0.0, TAU, 48, Color(1, 0.3, 0.2, 0.9), 1.5)

func set_hover(on: bool) -> void:
	Highlight.set_on(self, on)

func take_hit(dmg := 1) -> void:
	if state == State.DEAD:
		return
	if state == State.SLEEP:
		state = State.CHASE
		_timer = COOLDOWN * 0.5
	if dmg < armor:
		sprite.modulate = Color(0.6, 0.6, 0.7)
		create_tween().tween_property(sprite, "modulate", Color.WHITE, 0.15)
		if _hint_left <= 0.0:
			PlayerData.notice.emit("Clink! Only an iron sword hurts the Golem.")
			FloatText.spawn(self, global_position + Vector2(0, -40), "Needs", load("res://art/icons/iron_sword.png"), Color(1.0, 0.55, 0.45))
			_hint_left = 4.0
		return
	hits -= dmg
	sprite.modulate = Color(1, 0.4, 0.4)
	create_tween().tween_property(sprite, "modulate", Color.WHITE, 0.15)
	if hits <= max_hits / 2 and not summoned:
		summoned = true
		for side in [-1, 1]:
			var s: Node2D = SKELETON.instantiate()
			get_parent().add_child(s)
			s.global_position = global_position + Vector2(24 * side, 6)
			minions.append(s)
		PlayerData.notice.emit("The Golem calls for help!")
	if hits <= 0:
		_die()

func _die() -> void:
	state = State.DEAD
	queue_redraw()
	collision_layer = 0
	if core:
		PlayerData.give(core)
	PlayerData.add_coins(coins)
	PlayerData.notice.emit("+%d coins" % coins)
	defeated.emit()
	PlayerData.win()
	var tw := create_tween()
	tw.tween_property(self, "modulate:a", 0.0, 1.0)
	tw.tween_callback(queue_free)

## Back to full health, asleep where it started. Called when the player dies or leaves the island.
func reset() -> void:
	if state == State.DEAD:
		return
	state = State.SLEEP
	hits = max_hits
	summoned = false
	for m in minions:
		if is_instance_valid(m):
			m.queue_free()
	minions.clear()
	velocity = Vector2.ZERO
	global_position = home
	sprite.play("idle")
	queue_redraw()

func _on_player_died(_lost: int) -> void:
	reset()
