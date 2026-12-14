class_name ItemData
extends Resource

enum State {
	DEFAULT, # Bebidas, panes, vegetales
	RAW,     # Hamburguesa o papas congeladas
	COOKED,  # Listo para armar
	BURNT    # Quemado (solo va al tacho)
}

@export var id: String = ""
@export var display_name: String = ""
@export var can_cook: bool = false

@export_group("Textures")
@export var default_texture: Texture2D
@export var raw_texture: Texture2D
@export var cooked_texture: Texture2D
@export var burnt_texture: Texture2D

@export_group("Economy & Gameplay")
@export var price: int = 0
@export var satiety: int = 0

@export var current_state: State = State.DEFAULT

# Para contenedores:
# - id == "assembled_burger": [bun, hamburger, tomato, lettuce...]
# - id == "order_bag": [assembled_burger, fries, drink]
var sub_items: Array[ItemData] = []

func get_texture(state: State = State.DEFAULT) -> Texture2D:
	match state:
		State.RAW:
			return raw_texture if raw_texture != null else default_texture
		State.COOKED:
			return cooked_texture if cooked_texture != null else default_texture
		State.BURNT:
			return burnt_texture if burnt_texture != null else default_texture
		_:
			return default_texture

func get_current_texture() -> Texture2D:
	return get_texture(current_state)

func get_total_price() -> int:
	if sub_items.is_empty():
		return price
	var total := price
	for item in sub_items:
		if item != null:
			total += item.get_total_price()
	return total

func get_total_satiety() -> int:
	if sub_items.is_empty():
		return satiety
	var total := satiety
	for item in sub_items:
		if item != null:
			total += item.get_total_satiety()
	return total

func is_burger() -> bool:
	return id == "assembled_burger" or id == "bun"

func is_bag() -> bool:
	return id == "order_bag"
