class_name Rig
extends Panel

var reverb = preload("res://data/gear/reverb.tres")

@onready var slots = $Slots

func _ready():
	var slot = get_slots()[0]
	slot.set_card(CardFactory.create_gear(reverb))

func get_cards() -> Array[Card]:
	var cards: Array[Card] = []
	for slot in get_slots():
		var card = slot.get_card()
		if card:
			cards.append(card)
	return cards

func get_slots() -> Array[Slot]:
	var slot_nodes: Array[Slot] = []
	slot_nodes.assign(slots.get_children())
	return slot_nodes
	
func clear_card_scores():
	for slot in get_slots():
		var card = slot.get_card()
		slot.card_score_text = ''

func take_cards() -> Array[CardData]:
	var cards: Array[CardData] = []
	for slot in get_slots():
		var card := slot.take_card()
		if card:
			cards.append(card.data)
			card.queue_free()
	return cards
		
