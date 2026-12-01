class_name Boss
extends Control

const FADE_DELAY := 0.75
const PAUSE_DELAY := 0.25

@onready var title = $Title

var data: BossData:
	set(new_value):
		data = new_value
		_update_title()

var is_enabled := true
		
func _ready():
	modulate.a = 0.0
	title.modulate.a = 0.0
	_update_title()
	show_boss()

func show_boss():
	visible = true
	await _fade_in(self)
	await get_tree().create_timer(PAUSE_DELAY).timeout
	await _fade_in(title)
	await get_tree().create_timer(PAUSE_DELAY).timeout
	await _fade_out(title)
	await _fade_out(self)
		
func hide_boss():
	visible = false

func _fade_in(node: Node):
	visible = true
	var tween = create_tween()
	tween.set_trans(Tween.TRANS_QUAD)
	tween.set_ease(Tween.EASE_IN)
	tween.tween_property(node, 'modulate:a', 1.0, FADE_DELAY)
	return tween.finished

func _fade_out(node: Node):
	var tween = create_tween()
	tween.set_trans(Tween.TRANS_QUAD)
	tween.set_ease(Tween.EASE_IN)
	tween.tween_property(node, 'modulate:a', 0.0, FADE_DELAY)
	visible = true
	return tween.finished

func _update_title():
	if data and is_node_ready():
		title.text = data.name
