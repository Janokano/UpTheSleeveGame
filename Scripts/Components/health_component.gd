class_name HealthComponent
extends Area2D

@export var iFrame_time: float = 0.01
@export var max_health: int
@export var is_good: bool

var health: int:
	set(value):
		health = clamp(value, 0, max_health)
		print(health)
		if health == 0:
			die.emit()
		health_changed.emit(health)
var iFrame: bool = false

@onready var timer: Timer = $Timer

signal health_changed
signal is_hurt
signal die

func _ready() -> void:
	health = max_health

func hurt(damage):
	if not iFrame:
		iFrame = true
		health = health - damage
		is_hurt.emit()
		timer.start(iFrame_time)

func _on_timer_timeout():
	iFrame = false
