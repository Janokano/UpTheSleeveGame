class_name SpadesComponent
extends Node
#Bro what the hell did i do here? How is so many variables possible??

@export var plummet_attack: AttackComponent
@export var impact_attack: AttackComponent
var charging_jump := false
var min_jump := 150.0
var max_jump := 900.0
var jump_charge := 0.0
var jumpChargeRate := 1400

var active: bool = false
var canJump := false

var charging_attack := false
var min_attack := 0.2
var max_attack := 1.7
var attack_charge := 0.0
var attackChargeRate := 10

var plummeting := false
var plummet_speed := 900
var impact_timer: float = 0.0

signal startJump
signal startAttack
signal finishJump(JumpSpeed)
signal finishAttack(PlummetSpeed)

func _process(delta: float) -> void:
	plummet_attack.global_position = global.player_gposition
	impact_attack.global_position = global.player_gposition

func move_action(onFloor):
	if canJump and onFloor:
		jump_charge = min_jump
		charging_jump = true
		canJump = false
		startJump.emit()

func attack_action(onFloor):
	if not onFloor:
		attack_charge = min_attack
		canJump = false
		charging_attack = true
		startAttack.emit()

func ultimate_action():
	pass

func _physics_process(delta: float) -> void:
	if charging_jump and active:
		update_jump_charge(delta)
	if charging_attack and active:
		update_attack_charge(delta)
	if impact_timer:
		impact_timer -= delta * 10
	elif impact_timer < 0.5 and impact_timer != 0.0:
		impact_timer = 0.0
		print("endpact")

func update_jump_charge(delta):
	if Input.is_action_just_released("Movement"):
		charging_jump = false
		finishJump.emit(jump_charge)
		jump_charge = 0.0
		canJump = false
	else:
		jump_charge += delta*jumpChargeRate
		if jump_charge >= max_jump:
			jump_charge = max_jump

func update_attack_charge(delta):
	if Input.is_action_just_released("Attack"):
		plummet_attack.active = true
		plummeting = true
		charging_attack = false
		finishAttack.emit(plummet_speed * attack_charge)
		attack_charge = 0.0
	else:
		attack_charge += delta*attackChargeRate
		if attack_charge >= max_attack:
			attack_charge = max_attack

func end_plummet():
	plummet_attack.active = false
	impact_attack.active = true
	canJump = true
	impact_timer = 10
	
