class_name Score
extends Panel

@onready var target_score_label = $VBoxContainer/TargetPanel/MarginContainer/VBox/TargetScore
@onready var score_label = $VBoxContainer/ScorePanel/MarginContainer/VBox/Score

var target_score: int:
	set(value):
		target_score = value
		_update_target_score_label()
		
var score: int:
	set(value):
		score = value
		_update_score_label()
		
func _update_target_score_label():
	if !target_score or !is_node_ready():
		return
	target_score_label.text = str(target_score)
	
func _update_score_label():
	if !score or !is_node_ready():
		return
	score_label.text = str(score)
