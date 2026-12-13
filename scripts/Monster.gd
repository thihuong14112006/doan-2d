extends CharacterBody2D
## Quai: di lang vang quanh cho, duoi theo nguoi choi khi lai gan,
## gay sat thuong khi cham vao, chet thi hoi sinh sau vai giay.

@export var monster_type: String = "slime_green"
@export var aggro_range: float = 95.0
@export var contact_cooldown: float = 0.7
@export var respawn_time: float = 8.0

const TYPES := {
	"slime_green": {
		"texture": "res://assets/tiny_dungeon/Tiles/tile_0108.png",
		"hp": 50, "speed": 30.0, "damage": 8,
	},
	"slime_red": {
		"texture": "res://assets/tiny_dungeon/Tiles/tile_0115.png",
		"hp": 75, "speed": 36.0, "damage": 10,
	},
	"slime_blue": {
		"texture": "res://assets/tiny_dungeon/Tiles/tile_0116.png",
		"hp": 75, "speed": 32.0, "damage": 10,
	},
	"ghost": {
		"texture": "res://assets/tiny_dungeon/Tiles/tile_0121.png",
		"hp": 60, "speed": 44.0, "damage": 12,
	},
	"skeleton": {
		"texture": "res://assets/tiny_dungeon/Tiles/tile_0109.png",
		"hp": 100, "speed": 24.0, "damage": 15,
	},
}

@onready var sprite: Sprite2D = $Sprite2D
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


func _ready() -> void:
	add_to_group("monsters")
	var config: Dictionary = TYPES.get(monster_type, TYPES["slime_green"])
	_max_hp = int(config["hp"])
	_hp = _max_hp
	_speed = float(config["speed"])
	contact_damage = int(config["damage"])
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
		sprite.modulate = Color.WHITE if _flash <= 0.0 else Color(2.4, 2.4, 2.4)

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
		if absf(move_dir.x) > 0.01:
			sprite.flip_h = move_dir.x < 0.0
	move_and_slide()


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
	sprite.modulate = Color(2.4, 2.4, 2.4)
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
	sprite.visible = false
	bar.visible = false
	set_collision_layer_value(1, false)
	set_collision_mask_value(1, false)
	Sfx.play("monster_die")
	GameState.register_kill()


func _respawn() -> void:
	_dead = false
	_hp = _max_hp
	global_position = _home
	sprite.visible = true
	bar.visible = true
	sprite.modulate = Color.WHITE
	bar.call("set_health", _hp, _max_hp)
	set_collision_layer_value(1, true)
	set_collision_mask_value(1, true)


func _spawn_hit_fx() -> void:
	var fx := AnimatedSprite2D.new()
	fx.sprite_frames = load("res://assets/store/free_pixel_effects/hit-sparks/hit-spark-32-a.tres")
	get_parent().add_child(fx)
	fx.global_position = global_position + Vector2(0, -6)
	fx.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	fx.play()
	fx.animation_finished.connect(fx.queue_free)
