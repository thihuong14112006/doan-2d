extends Node
## Quan ly am thanh hieu ung: Sfx.play("slash"), Sfx.play("hit")...
## Dung 1 pool AudioStreamPlayer de nhieu tieng co the chong nhau.

const SOUNDS := {
	"click": ["res://assets/audio/sfx/click.ogg"],
	"start": ["res://assets/audio/sfx/start.ogg"],
	"slash": ["res://assets/audio/sfx/slash1.ogg", "res://assets/audio/sfx/slash2.ogg"],
	"hit": ["res://assets/audio/sfx/hit.ogg"],
	"monster_die": ["res://assets/audio/sfx/monster_die.ogg"],
	"hurt": ["res://assets/audio/sfx/hurt.ogg"],
	"stairs": ["res://assets/audio/sfx/stairs.ogg"],
	"step": ["res://assets/audio/sfx/step1.ogg", "res://assets/audio/sfx/step2.ogg"],
}

## Am luong rieng cho tung loai (dB), mac dinh 0.
const VOLUMES := {
	"step": -16.0,
	"slash": -4.0,
	"hit": -3.0,
	"monster_die": -4.0,
}

const POOL_SIZE: int = 12

var _streams: Dictionary = {}
var _players: Array[AudioStreamPlayer] = []
var _next: int = 0


func _ready() -> void:
	for key: String in SOUNDS.keys():
		var list: Array[AudioStream] = []
		for path: String in SOUNDS[key]:
			list.append(load(path) as AudioStream)
		_streams[key] = list
	for i: int in POOL_SIZE:
		var player := AudioStreamPlayer.new()
		add_child(player)
		_players.append(player)


func play(sound: String) -> void:
	if not _streams.has(sound):
		push_warning("Sfx: khong co am thanh '%s'" % sound)
		return
	var list: Array = _streams[sound]
	if list.is_empty():
		return
	var player: AudioStreamPlayer = _players[_next]
	_next = (_next + 1) % _players.size()
	player.stream = list[randi() % list.size()]
	player.volume_db = float(VOLUMES.get(sound, 0.0))
	player.play()
