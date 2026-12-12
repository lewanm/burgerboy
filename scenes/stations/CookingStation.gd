class_name CookingStation
extends BaseStation

@export var allowed_item_id: String = "" # Ej: "hamburger" o "fries"
@export var cook_duration: float = 5.0
@export var burn_duration: float = 4.0
@export_range(0.0, 0.8, 0.05) var submerge_bottom_ratio: float = 0.0 # 0.35 en freidora para efecto aceite

@onready var item_sprite: Sprite2D = $ItemSprite
@onready var progress_bar: TextureProgressBar = $CookProgressBar

var current_item: ItemData = null
var _elapsed: float = 0.0

func _ready() -> void:
	_reset_visuals()

func _process(delta: float) -> void:
	if current_item == null:
		return

	_elapsed += delta

	if current_item.current_state == ItemData.State.RAW:
		var ratio := clampf(_elapsed / cook_duration, 0.0, 1.0)
		var visual_ratio := ease(ratio, 2.0) # Arranca lento y acelera al final
		progress_bar.value = visual_ratio * 100.0
		progress_bar.value = ratio * 100.0
		progress_bar.tint_progress = Color(0.2, 0.85, 0.3)

		if _elapsed >= cook_duration:
			_elapsed = 0.0
			current_item.current_state = ItemData.State.COOKED
			_update_item_texture()

	elif current_item.current_state == ItemData.State.COOKED:
		var ratio := clampf(_elapsed / burn_duration, 0.0, 1.0)
		progress_bar.value = ratio * 100.0
		progress_bar.tint_progress = Color(0.95, 0.75, 0.15).lerp(Color(0.95, 0.15, 0.15), ratio)

		if _elapsed >= burn_duration:
			current_item.current_state = ItemData.State.BURNT
			_update_item_texture()
			progress_bar.visible = false

func interact(player: Player) -> void:
	# Caso 1: Estación vacía -> depositar ingrediente crudo válido
	if current_item == null:
		var held := player.held_item
		if held == null or not held.can_cook:
			return
		if held.current_state != ItemData.State.RAW:
			return
		if not allowed_item_id.is_empty() and held.id != allowed_item_id:
			return

		current_item = held
		player.set_held_item(null)
		_start_cooking()
		return

	# Caso 2: Estación ocupada -> solo permite retirar si ya está COOKED o BURNT
	if current_item.current_state == ItemData.State.RAW:
		return

	if player.held_item == null:
		var finished_item := current_item
		current_item = null
		_reset_visuals()
		player.set_held_item(finished_item)

func _start_cooking() -> void:
	_elapsed = 0.0
	item_sprite.visible = true
	_update_item_texture()
	progress_bar.value = 0.0
	progress_bar.tint_progress = Color(0.2, 0.85, 0.3)
	progress_bar.visible = true

func _update_item_texture() -> void:
	if current_item == null:
		return

	var tex: Texture2D = null
	match current_item.current_state:
		ItemData.State.RAW:
			tex = current_item.raw_texture
			item_sprite.modulate = Color.WHITE
		ItemData.State.COOKED:
			tex = current_item.cooked_texture
			item_sprite.modulate = Color.WHITE
		ItemData.State.BURNT:
			if current_item.burnt_texture != null:
				tex = current_item.burnt_texture
				item_sprite.modulate = Color.WHITE
			else:
				tex = current_item.cooked_texture
				item_sprite.modulate = Color(0.25, 0.22, 0.22)

	item_sprite.texture = tex
	_apply_submerge_crop(tex)

func _apply_submerge_crop(tex: Texture2D) -> void:
	if tex == null or submerge_bottom_ratio <= 0.0:
		item_sprite.region_enabled = false
		item_sprite.offset = Vector2.ZERO
		return

	var full_size := tex.get_size()
	var cut_pixels := full_size.y * submerge_bottom_ratio
	var visible_height := full_size.y - cut_pixels

	item_sprite.region_enabled = true
	item_sprite.region_rect = Rect2(0.0, 0.0, full_size.x, visible_height)
	# Desplazamos la mitad de lo recortado hacia abajo para que la línea de corte quede fija en el aceite
	item_sprite.offset = Vector2(0.0, cut_pixels * 0.5)

func _reset_visuals() -> void:
	_elapsed = 0.0
	if item_sprite != null:
		item_sprite.texture = null
		item_sprite.visible = false
		item_sprite.modulate = Color.WHITE
		item_sprite.region_enabled = false
		item_sprite.offset = Vector2.ZERO
	if progress_bar != null:
		progress_bar.value = 0.0
		progress_bar.visible = false
