class_name BurgerVisual
extends Node2D

@export var bun_top_closed_y: float = 5.5

@onready var layer_bun_bottom: Sprite2D = $LayerBunBottom
@onready var layer_patty: Sprite2D = $LayerPatty
@onready var layer_tomato: Sprite2D = $LayerTomato
@onready var layer_lettuce: Sprite2D = $LayerLettuce
@onready var layer_bun_top: Sprite2D = $LayerBunTop

var _y_bun_bottom: float
var _initialized: bool = false

func _ready() -> void:
	_init_positions()

func _init_positions() -> void:
	if _initialized:
		return
	_y_bun_bottom = layer_bun_bottom.position.y
	_initialized = true

func apply_item(burger_item: ItemData) -> void:
	_init_positions()

	if burger_item == null or not burger_item.is_burger():
		visible = false
		return

	visible = true
	var has_patty := false
	var has_lettuce := false
	var has_tomato := false

	if burger_item.id == "assembled_burger":
		for sub in burger_item.sub_items:
			match sub.id:
				"hamburger": has_patty = true
				"lettuce": has_lettuce = true
				"tomato": has_tomato = true

	layer_bun_bottom.visible = true
	layer_patty.visible = has_patty
	layer_tomato.visible = has_tomato
	layer_lettuce.visible = has_lettuce
	layer_bun_top.visible = true

	layer_bun_bottom.position.y = _y_bun_bottom
	var current_y := bun_top_closed_y

	if has_patty:
		layer_patty.position.y = current_y
		current_y -= 2.0

	if has_tomato:
		layer_tomato.position.y = current_y
		current_y -= 1.5

	if has_lettuce:
		layer_lettuce.position.y = current_y + 0.7
		current_y -= 1.5

	layer_bun_top.position.y = current_y
