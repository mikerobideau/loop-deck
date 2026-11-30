class_name Score
extends Panel

@onready var target_score_label = $VBox/TargetPanel/MarginContainer/VBox/TargetScore
@onready var score_label = $VBox/ScorePanel/MarginContainer/VBox/Score

var target_score: int:
	set(value):
		target_score = value
		_update_target_score_label()
		
var score: int:
	set(value):
		score = value
		_update_score_label()
		
func _update_target_score_label():
	target_score_label.text = str(target_score)
	
func _update_score_label():
	score_label.text = str(score)
