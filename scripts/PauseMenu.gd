extends CanvasLayer
## Menu tam dung (Esc): tiep tuc / luu game / ve menu chinh / thoat.
## Dung chung cho Main, Level2, Level3 (gan trong HUD.tscn).

@onready var root: Control = $Root
@onready var resume_button: Button = $Root/Center/VBox/ResumeButton
@onready var save_button: Button = $Root/Center/VBox/SaveButton
@onready var menu_button: Button = $Root/Center/VBox/MenuButton
@onready var quit_button: Button = $Root/Center/VBox/QuitButton
@onready var toast: Label = $Root/Toast


func _ready() -> void:
	# Phai chay khi cay scene dang pause.
	process_mode = Node.PROCESS_MODE_ALWAYS
	root.visible = false
	toast.visible = false
	resume_button.pressed.connect(_resume)
	save_button.pressed.connect(_save)
	menu_button.pressed.connect(_to_menu)
	quit_button.pressed.connect(_quit)
	for b: Button in [resume_button, save_button, menu_button, quit_button]:
		b.button_down.connect(_click)
	GameState.victory.connect(_on_victory)


func _click() -> void:
	Sfx.play("click")


func _unhandled_input(event: InputEvent) -> void:
	# Khi da thang (man hinh Chien thang) thi Esc khong mo menu nay nua.
	if GameState.won:
		return
	if event.is_action_pressed("ui_cancel"):
		if root.visible:
			_resume()
		else:
			_open()
		get_viewport().set_input_as_handled()


func _open() -> void:
	root.visible = true
	toast.visible = false
	get_tree().paused = true
	resume_button.grab_focus()


func _resume() -> void:
	root.visible = false
	get_tree().paused = false


func _save() -> void:
	var ok: bool = GameState.save_game()
	toast.text = "Đã lưu game" if ok else "Lưu thất bại!"
	toast.visible = true
	await get_tree().create_timer(1.6, true).timeout
	toast.visible = false


func _to_menu() -> void:
	get_tree().paused = false
	Sfx.play("click")
	GameState.go_to_scene(GameState.START_SCENE, "")


func _quit() -> void:
	get_tree().paused = false
	get_tree().quit()


func _on_victory() -> void:
	# Tranh 2 lop phu chong nhau.
	root.visible = false