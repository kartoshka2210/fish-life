extends Node

var money: int = 0
var rod_level: int = 1
var storage_level: int = 1
var house_level: int = 1

var max_storage: int = 3 # маленький лимит для быстрой проверки заполнения
var stored_fish: Array[FishData] = []
var fish_pool: Array[FishData] = []

func _ready() -> void:
	_load_fish_pool("res://data/fish/")

func _load_fish_pool(dir_path: String) -> void:
	var dir := DirAccess.open(dir_path)
	if not dir:
		push_error("Не найдена папка с рыбами: " + dir_path)
		return

	dir.list_dir_begin()
	var file_name := dir.get_next()
	while file_name != "":
		# Обработка .remap нужна, чтобы загрузка работала и после экспорта в .exe
		var clean_name := file_name.trim_suffix(".remap")
		if not dir.current_is_dir() and clean_name.ends_with(".tres"):
			var res := ResourceLoader.load(dir_path + clean_name)
			if res is FishData:
				fish_pool.append(res)
		file_name = dir.get_next()
	dir.list_dir_end()
	print("[GameState] Загружено видов рыб: ", fish_pool.size())

func is_storage_full() -> bool:
	return stored_fish.size() >= max_storage

func roll_random_fish() -> FishData:
	var available: Array[FishData] = []
	var total_weight: float = 0.0

	for fish in fish_pool:
		if fish.min_rod_level <= rod_level:
			available.append(fish)
			total_weight += fish.drop_weight

	if available.is_empty():
		return null

	var roll := randf() * total_weight
	var cumulative: float = 0.0
	for fish in available:
		cumulative += fish.drop_weight
		if roll <= cumulative:
			return fish
	return available.back()

func add_fish_to_storage(fish: FishData) -> bool:
	if not fish or is_storage_full():
		return false
	stored_fish.append(fish)
	Events.fish_stored.emit(fish)
	Events.storage_changed.emit(stored_fish.size(), max_storage)
	print("[Склад] Добавлено: %s (%d/%d)" % [fish.display_name, stored_fish.size(), max_storage])
	return true

func sell_all_fish() -> int:
	if stored_fish.is_empty():
		print("[Продажа] Склад пуст.")
		return 0

	var earned: int = 0
	for fish in stored_fish:
		earned += fish.base_price

	var count := stored_fish.size()
	stored_fish.clear()
	money += earned

	Events.storage_changed.emit(0, max_storage)
	Events.money_changed.emit(money)
	print("[Продажа] Продано рыб: %d на сумму +%d. Баланс: %d" % [count, earned, money])
	return earned
	
func get_level(branch: String) -> int:
	match branch:
		"storage": return storage_level
		"rod": return rod_level
		"house": return house_level
	return 1

func get_table(branch: String) -> Array[Dictionary]:
	match branch:
		"storage": return BalanceConfig.STORAGE_LEVELS
		"rod": return BalanceConfig.ROD_LEVELS
		"house": return BalanceConfig.HOUSE_LEVELS
	return []

func get_next_upgrade_cost(branch: String) -> int:
	var table := get_table(branch)
	var current_lvl := get_level(branch)
	if current_lvl >= table.size():
		return -1 # максимальный уровень
	return table[current_lvl]["cost"]

func get_fishing_duration() -> float:
	var idx := clampi(rod_level - 1, 0, BalanceConfig.ROD_LEVELS.size() - 1)
	return BalanceConfig.ROD_LEVELS[idx]["fishing_time"]

func get_house_color() -> Color:
	var idx := clampi(house_level - 1, 0, BalanceConfig.HOUSE_LEVELS.size() - 1)
	return BalanceConfig.HOUSE_LEVELS[idx]["color"]

func buy_upgrade(branch: String) -> bool:
	var cost := get_next_upgrade_cost(branch)
	if cost < 0 or money < cost:
		return false

	money -= cost
	match branch:
		"storage":
			storage_level += 1
			max_storage = BalanceConfig.STORAGE_LEVELS[storage_level - 1]["capacity"]
			Events.storage_changed.emit(stored_fish.size(), max_storage)
		"rod":
			rod_level += 1
		"house":
			house_level += 1

	Events.money_changed.emit(money)
	Events.upgrade_purchased.emit(branch, get_level(branch))
	print("[Прокачка] %s -> Ур. %d (остаток: %d)" % [branch, get_level(branch), money])
	return true

func get_fish_by_id(fish_id: String) -> FishData:
	for fish in fish_pool:
		if fish.id == fish_id:
			return fish
	return null

func export_save_data() -> Dictionary:
	var fish_ids: Array[String] = []
	for fish in stored_fish:
		fish_ids.append(fish.id)

	return {
		"schema_version": 1,
		"money": money,
		"storage_level": storage_level,
		"rod_level": rod_level,
		"house_level": house_level,
		"stored_fish_ids": fish_ids,
		"last_saved_time": int(Time.get_unix_time_from_system()),
	}

func import_save_data(data: Dictionary) -> void:
	money = int(data.get("money", 0))
	storage_level = clampi(int(data.get("storage_level", 1)), 1, BalanceConfig.STORAGE_LEVELS.size())
	rod_level = clampi(int(data.get("rod_level", 1)), 1, BalanceConfig.ROD_LEVELS.size())
	house_level = clampi(int(data.get("house_level", 1)), 1, BalanceConfig.HOUSE_LEVELS.size())

	max_storage = BalanceConfig.STORAGE_LEVELS[storage_level - 1]["capacity"]

	stored_fish.clear()
	for fish_id in data.get("stored_fish_ids", []):
		var fish := get_fish_by_id(str(fish_id))
		if fish and stored_fish.size() < max_storage:
			stored_fish.append(fish)

	Events.money_changed.emit(money)
	Events.storage_changed.emit(stored_fish.size(), max_storage)
