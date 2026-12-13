extends Node
## Preview: nap StartMenu va mo bang huong dan de chup anh.

func _ready() -> void:
	var menu: Node = load("res://scenes/StartMenu.tscn").instantiate()
	add_child(menu)
	await get_tree().process_frame
	await get_tree().process_frame
	menu.get_node("Panel/HelpButton").emit_signal("pressed")
