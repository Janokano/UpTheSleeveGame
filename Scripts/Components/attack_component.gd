class_name AttackComponent
extends Area2D

@export var active: bool = true
@export var damage: int
@export var destroyOnImpact: bool
@export var is_good: bool

signal impactDestruction

func _process(delta: float) -> void:
	if global.frozen:
		return
	var colliding = get_overlapping_areas()
	for area in colliding:
		if area is HealthComponent and active:
			if area.is_good != is_good:
				area.hurt(damage)
				if destroyOnImpact:
					impactDestruction.emit()
