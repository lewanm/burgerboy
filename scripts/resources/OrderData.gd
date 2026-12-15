class_name OrderData
extends Resource

enum Channel { COUNTER, DRIVE_THRU }

const COMBO_DISCOUNT_RATE := 0.20

@export var channel: Channel = Channel.COUNTER
@export var burger_recipe: BurgerRecipeData = null
@export var fries_item: ItemData = null
@export var drink_item: ItemData = null

func has_full_combo() -> bool:
	return burger_recipe != null and fries_item != null and drink_item != null

func get_raw_price() -> int:
	var total := 0
	if burger_recipe != null:
		total += burger_recipe.get_total_price()
	if fries_item != null:
		total += fries_item.get_total_price()
	if drink_item != null:
		total += drink_item.get_total_price()
	return total

func get_total_price() -> int:
	var raw := get_raw_price()
	if has_full_combo():
		return int(ceili(float(raw) * (1.0 - COMBO_DISCOUNT_RATE)))
	return raw

func get_total_satiety() -> int:
	var total := 0
	if burger_recipe != null:
		total += burger_recipe.get_total_satiety()
	if fries_item != null:
		total += fries_item.get_total_satiety()
	if drink_item != null:
		total += drink_item.get_total_satiety()
	return total

func matches_bag(bag_item: ItemData) -> bool:
	if bag_item == null or bag_item.id != "order_bag":
		return false

	var found_burger: ItemData = null
	var found_fries: bool = false
	var found_drink_id: String = ""
	var item_count := 0

	for item in bag_item.sub_items:
		if item == null:
			continue
		item_count += 1

		if item.id == "assembled_burger" or item.id == "bun":
			if found_burger != null:
				return false
			found_burger = item
		elif item.id == "fries":
			if item.current_state != ItemData.State.COOKED or found_fries:
				return false
			found_fries = true
		else:
			if not found_drink_id.is_empty():
				return false
			found_drink_id = item.id

	var expected_count := 0
	if burger_recipe != null:
		expected_count += 1
	if fries_item != null:
		expected_count += 1
	if drink_item != null:
		expected_count += 1

	if item_count != expected_count:
		return false

	if burger_recipe != null and not burger_recipe.matches_burger_item(found_burger):
		return false
	if (fries_item != null) != found_fries:
		return false

	var expected_drink_id := drink_item.id if drink_item != null else ""
	if expected_drink_id != found_drink_id:
		return false

	return true
