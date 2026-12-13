extends Area2D
## Vet chem: hien ra 1 luc (cung luoi liem ve bang code + tia lua), gay sat thuong 1 lan.

var damage: int = 25
var direction: Vector2 = Vector2.DOWN

@onready var fx: AnimatedSprite2D = $Fx


func _ready() -> void:
	# Node con "Arc" ve cung ve phia -Y, nen chi can xoay theo huong chem.
	rotation = direction.angle() + PI * 0.5
	fx.scale = Vector2(0.7, 0.7)
	fx.play()

	var tween := create_tween().set_parallel(true)
	tween.tween_property(fx, "scale", Vector2(1.1, 1.1), 0.2)
	# Giữ rõ một lúc rồi mờ dần nhanh cho dễ nhìn.
	tween.tween_property(fx, "modulate:a", 0.0, 0.24).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tween.chain().tween_callback(queue_free)

	# Cho vat ly cap nhat vung trung truoc khi gay sat thuong.
	await get_tree().physics_frame
	await get_tree().physics_frame
	for body: Node2D in get_overlapping_bodies():
		if body.is_in_group("monsters") and body.has_method("take_damage"):
			body.call("take_damage", damage, global_position)
