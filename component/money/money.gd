class_name Money
extends Panel

@onready var money_label = $Label

var money := 0:
	set(new_value):
		money = new_value
		_update_label()
		
func earn(amount: int):
	money += amount
	
func purchase(amount: int) -> bool:
	if money >= amount:
		money -= amount
		return true
	return false
		
func _ready():
	_update_label()

func _update_label():
	if is_node_ready():
		money_label.text = '$' + str(money)
