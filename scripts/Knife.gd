extends Area2D
## Dao nem (chieu 3): bay nhanh, xoay tron, trung 1 muc tieu roi cam xuong / bien mat.

@export var damage: int = 45
@export var speed: float = 340.0
@export var lifetime: float = 0.9
## Do xoay khi bay (radian/giay) — dao phi xoay tron.
@export var spin_speed: float = 16.0

const HIT_FX := "res://assets/store/free_pixel_effects/hit-sparks/hit-spark-32-a.tres"

var direction: Vector2 = Vector2.RIGHT

var _done: bool = false

@onready var sprite: Sprite2D = $Sprite2D


func _ready() -> void:
	body_entered.connect(_on_body_entered)


func launch(dir: Vector2) -> void:
	direction = dir.normalized()
	rotation = direction.angle() + PI * 0.5


func _physics_process(delta: float) -> void:
	if _done:
		return
	global_position += direction * speed * delta
	rotation += spin_speed * delta
	lifetime -= delta
	if lifetime <= 0.0:
		queue_free()


func _on_body_entered(node: Node2D) -> void:
	if _done or node.is_in_group("player"):
		return
	if node.is_in_group("monsters") and node.has_method("take_damage"):
		node.call("take_damage", damage, global_position)
		_finish()
	elif node is StaticBody2D:
		_finish()


func _finish() -> void:
	if _done:
		return
	_done = true
	if ResourceLoader.exists(HIT_FX):
		var fx := AnimatedSprite2D.new()
		fx.sprite_frames = load(HIT_FX)
		fx.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		get_parent().add_child(fx)
		fx.global_position = global_position
		fx.play()
		fx.animation_finished.connect(fx.queue_free)
	queue_free()