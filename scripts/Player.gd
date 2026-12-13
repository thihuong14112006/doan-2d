extends CharacterBody2D
## Nguoi choi: di chuyen WASD/mui ten, chem quai bang Space hoac chuot trai.
## 4 chieu: 1 (Xoay Kiem), 2 (Luot Chem), 3 (Hoa Cau), 4 (Hoi Phuc).
## Animation lay tu pack "Top-Down Prototype Character" (idle/walk/hurt/death x 3 huong).

@export var speed: float = 100.0
@export var attack_damage: int = 25
@export var attack_cooldown: float = 0.35
@export var invuln_time: float = 0.8
@export var bob_amplitude: float = 1.0
@export var bob_speed: float = 14.0
@export var respawn_delay: float = 2.0
## Thoi gian giu tu the "trung don" truoc khi quay lai idle/walk.
@export var hurt_anim_time: float = 0.3

const SLASH_SCENE := preload("res://scenes/Slash.tscn")
const FIREBALL_SCENE := preload("res://scenes/Fireball.tscn")

const FX_SPIN := "res://assets/store/free_pixel_effects/magic/magic-arcane-48.tres"
const FX_HEAL := "res://assets/store/free_pixel_effects/magic/magic-holy-32.tres"
const FX_DASH := "res://assets/store/free_pixel_effects/hit-sparks/hit-spark-white-32.tres"
## Hieu ung vong lap (pack Free Pixel Loops, CC0) cho cac chieu.
const LOOP_SPIN := "res://assets/store/free_pixel_loops/auras/aura-arcane-48.tres"
const LOOP_HEAL := "res://assets/store/free_pixel_loops/auras/aura-gold-48.tres"
const LOOP_DASH := "res://assets/store/free_pixel_loops/flames/flame-fire-32.tres"

@onready var sprite: AnimatedSprite2D = $Sprite2D


var facing: Vector2 = Vector2.DOWN
## Hoi chieu con lai cua 4 chieu (giay).
var skill_cd: Array[float] = [0.0, 0.0, 0.0, 0.0]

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
var _hurt_left: float = 0.0
var _anim_name: String = ""

var _dash_time: float = 0.0
var _dash_dir: Vector2 = Vector2.DOWN
var _dash_speed: float = 280.0
var _dash_damage: int = 30
var _dash_hit: Dictionary = {}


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

	for i: int in skill_cd.size():
		if skill_cd[i] > 0.0:
			skill_cd[i] = maxf(skill_cd[i] - delta, 0.0)

	if _invuln > 0.0:
		_invuln = maxf(_invuln - delta, 0.0)
		var blink: bool = fmod(_invuln, 0.16) < 0.08
		sprite.modulate.a = 1.0 if (blink or _invuln <= 0.0) else 0.35
	if _attack_timer > 0.0:
		_attack_timer = maxf(_attack_timer - delta, 0.0)
	if _hurt_left > 0.0:
		_hurt_left = maxf(_hurt_left - delta, 0.0)

	# Luot (dash) uu tien tuyet doi trong luc dang luot.
	if _dash_time > 0.0:
		_dash_time -= delta
		velocity = _dash_dir * _dash_speed
		move_and_slide()
		_dash_damage_tick()
		_update_sprite_offset(delta, true)
		_update_anim(true)
		if _dash_time <= 0.0:
			_dash_hit.clear()
		return

	for i: int in 4:
		if Input.is_action_just_pressed("skill_%d" % (i + 1)):
			_try_skill(i)

	var direction: Vector2 = Input.get_vector("move_left", "move_right", "move_up", "move_down")
	velocity = direction * speed
	move_and_slide()

	var moving: bool = direction.length_squared() > 0.0
	if moving:
		facing = direction.normalized()
	_update_anim(moving)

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


func _dir_name(dir: Vector2) -> String:
	# Huong animation: trai/phai dung chung "side" (lat hinh khi di sang trai).
	if absf(dir.x) > absf(dir.y):
		return "side"
	return "down" if dir.y >= 0.0 else "up"


func _play_anim(anim: String) -> void:
	if anim == _anim_name and sprite.is_playing():
		return
	_anim_name = anim
	sprite.play(anim)


func _update_anim(moving: bool) -> void:
	var dir: String = _dir_name(facing)
	if _hurt_left > 0.0:
		_play_anim("hurt_" + dir)
	elif moving:
		_play_anim("walk_" + dir)
	else:
		_play_anim("idle_" + dir)
	# Chi lat hinh voi huong nghieng (hinh ve dang quay sang phai).
	if dir == "side":
		sprite.flip_h = facing.x < 0.0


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


# --- KY NANG ---------------------------------------------------------------

func _try_skill(slot: int) -> void:
	if slot < 0 or slot >= SkillDB.SKILLS.size():
		return
	if skill_cd[slot] > 0.0:
		return
	var data: Dictionary = SkillDB.SKILLS[slot]
	var cd: float = float(data["cooldown"])
	skill_cd[slot] = cd
	GameState.skill_used.emit(slot, cd)
	match str(data["effect"]):
		"spin":
			_skill_spin(data)
		"dash":
			_skill_dash(data)
		"fireball":
			_skill_fireball(data)
		"heal":
			_skill_heal(data)


func _skill_spin(data: Dictionary) -> void:
	_lunge = 1.0
	_lunge_dir = facing
	var dmg: int = int(data["damage"])
	for m: Node in get_tree().get_nodes_in_group("monsters"):
		if m is Node2D and global_position.distance_to((m as Node2D).global_position) <= 52.0:
			if m.has_method("take_damage"):
				m.call("take_damage", dmg, global_position)
	_spawn_fx(FX_SPIN, global_position, 0.0, 1.0)
	_spawn_loop(LOOP_SPIN, global_position, 1.0, 0.6)
	Sfx.play("slash")


func _skill_dash(data: Dictionary) -> void:
	_dash_time = 0.2
	_dash_dir = facing
	_dash_damage = int(data["damage"])
	_dash_hit.clear()
	_invuln = maxf(_invuln, 0.25)
	_spawn_fx(FX_DASH, global_position, facing.angle(), 1.0)
	_spawn_loop(LOOP_DASH, global_position, 1.0, 0.35)
	Sfx.play("slash")


func _dash_damage_tick() -> void:
	for m: Node in get_tree().get_nodes_in_group("monsters"):
		if not (m is Node2D):
			continue
		var id: int = m.get_instance_id()
		if _dash_hit.has(id):
			continue
		if global_position.distance_to((m as Node2D).global_position) <= 22.0:
			_dash_hit[id] = true
			if m.has_method("take_damage"):
				m.call("take_damage", _dash_damage, global_position)


func _skill_fireball(data: Dictionary) -> void:
	var fb: Node = FIREBALL_SCENE.instantiate()
	fb.set("damage", int(data["damage"]))
	fb.set("direction", facing)
	get_parent().add_child(fb)
	fb.global_position = global_position + facing * 16.0
	Sfx.play("slash")


func _skill_heal(_data: Dictionary) -> void:
	GameState.heal(40)
	_spawn_fx(FX_HEAL, global_position + Vector2(0, -6), 0.0, 1.0)
	_spawn_loop(LOOP_HEAL, global_position + Vector2(0, -2), 1.0, 0.9)
	Sfx.play("start")


func _spawn_fx(frames_path: String, pos: Vector2, rot: float, scl: float) -> void:
	if not ResourceLoader.exists(frames_path):
		return
	var fx := AnimatedSprite2D.new()
	fx.sprite_frames = load(frames_path)
	fx.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	fx.rotation = rot
	fx.scale = Vector2(scl, scl)
	get_parent().add_child(fx)
	fx.global_position = pos
	fx.play()
	fx.animation_finished.connect(fx.queue_free)


## Hieu ung vong lap: chay lien tuc roi tu huy sau `duration` giay.
func _spawn_loop(frames_path: String, pos: Vector2, scl: float, duration: float) -> void:
	if not ResourceLoader.exists(frames_path):
		return
	var fx := AnimatedSprite2D.new()
	fx.sprite_frames = load(frames_path)
	fx.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	fx.scale = Vector2(scl, scl)
	get_parent().add_child(fx)
	fx.global_position = pos
	fx.play()
	await get_tree().create_timer(duration).timeout
	if is_instance_valid(fx):
		fx.queue_free()


func take_damage(amount: int, _from_position: Vector2 = Vector2.INF) -> void:
	if _dead or _invuln > 0.0:
		return
	_invuln = invuln_time
	_hurt_left = hurt_anim_time
	GameState.damage_player(amount)
	Sfx.play("hurt")
	if GameState.player_hp <= 0:
		_die()


func _die() -> void:
	_dead = true
	_respawn_left = respawn_delay
	velocity = Vector2.ZERO
	_hurt_left = 0.0
	_play_anim("death_" + _dir_name(facing))
	sprite.modulate = Color(1, 1, 1, 1)
	Sfx.play("monster_die")


func _respawn() -> void:
	_dead = false
	_invuln = invuln_time
	_hurt_left = 0.0
	_anim_name = ""
	sprite.modulate = Color.WHITE
	sprite.play("idle_down")
	GameState.set_hp(GameState.max_hp)
	for i: int in skill_cd.size():
		skill_cd[i] = 0.0
	GameState.skills_reset.emit()
	_place_at_spawn("SpawnStart")