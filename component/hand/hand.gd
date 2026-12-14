class_name Hand
extends Panel

signal card_drawn(card: Card)

@onready var slots = $Slots

var CardScene = preload("res://component/card/card.tscn")

const HAND_SIZE = 6

var deck: Deck

func get_cards() -> Array[Card]:
	var cards: Array[Card]
	for slot in slots.get_children():
		var card = slot.get_card()
		if card:
			cards.append(card)
	return cards

func deal():
	var n = HAND_SIZE - get_cards().size()
	for i in n:
		var slot = _get_next_available_slot()
		if !slot:
			push_error('Hand Error: draw card did not find an available slot')
			return
		var data = deck.draw()
		if data == null:
			push_warning('Hand Warning: no cards remaining')
			return
		var card = CardFactory.create_card(data)
		slot.set_card(card)
		card_drawn.emit(card)
		
func get_slots() -> Array[Slot]:
	var slot_nodes: Array[Slot] = []
	slot_nodes.assign(slots.get_children())
	return slot_nodes
	
func _get_next_available_slot():
	for slot in slots.get_children():
		if slot.is_empty():
			return slot

func take_cards(cards: Array[Card]) -> Array[CardData]:
	var taken: Array[CardData] = []
	for slot in get_slots():
		var card := slot.get_card()
		if card and card in cards:
			slot.take_card()
			taken.append(card.data)
			card.queue_free()
	return taken
