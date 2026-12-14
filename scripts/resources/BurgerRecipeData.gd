class_name BurgerRecipeData
extends Resource

@export var id: String = "" # Ej: "simple", "completa", "con_tomate"
@export var display_name: String = ""
@export var required_items: Array[ItemData] = [] # Arrastrás bun.tres, hamburger.tres, etc.
@export var icon: Texture2D

func get_total_price() -> int:
	var total := 0
	for item in required_items:
		if item != null:
			total += item.get_total_price()
	return total

func get_total_satiety() -> int:
	var total := 0
	for item in required_items:
		if item != null:
			total += item.get_total_satiety()
	return total

func matches_burger_item(burger_item: ItemData) -> bool:
	if burger_item == null:
		return false

	var actual_items: Array[ItemData] = []
	if burger_item.id == "assembled_burger":
		actual_items = burger_item.sub_items
	elif burger_item.id == "bun":
		actual_items = [burger_item]
	else:
		return false

	if actual_items.size() != required_items.size():
		return false

	var actual_ids: Array[String] = []
	for item in actual_items:
		if item.id == "hamburger" and item.current_state != ItemData.State.COOKED:
			return false
		actual_ids.append(item.id)

	var expected_ids: Array[String] = []
	for req in required_items:
		expected_ids.append(req.id)

	expected_ids.sort()
	actual_ids.sort()

	return actual_ids == expected_ids
