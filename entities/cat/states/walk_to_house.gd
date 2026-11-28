extends CatState

func enter() -> void:
	print("[FSM] Кот несет рыбу на склад")

func update(delta: float) -> void:
	var target := cat.door_point.global_position
	cat.global_position = cat.global_position.move_toward(target, cat.move_speed * delta)
	if cat.global_position.distance_to(target) < 2.0:
		GameState.add_fish_to_storage(cat.carried_fish)
		cat.carried_fish = null
		transition_requested.emit("IdleInHouse")
