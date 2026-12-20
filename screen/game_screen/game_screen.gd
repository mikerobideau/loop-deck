class_name GameScreen
extends Control

signal game_over()
signal round_complete()
signal won()

enum State {
	TURN,
	SCORING,
	SHOP
}

const DELAY = 0.5
const STARTING_MONEY = 10
const TURNS = 3
const DISCARDS = 2

var BoardScene = preload("res://component/board/board.tscn")
var ShopScene = preload("res://component/board/shop.tscn")

@onready var controls = $Controls
@onready var card_manager = $CardManager
@onready var run_state = $RunState
@onready var money = $MoneyContainer/Money
@onready var level_label = $TopLeft/VBox/Level
@onready var turns_remaining_label = $TopLeft/VBox/VBox/TurnsRemaining
@onready var discards_remaining_label = $TopLeft/VBox/VBox/DiscardsRemaining
@onready var rig = $Center/VBox/Rig
@onready var board = $Center/VBox/BoardAndShop/Board
@onready var shop = $Center/VBox/BoardAndShop/Shop
@onready var hand_score = $Center/VBox/HandScore
@onready var prompt = $Center/VBox/Prompt 
@onready var deck = $Bottom/DeckContainer/Deck
@onready var hand = $Bottom/Hand
@onready var score = $ScoreContainer/Score
@onready var boss_container = $BossContainer
@onready var play_button = $Bottom/ActionContainer/HBox/PlayButton
@onready var exit_shop_button = $Bottom/ActionContainer/HBox/ExitShopButton
@onready var discard_button = $Bottom/ActionContainer/HBox/DiscardButton

var turns_remaining:
	set(new_value):
		turns_remaining = new_value
		turns_remaining_label.text = str(turns_remaining) + ' turns remaining'
			
var discards_remaining:
	set(new_value):
		discards_remaining = new_value
		discards_remaining_label.text = str(discards_remaining) + ' discards remaining'
			
var is_game_over := false:
	set(new_value):
		is_game_over = new_value
		_set_interactive()
		
var is_boss := false
var state: State:
	set(new_value):
		state = new_value
		_set_interactive()
		match state:
			State.TURN:
				_setup_turn()
			State.SHOP:
				_setup_shop()
			State.SCORING:
				_setup_scoring()
			_:
				push_warning('Game screen - unknown state')

func _ready():
	_new_game()
	_start_round()
	
func _new_game():
	run_state.new_game()
	money.earn(STARTING_MONEY)
	deck.setup(CardFactory.create_standard_deck())
	hand.deck = deck
	controls.register_slots(hand.get_slots())
	controls.selection_changed.connect(_on_selection_changed)
	controls.can_drop = _can_drop
	hand.card_drawn.connect(controls.register_card)
	
func _start_round():
	level_label.text = 'LEVEL ' + str(run_state.level.number)
	turns_remaining = TURNS
	discards_remaining = DISCARDS
	score.score = 0
	hand_score.hide_score()
	score.target_score = run_state.level.score
	_setup_boss()
	_setup_turn()
	hand.deal()
	#hand.get_slots()[0].get_card().grab_focus()
	
func _set_interactive():
	var is_interactive = state != State.SCORING and is_game_over == false
	var mode = Node.PROCESS_MODE_INHERIT if is_interactive else Node.PROCESS_MODE_DISABLED
	board.process_mode = mode
	hand.process_mode = mode
	if not is_interactive:
		controls.clear_selection()
		get_viewport().gui_release_focus()
		play_button.disabled = true
	else:
		play_button.disabled = false

#-------------------------------------------------------------------------------
#TURN
#-------------------------------------------------------------------------------
	
func _setup_turn():
	prompt.text = 'Play up to 4 cards'
	board.show()
	shop.hide()
	controls.register_slots(board.get_slots())
	play_button.visible = true
	discard_button.visible = true
	exit_shop_button.visible = false
	
func _on_selection_changed(cards: Array[Card]):
	discard_button.disabled = discards_remaining == 0 or cards.is_empty() 

func _on_discard_button_pressed() -> void:
	if discards_remaining > 0:
		discards_remaining -= 1
		var cards: Array[Card] = controls.get_selected_cards()
		controls.clear_selection()
		deck.discard(hand.take_cards(cards))
		hand.deal()

func _can_drop(card: Card, from_slot: Slot, to_slot: Slot) -> bool:
	var entering_board = board.has_slot(to_slot) and not board.has_slot(from_slot)
	return not (entering_board and board.is_full())
		
#-------------------------------------------------------------------------------
#SCORING
#-------------------------------------------------------------------------------
func _setup_scoring():
	prompt.text = ''

func _on_play_button_pressed() -> void:
	state = State.SCORING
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
	var card = slot.get_card()
	if card is Loop:
		var base_score_effect = card_manager.get_base_score_effect(card)
		_handle_score_effect(slot, base_score_effect)
	await get_tree().create_timer(DELAY).timeout
	var effect = card_manager.get_effect(card, i, board_cards, hand_cards, deck_cards)
	if effect is ScoreEffectResponse:
		_handle_score_effect(slot, effect)
	else:
		print_debug('effect is not score effect')
	await get_tree().create_timer(DELAY).timeout
		
func _handle_score_effect(slot: Slot, effect: ScoreEffectResponse):
	slot.card_score_text = effect.text()
	hand_score.update(effect)
	
func _after_turn():
	turns_remaining -= 1
	if _is_game_over():
		print_debug('game over')
		is_game_over = true
		game_over.emit()
	elif _is_round_complete():
		if run_state.next_round():
			_start_round()
		else:
			won.emit()
	else:
		deck.discard(board.take_cards())
		hand.deal()
		state = State.SHOP

#-------------------------------------------------------------------------------
#SHOP
#-------------------------------------------------------------------------------

func _setup_shop():
	prompt.text = 'Buy cards'
	shop.reroll()
	board.hide()
	shop.show()
	shop.purchase_requested.connect(_on_purchase_requested)
	exit_shop_button.visible = true
	play_button.visible = false
	discard_button.visible = true
	
func _on_purchase_requested(card: Card):
	if money.purchase(card.data.get_cost()):
		deck.add(card.data)
		card.queue_free()
	else:
		print_debug('not purchased!')
	
func _on_exit_shop_button_pressed() -> void:
	state = State.TURN
	
#-------------------------------------------------------------------------------
#BOSS
#-------------------------------------------------------------------------------
	
func _setup_boss():
	if is_boss:
		boss_container.add_child(BossFactory.create_boss())
	else:
		for child in boss_container.get_children():
			child.queue_free()


#-------------------------------------------------------------------------------
#WIN/LOSS
#-------------------------------------------------------------------------------

func _is_game_over():
	return turns_remaining == 0
	
func _is_round_complete():
	return score.score >= score.target_score
