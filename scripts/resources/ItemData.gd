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
@export var default_texture: Texture2D # Para bebidas, panes, vegetales (y fallback)
@export var raw_texture: Texture2D
@export var cooked_texture: Texture2D
@export var burnt_texture: Texture2D

@export var current_state: State = State.DEFAULT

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
