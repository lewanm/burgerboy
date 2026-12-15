class_name OrderGenerator
extends RefCounted

const SATIETY_TOLERANCE := 0.25

static func generate_order(
	budget: int,
	current_satiety: int,
	max_satiety: int,
	recipes: Array[BurgerRecipeData],
	simple_recipe: BurgerRecipeData,
	fries_item: ItemData,
	drinks: Array[ItemData],
	channel: OrderData.Channel = OrderData.Channel.COUNTER
) -> OrderData:
	var fallback_recipe := simple_recipe if simple_recipe != null else _get_cheapest_recipe(recipes)
	if fallback_recipe == null:
		return null

	var needed_satiety := maxi(0, max_satiety - current_satiety)
	var min_target := int(floor(float(needed_satiety) * (1.0 - SATIETY_TOLERANCE)))
	var max_target := int(ceil(float(needed_satiety) * (1.0 + SATIETY_TOLERANCE)))

	# Construimos todas las combinaciones posibles (hamburguesa + opcional papas + opcional bebida)
	# que entren en el presupuesto del NPC (incluyendo el 20% de descuento si es combo completo)
	var affordable_candidates: Array[OrderData] = []
	var drink_options: Array[ItemData] = [null]
	for d in drinks:
		if d != null:
			drink_options.append(d)

	var fries_options: Array[ItemData] = [null]
	if fries_item != null:
		fries_options.append(fries_item)

	for recipe in recipes:
		if recipe == null:
			continue
		for f_opt in fries_options:
			for d_opt in drink_options:
				var candidate := OrderData.new()
				candidate.channel = channel
				candidate.burger_recipe = recipe
				candidate.fries_item = f_opt
				candidate.drink_item = d_opt

				if candidate.get_total_price() <= budget:
					affordable_candidates.append(candidate)

	# Fallback: si no le alcanza ni para la más barata, pide la hamburguesa simple (pan + patty)
	if affordable_candidates.is_empty():
		var fallback := OrderData.new()
		fallback.channel = channel
		fallback.burger_recipe = fallback_recipe
		return fallback

	# Filtrar candidatos que caigan dentro de la ventana de saciedad [needed - 25%, needed + 25%]
	var satiety_matched: Array[OrderData] = []
	for cand in affordable_candidates:
		var sat := cand.get_total_satiety()
		if sat >= min_target and sat <= max_target:
			satiety_matched.append(cand)

	if not satiety_matched.is_empty():
		return satiety_matched.pick_random()

	# Si ninguno entra exacto en la tolerancia, elegir entre los que más se acerquen a needed_satiety
	var best_diff := INF
	var closest_candidates: Array[OrderData] = []
	for cand in affordable_candidates:
		var diff := absf(float(cand.get_total_satiety() - needed_satiety))
		if diff < best_diff:
			best_diff = diff
			closest_candidates = [cand]
		elif is_equal_approx(diff, best_diff):
			closest_candidates.append(cand)

	return closest_candidates.pick_random()

static func _get_cheapest_recipe(recipes: Array[BurgerRecipeData]) -> BurgerRecipeData:
	var best: BurgerRecipeData = null
	for r in recipes:
		if r != null and (best == null or r.get_total_price() < best.get_total_price()):
			best = r
	return best
