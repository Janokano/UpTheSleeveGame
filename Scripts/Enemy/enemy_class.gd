class_name Enemy
extends CharacterBody2D


@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var health_component: HealthComponent = $HealthComponent
@onready var collision_attack: AttackComponent = $CollisionAttack
@onready var timer: Timer = $Timer
var parent_level: Level

func class_ready() -> void:
	timer.one_shot = true
	if get_parent() is Level:
		parent_level = get_parent()
	else:
		print("ERROR: An enemy isnt a child of a Level class: ", self)


var facing: int:
	set(value):
		facing = value
		if facing > 0:
			sprite.flip_h = true
		elif facing < 0:
			sprite.flip_h = false


func _death():
	queue_free()
	print("im ded")
	parent_level.enemy_killed()
	global.player.enemy_killed()
