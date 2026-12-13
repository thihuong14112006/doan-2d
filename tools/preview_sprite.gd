extends Node2D
## Preview rieng nhan vat (khong map, khong quai) de kiem chung sprite animation ve ra dung.

var _player: Node = null


func _ready() -> void:
	var bg := ColorRect.new()
	bg.color = Color(0.1, 0.1, 0.16, 1.0)
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	_player = load("res://scenes/Player.tscn").instantiate()
	add_child(_player)
	(_player as Node2D).global_position = Vector2.ZERO
	var cam := Camera2D.new()
	cam.zoom = Vector2(4, 4)
	cam.enabled = true
	add_child(cam)

	for i: int in 3:
		await get_tree().process_frame
	(_player.get_node("Sprite2D") as AnimatedSprite2D).sprite_frames.set_animation_speed("idle_side", 0.001)
	(_player.get_node("Sprite2D") as AnimatedSprite2D).sprite_frames.set_animation_speed("walk_side", 0.001)

	await _pose("idle_side", 0, Color(1, 1, 1, 1), "spr_idle_white")
	await _pose("idle_side", 0, Color(0, 0, 0, 1), "spr_idle_black")
	await _pose("walk_side", 0, Color(1, 1, 1, 1), "spr_walk0")
	await _pose("walk_side", 2, Color(1, 1, 1, 1), "spr_walk2")
	await _pose("walk_down", 0, Color(1, 1, 1, 1), "spr_walk_down")
	get_tree().quit(0)


func _pose(anim: String, frame: int, col: Color, name: String) -> void:
	var sprite: AnimatedSprite2D = _player.get_node("Sprite2D")
	sprite.modulate = col
	sprite.animation = anim
	sprite.frame = frame
	await get_tree().create_timer(0.25).timeout
	await RenderingServer.frame_post_draw
	var img: Image = get_viewport().get_texture().get_image()
	img.save_png("user://%s.png" % name)
	print("SAVED ", name, " anim=", anim, " frame=", frame)
