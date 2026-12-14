class_name AssemblyStation
extends BaseStation

enum TraySide { LEFT, RIGHT }

const BURGER_TOPPINGS: Array[String] = ["hamburger", "tomato", "lettuce"]

@export var tray_side: TraySide = TraySide.LEFT
@export var tray_offset_x: float = 16.0

@export var radial_menu: RadialMenu
@export var bag_texture: Texture2D
@export var assembled_burger_icon: Texture2D

@onready var burger_visual: BurgerVisual = $BurgerVisual
@onready var fries_sprite: Sprite2D = $FriesSprite
@onready var drink_sprite: Sprite2D = $DrinkSprite
@onready var collision_shape_2d: CollisionShape2D = $CollisionShape2D

var burger_slot: ItemData = null
var fries_slot: ItemData = null
var drink_slot: ItemData = null

var _active_player: Player = null

func _ready() -> void:
	_setup_side_layout()
	_refresh_visuals()

func _setup_side_layout() -> void:
	var direction := -1.0 if tray_side == TraySide.LEFT else 1.0
	var offset_x := direction * tray_offset_x

	if collision_shape_2d != null:
		collision_shape_2d.position.x = offset_x

func interact(player: Player) -> void:
	var held := player.held_item

	# Caso 1: Manos vacías -> abrir radial de retiro / bolsa si hay algo en la bandeja
	if held == null:
		if _is_empty():
			return
		_open_tray_radial(player)
		return

	# Caso 2: Trae una Bolsa de Pedidos -> desempaquetar solo si la bandeja está vacía
	if held.id == "order_bag":
		if not _is_empty():
			return
		for item in held.sub_items:
			_place_item_directly(item)
		player.set_held_item(null)
		_refresh_visuals()
		return

	# Caso 3: Trae un ingrediente o bebida individual -> validar reglas de aceptación
	if _try_accept_item(held):
		player.set_held_item(null)
		_refresh_visuals()

func _is_empty() -> bool:
	return burger_slot == null and fries_slot == null and drink_slot == null

func _try_accept_item(item: ItemData) -> bool:
	if item.id == "assembled_burger":
		if burger_slot != null:
			return false
		burger_slot = item
		return true

	if item.id == "bun":
		if burger_slot != null:
			return false
		burger_slot = item
		return true

	if item.id in BURGER_TOPPINGS:
		if burger_slot == null:
			return false
		if item.id == "hamburger" and item.current_state != ItemData.State.COOKED:
			return false

		if burger_slot.id == "bun":
			var assembled := ItemData.new()
			assembled.id = "assembled_burger"
			assembled.display_name = "Hamburguesa Armada"
			assembled.default_texture = assembled_burger_icon if assembled_burger_icon != null else burger_slot.get_current_texture()
			assembled.sub_items = [burger_slot]
			burger_slot = assembled

		for existing in burger_slot.sub_items:
			if existing.id == item.id:
				return false

		burger_slot.sub_items.append(item)
		return true

	if item.id == "fries":
		if fries_slot != null or item.current_state != ItemData.State.COOKED:
			return false
		fries_slot = item
		return true

	if item.current_state == ItemData.State.DEFAULT:
		if drink_slot != null:
			return false
		drink_slot = item
		return true

	return false

func _place_item_directly(item: ItemData) -> void:
	if item == null:
		return
	if item.id == "bun" or item.id == "assembled_burger":
		burger_slot = item
	elif item.id == "fries":
		fries_slot = item
	else:
		drink_slot = item

func _open_tray_radial(player: Player) -> void:
	if radial_menu == null:
		push_warning("[%s] No tiene RadialMenu asignado." % station_name)
		return

	_active_player = player
	_active_player.can_move = false

	# 0 (Top) = Hamburguesa | 3 (Left) = Papas | 2 (Bottom) = Bebida | 1 (Right) = Bolsa
	var fixed_options: Dictionary = {
		0: null,
		1: null,
		2: null,
		3: null
	}

	if burger_slot != null:
		fixed_options[0] = {
			"icon": burger_slot.get_current_texture(),
			"item": burger_slot,
			"data": "take_burger"
		}

	if fries_slot != null:
		fixed_options[3] = {
			"icon": fries_slot.get_current_texture(),
			"data": "take_fries"
		}

	if drink_slot != null:
		fixed_options[2] = {
			"icon": drink_slot.get_current_texture(),
			"data": "take_drink"
		}

	fixed_options[1] = {
		"icon": bag_texture,
		"data": "pack_bag"
	}

	radial_menu.option_selected.connect(_on_radial_option_selected, CONNECT_ONE_SHOT)
	radial_menu.menu_closed.connect(_on_radial_closed, CONNECT_ONE_SHOT)
	radial_menu.open_fixed(fixed_options, player)

func _on_radial_option_selected(option_data: Variant) -> void:
	if _active_player == null or not (option_data is Dictionary):
		return

	var action: String = option_data.get("data", "")
	match action:
		"take_burger":
			if burger_slot != null:
				_active_player.set_held_item(burger_slot)
				burger_slot = null
		"take_fries":
			if fries_slot != null:
				_active_player.set_held_item(fries_slot)
				fries_slot = null
		"take_drink":
			if drink_slot != null:
				_active_player.set_held_item(drink_slot)
				drink_slot = null
		"pack_bag":
			var bag := _create_order_bag()
			burger_slot = null
			fries_slot = null
			drink_slot = null
			_active_player.set_held_item(bag)

	_refresh_visuals()

func _on_radial_closed() -> void:
	if radial_menu != null and radial_menu.option_selected.is_connected(_on_radial_option_selected):
		radial_menu.option_selected.disconnect(_on_radial_option_selected)

	if _active_player != null:
		_active_player.can_move = true
		_active_player = null

func _create_order_bag() -> ItemData:
	var bag := ItemData.new()
	bag.id = "order_bag"
	bag.display_name = "Bolsa de Pedido"
	bag.default_texture = bag_texture

	var contents: Array[ItemData] = []
	if burger_slot != null:
		contents.append(burger_slot)
	if fries_slot != null:
		contents.append(fries_slot)
	if drink_slot != null:
		contents.append(drink_slot)

	bag.sub_items = contents
	return bag

func _refresh_visuals() -> void:
	burger_visual.apply_item(burger_slot)

	if fries_slot != null:
		fries_sprite.texture = fries_slot.get_current_texture()
		fries_sprite.visible = true
	else:
		fries_sprite.texture = null
		fries_sprite.visible = false

	if drink_slot != null:
		drink_sprite.texture = drink_slot.get_current_texture()
		drink_sprite.visible = true
	else:
		drink_sprite.texture = null
		drink_sprite.visible = false
