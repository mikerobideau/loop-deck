class_name LoopIsInstrument
extends ActiveCondition

@export var instrument: LoopData.Instrument

func is_active(context: ConditionContext) -> bool:
	var i = context.slot_index
	return context.board[i].data.instrument == instrument

func description() -> String:
	return 'If loop is ' + LoopData.instrument_text(instrument)
