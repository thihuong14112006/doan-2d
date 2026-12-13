class_name SkillDB
extends RefCounted
## Du lieu 4 chieu (data-driven). Player va SkillBar deu doc tu day.

const SKILLS: Array[Dictionary] = [
	{
		"id": "spin",
		"name": "Xoáy Kiếm",
		"key": "Q",
		"icon": "res://assets/ui/skills/skill_1.png",
		"cooldown": 4.0,
		"damage": 40,
		"effect": "spin",
		"desc": "Xoáy kiếm gây sát thương quanh người và đẩy lùi quái.",
	},
	{
		"id": "dash",
		"name": "Lướt Chém",
		"key": "W",
		"icon": "res://assets/ui/skills/skill_2.png",
		"cooldown": 5.0,
		"damage": 30,
		"effect": "dash",
		"desc": "Lướt nhanh theo hướng nhìn, bất tử và gây sát thương.",
	},
	{
		"id": "fireball",
		"name": "Hỏa Cầu",
		"key": "E",
		"icon": "res://assets/ui/skills/skill_3.png",
		"cooldown": 6.0,
		"damage": 50,
		"effect": "fireball",
		"desc": "Bắn một quả cầu lửa về phía trước.",
	},
	{
		"id": "heal",
		"name": "Hồi Phục",
		"key": "R",
		"icon": "res://assets/ui/skills/skill_4.png",
		"cooldown": 15.0,
		"damage": 0,
		"effect": "heal",
		"desc": "Hồi 40 máu và tỏa sáng.",
	},
]