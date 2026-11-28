class_name BalanceConfig
extends RefCounted

# Склад: вместимость рыбы
const STORAGE_LEVELS: Array[Dictionary] = [
	{"level": 1, "cost": 0,  "capacity": 3},
	{"level": 2, "cost": 15, "capacity": 6},
	{"level": 3, "cost": 40, "capacity": 12},
	{"level": 4, "cost": 90, "capacity": 20},
]

# Удочка: скорость ловли и доступ к редкой рыбе (min_rod_level)
const ROD_LEVELS: Array[Dictionary] = [
	{"level": 1, "cost": 0,   "fishing_time": 3.0},
	{"level": 2, "cost": 20,  "fishing_time": 2.3}, # открывает Золотого карпа!
	{"level": 3, "cost": 60,  "fishing_time": 1.6},
	{"level": 4, "cost": 150, "fishing_time": 1.0},
]

# Домик: стадии ремонта (пока меняем цвет заглушки, позже — текстуру)
const HOUSE_LEVELS: Array[Dictionary] = [
	{"level": 1, "cost": 0,   "name": "Ветхая хижина", "color": Color("#4a2e16")},
	{"level": 2, "cost": 25,  "name": "Крепкий домик", "color": Color("#7c4d25")},
	{"level": 3, "cost": 70,  "name": "Уютный коттедж", "color": Color("#b5733a")},
	{"level": 4, "cost": 180, "name": "Дом мечты",     "color": Color("#e09f52")},
]
