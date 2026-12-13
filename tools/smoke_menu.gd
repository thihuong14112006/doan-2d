extends Node
## Smoke test menu: co nut Huong dan, mo/dong bang duoc, 3 nut dung thu tu.

func _ready() -> void:
	var menu: Node = load("res://scenes/StartMenu.tscn").instantiate()
	add_child(menu)
	await get_tree().process_frame

	var ok: bool = true
	var panel: Node = menu.get_node("Panel")
	var names: Array[String] = []
	for child in panel.get_children():
		names.append(child.name)
	print("SMOKE_MENU buttons=", names)
	if names != ["ContinueButton", "StartButton", "HelpButton", "QuitButton"]:
		ok = false
		print("SMOKE_MENU_FAIL button order: ", names)
	# Khong co file luu -> nut "Tiep tuc" phai an.
	if (menu.get_node("Panel/ContinueButton") as Button).visible:
		ok = false
		print("SMOKE_MENU_FAIL ContinueButton hien khi khong co file luu")

	var help_root: Control = menu.get_node("Help")
	if help_root.visible:
		ok = false
		print("SMOKE_MENU_FAIL help visible at start")

	# Mo bang huong dan.
	(menu.get_node("Panel/HelpButton") as Button).emit_signal("pressed")
	await get_tree().process_frame
	await get_tree().process_frame
	if not help_root.visible:
		ok = false
		print("SMOKE_MENU_FAIL help not shown after press")

	# Kiem tra chu huong dan co bi tran ra ngoai khung khong.
	var body: Label = menu.get_node("Help/Box/Margin/VBox/Body")
	var need: Vector2 = body.get_minimum_size()
	var have: Vector2 = body.size
	print("SMOKE_MENU body_min=", need, " body_size=", have)
	if need.y > have.y + 1.0 or need.x > have.x + 1.0:
		ok = false
		print("SMOKE_MENU_FAIL help text overflow")

	# Dong bang nut Dong.
	(menu.get_node("Help/Box/Margin/VBox/CloseButton") as Button).emit_signal("pressed")
	await get_tree().process_frame
	if help_root.visible:
		ok = false
		print("SMOKE_MENU_FAIL help still visible after close")

	# Mo lai roi dong bang Esc.
	(menu.get_node("Panel/HelpButton") as Button).emit_signal("pressed")
	await get_tree().process_frame
	var esc := InputEventAction.new()
	esc.action = "ui_cancel"
	esc.pressed = true
	menu._unhandled_input(esc)
	await get_tree().process_frame
	if help_root.visible:
		ok = false
		print("SMOKE_MENU_FAIL Esc did not close help")

	print("SMOKE_MENU ok=", ok)
	get_tree().quit(0 if ok else 1)
