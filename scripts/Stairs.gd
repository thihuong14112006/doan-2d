extends Area2D
## Cau thang: nguoi choi buoc vao thi chuyen sang scene khac.

@export var target_scene: String = "res://scenes/Level2.tscn"
@export var spawn_name: String = "SpawnStart"
## true: cau thang di xuong, false: di len.
@export var goes_down: bool = true

const TEX_DOWN: String = "res://assets/generated/stairs_down.png"
const TEX_UP: String = "res://assets/generated/stairs_up.png"


func _ready() -> void:
	$Sprite2D.texture = load(TEX_DOWN if goes_down else TEX_UP)
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node2D) -> void:
	if not body.is_in_group("player"):
		return
	Sfx.play("stairs")
	GameState.go_to_scene(target_scene, spawn_name)
