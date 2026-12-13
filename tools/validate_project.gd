extends Node
## Kiem tra tinh "mang đi": moi duong dan res:// co ton tai, moi scene/resource nap duoc.
## Chay: godot --headless --path . res://tools/validate_project.tscn

const SKIP_DIRS: Array[String] = ["res://.godot", "res://addons", "res://.git"]

var _missing: Array[String] = []
var _load_fail: Array[String] = []
var _checked_paths: int = 0
var _checked_files: int = 0

var _re_path := RegEx.new()
var _re_script_path := RegEx.new()


func _ready() -> void:
	_re_path.compile('path="(res://[^"]+)"')
	_re_script_path.compile('"(res://[^"]+\\.(png|tres|tscn|gd|ogg|wav|json|svg))"')
	_walk("res://")
	_check_project_file()
	print("VALIDATE files=", _checked_files, " paths=", _checked_paths)
	if _missing.is_empty() and _load_fail.is_empty():
		print("VALIDATE OK - khong thieu file, moi scene nap duoc")
		get_tree().quit(0)
		return
	for m: String in _missing:
		print("VALIDATE_MISSING ", m)
	for l: String in _load_fail:
		print("VALIDATE_LOAD_FAIL ", l)
	print("VALIDATE FAIL missing=", _missing.size(), " load_fail=", _load_fail.size())
	get_tree().quit(1)


func _walk(dir_path: String) -> void:
	var dir := DirAccess.open(dir_path)
	if dir == null:
		return
	dir.list_dir_begin()
	var name: String = dir.get_next()
	while name != "":
		if name.begins_with("."):
			name = dir.get_next()
			continue
		var full: String = dir_path.path_join(name)
		if dir.current_is_dir():
			var skip: bool = false
			for s: String in SKIP_DIRS:
				if full.begins_with(s):
					skip = true
			if not skip:
				_walk(full)
		else:
			_check_file(full)
		name = dir.get_next()
	dir.list_dir_end()


func _check_file(path: String) -> void:
	var ext: String = path.get_extension().to_lower()
	if not ext in ["tscn", "tres", "gd", "godot", "cfg"]:
		return
	_checked_files += 1
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		_missing.append(path + " (khong doc duoc)")
		return
	var text: String = f.get_as_text()
	f.close()

	# 1) Moi duong dan path="res://..." phai ton tai.
	for m: RegExMatch in _re_path.search_all(text):
		_require(m.get_string(1), path)
	# 2) Trong script: moi chuoi "res://...<ext>" phai ton tai.
	if ext == "gd":
		for m: RegExMatch in _re_script_path.search_all(text):
			_require(m.get_string(1), path)

	# 3) Nap thu scene/resource.
	if ext == "tscn" or ext == "tres":
		var res: Resource = load(path)
		if res == null:
			_load_fail.append(path)


func _require(target: String, from_file: String) -> void:
	_checked_paths += 1
	# Bo qua chuoi vi du nhu "res://..." trong tai lieu.
	if target.contains("..."):
		return
	if ResourceLoader.exists(target) or FileAccess.file_exists(target):
		return
	var msg: String = target + "  (trong " + from_file + ")"
	if not _missing.has(msg):
		_missing.append(msg)


func _check_project_file() -> void:
	var text: String = FileAccess.get_file_as_string("res://project.godot")
	for m: RegExMatch in _re_script_path.search_all(text):
		_require(m.get_string(1), "project.godot")
	# Autoload phai tro toi file co that.
	var lines: PackedStringArray = text.split("\n")
	for line: String in lines:
		var l: String = line.strip_edges()
		if l.contains("=\"*res://"):
			var p: String = l.split("\"")[1]
			p = p.substr(1)
			_require(p, "project.godot [autoload]")
	if not FileAccess.file_exists("res://project.godot"):
		_missing.append("project.godot")