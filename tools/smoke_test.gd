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

	# Nhan phim trong tung o phai la 1 2 3 4.
	var key_texts: Array[String] = []
	for cell in skillbar.get_node("Slots").get_children():
		for child in cell.get_children():
			if child is Label and (child as Label).text != "":
				key_texts.append((child as Label).text)
	print("SMOKE skillbar labels=", key_texts)
	for want: String in ["1", "2", "3", "4"]:
		if not key_texts.has(want):
			ok = false
			print("SMOKE_FAIL missing skillbar label ", want)

	# Ban phim: chieu = 1 2 3 4, di chuyen phai co W A S D.
	var want_skill: Array[int] = [49, 50, 51, 52]
	var got_skill: Array[int] = []
	for i: int in 4:
		var evs: Array[InputEvent] = InputMap.action_get_events("skill_%d" % (i + 1))
		var code: int = (evs[0] as InputEventKey).physical_keycode
		got_skill.append(code)
		if code != want_skill[i]:
			ok = false
			print("SMOKE_FAIL skill_", i + 1, " key=", code)
	var move_codes: Array[int] = []
	for action in ["move_up", "move_left", "move_down", "move_right"]:
		for ev in InputMap.action_get_events(action):
			move_codes.append((ev as InputEventKey).physical_keycode)
	for need: int in [87, 65, 83, 68]:
		if not move_codes.has(need):
			ok = false
			print("SMOKE_FAIL missing move key ", need)
	var labels: Array[String] = []
	for s in SkillDB.SKILLS:
		labels.append(str(s["key"]))
	if labels != ["1", "2", "3", "4"]:
		ok = false
		print("SMOKE_FAIL skill labels ", labels)

	# Ten chieu: 1 = Qua Cau Xanh, 3 = Dao Nem.
	var names: Array[String] = []
	for s in SkillDB.SKILLS:
		names.append(str(s["name"]))
	if names[0] != "Quả Cầu Xanh" or names[2] != "Dao Ném":
		ok = false
		print("SMOKE_FAIL ten chieu ", names)

	# Chieu 1 sinh ra Orb, chieu 3 sinh ra Knife.
	var has_orb: bool = false
	var has_knife: bool = false
	for c in main.get_children():
		if str(c.name).begins_with("Orb"):
			has_orb = true
		elif str(c.name).begins_with("Knife"):
			has_knife = true
	if not has_orb:
		ok = false
		print("SMOKE_FAIL chieu 1 khong sinh ra Orb")
	if not has_knife:
		ok = false
		print("SMOKE_FAIL chieu 3 khong sinh ra Knife")
	print("SMOKE projectiles orb=", has_orb, " knife=", has_knife, " names=", names)

	print("SMOKE skill_cd=", player.get("skill_cd"), " slots=", slot_count, " ok=", ok)
	print("SMOKE keys=", got_skill, " move=", move_codes, " labels=", labels)
	get_tree().quit(0 if ok else 1)