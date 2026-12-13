extends Control
## Man hinh bat dau: tiep tuc van da luu, bat dau van moi, xem huong dan, thoat.

@onready var continue_button: Button = $Panel/ContinueButton
@onready var start_button: Button = $Panel/StartButton
@onready var help_button: Button = $Panel/HelpButton
@onready var quit_button: Button = $Panel/QuitButton
@onready var help_root: Control = $Help
@onready var help_close: Button = $Help/Box/Margin/VBox/CloseButton


func _ready() -> void:
	GameState.reset_run()
	start_button.pressed.connect(_on_start_pressed)
	continue_button.pressed.connect(_on_continue_pressed)
	help_button.pressed.connect(_on_help_pressed)
	quit_button.pressed.connect(_on_quit_pressed)
	for b: Button in [start_button, continue_button, help_button, quit_button]:
		b.button_down.connect(_click)
	help_close.pressed.connect(_on_help_close)
	help_close.button_down.connect(_click)
	help_root.visible = false
	Music.play("dungeon")

	# Chi hien "Tiep tuc" khi that su co file luu.
	var has_save: bool = GameState.has_save()
	continue_button.visible = has_save
	if has_save:
		continue_button.grab_focus()
	else:
		start_button.grab_focus()


func _unhandled_input(event: InputEvent) -> void:
	# Esc dong bang huong dan khi dang mo.
	if help_root.visible and event.is_action_pressed("ui_cancel"):
		_on_help_close()
		get_viewport().set_input_as_handled()


func _click() -> void:
	Sfx.play("click")


func _menu_buttons() -> Array[Button]:
	var out: Array[Button] = [start_button, help_button, quit_button]
	if continue_button.visible:
		out.append(continue_button)
	return out


func _set_menu_focus(enabled: bool) -> void:
	var mode: Control.FocusMode = Control.FOCUS_ALL if enabled else Control.FOCUS_NONE
	for b: Button in _menu_buttons():
		b.focus_mode = mode


func _on_help_pressed() -> void:
	help_root.visible = true
	_set_menu_focus(false)
	help_close.grab_focus()


func _on_help_close() -> void:
	help_root.visible = false
	_set_menu_focus(true)
	help_button.grab_focus()


func _lock_buttons() -> void:
	for b: Button in _menu_buttons():
		b.disabled = true


func _on_start_pressed() -> void:
	_lock_buttons()
	GameState.clear_save()
	Sfx.play("start")
	await get_tree().create_timer(0.12).timeout
	GameState.go_to_scene(GameState.MAIN_SCENE, "SpawnStart")


func _on_continue_pressed() -> void:
	_lock_buttons()
	Sfx.play("start")
	await get_tree().create_timer(0.12).timeout
	if not GameState.continue_game():
		# File luu hong -> coi nhu bat dau van moi.
		GameState.go_to_scene(GameState.MAIN_SCENE, "SpawnStart")


func _on_quit_pressed() -> void:
	Sfx.play("click")
	await get_tree().create_timer(0.12).timeout
	get_tree().quit()