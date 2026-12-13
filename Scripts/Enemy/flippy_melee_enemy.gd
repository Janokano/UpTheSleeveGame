extends Enemy

@export var Rface_cast: RayCast2D
@export var Rfloor_cast: RayCast2D
@export var Lfloor_cast: RayCast2D
@export var Lface_cast: RayCast2D
@onready var bite_attack: AttackComponent = $BiteAttack


const BULLET_BLUEPRINT = preload("uid://cnhtfcutjvdcl")
var speed: float = 100.0
const GRAV = 100
var player_direction: Vector2
var canAttack: bool = false
@export var iFrameTime: float

var noticed: bool = false
var moving: bool = true
var sHurt: bool
var sAttacking: bool

func _ready() -> void:
	class_ready()
	facing = 1
	health_component.iFrame_time = iFrameTime
	health_component.connect("is_hurt", _on_hurt)
	health_component.connect("die", _death) #func _death in enemy_class.gd
	timer.connect("timeout", _on_timer_timeout)
	canAttack = true


func _process(delta: float) -> void:
	player_direction = global_position.direction_to(global.player_gposition)
	
	#Flip left and right
	if true:
		var left_face = Lface_cast.get_collider()
		var right_face = Rface_cast.get_collider()
		if (left_face is TileMapLayer) or (left_face is StaticBody2D) or (right_face is TileMapLayer) or (right_face is StaticBody2D):
			facing = facing * -1
		
		if (Lfloor_cast.get_collider() == null) or (Rfloor_cast.get_collider() == null):
			facing = facing * -1
	
	#Attack check
	attack_check()
	
	#Animations:
	if sHurt:
		sprite.play('Hurt')
		moving = false
		velocity.x = 0
		if timer.is_stopped():
			timer.start(iFrameTime)
	elif sAttacking:
		if sprite.frame == 3 or sprite.frame == 4:
			bite_attack.active = true
		elif sprite.frame > 4:
			bite_attack.active = false
			sAttacking = false
	elif moving and noticed:
		sprite.play("RunNoticed")
	elif moving:
		sprite.play("Run")
	elif not moving and noticed:
		sprite.play("IdleNoticed")
	elif not moving:
		sprite.play("Idle")
	
	

func _physics_process(delta: float) -> void:
	if global.frozen:
		return
	if moving:
		velocity.x = facing * speed
	if moving and noticed:
		velocity.x = velocity.x * 1.5
	
	velocity.y += GRAV
	
	move_and_slide()

func _on_hurt():
	sHurt = true

func attack_check():
	if global.frozen:
		return
	var player_distance = global_position.distance_to(global.player_gposition)
	if player_distance < 200:
		moving = true
		noticed = true
		if not signf(player_direction.x) == 0:
			if abs(player_direction.x) > 0.1:
				facing = signf(player_direction.x)
			else: 
				moving = false
				velocity.x = 0
		if player_distance < 40:
			moving = false
			velocity.x = 0
			if canAttack:
				bite()
	else: 
		moving = true
		noticed = false

func bite():
	sprite.play("Attack")
	sAttacking = true
	canAttack = false
	timer.start(1)

func _on_timer_timeout():
	canAttack = true
	sHurt = false
	bite_attack.active = false
