class_name RadialMenu
extends Control

signal option_selected(option_data: Variant)
signal menu_closed

const DEFAULT_PLAYER_OFFSET := Vector2(0, -24)
const COLOR_NORMAL := Color.WHITE
const COLOR_HIGHLIGHT := Color(1.3, 1.3, 1.3, 1.0)
const COLOR_DISABLED := Color(0.38, 0.38, 0.38, 0.75)

# Orden de índices: 0 = Top, 1 = Right, 2 = Bottom, 3 = Left
@onready var slots: Array[Node2D] = [
	$SlotTop,
	$SlotRight,
	$SlotBottom,
	$SlotLeft
]

var slot_options: Array[Variant] = [null, null, null, null]
var slot_enabled: Array[bool] = [false, false, false, false]
var selected_index: int = -1
var is_open: bool = false
var _held_directions: Array[int] = []

func _ready() -> void:
	visible = false
	set_process_input(false)

# Modo dinámico (1 a 4 opciones): oculta los gajos sobrantes (usado por Dispensers)
func open(options: Array, target_player: Node2D = null) -> void:
	_prepare_open(target_player)
	var count := mini(options.size(), 4)
	var target_indices := _get_target_indices(count)

	for i in range(count):
		var slot_idx := target_indices[i]
		_configure_slot(slot_idx, options[i], true)

	_finish_open()

# Modo fijo (siempre muestra los 4 gajos; los null quedan grisados y bloqueados)
# fixed_slots = { 0: opt_top, 1: opt_right, 2: opt_bottom, 3: opt_left }
func open_fixed(fixed_slots: Dictionary, target_player: Node2D = null) -> void:
	_prepare_open(target_player)
	for idx in range(4):
		var opt: Variant = fixed_slots.get(idx, null)
		if opt != null:
			_configure_slot(idx, opt, true)
		else:
			_configure_slot(idx, null, false)

	_finish_open()

func _prepare_open(target_player: Node2D = null) -> void:
	if target_player != null:
		global_position = target_player.global_position + DEFAULT_PLAYER_OFFSET

	_held_directions.clear()
	selected_index = -1
	slot_options = [null, null, null, null]
	slot_enabled = [false, false, false, false]

	for slot in slots:
		slot.visible = false
		slot.scale = Vector2.ONE
		slot.get_node("BgSprite").modulate = COLOR_NORMAL
		slot.get_node("IconSprite").texture = null
		var burger_node: BurgerVisual = slot.get_node_or_null("BurgerVisual")
		if burger_node != null:
			burger_node.visible = false

func _configure_slot(slot_idx: int, opt: Variant, enabled: bool) -> void:
	var slot := slots[slot_idx]
	slot.visible = true
	slot.scale = Vector2.ONE
	slot_options[slot_idx] = opt
	slot_enabled[slot_idx] = enabled

	var icon_sprite: Sprite2D = slot.get_node("IconSprite")
	var burger_node: BurgerVisual = slot.get_node_or_null("BurgerVisual")
	if burger_node != null:
		burger_node.visible = false

	if enabled and opt is Dictionary:
		var item_ref: ItemData = opt.get("item", null)
		if burger_node != null and item_ref != null and item_ref.is_burger():
			icon_sprite.texture = null
			burger_node.apply_item(item_ref)
		else:
			icon_sprite.texture = opt.get("icon")
		slot.get_node("BgSprite").modulate = COLOR_NORMAL
	else:
		icon_sprite.texture = null
		slot.get_node("BgSprite").modulate = COLOR_DISABLED

func _finish_open() -> void:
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
			return [3, 1]
		3:
			return [3, 0, 1]
		_:
			return [0, 1, 2, 3]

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

	if _is_slot_selectable(index):
		_select_slot(index)
	else:
		_clear_highlight()

func _on_direction_released(index: int) -> void:
	_held_directions.erase(index)

	if not _held_directions.is_empty():
		var fallback: int = _held_directions.back()
		if _is_slot_selectable(fallback):
			_select_slot(fallback)
		else:
			_clear_highlight()
		return

	if selected_index != -1 and _is_slot_selectable(selected_index):
		var chosen: Variant = slot_options[selected_index]
		option_selected.emit(chosen)
		close()

func _is_slot_selectable(index: int) -> bool:
	return slots[index].visible and slot_enabled[index] and slot_options[index] != null

func _select_slot(index: int) -> void:
	_clear_highlight()
	selected_index = index
	var curr_slot := slots[selected_index]
	curr_slot.scale = Vector2(1.12, 1.12)
	curr_slot.get_node("BgSprite").modulate = COLOR_HIGHLIGHT

func _clear_highlight() -> void:
	if selected_index != -1:
		var prev_slot := slots[selected_index]
		prev_slot.scale = Vector2.ONE
		prev_slot.get_node("BgSprite").modulate = COLOR_NORMAL if slot_enabled[selected_index] else COLOR_DISABLED
		selected_index = -1
