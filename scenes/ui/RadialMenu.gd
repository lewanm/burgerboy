class_name RadialMenu
extends Control

signal option_selected(option_data: Variant)
signal menu_closed

# Orden de índices: 0 = Top, 1 = Right, 2 = Bottom, 3 = Left
@onready var slots: Array[Node2D] = [
	$SlotTop,
	$SlotRight,
	$SlotBottom,
	$SlotLeft
]

var slot_options: Array[Variant] = [null, null, null, null]
var selected_index: int = -1
var is_open: bool = false
var _held_directions: Array[int] = []

func _ready() -> void:
	visible = false
	set_process_input(false)

func open(options: Array) -> void:
	_held_directions.clear()
	selected_index = -1
	slot_options = [null, null, null, null]

	for slot in slots:
		slot.visible = false
		slot.scale = Vector2.ONE
		slot.get_node("BgSprite").modulate = Color.WHITE

	var count := mini(options.size(), 4)
	var target_indices := _get_target_indices(count)

	for i in range(count):
		var slot_idx := target_indices[i]
		var opt: Variant = options[i]
		slot_options[slot_idx] = opt

		var slot := slots[slot_idx]
		slot.visible = true
		var icon_sprite: Sprite2D = slot.get_node("IconSprite")
		icon_sprite.texture = opt.get("icon") if opt is Dictionary else null

	is_open = true
	visible = true

	await get_tree().process_frame
	if is_open:
		set_process_input(true)

func close() -> void:
	is_open = false
	visible = false
	set_process_input(false)
	_held_directions.clear()
	selected_index = -1
	menu_closed.emit()

func _input(event: InputEvent) -> void:
	if not is_open or event.is_echo():
		return

	if event.is_action_pressed("ui_cancel") or event.is_action_pressed("interact"):
		get_viewport().set_input_as_handled()
		close()
		return

	var dir_index := _get_direction_index(event)
	if dir_index == -1:
		return

	get_viewport().set_input_as_handled()

	if event.is_action_pressed("move_up") or event.is_action_pressed("move_right") \
		or event.is_action_pressed("move_down") or event.is_action_pressed("move_left"):
		_on_direction_pressed(dir_index)
	elif event.is_action_released("move_up") or event.is_action_released("move_right") \
		or event.is_action_released("move_down") or event.is_action_released("move_left"):
		_on_direction_released(dir_index)

func _get_target_indices(count: int) -> Array[int]:
	match count:
		1:
			return [0]
		2:
			return [3, 1] # Izquierda y Derecha
		3:
			return [3, 0, 1] # Izquierda, Arriba y Derecha
		_:
			return [0, 1, 2, 3] # Arriba, Derecha, Abajo e Izquierda

func _get_direction_index(event: InputEvent) -> int:
	if event.is_action("move_up"):
		return 0
	if event.is_action("move_right"):
		return 1
	if event.is_action("move_down"):
		return 2
	if event.is_action("move_left"):
		return 3
	return -1

func _on_direction_pressed(index: int) -> void:
	_held_directions.erase(index)
	_held_directions.append(index)

	if slots[index].visible and slot_options[index] != null:
		_select_slot(index)

func _on_direction_released(index: int) -> void:
	_held_directions.erase(index)

	if not _held_directions.is_empty():
		var fallback: int = _held_directions.back()
		if slots[fallback].visible and slot_options[fallback] != null:
			_select_slot(fallback)
		else:
			_clear_highlight()
		return

	if selected_index != -1 and slots[selected_index].visible and slot_options[selected_index] != null:
		var chosen: Variant = slot_options[selected_index]
		option_selected.emit(chosen)
		close()

func _select_slot(index: int) -> void:
	_clear_highlight()
	selected_index = index
	var curr_slot := slots[selected_index]
	curr_slot.scale = Vector2(1.12, 1.12)
	curr_slot.get_node("BgSprite").modulate = Color(1.3, 1.3, 1.3)

func _clear_highlight() -> void:
	if selected_index != -1:
		var prev_slot := slots[selected_index]
		prev_slot.scale = Vector2.ONE
		prev_slot.get_node("BgSprite").modulate = Color.WHITE
		selected_index = -1
