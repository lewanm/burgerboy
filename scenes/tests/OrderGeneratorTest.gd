extends Node

func _ready() -> void:
	print("=== INICIANDO TESTS DE GENERADOR PROCEDURAL (3.1) ===")

	var bun := _make_item("bun", 100, 10)
	var patty := _make_item("hamburger", 300, 30, ItemData.State.COOKED)
	var tomato := _make_item("tomato", 50, 5)
	var lettuce := _make_item("lettuce", 50, 5)
	var fries := _make_item("fries", 200, 20, ItemData.State.COOKED)
	var cola := _make_item("cola", 150, 10)

	# Simple: $400 / 40 sat | Completa: $500 / 50 sat
	var simple := _make_recipe("simple", [bun, patty])
	var completa := _make_recipe("completa", [bun, patty, tomato, lettuce])
	var recipes: Array[BurgerRecipeData] = [simple, completa]
	var drinks: Array[ItemData] = [cola]

	# 1. Descuento del 20% con redondeo hacia arriba
	# Simple ($400) + Papas ($200) + Cola ($150) = $750 raw -> * 0.8 = $600
	var combo := OrderData.new()
	combo.burger_recipe = simple
	combo.fries_item = fries
	combo.drink_item = cola
	assert(combo.has_full_combo() == true, "Debió detectar combo completo")
	assert(combo.get_raw_price() == 750, "Raw price debió ser 750")
	assert(combo.get_total_price() == 600, "Precio con 20% de descuento debió ser 600")

	# Prueba de redondeo hacia arriba: $101 * 0.8 = 80.8 -> 81
	var odd_item := _make_item("bun", 101, 10)
	var odd_recipe := _make_recipe("odd", [odd_item])
	var odd_combo := OrderData.new()
	odd_combo.burger_recipe = odd_recipe
	odd_combo.fries_item = _make_item("fries", 0, 0, ItemData.State.COOKED)
	odd_combo.drink_item = _make_item("cola", 0, 0)
	assert(odd_combo.get_total_price() == 81, "ceili(101 * 0.8) debió redondear a 81")
	print("[OK] Descuento 20% por combo y redondeo hacia arriba")

	# 2. Fallback por presupuesto bajo ($150 < $400) -> pide igual hamburguesa simple
	var poor_order := OrderGenerator.generate_order(150, 20, 100, recipes, simple, fries, drinks)
	assert(poor_order != null, "Debió generar orden fallback")
	assert(poor_order.burger_recipe == simple, "Debió pedir hamburguesa simple como fallback")
	assert(poor_order.fries_item == null and poor_order.drink_item == null, "Fallback no lleva extras")
	print("[OK] Fallback de presupuesto bajo pide hamburguesa simple")

	# 3. Tolerancia de saciedad: NPC con 50/100 (le faltan 50) y $600 -> puede pedir combo de 70 sat (simple 40 + papas 20 + cola 10 = 70, o simple + papas = 60 dentro de [37..63])
	for i in range(15):
		var mid_order := OrderGenerator.generate_order(600, 50, 100, recipes, simple, fries, drinks)
		assert(mid_order != null and mid_order.get_total_price() <= 600, "No debe superar presupuesto")
		assert(mid_order.get_total_satiety() >= 37 and mid_order.get_total_satiety() <= 63, "Debe respetar tolerancia ±25%")
	print("[OK] Tolerancia de saciedad (±25%) y aprovechamiento de descuento")

	print("=== TODOS LOS TESTS 3.1 PASARON OK ===")

func _make_item(id: String, price: int, satiety: int, state: ItemData.State = ItemData.State.DEFAULT) -> ItemData:
	var item := ItemData.new()
	item.id = id
	item.price = price
	item.satiety = satiety
	item.current_state = state
	return item

func _make_recipe(id: String, items: Array[ItemData]) -> BurgerRecipeData:
	var r := BurgerRecipeData.new()
	r.id = id
	r.required_items = items
	return r
