class_name StateMachine
extends Node

signal state_changed(state_name: String)
@export var initial_state: Node

var current_state: CatState
var states: Dictionary = {}

func init(cat_owner: Cat) -> void:
	for child in get_children():
		if child is CatState:
			states[child.name.to_lower()] = child
			child.cat = cat_owner
			child.transition_requested.connect(_on_transition_requested)
			if initial_state == null:
				initial_state = child

	if initial_state is CatState:
		current_state = initial_state
		current_state.enter()
		state_changed.emit(current_state.name)

func _process(delta: float) -> void:
	if current_state:
		current_state.update(delta)

func _on_transition_requested(next_state_name: String) -> void:
	var next_state: CatState = states.get(next_state_name.to_lower())
	if not next_state or next_state == current_state:
		return

	if current_state:
		current_state.exit()
	current_state = next_state
	current_state.enter()
