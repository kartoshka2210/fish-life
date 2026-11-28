extends Node2D

@onready var house: ColorRect = $HousePlaceholder
@onready var pier: ColorRect = $PierPlaceholder
@onready var upgrade_panel: PanelContainer = $UpgradePanel

func _ready() -> void:
	house.gui_input.connect(_on_house_gui_input)
	upgrade_panel.closed.connect(_close_menu)
	Events.upgrade_purchased.connect(_on_upgrade_purchased)

	house.color = GameState.get_house_color()
	upgrade_panel.visible = false

	await get_tree().create_timer(0.2).timeout
	_update_click_polygon()

func _update_click_polygon() -> void:
	if upgrade_panel.visible:
		# Когда меню открыто — делаем кликабельным всё компактное окно (420x240)
		var s := Vector2(get_window().size)
		DisplayServer.window_set_mouse_passthrough(PackedVector2Array([
			Vector2(0, 0), Vector2(s.x, 0), Vector2(s.x, s.y), Vector2(0, s.y)
		]))
		return

	# Когда меню закрыто — сжимаем область кликов обратно до домика и пирса
	var h := house.get_global_rect()
	var p := pier.get_global_rect()
	var pier_top := p.position.y - 60.0

	DisplayServer.window_set_mouse_passthrough(PackedVector2Array([
		Vector2(h.position.x, h.position.y),
		Vector2(h.end.x, h.position.y),
		Vector2(h.end.x, pier_top),
		Vector2(p.end.x, pier_top),
		Vector2(p.end.x, p.end.y),
		Vector2(h.position.x, h.end.y),
	]))

func _on_house_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		upgrade_panel.visible = not upgrade_panel.visible
		if upgrade_panel.visible:
			upgrade_panel.refresh()
		_update_click_polygon()

func _close_menu() -> void:
	upgrade_panel.visible = false
	_update_click_polygon()

func _on_upgrade_purchased(branch: String, _new_level: int) -> void:
	if branch == "house":
		house.color = GameState.get_house_color()

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		SaveManager.save_game()
		get_tree().quit()
