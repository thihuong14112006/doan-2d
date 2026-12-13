extends Node
## Smoke test man cuoi: nap Level3, giet boss, kiem tra victory + pause.

func _ready() -> void:
	GameState.reset_run()
	var level: Node = load("res://scenes/Level3.tscn").instantiate()
	add_child(level)
	await get_tree().process_frame
	await get_tree().process_frame

	var ok: bool = true
	if not level.has_node("Boss"):
		ok = false
		print("SMOKE_BOSS_FAIL no Boss node")
	if not level.has_node("Victory"):
		ok = false
		print("SMOKE_BOSS_FAIL no Victory node")

	var fired: Array = [false]
	GameState.victory.connect(func() -> void: fired[0] = true)

	var boss: Node = level.get_node("Boss")
	boss.call("take_damage", 9999, boss.global_position)
	# Doi tween chet (0.4s) + trigger victory.
	await get_tree().create_timer(0.9).timeout

	if not bool(fired[0]):
		ok = false
		print("SMOKE_BOSS_FAIL victory signal not fired")
	if not GameState.won:
		ok = false
		print("SMOKE_BOSS_FAIL won flag false")

	get_tree().paused = false
	print("SMOKE_BOSS won=", GameState.won, " fired=", fired[0], " kills=", GameState.kills, " ok=", ok)
	get_tree().quit(0 if ok else 1)