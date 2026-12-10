class_name TrashStation
extends BaseStation

func interact(player: Player) -> void:
	if player.held_item == null:
		return

	print("[%s] Descartado -> ID: '%s' | Nombre: '%s' (%s)" % [
		station_name,
		player.held_item.id,
		player.held_item.display_name,
		ItemData.State.keys()[player.held_item.current_state]
	])
	player.set_held_item(null)
