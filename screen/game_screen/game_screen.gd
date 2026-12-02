class_name GameScreen
extends Control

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
	for slot in board.get_slots():
		var card = slot.get_card()
		if !card:
			continue
		var effect = card_manager.get_effect(card, board.get_cards(), hand.get_cards(), deck.cards)
		if effect is ScoreEffectResponse:
			slot.card_score_text = effect.text()
			hand_score.update(effect)
		else:
			print_debug('effect is not score effect')
		await get_tree().create_timer(1).timeout
	score.score += hand_score.product()
	hand_score.hide_score()
	hand_score.reset()
	board.clear_card_scores()
	_after_turn()
	
func _after_turn():
	deck.discard(board.take_cards())
	hand.deal()
	
