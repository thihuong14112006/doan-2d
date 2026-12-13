extends Area2D
## Vet chem: hien ra 1 luc, gay sat thuong 1 lan cho moi quai trong vung.

var damage: int = 25
var direction: Vector2 = Vector2.DOWN

@onready var sprite: Sprite2D = $Sprite2D


func _ready() -> void:
	# Anh vet chem huong len (-Y), xoay theo huong chem.
	rotation = direction.angle() + PI * 0.5
	sprite.scale = Vector2(0.8, 0.8)
	if has_node("Fx"):
		$Fx.play()

	var tween := create_tween().set_parallel(true)
	tween.tween_property(sprite, "scale", Vector2(1.4, 1.4), 0.22)
	# Giu ro mot luc roi moi mo dan nhanh (EASE_IN) cho de nhin.
	tween.tween_property(sprite, "modulate:a", 0.0, 0.24).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tween.chain().tween_callback(queue_free)

	# Cho vat ly cap nhat vung trung truoc khi gay sat thuong.
	await get_tree().physics_frame
	await get_tree().physics_frame
	for body: Node2D in get_overlapping_bodies():
		if body.is_in_group("monsters") and body.has_method("take_damage"):
			body.call("take_damage", damage, global_position)
