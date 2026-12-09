class_name BaseStation
extends StaticBody2D

@export var station_name: String = "Station"

# Referencia opcional a un Sprite2D o nodo visual para resaltar la estación seleccionada
@onready var visual_node: CanvasItem = get_node_or_null("Sprite2D")

func set_highlighted(active: bool) -> void:
	if visual_node:
		# Aclara ligeramente el sprite cuando el jugador la tiene en foco
		visual_node.modulate = Color(1.25, 0.0, 0.0, 1.0) if active else Color.WHITE

# Método virtual que sobrescribirá cada estación específica
func interact(player: Player) -> void:
	print("[%s] Interacción ejecutada por %s" % [station_name, player.name])
