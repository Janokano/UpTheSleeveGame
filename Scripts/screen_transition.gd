extends Area2D


@export var next_level: int
@export var active: bool = true
@export var flip_sprite: bool
@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D


func _on_body_entered(body: Node2D) -> void:
	if body is Player:
		global.switch_level.emit(next_level)

func _ready() -> void:
	if flip_sprite:
		sprite.flip_h = true
	else:
		sprite.flip_h = false
