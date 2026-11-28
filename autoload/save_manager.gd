extends Node

const SAVE_PATH := "user://save.json"
const TMP_PATH := "user://save.json.tmp"
const AUTOSAVE_INTERVAL := 60.0

func _ready() -> void:
	load_game()

	# Автосохранение по таймеру
	var timer := Timer.new()
	timer.wait_time = AUTOSAVE_INTERVAL
	timer.autostart = true
	timer.timeout.connect(save_game)
	add_child(timer)

	# Сохраняем сразу после важных действий
	Events.upgrade_purchased.connect(func(_b, _l): save_game())

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		save_game()

func save_game() -> void:
	var data := GameState.export_save_data()
	var json_text := JSON.stringify(data, "\t")

	var file := FileAccess.open(TMP_PATH, FileAccess.WRITE)
	if not file:
		push_error("[SaveManager] Не удалось открыть временный файл для записи")
		return
	file.store_string(json_text)
	file.flush()
	file.close()

	# Атомарная замена основного файла
	var err := DirAccess.rename_absolute(
		ProjectSettings.globalize_path(TMP_PATH),
		ProjectSettings.globalize_path(SAVE_PATH)
	)
	if err == OK:
		print("[SaveManager] Игра сохранена.")
	else:
		push_error("[SaveManager] Ошибка переименования файла сохранения: " + str(err))

func load_game() -> void:
	if not FileAccess.file_exists(SAVE_PATH):
		print("[SaveManager] Файл сохранения не найден — старт новой игры.")
		return

	var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if not file:
		return
	var parsed = JSON.parse_string(file.get_as_text())
	file.close()

	if typeof(parsed) != TYPE_DICTIONARY:
		push_error("[SaveManager] Файл сохранения поврежден.")
		return

	GameState.import_save_data(parsed)
	_process_offline_progress(int(parsed.get("last_saved_time", 0)))

func _process_offline_progress(last_saved_time: int) -> void:
	if last_saved_time <= 0:
		return

	var now := int(Time.get_unix_time_from_system())
	var elapsed := maxi(0, now - last_saved_time)
	if elapsed < 10:
		return

	# Примерное время одного полного цикла кота: отдых (2с) + дорога туда-обратно (~5.5с) + рыбалка
	var cycle_time := 7.5 + GameState.get_fishing_duration()
	var potential_catches := int(elapsed / cycle_time)
	var free_slots := GameState.max_storage - GameState.stored_fish.size()
	var actual_catches := mini(potential_catches, free_slots)

	for i in actual_catches:
		var fish := GameState.roll_random_fish()
		if fish:
			GameState.add_fish_to_storage(fish)

	if actual_catches > 0:
		print("[Офлайн] Прошло %d сек. Кот поймал рыб: %d" % [elapsed, actual_catches])
