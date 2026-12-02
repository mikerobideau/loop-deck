class_name GameScreen
extends Control

const DELAY = 0.5

@onready var controls = $Controls
@onready var card_manager = $CardManager
@onready var rig = $Center/VBox/Rig
@onready var board = $Center/VBox/Board
@onready var hand_score = $Center/VBox/HandScore
@onready var deck = $Bottom/DeckContainer/Deck
@onready var hand = $Bottom/Hand
@onready var score = $ScoreContainer/Score
@onready var boss_container = $BossContainer

var boss: Boss

var is_boss := true

func _ready():
	if is_boss:
		boss = BossFactory.create_boss()
		boss_container.add_child(boss)
	else:
		for child in boss_container.get_children():
			child.queue_free()
	deck.setup(CardFactory.create_standard_deck())
	controls.register_slots(hand.get_slots())
	controls.register_slots(board.get_slots())
	hand.card_drawn.connect(controls.register_card)
	controls.card_moved.connect(_on_card_moved)
	hand_score.hide_score()
	score.target_score = 100
	score.score = 0
	hand.deck = deck
	hand.deal()
	#hand.get_slots()[0].get_card().grab_focus()

func _on_card_moved(card: Card, from_slot: Slot, to_slot: Slot):
	pass

func _on_play_button_pressed() -> void:
	hand_score.show_score()
	var board_cards = board.get_cards_by_slot()
	var hand_cards = hand.get_cards()
	var deck_cards = deck.all_cards()
	var board_slots: Array[Slot] = board.get_slots()
	var rig_slots: Array[Slot] = rig.get_slots()
	
	#loops
	for i in board_slots.size():
		
		#board slot
		var board_slot = board_slots[i]
		if board_slot.is_empty():
			continue
		await _play_slot(board_slot, i, board_cards, hand_cards, deck_cards)
		
		#rig slot
		var rig_slot = rig_slots[i]
		if rig_slot.is_empty():
			continue
		await _play_slot(rig_slot, i, board_cards, hand_cards, deck_cards)
		
	score.score += hand_score.product()
	hand_score.hide_score()
	hand_score.reset()
	board.clear_card_scores()
	_after_turn()

func _play_slot(slot: Slot, i: int, board_cards: Array[Card], hand_cards: Array[Card], deck_cards: Array[Card]):
	var effect = card_manager.get_effect(slot.get_card(), board_cards, hand_cards, deck_cards)
	if effect is ScoreEffectResponse:
		_handle_score_effect(slot, effect)
	else:
		print_debug('effect is not score effect')
	await get_tree().create_timer(DELAY).timeout
		
func _handle_score_effect(slot: Slot, effect: ScoreEffectResponse):
	slot.card_score_text = effect.text()
	hand_score.update(effect)
		
func _after_turn():
	deck.discard(board.take_cards())
	hand.deal()
