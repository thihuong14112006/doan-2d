extends Area2D
## Qua cau xanh (chieu 1): qua cau nang luong tron phat sang, bay cham va xuyen qua quai.
## Hinh qua cau ve bang code (quang sang + loi trang + 3 hat nang luong xoay).

@export var damage: int = 30
@export var speed: float = 150.0
@export var lifetime: float = 1.5
## So quai toi da bi xuyen qua truoc khi cau no.
@export var max_hits: int = 4

const HIT_FX := "res://assets/store/free_pixel_effects/hit-sparks/hit-spark-frost-32.tres"
const BOOM_FX := "res://assets/store/free_pixel_effects/explosions/explosion-frost-32.tres"

var direction: Vector2 = Vector2.RIGHT

var _hit: Dictionary = {}
var _hits: int = 0
var _t: float = 0.0
var _done: bool = false


func _ready() -> void:
	body_entered.connect(_on_body_entered)


func launch(dir: Vector2) -> void:
	direction = dir.normalized()


func _physics_process(delta: float) -> void:
	if _done:
		return
	global_position += direction * speed * delta
	lifetime -= delta
	if lifetime <= 0.0:
		_die(true)


func _process(delta: float) -> void:
	if _done:
		return
	_t += delta
	queue_redraw()


func _draw() -> void:
	var k: float = 1.0 + 0.08 * sin(_t * 9.0)
	# Quang sang ngoai -> loi trang.
	draw_circle(Vector2.ZERO, 11.0 * k, Color(0.30, 0.62, 1.0, 0.16))
	draw_circle(Vector2.ZERO, 8.0 * k, Color(0.40, 0.75, 1.0, 0.32))
	draw_circle(Vector2.ZERO, 5.8 * k, Color(0.60, 0.88, 1.0, 0.85))
	draw_circle(Vector2(-0.6, -0.8), 2.8 * k, Color(1.0, 1.0, 1.0, 0.95))
	# 3 hat nang luong xoay quanh qua cau.
	var a: float = _t * 6.5
	for i: int in 3:
		var ang: float = a + TAU * float(i) / 3.0
		var p: Vector2 = Vector2(cos(ang), sin(ang)) * 9.0 * k
		draw_circle(p, 1.6, Color(0.75, 0.94, 1.0, 0.9))


func _on_body_entered(node: Node2D) -> void:
	if _done or node.is_in_group("player"):
		return
	if node is StaticBody2D:
		_die(true)
		return
	if not node.is_in_group("monsters"):
		return
	var id: int = node.get_instance_id()
	if _hit.has(id):
		return
	_hit[id] = true
	_hits += 1
	if node.has_method("take_damage"):
		node.call("take_damage", damage, global_position)
	_spawn_hit_fx(HIT_FX, global_position)
	if _hits >= max_hits:
		_die(true)


func _die(boom: bool) -> void:
	if _done:
		return
	_done = true
	if boom:
		_spawn_hit_fx(BOOM_FX, global_position)
	queue_free()


func _spawn_hit_fx(path: String, pos: Vector2) -> void:
	if not ResourceLoader.exists(path):
		return
	var fx := AnimatedSprite2D.new()
	fx.sprite_frames = load(path)
	fx.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	get_parent().add_child(fx)
	fx.global_position = pos
	fx.play()
	fx.animation_finished.connect(fx.queue_free)