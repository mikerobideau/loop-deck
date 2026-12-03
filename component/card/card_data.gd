class_name CardData
extends Resource

@export var name: String
@export var rarity: Rarity.Value
@export var ability: Ability

var rarity_cost: Dictionary = {
	Rarity.Value.COMMON: 3,
	Rarity.Value.UNCOMMON: 5,
	Rarity.Value.RARE: 7, 
	Rarity.Value.LEGENDARY: 9
}

var description: String:
	get():
		return ability.description()

func get_cost() -> int:
	return rarity_cost.get(rarity)
