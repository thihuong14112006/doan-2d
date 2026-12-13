extends Control
## Thanh chieu thuc 4 o (phim 1 2 3 4) o goc duoi-phai HUD.
## Tao 4 slot tu SkillDB, hien icon + phim + hoi chieu.

@onready var slots_box: HBoxContainer = $Slots

var _slots: Array[Control] = []


func _ready() -> void:
	for i in SkillDB.SKILLS.size():
		var slot := _make_slot(i)
		slots_box.add_child(slot)
		_slots.append(slot)
	GameState.skill_used.connect(_on_skill_used)
	GameState.skills_reset.connect(_reset_all)


func _make_slot(index: int) -> Control:
	var data: Dictionary = SkillDB.SKILLS[index]

	var cell := Control.new()
	cell.custom_minimum_size = Vector2(56, 56)
	cell.mouse_filter = Control.MOUSE_FILTER_PASS
	cell.tooltip_text = "%s  (%s)\n%s\nHồi chiêu: %.0f giây" % [
		data["name"], data["key"], data["desc"], float(data["cooldown"])
	]

	var panel := Panel.new()
	panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.13, 0.15, 0.22, 0.96)
	style.border_color = Color(0.32, 0.37, 0.5, 1.0)
	style.set_border_width_all(2)
	style.set_corner_radius_all(6)
	panel.add_theme_stylebox_override("panel", style)
	cell.add_child(panel)

	var icon := TextureRect.new()
	icon.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	icon.offset_left = 8
	icon.offset_top = 8
	icon.offset_right = -8
	icon.offset_bottom = -8
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var icon_path: String = str(data["icon"])
	if ResourceLoader.exists(icon_path):
		icon.texture = load(icon_path)
	cell.add_child(icon)

	var key_label := Label.new()
	key_label.text = str(data["key"])
	key_label.add_theme_font_size_override("font_size", 16)
	key_label.add_theme_color_override("font_color", Color(1, 0.92, 0.62, 1))
	key_label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.9))
	key_label.add_theme_constant_override("outline_size", 5)
	key_label.position = Vector2(5, 1)
	key_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cell.add_child(key_label)

	var cd_label := Label.new()
	cd_label.text = ""
	cd_label.add_theme_font_size_override("font_size", 22)
	cd_label.add_theme_color_override("font_color", Color(1, 1, 1, 1))
	cd_label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.9))
	cd_label.add_theme_constant_override("outline_size", 5)
	cd_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	cd_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	cd_label.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	cd_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cell.add_child(cd_label)

	cell.set_meta("icon", icon)
	cell.set_meta("cd_label", cd_label)
	cell.set_meta("remaining", 0.0)
	return cell


func _on_skill_used(slot_index: int, duration: float) -> void:
	if slot_index < 0 or slot_index >= _slots.size():
		return
	_slots[slot_index].set_meta("remaining", duration)


func _reset_all() -> void:
	for cell in _slots:
		cell.set_meta("remaining", 0.0)


func _process(delta: float) -> void:
	for cell in _slots:
		var remaining: float = float(cell.get_meta("remaining")) - delta
		if remaining < 0.0:
			remaining = 0.0
		cell.set_meta("remaining", remaining)

		var cd_label: Label = cell.get_meta("cd_label")
		var icon: TextureRect = cell.get_meta("icon")
		if remaining > 0.05:
			cd_label.text = str(int(ceil(remaining)))
			icon.modulate = Color(0.45, 0.45, 0.52, 1.0)
		else:
			cd_label.text = ""
			icon.modulate = Color(1, 1, 1, 1)