extends Control
## Man hinh bat dau: bam nut de vao game, mo bang huong dan choi.

@onready var start_button: Button = $Panel/StartButton
@onready var help_button: Button = $Panel/HelpButton
@onready var quit_button: Button = $Panel/QuitButton
@onready var help_root: Control = $Help
@onready var help_close: Button = $Help/Box/Margin/VBox/CloseButton


func _ready() -> void:
	GameState.reset_run()
	start_button.pressed.connect(_on_start_pressed)
	help_button.pressed.connect(_on_help_pressed)
	quit_button.pressed.connect(_on_quit_pressed)
	start_button.button_down.connect(_click)
	help_button.button_down.connect(_click)
	quit_button.button_down.connect(_click)
	help_close.pressed.connect(_on_help_close)
	help_close.button_down.connect(_click)
	help_root.visible = false
	start_button.grab_focus()


func _unhandled_input(event: InputEvent) -> void:
	# Esc dong bang huong dan khi dang mo.
	if help_root.visible and event.is_action_pressed("ui_cancel"):
		_on_help_close()
		get_viewport().set_input_as_handled()


func _click() -> void:
	Sfx.play("click")


func _set_menu_focus(enabled: bool) -> void:
	var mode: Control.FocusMode = Control.FOCUS_ALL if enabled else Control.FOCUS_NONE
	start_button.focus_mode = mode
	help_button.focus_mode = mode
	quit_button.focus_mode = mode


func _on_help_pressed() -> void:
	help_root.visible = true
	_set_menu_focus(false)
	help_close.grab_focus()


func _on_help_close() -> void:
	help_root.visible = false
	_set_menu_focus(true)
	help_button.grab_focus()


func _on_start_pressed() -> void:
	start_button.disabled = true
	help_button.disabled = true
	quit_button.disabled = true
	Sfx.play("start")
	await get_tree().create_timer(0.12).timeout
	GameState.go_to_scene(GameState.MAIN_SCENE, "SpawnStart")


func _on_quit_pressed() -> void:
	Sfx.play("click")
	await get_tree().create_timer(0.12).timeout
	get_tree().quit()
