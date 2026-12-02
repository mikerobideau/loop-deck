class_name CardFactoryGlobal
extends Node

var CardScene = preload("res://component/card/card.tscn")
var GearScene = preload("res://asset/gear/1x/gear.png")
var StandardDeckData = preload("res://data/deck/standard_deck.tres")

func create_card(data: CardData) -> Card:
	var card = CardScene.instantiate()
	card.data = data
	return card

func create_gear(data: GearData) -> Card:
	var gear = GearScene.instantiate()
	gear.data = data
	return gear
	
func create_standard_deck() -> Array[CardData]:
	var cards: Array[CardData] = []
	for data in StandardDeckData.cards:
		cards.append(data.duplicate())
	return cards
