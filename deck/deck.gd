class_name Deck
extends TextureRect

signal changed

var draw_pile: Array[CardData]
var discard_pile: Array[CardData]

func setup(cards: Array[CardData]):
	draw_pile = cards.duplicate()
	discard_pile.clear()
	draw_pile.shuffle()
	changed.emit()

func draw() -> CardData:
	if draw_pile.is_empty():
		_reshuffle_discard()
	if draw_pile.is_empty():
		return null
	var card: CardData = draw_pile.pop_back()
	changed.emit()
	return card
	
func draw_many(n: int):
	var drawn: Array[CardData] = []
	for i in n:
		var card := draw()
		if card == null:
			break
		drawn.append(card)
	return drawn	
	
func discard(cards: Array[CardData]):
	discard_pile.append_array(cards)
	changed.emit()
	
func all_cards() -> Array[Card]:
	var all: Array[Card] = []
	var all_data = draw_pile + discard_pile
	for card in all_data:
		all.append(CardFactory.create_card(card))
	return all
	
func draw_count():
	return draw_pile.size()
	
func discard_count():
	return discard_pile.size()
	
func add(card_data: CardData):
	draw_pile.append(card_data)
		
func _reshuffle_discard():
	if discard_pile.is_empty():
		return
	draw_pile.append_array(discard_pile)
	discard_pile.clear()
	draw_pile.shuffle()
