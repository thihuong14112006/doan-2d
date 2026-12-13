extends Node
## Nhac nen dung chung (autoload): phat lap di lap lai, khong tat khi doi man.
## HUD cua moi man goi Music.play("dungeon"/"boss").

const TRACKS := {
	"dungeon": "res://assets/audio/music/dungeon.ogg",
	"boss": "res://assets/audio/music/boss.ogg",
}
const VOLUME_DB: float = -15.0
const FADE_TIME: float = 0.8

var _player: AudioStreamPlayer
var _streams: Dictionary = {}
var _current: String = ""
var _tween: Tween


func _ready() -> void:
	# Van chay khi game pause (dung cho menu tam dung).
	process_mode = Node.PROCESS_MODE_ALWAYS
	_player = AudioStreamPlayer.new()
	_player.volume_db = VOLUME_DB
	add_child(_player)
	for key: String in TRACKS.keys():
		var path: String = str(TRACKS[key])
		if not ResourceLoader.exists(path):
			continue
		var stream: AudioStream = load(path)
		# Cho nhac lap lai lien mach.
		if stream is AudioStreamOggVorbis:
			(stream as AudioStreamOggVorbis).loop = true
		elif stream is AudioStreamWAV:
			(stream as AudioStreamWAV).loop_mode = AudioStreamWAV.LOOP_FORWARD
		_streams[key] = stream


func play(track: String) -> void:
	if track == _current:
		return
	if not _streams.has(track):
		return
	_current = track
	_player.stream = _streams[track]
	_fade_to(VOLUME_DB, FADE_TIME)
	_player.play()


func stop(fade: bool = true) -> void:
	_current = ""
	if not fade:
		_player.stop()
		return
	_fade_to(-60.0, FADE_TIME)
	await get_tree().create_timer(FADE_TIME, true).timeout
	_player.stop()
	_player.volume_db = VOLUME_DB


func _fade_to(db: float, time: float) -> void:
	if _tween != null and _tween.is_valid():
		_tween.kill()
	_tween = create_tween()
	_tween.tween_property(_player, "volume_db", db, time)