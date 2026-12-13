class_name Player
extends CharacterBody2D

#Other components
@onready var input_component: InputComponent = %InputComponent
@onready var move_component: MoveComponent = %MoveComponent
@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var timer: Timer = $Timer
@onready var health_component: HealthComponent = %HealthComponent
@onready var audio: AudioStreamPlayer2D = $AudioStreamPlayer2D


#Suits
@onready var hearts_component: HeartsComponent = %HeartsComponent
@onready var clubs_component: ClubsComponent = %ClubsComponent
@onready var diamonds_component: DiamondsComponent = %DiamondsComponent
@onready var nosuit_component: NoSuitComponent = $NoSuitComponent
@onready var current_suit: Node = null:
	set(value):
		current_suit = value
		suit_changed.emit(current_suit)
var next_suit: Node = null

#Variables
var canMove := true
var mouse_direction: Vector2
var iFrame := false
var dashing := false
var is_gravity := true
var capYSpeed := false
var capXSpeed := false
var kill_count := 0
var needed_kill_count := 4
var speed_modifier := 1.0
var frozen_velocity

@export var clubsBullet: Texture2D

signal player_death
signal suit_changed
signal killed_enemy

func _ready() -> void:
	global.player = self
	health_component.max_health = 4
	health_component.connect("die", _death)
	health_component.connect("health_changed", _health_changed)
	health_component.connect("is_hurt", _hurt)

func _process(delta: float) -> void:
	global.player_gposition = global_position
	if current_suit == null:
		current_suit = hearts_component
	if dashing:
		move_component.do_friction = false
	else:
		move_component.do_friction = true

func _physics_process(delta: float) -> void:
	if global.frozen:
		if not frozen_velocity:
			frozen_velocity = velocity
		return
	elif frozen_velocity:
		velocity = frozen_velocity
		frozen_velocity = 0
	mouse_direction = global_position.direction_to(get_global_mouse_position())
	var hDirection = input_component.check_dir()
	var maction := input_component.check_maction()
	var attacking := input_component.check_attack()
	var ultimating := input_component.check_ultimate()
	var facing := input_component.check_facing()
	
	
	if is_on_floor():
		clubs_component.jumps = 2
		hearts_component.canJump = true
		diamonds_component.canJump = true
		canMove = true
		capYSpeed = true
		capXSpeed = true
		nosuit_component.canJump = true
	
	
	#Flip the sprite
	if velocity.x > 0:
		sprite.flip_h = true
	elif velocity.x < 0:
		sprite.flip_h = false
	
	#Play Animations
	if dashing:
		sprite.play("Dash")
		if sprite.frame == 4:
			diamonds_component.disable_dash()
			dashing = false
	elif hDirection and is_on_floor():
		sprite.play("Run")
	elif is_on_floor():
		sprite.play("Idle")
	elif not is_on_floor():
		sprite.play("Air")
	
	#Movement Actions
	if maction:
		movement_actions(facing)
	
	#Attack Actions
	if attacking:
		attack_actions()
	
	#Ultimate Actions
	if ultimating:
		ultimate_actions()
	
	
	velocity = move_component.move(hDirection, delta, velocity, canMove, is_on_floor(), is_gravity, speed_modifier)
	if capXSpeed:
		velocity.x = clamp(velocity.x, -400*speed_modifier, 400*speed_modifier)
	if capYSpeed:
		velocity.y = clamp(velocity.y, -500*speed_modifier, 500*speed_modifier)
	move_and_slide()



#Movement Actions
func movement_actions(facing):
	if current_suit is ClubsComponent:
		var jump_force = clubs_component.move_action(speed_modifier)
		if jump_force != 0:
			velocity.y = jump_force
			audio.play_jump()
	elif current_suit is HeartsComponent:
		if hearts_component.canJump:
			audio.play_jump()
		if not is_on_wall():
			velocity += hearts_component.move_action(facing.x, speed_modifier)
		else:
			velocity += hearts_component.walljump(get_wall_normal().x, speed_modifier)

	elif current_suit is DiamondsComponent:
		if diamonds_component.canJump:
			audio.play_jump()
		velocity.y += diamonds_component.move_action(speed_modifier)
	elif current_suit is NoSuitComponent:
		velocity.y += nosuit_component.move_action(speed_modifier)
		if nosuit_component.canJump:
			audio.play_jump() 


#Attack Actions
func attack_actions():
	if current_suit is ClubsComponent:
		if clubs_component.canAttack:
			audio.play_card()
		clubs_component.attack_action()
	elif current_suit is HeartsComponent:
		if hearts_component.canAttack:
			velocity += -mouse_direction*400
			audio.play_card()
		hearts_component.attack_action()
	elif current_suit is DiamondsComponent:
		var nDash = diamonds_component.attack_action(mouse_direction)
		if nDash != Vector2.ZERO:
			audio.play_dash()
			velocity = nDash
			dashing = true
			diamonds_component.canJump = false
			health_component.iFrame = true
			capXSpeed = false
			capYSpeed = false
			canMove = false
			timer.start(0.45)

func ultimate_actions():
	if current_suit is ClubsComponent and kill_count >= needed_kill_count:
		kill_count = 0
		audio.play_boom()
		clubs_component.ultimate_action()
		health_component.health += 1
		current_suit = nosuit_component
		killed_enemy.emit(kill_count)
		change_suit(clubs_component)
	elif current_suit is HeartsComponent and kill_count >= needed_kill_count:
		kill_count = 0
		health_component.health = health_component.max_health
		current_suit = nosuit_component
		killed_enemy.emit(kill_count)
		change_suit(hearts_component)
	elif current_suit is DiamondsComponent and kill_count >= needed_kill_count:
		kill_count = 0
		health_component.health += 1
		speed_modifier = 1.5
		timer.start(10)
		current_suit = nosuit_component
		killed_enemy.emit(kill_count)
		change_suit(diamonds_component)


func _on_timeout() -> void:
	health_component.iFrame = false
	is_gravity = true
	canMove = true
	capXSpeed = true
	if next_suit:
		current_suit = next_suit
		next_suit = null
	speed_modifier = 1.0

func _death():
	player_death.emit()

func _health_changed(new_hp):
	global.player_hp_changed.emit(new_hp)

func enemy_killed():
	kill_count += 1
	killed_enemy.emit(kill_count)
	audio.play_kill()

func change_suit(previous_suit: Node):
	var possible_suits: Array =[
		hearts_component,
		diamonds_component,
		clubs_component
	]
	possible_suits.erase(previous_suit)
	possible_suits.shuffle()
	next_suit = possible_suits[0]
	timer.start(3)

func restart():
	var possible_suits: Array =[
	hearts_component,
	diamonds_component,
	clubs_component
	]
	possible_suits.shuffle()
	current_suit = possible_suits[0]
	health_component.health = health_component.max_health
	kill_count = 0
	killed_enemy.emit(kill_count)

func _hurt():
	audio.play_hurt()
