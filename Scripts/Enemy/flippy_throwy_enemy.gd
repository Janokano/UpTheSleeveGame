extends Enemy

@export var Rface_cast: RayCast2D
@export var Rfloor_cast: RayCast2D
@export var Lfloor_cast: RayCast2D
@export var Lface_cast: RayCast2D
@export var bullet_texture: Texture2D

const BULLET_BLUEPRINT = preload("uid://cnhtfcutjvdcl")
var speed: float = 100.0
const GRAV = 100
var player_direction: Vector2
var canAttack: bool = false
@export var iFrameTime: float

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
	canAttack = false
	timer.start(1)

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
	
	
	attack_check()
	
	#Animations:
	if sHurt:
		sprite.play('Hurt')
		moving = false
		velocity.x = 0
		if timer.is_stopped():
			timer.start(iFrameTime)
	elif moving:
		sprite.play("Run")
	elif not moving:
		sprite.play("Idle")
	
	

func _physics_process(delta: float) -> void:
	if global.frozen:
		return
	if moving:
		velocity.x = facing * speed
	
	velocity.y += GRAV
	
	move_and_slide()

func _on_hurt():
	sHurt = true

func attack_check():
	if global.frozen:
		return
	if global_position.distance_to(global.player_gposition) < 150:
		moving = false
		velocity.x = 0
		if not signf(player_direction.x) == 0:
			facing = signf(player_direction.x)
		if canAttack:
			throw()
	else: 
		moving = true

func throw():
	var bullet_speed = 6
	var damage = 1
	if true: #Bullet spawning wall of text
		var new_bullet: Bullet = BULLET_BLUEPRINT.instantiate()
		new_bullet.position = position
		new_bullet.linear_velocity = player_direction * bullet_speed
		new_bullet.is_good = false
		new_bullet.damage = damage
		new_bullet.texture = bullet_texture
		new_bullet.angular_velocity = 1
		add_sibling(new_bullet)
	canAttack = false
	timer.start(1)

func _on_timer_timeout():
	canAttack = true
	sHurt = false
