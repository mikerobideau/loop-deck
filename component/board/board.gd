class_name Board
extends Panel

const MAX_CARDS = 4

@onready var slots = $Slots

func get_cards() -> Array[Card]:
	var cards: Array[Card] = []
	for slot in get_slots():
		var card = slot.get_card()
		if card:
			cards.append(card)
	return cards
	
#get card array including nulls
func get_cards_by_slot() -> Array[Card]:
	var cards: Array[Card] = []
	for slot in get_slots():
		var card = slot.get_card()
		cards.append(card)
	return cards

func get_slots() -> Array[Slot]:
	var slot_nodes: Array[Slot] = []
	slot_nodes.assign(slots.get_children())
	return slot_nodes
	
func has_slot(slot: Slot) -> bool:
	return slot in get_slots()
	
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
		
func is_full() -> bool:
	return get_cards().size() >= MAX_CARDS
