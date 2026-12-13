extends Node2D
## Chup rieng tung vien dan tren nen toi de kiem chung hinh dang/mau.

var _world: Node2D


func _shot(name: String) -> void:
	await RenderingServer.frame_post_draw
	var img: Image = get_viewport().get_texture().get_image()
	var path: String = "user://proj_%s.png" % name
	img.save_png(path)
	print("SAVED ", ProjectSettings.globalize_path(path))


func _ready() -> void:
	var bg := ColorRect.new()
	bg.color = Color(0.06, 0.06, 0.09, 1.0)
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	var cam := Camera2D.new()
	cam.zoom = Vector2(4, 4)
	cam.enabled = true
	add_child(cam)
	_world = Node2D.new()
	add_child(_world)

	var orb: Node = load("res://scenes/Orb.tscn").instantiate()
	_world.add_child(orb)
	(orb as Node2D).global_position = Vector2.ZERO
	orb.call("launch", Vector2.RIGHT)
	await get_tree().create_timer(0.1).timeout
	await _shot("orb")
	orb.queue_free()

	var knife: Node = load("res://scenes/Knife.tscn").instantiate()
	_world.add_child(knife)
	(knife as Node2D).global_position = Vector2.ZERO
	knife.call("launch", Vector2.RIGHT)
	await get_tree().create_timer(0.02).timeout
	await _shot("knife")
	knife.queue_free()

	get_tree().quit(0)