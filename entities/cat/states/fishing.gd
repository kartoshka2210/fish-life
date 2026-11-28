extends CatState

var _timer: float = 0.0

func enter() -> void:
	_timer = GameState.get_fishing_duration()
	print("[FSM] Кот закинул удочку...")

func update(delta: float) -> void:
	_timer -= delta
	if _timer <= 0.0:
		cat.carried_fish = GameState.roll_random_fish()
		if cat.carried_fish:
			print("[FSM] Поймана рыба: %s (цена: %d)" % [cat.carried_fish.display_name, cat.carried_fish.base_price])
		transition_requested.emit("WalkToHouse")
