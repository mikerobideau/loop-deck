class_name Loop
extends Card

@onready var value_label = $Value
@onready var name_label = $Name
@onready var rarity_label = $Rarity
@onready var art = $Swirl

func _on_data_set():
	_update_labels_and_art()

func _update_labels_and_art():
	if is_node_ready() and data:
		name_label.text = data.name
		value_label.text = str(data.value)
		rarity_label.text = Rarity.text_of(data.rarity)
		art.texture = data.art
