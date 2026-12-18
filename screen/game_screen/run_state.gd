class_name RunState
extends Node

var levels: Array[Level] = [ 
	Level.new(1, 1, false),
	Level.new(2, 150, false),
	Level.new(3, 200, true),
	Level.new(4, 300, false),
	Level.new(5, 400, false),
	Level.new(6, 500, true),
	Level.new(7, 700, false),
	Level.new(8, 900, false),
	Level.new(9, 1100, true)
]

var level_index: int
var level: Level

func new_game():
	var level_index = 0
	level = levels[level_index]

func next_round() -> bool:
	if level_index == levels.size() - 1:
		return false
	level_index += 1
	level = levels[level_index]
	return true
