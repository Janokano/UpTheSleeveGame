extends TextureRect

@export var fullTexture: Texture2D
@export var emptyTexture: Texture2D
@export var full: bool = true:
	set(value):
		full = value
		if full == true:
			texture = fullTexture
		else:
			texture = emptyTexture

func _ready() -> void:
	full = full
