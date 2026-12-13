extends CanvasLayer
## HUD co dinh tren man hinh (di theo camera): thanh mau nguoi choi,
## so quai da ha, ten tang, huong dan, man hinh "game over".

@export var level_title: String = "Tầng 1"
## Dòng credit ở dưới thanh máu.
@export var credit_text: String = "Game làm bởi Bùi Thành Đạt"
## Ban nhac nen cua man: "dungeon" (hang thuong) hoac "boss" (man cuoi).
@export var music_track: String = "dungeon"

@onready var bar: Node2D = $Root/HpBar
@onready var hp_label: Label = $Root/HpLabel
@onready var kills_label: Label = $Root/KillsLabel
@onready var title_label: Label = $Root/TitleLabel
@onready var credit_label: Label = $Root/CreditLabel
@onready var game_over: Control = $Root/GameOver


func _ready() -> void:
	GameState.hp_changed.connect(_on_hp_changed)
	GameState.kills_changed.connect(_on_kills_changed)
	title_label.text = level_title
	credit_label.text = credit_text
	game_over.visible = false
	_on_hp_changed(GameState.player_hp, GameState.max_hp)
	_on_kills_changed(GameState.kills)
	Music.play(music_track)


func _on_hp_changed(hp: int, max_hp: int) -> void:
	bar.call("set_health", hp, max_hp)
	hp_label.text = "MÁU  %d / %d" % [hp, max_hp]
	game_over.visible = hp <= 0


func _on_kills_changed(kills: int) -> void:
	kills_label.text = "Đã hạ được: %d quái" % kills
