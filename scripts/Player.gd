extends CharacterBody2D
## Nguoi choi: di chuyen WASD/mui ten, chem quai bang Space hoac chuot trai.

@export var speed: float = 100.0
@export var attack_damage: int = 25
@export var attack_cooldown: float = 0.35
@export var invuln_time: float = 0.8
@export var bob_amplitude: float = 1.0
@export var bob_speed: float = 14.0
@export var respawn_delay: float = 2.0

const SLASH_SCENE := preload("res://scenes/Slash.tscn")

@onready var sprite: Sprite2D = $Sprite2D

var facing: Vector2 = Vector2.DOWN

var _bob_time: float = 0.0
var _bob_weight: float = 0.0
var _base_offset: Vector2 = Vector2.ZERO
var _base_scale_y: float = 1.0
var _attack_timer: float = 0.0
var _invuln: float = 0.0
var _step_timer: float = 0.0
var _lunge: float = 0.0
var _lunge_dir: Vector2 = Vector2.DOWN
var _dead: bool = false
var _respawn_left: float = 0.0


func _ready() -> void:
	add_to_group("player")
	_base_offset = sprite.offset
	_base_scale_y = sprite.scale.y
	if GameState.player_hp <= 0:
		GameState.set_hp(GameState.max_hp)
	_place_at_spawn(GameState.next_spawn)


func is_alive() -> bool:
	return not _dead


func _place_at_spawn(spawn_name: String) -> void:
	var level: Node = get_parent()
	if spawn_name == "" or not level.has_node("Spawns/" + spawn_name):
		return
	var marker: Node2D = level.get_node("Spawns/" + spawn_name)
	global_position = marker.global_position


func _physics_process(delta: float) -> void:
	if _dead:
		_respawn_left -= delta
		if _respawn_left <= 0.0:
			_respawn()
		return

	if _invuln > 0.0:
		_invuln = maxf(_invuln - delta, 0.0)
		var blink: bool = fmod(_invuln, 0.16) < 0.08
		sprite.modulate.a = 1.0 if (blink or _invuln <= 0.0) else 0.35
	if _attack_timer > 0.0:
		_attack_timer = maxf(_attack_timer - delta, 0.0)

	var direction: Vector2 = Input.get_vector("move_left", "move_right", "move_up", "move_down")
	velocity = direction * speed
	move_and_slide()

	var moving: bool = direction.length_squared() > 0.0
	if moving:
		facing = direction.normalized()
	if absf(direction.x) > 0.01:
		sprite.flip_h = direction.x < 0.0

	if moving:
		_step_timer -= delta
		if _step_timer <= 0.0:
			_step_timer = 0.32
			Sfx.play("step")
	else:
		_step_timer = 0.0

	if Input.is_action_just_pressed("attack"):
		_attack()

	_update_sprite_offset(delta, moving)


func _update_sprite_offset(delta: float, moving: bool) -> void:
	_bob_weight = lerpf(_bob_weight, 1.0 if moving else 0.0, clampf(delta * 12.0, 0.0, 1.0))
	if moving:
		_bob_time += delta * bob_speed
	var bob: float = sin(_bob_time) * bob_amplitude * _bob_weight
	_lunge = maxf(_lunge - delta * 8.0, 0.0)
	sprite.offset = _base_offset + Vector2(0.0, bob) + _lunge_dir * (_lunge * 3.0)
	sprite.scale.y = _base_scale_y + bob * 0.05


func _attack() -> void:
	if _attack_timer > 0.0:
		return
	_attack_timer = attack_cooldown
	_lunge = 1.0
	_lunge_dir = facing

	var slash: Node2D = SLASH_SCENE.instantiate()
	slash.set("damage", attack_damage)
	slash.set("direction", facing)
	get_parent().add_child(slash)
	slash.global_position = global_position + facing * 10.0
	Sfx.play("slash")


func take_damage(amount: int, _from_position: Vector2 = Vector2.INF) -> void:
	if _dead or _invuln > 0.0:
		return
	_invuln = invuln_time
	GameState.damage_player(amount)
	Sfx.play("hurt")
	if GameState.player_hp <= 0:
		_die()


func _die() -> void:
	_dead = true
	_respawn_left = respawn_delay
	velocity = Vector2.ZERO
	sprite.modulate = Color(1, 1, 1, 0.35)
	Sfx.play("monster_die")


func _respawn() -> void:
	_dead = false
	_invuln = invuln_time
	sprite.modulate = Color.WHITE
	GameState.set_hp(GameState.max_hp)
	_place_at_spawn("SpawnStart")
