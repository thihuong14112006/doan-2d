extends Node
## Preview 2 chieu moi: qua cau xanh (1) va dao nem (3), chup anh luc dang bay.

func _shot(name: String) -> void:
	await RenderingServer.frame_post_draw
	var img: Image = get_viewport().get_texture().get_image()
	var path: String = "user://sk_%s.png" % name
	img.save_png(path)
	print("SAVED ", ProjectSettings.globalize_path(path))


func _ready() -> void:
	var main: Node = load("res://scenes/Main.tscn").instantiate()
	main.name = "Main"
	add_child(main)
	for i: int in 4:
		await get_tree().process_frame
	var player: Node = main.get_node("Player")

	# Dung chieu 1 (qua cau xanh) roi chup luc cau dang bay.
	player.call("_try_skill", 0)
	await get_tree().create_timer(0.25).timeout
	await _shot("orb")

	# Cho dao hoi chieu xong roi nem dao, chup luc dao dang bay.
	await get_tree().create_timer(0.8).timeout
	player.call("_try_skill", 2)
	await get_tree().create_timer(0.07).timeout
	await _shot("knife")

	get_tree().quit(0)