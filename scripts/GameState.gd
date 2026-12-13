extends Node
## Trang thai dung chung giua cac scene: mau nguoi choi, so quai da ha,
## chuyen man hinh co hieu ung mo dan (fade).

signal hp_changed(hp: int, max_hp: int)
signal kills_changed(kills: int)
## Phat khi nguoi choi dung chieu (SkillBar hien hoi chieu).
signal skill_used(slot: int, duration: float)
## Phat khi hoi sinh / doi man: reset hien thi hoi chieu.
signal skills_reset
## Phat khi ha duoc boss (man cuoi).
signal victory

const MAIN_SCENE: String = "res://scenes/Main.tscn"
const START_SCENE: String = "res://scenes/StartMenu.tscn"
const LEVEL3_SCENE: String = "res://scenes/Level3.tscn"
const SAVE_PATH: String = "user://save.json"

var max_hp: int = 100
var player_hp: int = 100
var kills: int = 0
var won: bool = false
## Ten Marker2D trong scene moi, dung de dat nguoi choi vao dung cho.
var next_spawn: String = ""

var _fade: ColorRect
var _busy: bool = false


func _ready() -> void:
	# Van chay khi game bi pause (dung cho hieu ung fade).
	process_mode = Node.PROCESS_MODE_ALWAYS
	var layer := CanvasLayer.new()
	layer.layer = 100
	add_child(layer)
	_fade = ColorRect.new()
	_fade.color = Color(0, 0, 0, 0)
	_fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fade.set_anchors_preset(Control.PRESET_FULL_RECT)
	layer.add_child(_fade)


func reset_run() -> void:
	player_hp = max_hp
	kills = 0
	won = false
	next_spawn = ""
	hp_changed.emit(player_hp, max_hp)
	kills_changed.emit(kills)


func set_hp(value: int) -> void:
	player_hp = clampi(value, 0, max_hp)
	hp_changed.emit(player_hp, max_hp)


func damage_player(amount: int) -> void:
	if player_hp <= 0:
		return
	set_hp(player_hp - amount)


func heal(amount: int) -> void:
	if player_hp <= 0:
		return
	set_hp(player_hp + amount)


func register_kill() -> void:
	kills += 1
	kills_changed.emit(kills)


func trigger_victory() -> void:
	if won:
		return
	won = true
	victory.emit()


func go_to_scene(path: String, spawn_name: String = "") -> void:
	if _busy:
		return
	_busy = true
	next_spawn = spawn_name

	var fade_out := create_tween()
	fade_out.tween_property(_fade, "color:a", 1.0, 0.2)
	await fade_out.finished

	get_tree().change_scene_to_file(path)
	await get_tree().process_frame
	await get_tree().process_frame

	var fade_in := create_tween()
	fade_in.tween_property(_fade, "color:a", 0.0, 0.28)
	await fade_in.finished
	# Luu lai moc vua toi (tru khi quay ve menu chinh).
	if path != START_SCENE:
		save_game()
	_busy = false


# --- LUU / TIEP TUC --------------------------------------------------------

func current_scene_path() -> String:
	var scene: Node = get_tree().current_scene
	if scene != null and scene.scene_file_path != "":
		return scene.scene_file_path
	return MAIN_SCENE


func save_game() -> bool:
	var scene_path: String = current_scene_path()
	# Khong luu khi dang o menu chinh.
	if scene_path == START_SCENE:
		return false
	var data: Dictionary = {
		"hp": player_hp,
		"kills": kills,
		"scene": scene_path,
		"won": won,
		"saved_at": Time.get_datetime_string_from_system(),
	}
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file == null:
		return false
	file.store_string(JSON.stringify(data))
	file.close()
	return true


func has_save() -> bool:
	return FileAccess.file_exists(SAVE_PATH)


func read_save() -> Dictionary:
	if not has_save():
		return {}
	var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file == null:
		return {}
	var text: String = file.get_as_text()
	file.close()
	var parsed: Variant = JSON.parse_string(text)
	return parsed if parsed is Dictionary else {}


func clear_save() -> void:
	if has_save():
		DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE_PATH))


## Doc file luu roi vao lai dung man da luu.
func continue_game() -> bool:
	var data: Dictionary = read_save()
	if data.is_empty():
		return false
	player_hp = clampi(int(data.get("hp", max_hp)), 1, max_hp)
	kills = maxi(int(data.get("kills", 0)), 0)
	won = false
	hp_changed.emit(player_hp, max_hp)
	kills_changed.emit(kills)
	var path: String = str(data.get("scene", MAIN_SCENE))
	if not FileAccess.file_exists(path):
		path = MAIN_SCENE
	go_to_scene(path, "SpawnStart")
	return true
