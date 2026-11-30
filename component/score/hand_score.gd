class_name HandScore
extends Panel

@onready var score_label = $CenterContainer/HBoxContainer/ScoreLabel
@onready var mult_label = $CenterContainer/HBoxContainer/MultLabel

var score: float:
	set(new_score):
		score = new_score
		_update_score_label()
		
var mult: float:
	set(new_mult):
		mult = new_mult
		_update_mult_label()

func _ready():
	reset()
		
func reset():
	score = 0
	mult = 1

func update(effect: ScoreEffectResponse):
	match effect.type:
		ScoreEffect.Type.POINTS:
			score += effect.value
		ScoreEffect.Type.MULT:
			mult += effect.value
		_:
			pass
	return
	
func hide_score():
	modulate.a = 0.0
	
func show_score():
	modulate.a = 1.0
	
func product() -> float:
	return score * mult
		
func _update_score_label():
	score_label.text = str(score)
	
func _update_mult_label():
	mult_label.text = str(mult)
