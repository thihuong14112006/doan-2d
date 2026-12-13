extends Node
## Preview: quai co animation dung canh nguoi choi + menu tam dung (Esc).

func _shot(name: String) -> void:
	await RenderingServer.frame_post_draw
	var img: Image = get_viewport().get_texture().get_image()
	var path: String = "user://p6_%s.png" % name
	img.save_png(path)
	print("SAVED ", ProjectSettings.globalize_path(path))


func _ready() -> void:
	var main: Node = load("res://scenes/Main.tscn").instantiate()
	main.name = "Main"
	add_child(main)
	for i: int in 4:
		await get_tree().process_frame
	var player: Node2D = main.get_node("Player")

	# 1) Them 1 quai co animation ngay canh nguoi choi de chup hinh.
	var grunt: Node = load("res://scenes/Monster.tscn").instantiate()
	grunt.set("monster_type", "grunt")
	main.get_node("Monsters").add_child(grunt)
	(grunt as Node2D).global_position = player.global_position + Vector2(-26, 6)
	await get_tree().create_timer(0.9).timeout
	await _shot("monster")

	# 2) Mo menu tam dung bang Esc.
	var pause: Node = main.get_node("HUD/PauseMenu")
	var esc := InputEventAction.new()
	esc.action = "ui_cancel"
	esc.pressed = true
	pause.call("_unhandled_input", esc)
	await get_tree().create_timer(0.3).timeout
	await _shot("pause")

	get_tree().paused = false
	get_tree().quit(0)