class_name ClubsComponent
extends Node

var bullet_blueprint := preload("uid://cnhtfcutjvdcl")
@export var jump_speed: float
var jumps := 2
var damage := 3
@export var bullet_texture: Texture2D
@export var boom_component: AttackComponent
@export var boom_sprite: Sprite2D
@onready var timer: Timer = $Timer
var canAttack: bool = true
var boom_timer: float



func _ready() -> void:
	timer.connect("timeout", _timeout)

func move_action(modifier):
	if jumps > 0:
		jumps -= 1
		return jump_speed* modifier
	else:
		return 0

func _process(delta: float) -> void:
	boom_component.global_position = global.player.position
	if boom_timer:
		boom_timer += delta * 10
		if boom_timer >= 5:
			boom_timer = 0.0
			boom_component.active = false
			boom_sprite.visible = false

func attack_action(): #Oh god what have i done
	if not canAttack:
		return
	var bullet1: Area2D = bullet_blueprint.instantiate()
	var bullet2: Area2D = bullet_blueprint.instantiate()
	var bullet3: Area2D = bullet_blueprint.instantiate()
	var bullet_speed := 10
	var mouse_direction := global.player.mouse_direction
	var force := mouse_direction*bullet_speed
	var bullet_offset := 0.26
	var player_pos = global.player.position
	bullet1.linear_velocity = force
	bullet1.position = player_pos
	bullet1.damage = damage 
	bullet1.is_good = true
	bullet1.texture = bullet_texture
	bullet1.angular_velocity = 0.5
	bullet1.destroyOnImpact = true
	global.player.add_sibling(bullet1) 
	bullet2.linear_velocity = force.rotated(bullet_offset)
	bullet2.position = player_pos
	bullet2.damage = damage 
	bullet2.is_good = true
	bullet2.texture = bullet_texture
	bullet2.angular_velocity = 0.5
	bullet2.destroyOnImpact = true
	global.player.add_sibling(bullet2) 
	bullet3.linear_velocity = force.rotated(-bullet_offset)
	bullet3.position = player_pos
	bullet3.damage = damage
	bullet3.is_good = true
	bullet3.texture = bullet_texture
	bullet3.angular_velocity = 0.5
	bullet3.destroyOnImpact = true
	global.player.add_sibling(bullet3) 
	canAttack = false
	timer.start(0.6)
	

func ultimate_action():
	boom_component.active = true
	boom_sprite.visible = true
	boom_timer = 0.1

func _timeout():
	canAttack = true
