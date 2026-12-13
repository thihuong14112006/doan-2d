extends CanvasLayer
## Man hinh chien thang: hien khi ha boss, dung game va cho quay ve menu.

@onready var root: Control = $Root
@onready var menu_button: Button = $Root/Center/VBox/MenuButton


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	root.visible = false
	GameState.victory.connect(_on_victory)
	menu_button.pressed.connect(_on_menu)
	menu_button.button_down.connect(func() -> void: Sfx.play("click"))


func _on_victory() -> void:
	root.visible = true
	get_tree().paused = true
	menu_button.grab_focus()


func _on_menu() -> void:
	get_tree().paused = false
	Sfx.play("click")
	GameState.go_to_scene(GameState.START_SCENE, "")