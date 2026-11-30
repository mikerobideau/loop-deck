class_name ScoreEffectResponse
extends EffectResponse

@export var type: ScoreEffect.Type
@export var value: int

func text() -> String:
	return str(value) + ' ' + ScoreEffect.type_text(type)
