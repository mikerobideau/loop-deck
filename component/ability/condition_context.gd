class_name ConditionContext
extends RefCounted

var card: Card
var played_cards: Array[Card]
var hand: Array[Card]
var deck: Array[CardData]

func _init(c: Card, pc: Array[Card], h: Array[Card], d: Array[CardData]):
	card = c
	played_cards = pc
	hand = h
	deck = d
