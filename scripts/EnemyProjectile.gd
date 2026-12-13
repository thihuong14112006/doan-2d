extends Area2D
## Riu bay cua boss: bay thang, trung nguoi choi gay sat thuong.

@export var damage: int = 8
@export var speed: float = 135.0
@export var lifetime: float = 3.0

var direction: Vector2 = Vector2.LEFT


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	rotation = direction.angle()


func launch(dir: Vector2) -> void:
	direction = dir.normalized()
	rotation = direction.angle()


func _physics_process(delta: float) -> void:
	global_position += direction * speed * delta
	lifetime -= delta
	if lifetime <= 0.0:
		queue_free()


func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("boss") or body.is_in_group("monsters"):
		return
	if body.is_in_group("player") and body.has_method("take_damage"):
		body.call("take_damage", damage, global_position)
		queue_free()
	elif body is StaticBody2D:
		queue_free()