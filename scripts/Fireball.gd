extends Area2D
## Hoa cau (chieu E): bay theo huong, trung quai gay sat thuong va no.

@export var damage: int = 50
@export var speed: float = 200.0
@export var lifetime: float = 1.5

const HIT_FX := "res://assets/store/free_pixel_effects/explosions/explosion-fire-32-a.tres"

var direction: Vector2 = Vector2.RIGHT


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	rotation = direction.angle()
	if has_node("Trail"):
		$Trail.play()


func _physics_process(delta: float) -> void:
	global_position += direction * speed * delta
	lifetime -= delta
	if lifetime <= 0.0:
		queue_free()


func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		return
	if body.is_in_group("monsters") and body.has_method("take_damage"):
		body.call("take_damage", damage, global_position)
	_boom()


func _boom() -> void:
	var fx := AnimatedSprite2D.new()
	fx.sprite_frames = load(HIT_FX)
	get_parent().add_child(fx)
	fx.global_position = global_position
	fx.play()
	fx.animation_finished.connect(fx.queue_free)
	queue_free()