class_name Pricetag
extends VBoxContainer

signal buy_button_pressed()

@onready var price_label = $Panel/Label

var price: int:
	set(new_value):
		price = new_value
		_update_label()
		
func _ready():
	_update_label()

func _update_label():
	if is_node_ready():
		price_label.text = '$' + str(price)

func _on_buy_button_pressed() -> void:
	buy_button_pressed.emit()
