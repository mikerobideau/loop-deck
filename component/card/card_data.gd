class_name CardData
extends Resource

@export var name: String
@export var rarity: Rarity.Value
@export var ability: Ability

var description: String:
	get():
		return ability.description()
