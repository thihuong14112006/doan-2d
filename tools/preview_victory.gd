extends Node
## Preview: nap Level3, giet boss ngay de chup man hinh CHIEN THANG.

func _ready() -> void:
	GameState.reset_run()
	var level: Node = load("res://scenes/Level3.tscn").instantiate()
	add_child(level)
	await get_tree().process_frame
	await get_tree().process_frame
	var boss: Node = level.get_node("Boss")
	boss.call("take_damage", 9999, boss.global_position)