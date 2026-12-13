extends Node
## Smoke test animation: kiem tra hero.tres, trang thai anim cua Player, vet chem, VFX vong lap.

const LOOPS: Array[String] = [
	"res://assets/store/free_pixel_loops/auras/aura-arcane-48.tres",
	"res://assets/store/free_pixel_loops/auras/aura-gold-48.tres",
	"res://assets/store/free_pixel_loops/flames/flame-fire-32.tres",
]

var ok: bool = true


func _fail(msg: String) -> void:
	ok = false
	print("SMOKE_ANIM_FAIL ", msg)


func _ready() -> void:
	# 1) Sheet da xuat thanh SpriteFrames dung so frame chua?
	var frames: SpriteFrames = load("res://assets/store/snoblin_topdown/anim/hero.tres")
	var want: Dictionary = {"idle": 2, "walk": 4, "hurt": 2, "death": 3}
	print("SMOKE_ANIM anims=", frames.get_animation_names() if frames else "NULL")
	for group: String in want:
		for dir: String in ["down", "side", "up"]:
			var name: String = "%s_%s" % [group, dir]
			if not frames.has_animation(name):
				_fail("thieu animation " + name)
				continue
			var n: int = frames.get_frame_count(name)
			if n != int(want[group]):
				_fail("%s co %d frame (mong doi %d)" % [name, n, int(want[group])])
			if group == "death" and frames.get_animation_loop(name):
				_fail("death khong duoc lap")

	# 2) VFX vong lap moi tai ve co nap duoc khong?
	for path: String in LOOPS:
		if not ResourceLoader.exists(path):
			_fail("khong thay " + path)
			continue
		var f: SpriteFrames = load(path)
		if f == null or f.get_animation_names().is_empty():
			_fail("nap loi " + path)

	# 3) Player: idle -> walk theo huong -> hurt -> chet.
	var main: Node = load("res://scenes/Main.tscn").instantiate()
	add_child(main)
	await get_tree().process_frame
	await get_tree().physics_frame
	var player: Node = main.get_node("Player")
	var sprite: AnimatedSprite2D = player.get_node("Sprite2D")
	print("SMOKE_ANIM node=", sprite.get_class(), " anim=", sprite.animation, " playing=", sprite.is_playing())
	if sprite.get_class() != "AnimatedSprite2D":
		_fail("Player khong dung AnimatedSprite2D")
	if sprite.animation != "idle_down":
		_fail("luc dau phai la idle_down, dang la " + str(sprite.animation))

	# di sang phai
	Input.action_press("move_right")
	await get_tree().physics_frame
	await get_tree().physics_frame
	if sprite.animation != "walk_side" or sprite.flip_h:
		_fail("di phai phai la walk_side khong lat, dang la %s flip=%s" % [sprite.animation, sprite.flip_h])
	# di sang trai (lat hinh)
	Input.action_release("move_right")
	Input.action_press("move_left")
	await get_tree().physics_frame
	await get_tree().physics_frame
	if sprite.animation != "walk_side" or not sprite.flip_h:
		_fail("di trai phai lat hinh, dang la %s flip=%s" % [sprite.animation, sprite.flip_h])
	Input.action_release("move_left")
	# di len / xuong
	Input.action_press("move_up")
	await get_tree().physics_frame
	await get_tree().physics_frame
	if sprite.animation != "walk_up":
		_fail("di len phai la walk_up, dang la " + str(sprite.animation))
	Input.action_release("move_up")
	Input.action_press("move_down")
	await get_tree().physics_frame
	await get_tree().physics_frame
	if sprite.animation != "walk_down":
		_fail("di xuong phai la walk_down, dang la " + str(sprite.animation))
	Input.action_release("move_down")
	# dung yen -> idle
	await get_tree().physics_frame
	await get_tree().physics_frame
	if sprite.animation != "idle_down":
		_fail("dung yen phai la idle_down, dang la " + str(sprite.animation))

	# 4) Trung don -> hurt
	player.call("take_damage", 1, player.global_position)
	await get_tree().physics_frame
	if not str(sprite.animation).begins_with("hurt_"):
		_fail("trung don phai la hurt_*, dang la " + str(sprite.animation))

	# 5) Danh thuong -> co vet chem (Slash) voi cung luoi liem (Arc)
	player.call("_attack")
	await get_tree().process_frame
	var slash: Node = null
	for c in main.get_children():
		if c.name.begins_with("Slash"):
			slash = c
			break
	if slash == null:
		_fail("khong sinh ra vet chem Slash")
	elif not slash.has_node("Arc"):
		_fail("vet chem thieu node Arc (luoi liem)")

	# 6) Chet -> death anim
	player.call("_die")
	await get_tree().process_frame
	if not str(sprite.animation).begins_with("death_"):
		_fail("chet phai la death_*, dang la " + str(sprite.animation))

	print("SMOKE_ANIM ok=", ok)
	get_tree().quit(0 if ok else 1)
