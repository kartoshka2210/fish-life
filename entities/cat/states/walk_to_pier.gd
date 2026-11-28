extends CatState

func enter() -> void:
	cat.visible = true
	print("[FSM] Кот идет на пирс")

func update(delta: float) -> void:
	var target := cat.fishing_point.global_position
	cat.global_position = cat.global_position.move_toward(target, cat.move_speed * delta)
	if cat.global_position.distance_to(target) < 2.0:
		transition_requested.emit("Fishing")
