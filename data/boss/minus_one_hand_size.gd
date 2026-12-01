class_name MinusOneHandSize
extends BossData

func get_hand_size(current_hand_size: int) -> int:
	return clamp(current_hand_size - 1, 1, INF)
