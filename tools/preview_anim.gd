extends Node
## Preview animation: chup anh luc di, luc chem (vet luoi liem) va luc dung chieu.

func _shot(name: String) -> void:
	await RenderingServer.frame_post_draw
	var img: Image = get_viewport().get_texture().get_image()
	var path: String = "user://anim_%s.png" % name
	img.save_png(path)
	print("SAVED ", ProjectSettings.globalize_path(path))


func _report_pos(tag: String) -> void:
	var player: Node = get_node_or_null("Main/Player")
	if player == null:
		return
	var ct: Transform2D = get_viewport().get_canvas_transform()
	var pos: Vector2 = ct * (player as Node2D).global_position
	print("POS ", tag, " = ", pos, " anim=", (player.get_node("Sprite2D") as AnimatedSprite2D).animation)


func _ready() -> void:
	var main: Node = load("res://scenes/Main.tscn").instantiate()
	main.name = "Main"
	add_child(main)
	for i: int in 4:
		await get_tree().process_frame
	var player: Node = main.get_node("Player")

	# 1) dang di sang phai
	Input.action_press("move_right")
	await get_tree().create_timer(0.4).timeout
	await _report_pos("walk")
	await _shot("walk")

	# 2) vua chem: hien cung luoi liem
	Input.action_release("move_right")
	await get_tree().create_timer(0.15).timeout
	player.call("_attack")
	await get_tree().create_timer(0.06).timeout
	await _report_pos("slash")
	await _shot("slash")

	# 3) chieu 1 (Xoay Kiem): hao quang arcane
	await get_tree().create_timer(0.5).timeout
	player.call("_try_skill", 0)
	await get_tree().create_timer(0.12).timeout
	await _report_pos("spin")
	await _shot("spin")

	# 4) chieu 4 (Hoi Phuc): hao quang gold
	await get_tree().create_timer(0.6).timeout
	player.call("_try_skill", 3)
	await get_tree().create_timer(0.2).timeout
	await _report_pos("heal")
	await _shot("heal")

	# 5) Kiem chung sprite co ve ra khong: chup 2 anh giong het nhau, chi khac mau nhan vat.
	var sprite: AnimatedSprite2D = player.get_node("Sprite2D")
	var cam: Camera2D = player.get_node_or_null("Camera2D")
	if cam != null:
		cam.position_smoothing_enabled = false
		print("CAM zoom=", cam.zoom)
	var in_ten: String = "idle_side"
	sprite.sprite_frames.set_animation_speed(in_ten, 0.01)
	sprite.animation = in_ten
	sprite.frame = 0
	sprite.modulate = Color(1.0, 1.0, 1.0, 1.0)
	await get_tree().create_timer(0.6).timeout
	await _report_pos("cmp_white")
	await _shot("cmp_white")
	sprite.modulate = Color(0.0, 0.0, 0.0, 1.0)
	await get_tree().create_timer(0.3).timeout
	await _shot("cmp_black")

	get_tree().quit(0)
