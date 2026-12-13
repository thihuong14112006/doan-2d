extends Node
## Smoke test headless: nap Main.tscn, dung lan luot 4 chieu, kiem tra cooldown + SkillBar.

func _ready() -> void:
	var main: Node = load("res://scenes/Main.tscn").instantiate()
	add_child(main)
	await get_tree().process_frame
	await get_tree().process_frame
	await get_tree().process_frame

	var player: Node = main.get_node("Player")
	var ok: bool = true

	for i: int in 4:
		player.call("_try_skill", i)
		var cd: Array = player.get("skill_cd")
		if not (float(cd[i]) > 0.0):
			ok = false
			print("SMOKE_FAIL skill ", i, " cd=", cd[i])

	# Ban lai chieu 1 khi dang hoi chieu -> khong duoc reset ve full cooldown (van > 0).
	var before: float = float(player.get("skill_cd")[0])
	player.call("_try_skill", 0)
	var after: float = float(player.get("skill_cd")[0])
	if after > before + 0.001:
		ok = false
		print("SMOKE_FAIL cooldown reset while cooling: ", before, " -> ", after)

	# SkillBar: 4 o.
	var hud: Node = main.get_node("HUD")
	var skillbar: Node = hud.get_node("Root/SkillBar")
	var slot_count: int = skillbar.get_node("Slots").get_child_count()
	if slot_count != 4:
		ok = false
		print("SMOKE_FAIL skillbar slots=", slot_count)

	print("SMOKE skill_cd=", player.get("skill_cd"), " slots=", slot_count, " ok=", ok)
	get_tree().quit(0 if ok else 1)