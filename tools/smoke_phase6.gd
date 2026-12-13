extends Node
## Smoke test Phase 6: menu tam dung (Esc), luu/doc file luu, nhac nen, quai co animation.

var ok: bool = true


func _fail(msg: String) -> void:
	ok = false
	print("SMOKE_P6_FAIL ", msg)


func _esc() -> InputEventAction:
	var e := InputEventAction.new()
	e.action = "ui_cancel"
	e.pressed = true
	return e


func _ready() -> void:
	# Test van phai chay khi cay scene bi pause.
	process_mode = Node.PROCESS_MODE_ALWAYS
	GameState.clear_save()
	GameState.won = false

	# --- 1) Nhac nen (autoload) ---
	var music: Node = get_node_or_null("/root/Music")
	if music == null:
		_fail("thieu autoload Music")
	else:
		music.call("play", "dungeon")
		await get_tree().process_frame
		var stream: AudioStream = music.get("_player").stream if music.get("_player") != null else null
		print("SMOKE_P6 music current=", music.get("_current"), " stream=", stream != null)
		if music.get("_current") != "dungeon" or stream == null:
			_fail("nhac nen khong phat")
		music.call("play", "boss")
		await get_tree().process_frame
		if music.get("_current") != "boss":
			_fail("khong doi duoc sang nhac boss")

	# --- 2) Quai: loai co animation vs loai anh tinh ---
	var monster_scene: PackedScene = load("res://scenes/Monster.tscn")
	var grunt: Node = monster_scene.instantiate()
	grunt.set("monster_type", "grunt")
	add_child(grunt)
	var skeleton: Node = monster_scene.instantiate()
	skeleton.set("monster_type", "skeleton")
	add_child(skeleton)
	await get_tree().process_frame
	var grunt_anim: AnimatedSprite2D = grunt.get_node("Anim")
	var grunt_sprite: Sprite2D = grunt.get_node("Sprite2D")
	if not grunt_anim.visible or grunt_sprite.visible:
		_fail("quai grunt phai dung AnimatedSprite2D")
	if not grunt_anim.is_playing() or not grunt_anim.sprite_frames.has_animation("walk_down"):
		_fail("quai grunt khong chay animation")
	if not skeleton.get_node("Sprite2D").visible or skeleton.get_node("Anim").visible:
		_fail("quai skeleton phai dung anh tinh")
	print("SMOKE_P6 monster grunt_anim=", grunt_anim.animation, " skel_static=", skeleton.get_node("Sprite2D").visible)

	# --- 3) Menu tam dung trong HUD ---
	var main: Node = load("res://scenes/Main.tscn").instantiate()
	add_child(main)
	await get_tree().process_frame
	var pause: Node = main.get_node("HUD/PauseMenu")
	var pause_root: Control = pause.get_node("Root")
	if pause_root.visible:
		_fail("menu tam dung phai an luc dau")

	# Dong credit duoi thanh mau + khong con nhan huong dan WASD.
	var credit: Label = main.get_node("HUD/Root/CreditLabel")
	print("SMOKE_P6 credit=", credit.text)
	if credit.text != "Game làm bởi Bùi Thành Đạt":
		_fail("dong credit sai: " + credit.text)
	if main.get_node("HUD/Root").has_node("HintLabel"):
		_fail("van con nhan huong dan HintLabel")
	pause.call("_unhandled_input", _esc())
	await get_tree().process_frame
	if not pause_root.visible or not get_tree().paused:
		_fail("Esc phai mo menu va pause game")
	pause.call("_unhandled_input", _esc())
	await get_tree().process_frame
	if pause_root.visible or get_tree().paused:
		_fail("Esc lan 2 phai dong menu va chay tiep")

	# --- 4) Luu / doc file luu ---
	GameState.player_hp = 42
	GameState.kills = 7
	if not GameState.save_game():
		_fail("save_game tra ve false")
	if not GameState.has_save():
		_fail("has_save phai true sau khi luu")
	var data: Dictionary = GameState.read_save()
	print("SMOKE_P6 save=", data)
	if int(data.get("hp", -1)) != 42 or int(data.get("kills", -1)) != 7:
		_fail("noi dung file luu sai")
	GameState.clear_save()
	if GameState.has_save():
		_fail("clear_save khong xoa file")

	# --- 5) Menu chinh: nut "Tiep tuc" an/hien theo file luu ---
	var menu: Node = load("res://scenes/StartMenu.tscn").instantiate()
	add_child(menu)
	await get_tree().process_frame
	var cont: Button = menu.get_node("Panel/ContinueButton")
	if cont.visible:
		_fail("khong co file luu thi phai an nut Tiep tuc")
	GameState.player_hp = 55
	GameState.kills = 3
	GameState.save_game()
	menu.queue_free()
	await get_tree().process_frame
	var menu2: Node = load("res://scenes/StartMenu.tscn").instantiate()
	add_child(menu2)
	await get_tree().process_frame
	var cont2: Button = menu2.get_node("Panel/ContinueButton")
	if not cont2.visible:
		_fail("co file luu thi phai hien nut Tiep tuc")
	print("SMOKE_P6 continue_visible=", cont2.visible)
	GameState.clear_save()
	GameState.player_hp = GameState.max_hp
	GameState.kills = 0

	print("SMOKE_P6 ok=", ok)
	get_tree().paused = false
	get_tree().quit(0 if ok else 1)