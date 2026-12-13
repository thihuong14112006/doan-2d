extends CharacterBody2D
## Quai: di lang vang quanh cho, duoi theo nguoi choi khi lai gan,
## gay sat thuong khi cham vao, chet thi hoi sinh sau vai giay.
## Co 2 kieu hien thi:
##  - "anim": true  -> dung animation 16x16 (idle/walk/hurt/death, pack Snoblin CC0)
##  - "anim": false -> dung anh tinh cua Kenney, them nhun/nhay + ngat dieu khi chet

@export var monster_type: String = "slime_green"
@export var aggro_range: float = 95.0
@export var contact_cooldown: float = 0.7
@export var respawn_time: float = 8.0

const TYPES := {
	"slime_green": {
		"texture": "res://assets/tiny_dungeon/Tiles/tile_0108.png",
		"hp": 50, "speed": 30.0, "damage": 8, "anim": false,
	},
	"slime_red": {
		"texture": "res://assets/tiny_dungeon/Tiles/tile_0115.png",
		"hp": 75, "speed": 36.0, "damage": 10, "anim": false,
	},
	"slime_blue": {
		"texture": "res://assets/tiny_dungeon/Tiles/tile_0116.png",
		"hp": 75, "speed": 32.0, "damage": 10, "anim": false,
	},
	"ghost": {
		"texture": "res://assets/tiny_dungeon/Tiles/tile_0121.png",
		"hp": 60, "speed": 44.0, "damage": 12, "anim": false,
	},
	"skeleton": {
		"texture": "res://assets/tiny_dungeon/Tiles/tile_0109.png",
		"hp": 100, "speed": 24.0, "damage": 15, "anim": false,
	},
	## Quai co animation day du (nhan vat do cua pack Snoblin).
	"grunt": {
		"texture": "", "hp": 90, "speed": 36.0, "damage": 14, "anim": true,
	},
	"grunt_brute": {
		"texture": "", "hp": 150, "speed": 28.0, "damage": 18, "anim": true,
	},
}

const HIT_FX := "res://assets/store/free_pixel_effects/hit-sparks/hit-spark-32-a.tres"
const HURT_TIME: float = 0.28

@onready var sprite: Sprite2D = $Sprite2D
@onready var anim: AnimatedSprite2D = $Anim
@onready var bar: Node2D = $HealthBar

var contact_damage: int = 10

var _hp: int = 1
var _max_hp: int = 1
var _speed: float = 20.0
var _home: Vector2 = Vector2.ZERO
var _dead: bool = false
var _respawn_left: float = 0.0
var _flash: float = 0.0
var _contact_timer: float = 0.0
var _wander_timer: float = 0.0
var _wander_dir: Vector2 = Vector2.ZERO
var _animated: bool = false
var _facing: Vector2 = Vector2.DOWN
var _hurt_left: float = 0.0
var _anim_name: String = ""
var _bob_time: float = 0.0
var _base_offset: Vector2 = Vector2(0, -3)


func _ready() -> void:
	add_to_group("monsters")
	var config: Dictionary = TYPES.get(monster_type, TYPES["slime_green"])
	_max_hp = int(config["hp"])
	_hp = _max_hp
	_speed = float(config["speed"])
	contact_damage = int(config["damage"])
	_animated = bool(config.get("anim", false))
	_base_offset = sprite.offset
	if _animated:
		sprite.visible = false
		anim.visible = true
		anim.play("idle_down")
	else:
		sprite.texture = load(str(config["texture"])) as Texture2D
	_home = global_position
	_wander_dir = Vector2.from_angle(randf() * TAU)
	bar.call("set_health", _hp, _max_hp)


func _physics_process(delta: float) -> void:
	if _dead:
		_respawn_left -= delta
		if _respawn_left <= 0.0:
			_respawn()
		return

	if _flash > 0.0:
		_flash = maxf(_flash - delta, 0.0)
		if _flash <= 0.0:
			sprite.modulate = Color.WHITE
			anim.modulate = Color.WHITE
	if _hurt_left > 0.0:
		_hurt_left = maxf(_hurt_left - delta, 0.0)

	var target: Node2D = _find_player()
	var move_dir := Vector2.ZERO

	if target != null:
		var to_target: Vector2 = target.global_position - global_position
		if to_target.length() < aggro_range:
			move_dir = to_target.normalized()
			if to_target.length() < 15.0:
				_contact_timer -= delta
				if _contact_timer <= 0.0:
					_contact_timer = contact_cooldown
					if target.has_method("take_damage"):
						target.call("take_damage", contact_damage, global_position)
			else:
				_contact_timer = 0.0
		else:
			_contact_timer = 0.0
			move_dir = _wander(delta)
	else:
		move_dir = _wander(delta)

	if move_dir == Vector2.ZERO:
		velocity = Vector2.ZERO
	else:
		velocity = move_dir * _speed
		_facing = move_dir.normalized()
	move_and_slide()

	_update_look(delta, move_dir != Vector2.ZERO)


func _update_look(delta: float, moving: bool) -> void:
	if _animated:
		var dir: String = _dir_name(_facing)
		var next: String = "idle_" + dir
		if _hurt_left > 0.0:
			next = "hurt_" + dir
		elif moving:
			next = "walk_" + dir
		if next != _anim_name or not anim.is_playing():
			_anim_name = next
			anim.play(next)
		if dir == "side":
			anim.flip_h = _facing.x < 0.0
		return

	# Anh tinh: nhun nhay khi di + nghieng nhe, cho do "chet cung".
	if moving:
		_bob_time += delta * 12.0
		var s: float = sin(_bob_time)
		sprite.offset = _base_offset + Vector2(0.0, -absf(s) * 1.2)
		sprite.scale = Vector2(1.0 - 0.06 * s, 1.0 + 0.08 * s)
		if absf(_facing.x) > 0.01:
			sprite.flip_h = _facing.x < 0.0
	else:
		sprite.offset = _base_offset
		sprite.scale = Vector2.ONE


func _dir_name(dir: Vector2) -> String:
	if absf(dir.x) > absf(dir.y):
		return "side"
	return "down" if dir.y >= 0.0 else "up"


func _wander(delta: float) -> Vector2:
	_wander_timer -= delta
	if _wander_timer <= 0.0:
		_wander_timer = randf_range(1.0, 2.5)
		if global_position.distance_to(_home) > 24.0:
			_wander_dir = (_home - global_position).normalized() * 0.6
		else:
			_wander_dir = Vector2.from_angle(randf() * TAU) * 0.5
	return _wander_dir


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
	bar.call("set_health", maxi(_hp, 0), _max_hp)
	_flash = 0.14
	_hurt_left = HURT_TIME
	sprite.modulate = Color(2.4, 2.4, 2.4)
	anim.modulate = Color(2.4, 2.4, 2.4)
	Sfx.play("hit")
	_spawn_hit_fx()
	if from_position.is_finite():
		move_and_collide((global_position - from_position).normalized() * 5.0)
	if _hp <= 0:
		_die()


func _die() -> void:
	_dead = true
	_respawn_left = respawn_time
	velocity = Vector2.ZERO
	_hurt_left = 0.0
	bar.visible = false
	set_collision_layer_value(1, false)
	set_collision_mask_value(1, false)
	Sfx.play("monster_die")
	GameState.register_kill()

	if _animated:
		# Chay animation chet (3 khung) roi bien mat.
		var dir: String = _dir_name(_facing)
		_anim_name = "death_" + dir
		anim.play(_anim_name)
		var tween := create_tween()
		tween.tween_interval(0.45)
		tween.tween_callback(func() -> void: anim.visible = false)
		return

	# Anh tinh: loe trang -> xoay + thu nho + mo dan (nhin ro la "ngat dieu").
	sprite.modulate = Color(2.4, 2.4, 2.4)
	var t := create_tween()
	t.tween_property(sprite, "scale", Vector2(1.5, 1.5), 0.1)
	t.tween_property(sprite, "rotation", PI * 0.6, 0.35)
	t.parallel().tween_property(sprite, "scale", Vector2(0.2, 0.2), 0.35)
	t.parallel().tween_property(sprite, "modulate:a", 0.0, 0.35)
	t.tween_callback(func() -> void: sprite.visible = false)


func _respawn() -> void:
	_dead = false
	_hp = _max_hp
	global_position = _home
	_hurt_left = 0.0
	_anim_name = ""
	sprite.visible = not _animated
	sprite.modulate = Color.WHITE
	sprite.rotation = 0.0
	sprite.scale = Vector2.ONE
	sprite.offset = _base_offset
	if _animated:
		anim.visible = true
		anim.modulate = Color.WHITE
		anim.play("idle_down")
	bar.visible = true
	bar.call("set_health", _hp, _max_hp)
	set_collision_layer_value(1, true)
	set_collision_mask_value(1, true)


func _spawn_hit_fx() -> void:
	if not ResourceLoader.exists(HIT_FX):
		return
	var fx := AnimatedSprite2D.new()
	fx.sprite_frames = load(HIT_FX)
	get_parent().add_child(fx)
	fx.global_position = global_position + Vector2(0, -6)
	fx.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	fx.play()
	fx.animation_finished.connect(fx.queue_free)