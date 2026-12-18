class_name Level
extends Resource

@export var number: int
@export var score: int
@export var is_boss: bool

func _init(n: int, s: int, b: bool):
	number = n
	score = s
	is_boss = b
