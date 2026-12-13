class_name NoSuitComponent
extends Node


var canJump: bool = true
@export var jump_speed: float

func move_action(modifier):
	if canJump:
		canJump = false
		return jump_speed * modifier
	else:
		return 0
