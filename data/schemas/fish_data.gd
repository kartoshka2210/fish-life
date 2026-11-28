class_name FishData
extends Resource

enum Rarity { COMMON, UNCOMMON, RARE, LEGENDARY }

@export var id: String = "carp"
@export var display_name: String = "Карась"
@export var base_price: int = 5
@export var rarity: Rarity = Rarity.COMMON
@export var min_rod_level: int = 1
@export var drop_weight: float = 10.0
