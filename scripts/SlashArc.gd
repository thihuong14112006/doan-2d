extends Node2D
## Vet chem (luoi liem) ve bang code: quet 1 cung tron, loe sang roi tat.
## Node duoc dat trong Slash.tscn nen da xoay theo huong chem.

@export var inner_radius: float = 5.0
@export var outer_radius: float = 17.0
@export var arc_span: float = 1.8
@export var life: float = 0.22
@export var glow_color: Color = Color(0.75, 0.85, 1.0, 1.0)
## Tam cung: lech ve phia truoc mat (theo truc -Y cua Slash).
@export var pivot: Vector2 = Vector2(0.0, -12.0)

var _t: float = 0.0


func _process(delta: float) -> void:
	_t += delta
	if _t >= life:
		queue_free()
		return
	queue_redraw()


func _draw() -> void:
	var k: float = clampf(1.0 - _t / life, 0.0, 1.0)
	# Trong 45% dau: cung quet dan tu nho den het. Sau do chi mo dan.
	var grow: float = clampf(_t / (life * 0.45), 0.4, 1.0)
	var span: float = arc_span * grow
	var a0: float = -PI * 0.5 - span * 0.5
	var segs: int = 14
	var r: float = outer_radius * (0.92 + 0.16 * grow)
	var prev := Vector2.ZERO
	for i: int in segs + 1:
		var a: float = a0 + span * (float(i) / float(segs))
		var p: Vector2 = pivot + Vector2(cos(a), sin(a)) * r
		if i > 0:
			# Quang sang + luoi chinh.
			draw_line(prev, p, Color(glow_color.r, glow_color.g, glow_color.b, 0.30 * k), 7.0 + 3.0 * k, true)
			draw_line(prev, p, Color(1.0, 1.0, 1.0, 0.95 * k), 2.0 + 2.0 * k, true)
		prev = p
	# Vet mo nhat ben trong (nhu luoi kiem luot qua).
	var r2: float = inner_radius
	var prev2 := Vector2.ZERO
	for i: int in segs + 1:
		var a: float = a0 + span * (float(i) / float(segs))
		var p: Vector2 = pivot + Vector2(cos(a), sin(a)) * r2
		if i > 0:
			draw_line(prev2, p, Color(glow_color.r, glow_color.g, glow_color.b, 0.22 * k), 3.0, true)
		prev2 = p
