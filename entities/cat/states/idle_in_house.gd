extends CatState

var _timer: float = 0.0
var _waiting_logged: bool = false

func enter() -> void:
	cat.visible = false
	cat.global_position = cat.door_point.global_position
	_timer = cat.rest_duration
	_waiting_logged = false
	print("[FSM] Кот отдыхает в домике...")

func update(delta: float) -> void:
	if _timer > 0.0:
		_timer -= delta
		return

	if GameState.is_storage_full():
		if not _waiting_logged:
			print("[FSM] Склад полон! Кот ждет продажи рыбы.")
			_waiting_logged = true
		return

	transition_requested.emit("WalkToPier")
