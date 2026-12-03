class_name GameScreen
extends Control

const DELAY = 0.5
const STARTING_MONEY = 10

var BoardScene = preload("res://component/board/board.tscn")
var ShopScene = preload("res://component/board/shop.tscn")

@onready var controls = $Controls
@onready var card_manager = $CardManager
@onready var money = $MoneyContainer/Money
@onready var rig = $Center/VBox/Rig
@onready var board_and_shop = $Center/VBox/BoardAndShop
@onready var hand_score = $Center/VBox/HandScore
@onready var deck = $Bottom/DeckContainer/Deck
@onready var hand = $Bottom/Hand
@onready var score = $ScoreContainer/Score
@onready var boss_container = $BossContainer
var board: Board
var shop: Shop
var is_boss := false

func _ready():
	if is_boss:
		boss_container.add_child(BossFactory.create_boss())
	else:
		for child in boss_container.get_children():
			child.queue_free()
	money.earn(STARTING_MONEY)
	deck.setup(CardFactory.create_standard_deck())
	controls.register_slots(hand.get_slots())
	_setup_shop()
	hand.card_drawn.connect(controls.register_card)
	controls.card_moved.connect(_on_card_moved)
	hand_score.hide_score()
	score.target_score = 100
	score.score = 0
	hand.deck = deck
	hand.deal()
	#hand.get_slots()[0].get_card().grab_focus()
	
func _setup_board():
	_clear_board_and_shop()
	board = BoardScene.instantiate()
	board_and_shop.add_child(board)
	controls.register_slots(board.get_slots())

func _setup_shop():
	_clear_board_and_shop()
	shop = ShopScene.instantiate()
	board_and_shop.add_child(shop)
	shop.purchase_requested.connect(_on_purchase_requested)
	
func _clear_board_and_shop():
	for child in board_and_shop.get_children():
		child.queue_free()
		
func _on_purchase_requested(card: Card):
	if money.purchase(card.data.get_cost()):
		print_debug('purchased!')
	else:
		print_debug('not purchased!')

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
	rig.clear_card_scores()
	_after_turn()

func _play_slot(slot: Slot, i: int, board_cards: Array[Card], hand_cards: Array[Card], deck_cards: Array[Card]):
	var effect = card_manager.get_effect(slot.get_card(), i, board_cards, hand_cards, deck_cards)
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
	_setup_shop()
