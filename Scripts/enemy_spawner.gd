class_name Spawner
extends Node2D



@export var possible_enemies: Array[PackedScene]

func spawn_enemy():
	var new_enemy: Enemy = possible_enemies[0].instantiate()
	possible_enemies.shuffle()
	get_parent().add_sibling(new_enemy)
	print("spawned")
	new_enemy.position = position
	

func _ready() -> void:
	possible_enemies.shuffle()
