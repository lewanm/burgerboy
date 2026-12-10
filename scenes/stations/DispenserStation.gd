class_name DispenserStation
extends BaseStation

@export var radial_menu: RadialMenu
@export var items: Array[ItemData] = []
@export var initial_state: ItemData.State = ItemData.State.DEFAULT

var _active_player: Player = null

func interact(player: Player) -> void:
	if player.held_item != null or items.is_empty():
		return

	if items.size() == 1:
		_give_item_to_player(player, items[0])
		return

	if radial_menu == null:
		return

	_active_player = player
	_active_player.can_move = false
	radial_menu.global_position = player.global_position + Vector2(0, -24)

	var options: Array[Dictionary] = []
	for item in items:
		options.append({
			"icon": item.get_texture(initial_state),
			"data": item
		})

	radial_menu.option_selected.connect(_on_item_selected, CONNECT_ONE_SHOT)
	radial_menu.menu_closed.connect(_on_menu_closed, CONNECT_ONE_SHOT)
	radial_menu.open(options)

func _on_item_selected(option_data: Variant) -> void:
	if _active_player == null:
		return

	var item: ItemData = option_data["data"] if option_data is Dictionary else option_data as ItemData
	if item != null:
		_give_item_to_player(_active_player, item)

func _on_menu_closed() -> void:
	if radial_menu != null and radial_menu.option_selected.is_connected(_on_item_selected):
		radial_menu.option_selected.disconnect(_on_item_selected)

	if _active_player != null:
		_active_player.can_move = true
		_active_player = null

func _give_item_to_player(player: Player, base_item: ItemData) -> void:
	var instance: ItemData = base_item.duplicate()
	instance.current_state = initial_state
	player.set_held_item(instance)
	print("[%s] Entregado -> ID: '%s' | Nombre: '%s' | Estado: %s" % [
		station_name,
		instance.id,
		instance.display_name,
		ItemData.State.keys()[instance.current_state]
	])
