extends Control
## Man hinh bat dau: bam nut de vao game.

@onready var start_button: Button = $Panel/StartButton
@onready var quit_button: Button = $Panel/QuitButton


func _ready() -> void:
	GameState.reset_run()
	start_button.pressed.connect(_on_start_pressed)
	quit_button.pressed.connect(_on_quit_pressed)
	start_button.button_down.connect(_click)
	quit_button.button_down.connect(_click)
	start_button.grab_focus()


func _click() -> void:
	Sfx.play("click")


func _on_start_pressed() -> void:
	start_button.disabled = true
	quit_button.disabled = true
	Sfx.play("start")
	await get_tree().create_timer(0.12).timeout
	GameState.go_to_scene(GameState.MAIN_SCENE, "SpawnStart")


func _on_quit_pressed() -> void:
	Sfx.play("click")
	await get_tree().create_timer(0.12).timeout
	get_tree().quit()
