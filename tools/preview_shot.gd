extends Node
## Preview: nap Main, dung chieu 1 (de thay hoi chieu) roi luu anh viewport.

func _ready() -> void:
	var main: Node = load("res://scenes/Main.tscn").instantiate()
	add_child(main)
	await get_tree().process_frame
	await get_tree().process_frame
	await get_tree().process_frame
	var player: Node = main.get_node("Player")
	player.call("_try_skill", 0)
	await get_tree().create_timer(0.5).timeout
	await RenderingServer.frame_post_draw
	var img: Image = get_viewport().get_texture().get_image()
	var path: String = "user://shot_main.png"
	img.save_png(path)
	print("SAVED ", ProjectSettings.globalize_path(path), " size=", img.get_size())
	get_tree().quit(0)
