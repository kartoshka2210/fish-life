extends Node

@export var overlay_size: Vector2i = Vector2i(420, 240)

func _ready() -> void:
	_setup_window()

func _setup_window() -> void:
	var win := get_window()
	win.transparent_bg = true
	Engine.max_fps = 30

	var screen_id := DisplayServer.window_get_current_screen()
	var usable_rect := DisplayServer.screen_get_usable_rect(screen_id)

	win.size = overlay_size
	# Прижимаем окно к левому нижнему углу над панелью задач
	win.position = Vector2i(usable_rect.position.x, usable_rect.end.y - overlay_size.y)

	print("Window pos: ", win.position, " | size: ", win.size)

const ACTIVE_FPS := 30
const IDLE_FPS := 15

func _process(_delta: float) -> void:
	var win := get_window()
	var win_rect := Rect2i(win.position, win.size)
	var mouse_pos := DisplayServer.mouse_get_position()

	var target_fps := ACTIVE_FPS if win_rect.has_point(mouse_pos) else IDLE_FPS
	if Engine.max_fps != target_fps:
		Engine.max_fps = target_fps
