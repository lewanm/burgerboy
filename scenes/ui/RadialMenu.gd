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

func _ready() -> void:
	visible = false
	set_process_input(false)

# Recibe un Array de Diccionarios: [{ "icon": Texture2D, "data": Variant }, ...]
func open(options: Array) -> void:
	slot_options = [null, null, null, null]
	selected_index = -1

	var target_indices: Array[int] = []
	match options.size():
		1:
			target_indices = [0]
		2:
			target_indices = [3, 1]
		3:
			target_indices = [0, 1, 3]
		_:
			target_indices = [0, 1, 2, 3]

	for i in range(slots.size()):
		slots[i].visible = false
		slots[i].scale = Vector2.ONE
		slots[i].get_node("BgSprite").modulate = Color.WHITE

	var count := mini(options.size(), 4)
	for i in range(count):
		var slot_idx := target_indices[i]
		var opt = options[i]
		slot_options[slot_idx] = opt

		var slot := slots[slot_idx]
		slot.visible = true
		var icon_sprite: Sprite2D = slot.get_node("IconSprite")
		icon_sprite.texture = opt.get("icon") if opt is Dictionary else null

	if count > 0:
		_select_slot(target_indices[0])

	is_open = true
	visible = true
	# Esperamos 1 frame para que la tecla E que abrió el menú no dispare la confirmación al instante
	await get_tree().process_frame
	if is_open:
		set_process_input(true)

func close() -> void:
	if not is_open:
		return
	is_open = false
	visible = false
	set_process_input(false)
	menu_closed.emit()

func _input(event: InputEvent) -> void:
	if not is_open or event.is_echo():
		return

	if event.is_action_pressed("move_up"):
		_try_select(0)
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("move_right"):
		_try_select(1)
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("move_down"):
		_try_select(2)
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("move_left"):
		_try_select(3)
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("interact"):
		if selected_index != -1 and slot_options[selected_index] != null:
			var chosen = slot_options[selected_index]
			option_selected.emit(chosen)
			close()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("ui_cancel"):
		close()
		get_viewport().set_input_as_handled()

func _try_select(index: int) -> void:
	if slots[index].visible and slot_options[index] != null:
		_select_slot(index)

func _select_slot(index: int) -> void:
	if selected_index != -1:
		var prev_slot := slots[selected_index]
		prev_slot.scale = Vector2.ONE
		prev_slot.get_node("BgSprite").modulate = Color.WHITE

	selected_index = index
	var curr_slot := slots[selected_index]
	curr_slot.scale = Vector2(1.12, 1.12)
	curr_slot.get_node("BgSprite").modulate = Color(1.3, 1.3, 1.3)
