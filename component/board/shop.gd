class_name Shop
extends Panel

signal purchase_requested(card: Card)

@onready var slots = $Slots

func _ready():
	_populate()

func _populate():
	for slot in get_slots():
		var card = CardFactory.random()
		slot.set_card(card)	
		slot.pricetag.price = card.data.get_cost()
		slot.buy_button_pressed.connect(_on_buy_button_pressed)
		slot.show_pricetag()
		
func get_slots() -> Array[Slot]:
	var slot_nodes: Array[Slot] = []
	slot_nodes.assign(slots.get_children())
	return slot_nodes
	
func _on_buy_button_pressed(card: Card):
	purchase_requested.emit(card)
