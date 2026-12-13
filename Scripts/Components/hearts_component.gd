class_name HeartsComponent
extends Node


var bullet_blueprint := preload("uid://cnhtfcutjvdcl")
var canJump := false
var damage := 5
var canAttack: bool = true
const HJUMP = 250
const VJUMP = -450
signal spawnBulletHearts(bullet)
@export var bullet_texture: Texture2D
@onready var timer: Timer = $Timer

func _ready() -> void:
	timer.connect("timeout", _timeout)

func move_action(facing, modifier):
	if canJump:
		var velocity = Vector2(facing* HJUMP*modifier, VJUMP*modifier)
		canJump = false
		return velocity
	else:
		return Vector2.ZERO

func walljump(wallNormal, modifier):
	var velocity = Vector2(wallNormal*HJUMP*2*modifier, VJUMP*modifier)
	canJump = false
	return velocity

func attack_action():
	if not canAttack:
		return
	canJump = false
	var mouse_direction = global.player.mouse_direction
	var new_bullet: Area2D = bullet_blueprint.instantiate()
	spawnBulletHearts.emit(new_bullet, damage)
	var bullet_speed = 10
	var force = mouse_direction*bullet_speed
	new_bullet.linear_velocity = force
	new_bullet.position = global.player.position
	new_bullet.damage = damage
	new_bullet.is_good = true
	new_bullet.texture = bullet_texture
	new_bullet.angular_velocity = 0.5
	new_bullet.destroyOnImpact = true
	global.player.add_sibling(new_bullet) 
	canAttack = false
	timer.start(0.6)

func _timeout():
	canAttack = true
