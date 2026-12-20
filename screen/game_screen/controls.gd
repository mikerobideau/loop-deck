class_name Controls
extends Node2D

signal card_moved(card: Card, from_slot: Slot, to_slot: Slot)
signal selection_changed(cards: Array[Card])

var dragged_card: Card
var selected_cards: Array[Card] = []
var source_slot: Slot
var highlight_slot: Slot = null
var slots: Array[Slot] = []
var can_drop: Callable

func _process(_delta: float):
	if dragged_card:
		_highlight(_best_slot())
	elif selected_cards.size() == 1:
		var focused := get_viewport().gui_get_focus_owner()
		if focused is Slot and focused.is_empty():
			_highlight(focused)
		else:
			_highlight(_slot_under_mouse())
	else: 
		_highlight(null)
		
func _allows(card: Card, from_slot: Slot, to_slot: Slot) -> bool:
	return not can_drop.is_valid() or can_drop.call(card, from_slot, to_slot)
		
func _unhandled_input(event: InputEvent):
	if event.is_action_pressed('ui_cancel') or event.is_action_pressed('cancel'):
		clear_selection()

func get_selected_cards() -> Array[Card]:
	return selected_cards.duplicate()

func register_slots(new_slots: Array):
	for slot in new_slots:
		slots.append(slot as Slot)
		slot.clicked.connect(_on_slot_clicked)
		slot.tree_exiting.connect(func(): slots.erase(slot))
		
func register_card(card: Card):
	card.draggable = true
	card.drag_started.connect(_on_drag_started)
	card.drag_ended.connect(_on_drag_ended)
	card.clicked.connect(_on_card_clicked)
	card.tree_exiting.connect(_deselect.bind(card))
	
func clear_selection():
	for card in selected_cards.duplicate():
		_deselect(card)
		
func _deselect(card: Card):
	if card not in selected_cards:
		return
	selected_cards.erase(card)
	card.set_selected(false)
	if selected_cards.is_empty():
		_highlight(null)
	selection_changed.emit(selected_cards)
		
func _on_slot_clicked(slot: Slot):
	var card = selected_cards[0] if selected_cards.size() == 1 else null
	if card and slot.is_empty():
		var from_slot := card.get_parent().get_parent() as Slot
		if not _allows(card, from_slot, slot):
			return
		clear_selection()
		_place(card, card.get_parent().get_parent() as Slot, slot)
		
func _on_card_clicked(card: Card):
	if card in selected_cards:
		_deselect(card)
	else:
		selected_cards.append(card)
		card.set_selected(true)
		selection_changed.emit(selected_cards)
		
func _place(card: Card, from_slot: Slot, to_slot: Slot):
	to_slot.set_card(card)
	card.accept_drop()
	card_moved.emit(card, from_slot, to_slot)
	card.grab_focus()
		
func _best_slot():
	var card_rect = Rect2(dragged_card.global_position, dragged_card.size)
	var best_slot: Slot = null
	var best_area = 0.0
	for slot in slots:
		if not slot.is_visible_in_tree() or not slot.is_empty():
			continue
		if not _allows(dragged_card, source_slot, slot):
			continue
		var area := card_rect.intersection(slot.get_global_rect()).get_area()
		if area > best_area:
			best_area = area
			best_slot = slot
	return best_slot
	
func _slot_under_mouse() -> Slot:
	var card: Card = selected_cards[0] if selected_cards.size() == 1 else null
	var from_slot = card.get_parent().get_parent() as Slot if card else null
	var mouse_pos = get_global_mouse_position()
	for slot in slots:
		if slot.is_visible_in_tree() and slot.is_empty() and slot.get_global_rect().has_point(mouse_pos) and _allows(card, from_slot, slot):
			return slot
	return null

func _highlight(slot: Slot):
	if slot == highlight_slot:
		return
	if highlight_slot:
		highlight_slot.set_highlight(false)
	highlight_slot = slot
	if highlight_slot:
		slot.set_highlight(true)
	
func _on_drag_started(card: Card):
	clear_selection()
	dragged_card = card
	source_slot = card.get_parent().get_parent() as Slot
	
func _on_drag_ended(card: Card):
	var to_slot := highlight_slot
	_highlight(null)
	var from_slot = source_slot
	dragged_card = null
	source_slot = null
	if to_slot == null:
		card.return_home()
		return
	_place(card, from_slot, to_slot)
