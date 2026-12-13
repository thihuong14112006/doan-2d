extends Node
## Doc sheet Snoblin: bao cao layout, tu doan huong (down/side/up) roi xuat SpriteFrames .tres.
## Chay headless: godot --headless --path . res://tools/build_char_anim.tscn

const CELL: int = 32
const FRAME: int = 16
const PAD: int = 8
const ROWS: int = 12
const COLS: int = 4
## So frame tung nhom (theo mo ta tren store: Idle 2, Walk 4, Hurt 2, Death 3 x 3 huong).
const GROUP_FRAMES: Array[int] = [2, 4, 2, 3]
const GROUP_NAMES: Array[String] = ["idle", "walk", "hurt", "death"]

const SHEETS := {
	"hero": "res://assets/store/snoblin_topdown/assets/sprites/prototype_character_blue.png",
	"grunt": "res://assets/store/snoblin_topdown/assets/sprites/prototype_character_red.png",
}
const OUT_DIR: String = "res://assets/store/snoblin_topdown/anim"


func _ready() -> void:
	DirAccess.make_dir_recursive_absolute(OUT_DIR)
	for key: String in SHEETS:
		_build(key, SHEETS[key])
	get_tree().quit(0)


func _mask(img: Image, row: int, col: int) -> Array:
	# Tra ve mang 16x16: 1 = co pixel, kem do sang de tim mat.
	var out: Array = []
	var y0: int = row * CELL + PAD
	var x0: int = col * CELL + PAD
	for yy: int in FRAME:
		var line: Array[int] = []
		for xx: int in FRAME:
			var c: Color = img.get_pixel(x0 + xx, y0 + yy)
			if c.a <= 0.08:
				line.append(0)
			else:
				var lum: float = (c.r + c.g + c.b) / 3.0
				line.append(2 if lum < 0.28 else 1)
		out.append(line)
	return out


func _frame_count(img: Image, row: int) -> int:
	var last: int = 0
	for c: int in COLS:
		if _has_pixels(_mask(img, row, c)):
			last = c + 1
	return last


func _has_pixels(m: Array) -> bool:
	for line: Array in m:
		for v: int in line:
			if v > 0:
				return true
	return false


func _asymmetry(m: Array) -> int:
	var diff: int = 0
	for yy: int in FRAME:
		for xx: int in FRAME:
			var a: int = 1 if m[yy][xx] > 0 else 0
			var b: int = 1 if m[yy][FRAME - 1 - xx] > 0 else 0
			if a != b:
				diff += 1
	return diff


func _eye_score(m: Array) -> int:
	# Mat nam o dai dau (hang 10..13 cua khung 16x16), la diem toi.
	var n: int = 0
	for yy: int in range(10, 14):
		for xx: int in FRAME:
			if m[yy][xx] == 2:
				n += 1
	return n


func _iou(a: Array, b: Array) -> int:
	var inter: int = 0
	var uni: int = 0
	for yy: int in FRAME:
		for xx: int in FRAME:
			var pa: int = 1 if a[yy][xx] > 0 else 0
			var pb: int = 1 if b[yy][xx] > 0 else 0
			if pa == 1 or pb == 1:
				uni += 1
				if pa == pb:
					inter += 1
	return int(100.0 * float(inter) / float(maxi(uni, 1)))


func _build(key: String, sheet_path: String) -> void:
	var img: Image = Image.load_from_file(ProjectSettings.globalize_path(sheet_path))
	if img == null:
		print("BUILD_FAIL load ", sheet_path)
		return
	print("=== SHEET ", key, " ", img.get_width(), "x", img.get_height(), " ===")

	# 1) so frame + do lech + diem mat cho tung hang
	var counts: Array[int] = []
	var masks: Array = []
	for r: int in ROWS:
		var n: int = _frame_count(img, r)
		counts.append(n)
		var m0: Array = _mask(img, r, 0)
		masks.append(m0)
		print("  hang %2d: %d frame | lech doi xung %3d | diem mat %2d" % [r, n, _asymmetry(m0), _eye_score(m0)])

	# 2) Quy luat cua sheet: moi nhom 3 hang = down, side, up (hang giua lech nhat = nhin nghieng).
	var dirs: Array[String] = ["down", "side", "up"]
	var asym: Array[int] = [_asymmetry(masks[0]), _asymmetry(masks[1]), _asymmetry(masks[2])]
	print("  -> huong 3 hang moi nhom: ", dirs, " | lech doi xung Idle = ", asym)
	if asym[1] <= asym[0] or asym[1] <= asym[2]:
		print("  CANH BAO: hang giua khong phai nhin nghieng nhat, kiem tra lai sheet!")
	# Kiem chung: hang 'up' (hang 3) khong co mat, 2 hang kia co.
	var eyes: Array[int] = [_eye_score(masks[0]), _eye_score(masks[1]), _eye_score(masks[2])]
	print("  -> diem mat 3 hang Idle: ", eyes)

	var row_dir: Dictionary = {}
	for r: int in ROWS:
		row_dir[r] = dirs[r % 3]

	# 4) Xuat SpriteFrames
	var frames := SpriteFrames.new()
	frames.remove_animation("default")
	var tex: Texture2D = load(sheet_path)
	if tex == null:
		print("BUILD_FAIL texture ", sheet_path)
		return
	for g: int in GROUP_FRAMES.size():
		for d: int in 3:
			var row: int = g * 3 + d
			var dir: String = str(row_dir.get(row, "down"))
			var anim_name: String = "%s_%s" % [GROUP_NAMES[g], dir]
			frames.add_animation(anim_name)
			var speeds: Array[float] = [4.0, 8.0, 8.0, 6.0]
			frames.set_animation_speed(anim_name, speeds[g])
			frames.set_animation_loop(anim_name, GROUP_NAMES[g] != "death")
			for c: int in GROUP_FRAMES[g]:
				var at := AtlasTexture.new()
				at.atlas = tex
				at.region = Rect2(c * CELL + PAD, row * CELL + PAD, FRAME, FRAME)
				at.filter_clip = true
				frames.add_frame(anim_name, at)
	var out_path: String = "%s/%s.tres" % [OUT_DIR, key]
	var err: int = ResourceSaver.save(frames, out_path)
	print("  luu ", out_path, " err=", err, " anim=", frames.get_animation_names().size())
