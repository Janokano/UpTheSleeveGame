class_name InputComponent
extends Node

var facing: Vector2 = Vector2.RIGHT
var looking: Vector2 = Vector2.RIGHT

func check_dir():
	var horizontal_dir := Input.get_axis("A", "D")
	return horizontal_dir

func check_maction() -> bool:
	var maction := Input.is_action_just_pressed("Movement")
	if maction:
		return true
	else:
		return false

func check_attack() -> bool:
	var attack := Input.is_action_just_pressed("Attack")
	if attack:
		return true
	else:
		return false

func check_facing() -> Vector2:
	var pressing = Input.get_vector("A", "D", "W", "S")
	if pressing.y > 0:
		facing.y = 1
	elif pressing.y < 0:
		facing.y = -1
	elif pressing.y == 0: 
		facing.y = 0
	if pressing.x > 0:
		facing = Vector2.RIGHT
	elif pressing.x < 0:
		facing = Vector2.LEFT
	return facing

func check_ultimate() -> bool:
	var ultimate := Input.is_action_just_pressed("Ultimate")
	if ultimate:
		return true
	else:
		return false
