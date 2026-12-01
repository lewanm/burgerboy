class_name Player
extends CharacterBody2D

@export var move_speed: float = 220.0

@onready var body_sprite: Sprite2D = $BodySprite
@onready var hold_point: Marker2D = $HoldPoint
@onready var held_item_sprite: Sprite2D = $HoldPoint/HeldItemSprite
@onready var anim_player: AnimationPlayer = $AnimationPlayer
@onready var interaction_pivot: Node2D = $InteractionPivot

var held_item: Variant = null # Recibirá el Resource o Dictionary del ítem en Fase 2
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

	# W/Up = move_backward | S/Down = move_forward
	var input_dir := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	velocity = input_dir * move_speed
	move_and_slide()

	if input_dir != Vector2.ZERO:
		facing_direction = input_dir
		_update_interaction_pivot(input_dir)

	_update_animation(input_dir)

# Método público para equipar o vaciar el ítem en mano desde las estaciones
func set_held_item(item: Variant) -> void:
	held_item = item
	var tex: Texture2D = null

	if held_item != null:
		if held_item is Dictionary:
			tex = held_item.get("sprite")
		elif "sprite" in held_item:
			tex = held_item.sprite

	if tex != null:
		held_item_sprite.texture = tex
		held_item_sprite.visible = true
	else:
		held_item_sprite.texture = null
		held_item_sprite.visible = false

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
		anim_player.play(anim_name)
