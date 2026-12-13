class_name SkillDB
extends RefCounted
## Du lieu 4 chieu (data-driven). Player va SkillBar deu doc tu day.

const SKILLS: Array[Dictionary] = [
	{
		"id": "orb",
		"name": "Quả Cầu Xanh",
		"key": "1",
		"icon": "res://assets/ui/skills/skill_1.png",
		"cooldown": 4.0,
		"damage": 30,
		"effect": "orb",
		"desc": "Bắn quả cầu năng lượng xanh bay xuyên qua tối đa 4 quái.",
	},
	{
		"id": "dash",
		"name": "Lướt Chém",
		"key": "2",
		"icon": "res://assets/ui/skills/skill_2.png",
		"cooldown": 5.0,
		"damage": 30,
		"effect": "dash",
		"desc": "Lướt nhanh theo hướng nhìn, bất tử và gây sát thương.",
	},
	{
		"id": "knife",
		"name": "Dao Ném",
		"key": "3",
		"icon": "res://assets/ui/skills/skill_3.png",
		"cooldown": 5.0,
		"damage": 45,
		"effect": "knife",
		"desc": "Ném con dao bay xoay tới, trúng mục tiêu đầu tiên thì biến mất.",
	},
	{
		"id": "heal",
		"name": "Hồi Phục",
		"key": "4",
		"icon": "res://assets/ui/skills/skill_4.png",
		"cooldown": 15.0,
		"damage": 0,
		"effect": "heal",
		"desc": "Hồi 40 máu và tỏa sáng.",
	},
]