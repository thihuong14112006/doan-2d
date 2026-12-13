extends CharacterBody2D
## Quy Vuong (boss man cuoi): duoi theo nguoi choi, lao toi va nem riu.

@export var max_hp: int = 420
@export var speed: float = 44.0
@export var contact_damage: int = 12
@export var aggro_range: float = 240.0
@export var contact_cooldown: float = 1.0
@export var dash_interval: float = 3.2
@export var dash_speed: float = 300.0
@export var dash_time: float = 0.32
## Thoi gian "lay da" truoc khi lao (bao truoc cho nguoi choi ne).
@export var windup_time: float = 0.3
@export var volley_interval: float = 2.6
@export var projectile_scene: PackedScene = preload("res://scenes/EnemyProjectile.tscn")

const HIT_FX := "res://assets/store/free_pixel_effects/hit-sparks/hit-spark-32-a.tres"

@onready var sprite: Sprite2D = $Sprite2D
@onready var bar: Node2D = $HealthBar

var _hp: int = 1
var _dead: bool = false
var _flash: float = 0.0
var _contact_timer: float = 0.0
var _dash_timer: float = 0.0
var _dashing: float = 0.0
var _dash_dir: Vector2 = Vector2.ZERO
var _volley_timer: float = 0.0
var _base_scale: Vector2 = Vector2.ONE
var _intro: float = 1.2
var _windup: float = 0.0
var _windup_dir: Vector2 = Vector2.ZERO
var _breath: float = 0.0


func _ready() -> void:
	add_to_group("monsters")
	add_to_group("boss")
	_hp = max_hp
	_base_scale = sprite.scale
	bar.call("set_health", _hp, max_hp)
	_dash_timer = 2.0
	_volley_timer = volley_interval


func is_alive() -> bool:
	return not _dead


func _physics_process(delta: float) -> void:
	if _dead:
		return

	if _flash > 0.0:
		_flash = maxf(_flash - delta, 0.0)
		sprite.modulate = Color.WHITE if _flash <= 0.0 else Color(2.6, 1.6, 1.6)
	if _dash_timer > 0.0:
		_dash_timer -= delta
	if _volley_timer > 0.0:
		_volley_timer -= delta

	# 1.2s mo man: dung yen cho nguoi choi dinh huong.
	if _intro > 0.0:
		_intro -= delta
		velocity = Vector2.ZERO
		move_and_slide()
		return

	var player: Node2D = _find_player()
	if player == null:
		velocity = Vector2.ZERO
		move_and_slide()
		return

	var to_player: Vector2 = player.global_position - global_position

	if _dashing > 0.0:
		_dashing -= delta
		velocity = _dash_dir * dash_speed
		move_and_slide()
		return

	# Lay da truoc khi lao: dung yen, nhap nhay do, phong to dan.
	if _windup > 0.0:
		_windup -= delta
		velocity = Vector2.ZERO
		var blink: bool = fmod(_windup, 0.16) < 0.08
		sprite.modulate = Color(2.0, 0.9, 0.9) if blink else Color.WHITE
		var k: float = clampf(1.0 - _windup / maxf(windup_time, 0.01), 0.0, 1.0)
		sprite.scale = _base_scale * (1.0 + 0.14 * k)
		move_and_slide()
		if _windup <= 0.0:
			sprite.modulate = Color.WHITE
			sprite.scale = _base_scale
			_dashing = dash_time
			_dash_dir = _windup_dir
			Sfx.play("slash")
		return

	if _dash_timer <= 0.0 and to_player.length() < aggro_range and to_player.length() > 48.0:
		_dash_timer = dash_interval
		_windup = windup_time
		_windup_dir = to_player.normalized()
		return

	if _volley_timer <= 0.0 and to_player.length() < aggro_range:
		_volley_timer = volley_interval
		_shoot_volley(player)

	var dir := Vector2.ZERO
	if to_player.length() < aggro_range:
		dir = to_player.normalized()
		if to_player.length() < 30.0:
			_contact_timer -= delta
			if _contact_timer <= 0.0:
				_contact_timer = contact_cooldown
				if player.has_method("take_damage"):
					player.call("take_damage", contact_damage, global_position)
		else:
			_contact_timer = 0.0

	velocity = dir * speed
	if absf(dir.x) > 0.01:
		sprite.flip_h = dir.x < 0.0
	# Tho nhe (phong to/thu nho) cho boss "song dong".
	_breath += delta
	if dir != Vector2.ZERO:
		sprite.scale = _base_scale * (1.0 + 0.035 * sin(_breath * 4.0))
	move_and_slide()


func _shoot_volley(player: Node2D) -> void:
	if projectile_scene == null:
		return
	var base: Vector2 = (player.global_position - global_position).normalized()
	for i: int in 3:
		var proj: Node = projectile_scene.instantiate()
		get_parent().add_child(proj)
		proj.global_position = global_position + base * 22.0
		proj.call("launch", base.rotated(-0.3 + 0.3 * i))
	Sfx.play("slash")


func _find_player() -> Node2D:
	var players: Array[Node] = get_tree().get_nodes_in_group("player")
	if players.is_empty():
		return null
	var player: Node2D = players[0]
	if player.has_method("is_alive") and not bool(player.call("is_alive")):
		return null
	return player


func take_damage(amount: int, from_position: Vector2 = Vector2.INF) -> void:
	if _dead:
		return
	_hp -= amount
	bar.call("set_health", maxi(_hp, 0), max_hp)
	_flash = 0.12
	sprite.modulate = Color(2.6, 1.6, 1.6)
	Sfx.play("hit")
	_spawn_hit_fx()
	if from_position.is_finite():
		move_and_collide((global_position - from_position).normalized() * 4.0)
	if _hp <= 0:
		_die()


func _die() -> void:
	_dead = true
	velocity = Vector2.ZERO
	bar.visible = false
	set_collision_layer_value(1, false)
	set_collision_mask_value(1, false)
	Sfx.play("monster_die")
	GameState.register_kill()
	var tween := create_tween()
	tween.tween_property(sprite, "scale", _base_scale * 1.8, 0.3)
	tween.parallel().tween_property(sprite, "modulate:a", 0.0, 0.4)
	tween.tween_callback(_on_defeated)


func _on_defeated() -> void:
	sprite.visible = false
	GameState.trigger_victory()


func _spawn_hit_fx() -> void:
	var fx := AnimatedSprite2D.new()
	fx.sprite_frames = load(HIT_FX)
	get_parent().add_child(fx)
	fx.global_position = global_position + Vector2(0, -8)
	fx.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	fx.play()
	fx.animation_finished.connect(fx.queue_free)