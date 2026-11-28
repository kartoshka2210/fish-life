class_name Cat
extends Node2D

@export var move_speed: float = 90.0
@export var rest_duration: float = 2.0
@export var fishing_duration: float = 3.0

@export var door_point: Marker2D
@export var fishing_point: Marker2D

@onready var state_machine: StateMachine = $StateMachine
@onready var visual: ColorRect = $Visual
# Когда нарисуешь спрайты, добавь узел AnimatedSprite2D в Cat.tscn
# и раскомментируй строчку ниже:
# @onready var sprite: AnimatedSprite2D = $AnimatedSprite2D

var carried_fish: FishData = null

func _ready() -> void:
	if door_point and fishing_point:
		state_machine.state_changed.connect(_on_state_changed)
		state_machine.init(self)
	else:
		push_error("Назначь DoorPoint и FishingPoint в инспекторе кота!")

func _on_state_changed(state_name: String) -> void:
	# Разворот в сторону движения (работает и для будущего Sprite2D/AnimatedSprite2D)
	if state_name == "WalkToPier" or state_name == "Fishing":
		scale.x = 1.0
	elif state_name == "WalkToHouse":
		scale.x = -1.0

	# Подготовка под будущие анимации:
	# if sprite and sprite.sprite_frames.has_animation(state_name):
	#     sprite.play(state_name)
