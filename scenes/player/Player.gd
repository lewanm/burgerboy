class_name Player
extends CharacterBody2D

@export var move_speed: float = 220.0

@onready var body_sprite: Sprite2D = $BodySprite
@onready var hold_point: Marker2D = $HoldPoint
@onready var held_item_sprite: Sprite2D = $HoldPoint/HeldItemSprite
@onready var held_burger_visual: BurgerVisual = $HoldPoint/HeldBurgerVisual
@onready var anim_player: AnimationPlayer = $AnimationPlayer
@onready var interaction_pivot: Node2D = $InteractionPivot
@onready var interaction_area: Area2D = $InteractionPivot/InteractionArea

var current_station: BaseStation = null
var held_item: ItemData = null
var can_move: bool = true
var facing_direction: Vector2 = Vector2.DOWN

func _ready() -> void:
	held_item_sprite.visible = false
	anim_player.play("idle_down")

func _physics_process(_delta: float) -> void:
	if not can_move:
		velocity = Vector2.ZERO
		_update_animation(Vector2.ZERO)
		return

	var input_dir := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	velocity = input_dir * move_speed
	move_and_slide()

	if input_dir != Vector2.ZERO:
		facing_direction = input_dir
		_update_interaction_pivot(input_dir)

	_update_animation(input_dir)
	_update_closest_station()

# Método público para equipar o vaciar el ítem en mano desde las estaciones
func set_held_item(item: ItemData) -> void:
	held_item = item
	if held_item == null:
		held_item_sprite.texture = null
		held_item_sprite.visible = false
		held_burger_visual.visible = false
		return

	if held_item.is_burger():
		held_item_sprite.texture = null
		held_item_sprite.visible = false
		held_burger_visual.apply_item(held_item)
	else:
		held_burger_visual.visible = false
		held_item_sprite.texture = held_item.get_current_texture()
		held_item_sprite.visible = held_item_sprite.texture != null

func _update_interaction_pivot(dir: Vector2) -> void:
	if abs(dir.x) > abs(dir.y):
		interaction_pivot.rotation = 0.0 if dir.x > 0 else PI
	else:
		interaction_pivot.rotation = PI / 2.0 if dir.y > 0 else -PI / 2.0

func _update_animation(dir: Vector2) -> void:
	var is_moving := dir != Vector2.ZERO
	var hold_prefix := "hold_" if held_item != null else ""
	var state_prefix := "walk_" if is_moving else "idle_"
	var dir_suffix := "down"

	if abs(facing_direction.x) > abs(facing_direction.y):
		dir_suffix = "left" if facing_direction.x < 0 else "right"
	else:
		dir_suffix = "up" if facing_direction.y < 0 else "down"

	var anim_name := hold_prefix + state_prefix + dir_suffix
	if anim_player.has_animation(anim_name) and anim_player.current_animation != anim_name:
		var was_idle := anim_player.current_animation.contains("idle")
		anim_player.play(anim_name)
		if is_moving and was_idle:
			anim_player.seek(0.125, true)

func _unhandled_input(event: InputEvent) -> void:
	if not can_move:
		return

	if event.is_action_pressed("interact") and current_station != null:
		current_station.interact(self)
		get_viewport().set_input_as_handled()

func _update_closest_station() -> void:
	var overlapping := interaction_area.get_overlapping_bodies()
	var closest: BaseStation = null
	var min_dist := INF

	for body in overlapping:
		if body is BaseStation:
			var dist := interaction_pivot.global_position.distance_squared_to(body.global_position)
			if dist < min_dist:
				min_dist = dist
				closest = body

	if closest != current_station:
		if current_station != null:
			current_station.set_highlighted(false)
		current_station = closest
		if current_station != null:
			current_station.set_highlighted(true)
