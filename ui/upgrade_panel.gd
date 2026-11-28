extends PanelContainer

signal closed

@onready var info_label: Label = $VBox/Header/InfoLabel
@onready var close_btn: Button = $VBox/Header/CloseBtn
@onready var sell_btn: Button = $VBox/SellBtn
@onready var storage_btn: Button = $VBox/StorageBtn
@onready var rod_btn: Button = $VBox/RodBtn
@onready var house_btn: Button = $VBox/HouseBtn

func _ready() -> void:
	close_btn.pressed.connect(func(): closed.emit())
	sell_btn.pressed.connect(func(): GameState.sell_all_fish())
	storage_btn.pressed.connect(func(): GameState.buy_upgrade("storage"))
	rod_btn.pressed.connect(func(): GameState.buy_upgrade("rod"))
	house_btn.pressed.connect(func(): GameState.buy_upgrade("house"))

	Events.money_changed.connect(func(_m): refresh())
	Events.storage_changed.connect(func(_c, _max): refresh())
	Events.upgrade_purchased.connect(func(_b, _l): refresh())
	refresh()

func refresh() -> void:
	info_label.text = "$%d | Рыба: %d/%d" % [
		GameState.money, GameState.stored_fish.size(), GameState.max_storage
	]
	sell_btn.disabled = GameState.stored_fish.is_empty()
	_update_upgrade_btn(storage_btn, "Склад", "storage")
	_update_upgrade_btn(rod_btn, "Удочка", "rod")
	_update_upgrade_btn(house_btn, "Домик", "house")

func _update_upgrade_btn(btn: Button, title: String, branch: String) -> void:
	var lvl := GameState.get_level(branch)
	var cost := GameState.get_next_upgrade_cost(branch)
	if cost < 0:
		btn.text = "%s (Ур. %d) — MAX" % [title, lvl]
		btn.disabled = true
	else:
		btn.text = "%s (Ур. %d) — $%d" % [title, lvl, cost]
		btn.disabled = GameState.money < cost
