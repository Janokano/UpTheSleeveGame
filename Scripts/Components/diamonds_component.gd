class_name DiamondsComponent
extends Node

const JUMP := -550
var dash := 700
var canJump := false
var canDash := true
var damage := 6.0

@export var attack_component: AttackComponent
@onready var timer: Timer = $Timer

func _ready() -> void:
	timer.connect("timeout", _timeout)

func move_action(modifier):
	if canJump:
		canJump = false
		return JUMP * modifier
	else:
		return 0

func _process(delta: float) -> void:
	attack_component.global_position = global.player_gposition

func attack_action(mouse_direction: Vector2):
	if canDash:
		var force: Vector2 = dash * mouse_direction
		canDash = false
		attack_component.active = true
		timer.start(1)
		return force
	else:
		return Vector2.ZERO

func disable_dash():
	attack_component.active = false

func _timeout():
	canDash = true
