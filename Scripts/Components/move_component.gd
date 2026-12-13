class_name MoveComponent
extends Node

var ground_acceleration := 1200
var air_acceleration := 900
var ground_friction := 1500
var air_friction := 120
var do_friction: bool = true
const GRAV = 1200

func move(direction, delta, velocity, canMove, onFloor, is_gravity, modifier) -> Vector2:
	var friction
	if onFloor:
		friction = ground_friction
	else:
		friction = air_friction
	
	var acceleration
	if onFloor:
		acceleration = ground_acceleration
	else:
		acceleration = air_acceleration
	
	#Move
	if direction != 0.0 and canMove:
		velocity.x += direction * acceleration * delta * modifier
	elif do_friction:
		velocity.x = move_toward(velocity.x, 0.0, friction * delta)
	
	#Gravity
	if is_gravity:
		velocity.y += GRAV * delta
	if do_friction:
		velocity.y = move_toward(velocity.y, 0.0, friction * delta)
	
	return velocity
	
