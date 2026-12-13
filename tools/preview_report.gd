extends Node
## Bao cao: vi tri thanh chieu + tung o trong viewport (de kiem chung goc duoi-phai).

func _ready() -> void:
	var main: Node = load("res://scenes/Main.tscn").instantiate()
	add_child(main)
	await get_tree().process_frame
	await get_tree().process_frame
	await get_tree().process_frame

	var vp: Vector2 = get_viewport().get_visible_rect().size
	var bar: Control = main.get_node("HUD/Root/SkillBar")
	print("REPORT viewport=", vp)
	print("REPORT skillbar rect=", bar.get_global_rect())
	var slots: Node = bar.get_node("Slots")
	for i in slots.get_child_count():
		var cell: Control = slots.get_child(i)
		print("REPORT slot ", i, " rect=", cell.get_global_rect(), " key=", cell.get_meta("icon") != null)
	print("REPORT bar_in_bottom_right=", bar.get_global_rect().end.x <= vp.x + 1 and bar.get_global_rect().end.y <= vp.y + 1)
	get_tree().quit(0)
