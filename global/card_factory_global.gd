class_name CardFactoryGlobal
extends Node

var CardScene = preload("res://component/card/card.tscn")
var LoopScene = preload("res://component/card/loop.tscn")
var GearScene = preload("res://component/card/gear.tscn")
var StandardDeckData = preload("res://data/deck/standard_deck.tres")

func create_card(data: CardData) -> Card:
	if data is LoopData:
		return create_loop(data)
	elif data is GearData:
		return create_gear(data)
	var card = CardScene.instantiate()
	card.data = data
	return card
	
func create_loop(data: LoopData) -> Loop:
	var loop = LoopScene.instantiate()
	loop.data = data
	return loop

func create_gear(data: GearData) -> Gear:
	var gear = GearScene.instantiate()
	gear.data = data
	return gear
	
func random() -> Card:
	return create_card(create_standard_deck().pick_random())
	
func create_standard_deck() -> Array[CardData]:
	var cards: Array[CardData] = []
	for data in StandardDeckData.cards:
		cards.append(data.duplicate())
	return cards
