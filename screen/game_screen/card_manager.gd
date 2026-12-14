class_name CardManager
extends Node

func get_effect(card: Card, slot_index: int, board: Array[Card], hand: Array[Card], deck: Array[Card]) -> EffectResponse:
	var context = get_context(card, slot_index, board, hand, deck)
	var ability = card.data.ability
	if ability == null:
		return null
	if ability.active_condition and !ability.active_condition.is_active(context):
		return null
	if ability.effect is ScoreEffect:
		return get_score_effect(context)
	else:
		return null

func get_context(card: Card, slot_index: int, board: Array[Card], hand: Array[Card], deck: Array[Card]) -> ConditionContext:
	var played: Array[Card] = []
	for c in board:
		if c:
			played.append(c)
	var context = ConditionContext.new()
	context.card = card
	context.slot_index = slot_index
	context.board = board
	context.hand = hand
	context.deck = deck
	context.played_cards = played
	return context

func find_matches(context: ConditionContext) -> MatchResponse:
	return context.card.data.ability.match_condition.find_matches(context)
	
func get_score_effect(context: ConditionContext) -> ScoreEffectResponse:
	var ability = context.card.data.ability
	var response = ScoreEffectResponse.new()
	var score_effect = ability.effect
	response.type = score_effect.type
	var total = 0
	if ability.match_condition: #reward for each match
		for match in find_matches(context).matches:
			total += score_effect.value
	else: #flat reward
		total = score_effect.value
	response.value = total
	return response

func get_base_score_effect(card: Card) -> ScoreEffectResponse:
	var response = ScoreEffectResponse.new()
	response.type = ScoreEffect.Type.POINTS
	response.value = card.data.value
	return response
