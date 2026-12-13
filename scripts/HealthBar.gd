extends Node2D
## Thanh mau nho ve bang code (khong can asset).
## Dung cho ca HUD (thanh to) lan tren dau quai (thanh nho).

@export var max_value: int = 50
@export var value: int = 50
@export var size_px: Vector2 = Vector2(16, 4)
## true: ve can giua node; false: ve tu goc node sang phai.
@export var centered: bool = true
@export var background_color: Color = Color(0.09, 0.1, 0.16, 0.95)
@export var fill_color: Color = Color(0.91, 0.27, 0.22)
@export var low_color: Color = Color(0.98, 0.68, 0.2)


func set_health(current: int, maximum: int) -> void:
	value = current
	max_value = maxi(maximum, 1)
	queue_redraw()


func _draw() -> void:
	var origin: Vector2 = Vector2(-size_px.x * 0.5, -size_px.y * 0.5) if centered else Vector2.ZERO
	draw_rect(Rect2(origin - Vector2.ONE, size_px + Vector2(2, 2)), Color(0, 0, 0, 0.55), true)
	draw_rect(Rect2(origin, size_px), background_color, true)
	var ratio: float = clampf(float(value) / float(max_value), 0.0, 1.0)
	if ratio > 0.0:
		var color: Color = fill_color.lerp(low_color, 1.0 - ratio)
		draw_rect(Rect2(origin, Vector2(size_px.x * ratio, size_px.y)), color, true)
