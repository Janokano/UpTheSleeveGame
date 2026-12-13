class_name Bullet
extends Area2D

@export var texture: Texture2D
var linear_velocity: Vector2
var angular_velocity: float
@export var damage: int
@export var is_good: bool
@export var destroyOnImpact: bool
var not_visible: float

@onready var attack_component: AttackComponent = $AttackComponent
@onready var sprite: Sprite2D = $Sprite2D
@onready var visible_notifier: VisibleOnScreenNotifier2D = $VisibleOnScreenNotifier2D


func _ready() -> void:
	sprite.texture = texture
	attack_component.damage = damage
	attack_component.destroyOnImpact = destroyOnImpact
	attack_component.is_good = is_good
	attack_component.connect("impactDestruction", _impact_destroy)

func _physics_process(delta: float) -> void:
	rotation += angular_velocity
	position += linear_velocity
	
	if position.abs() > Vector2(3000, 3000):
		queue_free()
		print("bullet out of bounds")

func _process(delta: float) -> void:
	if not visible_notifier.is_on_screen():
		not_visible += delta * 10
		if not_visible > 2:
			queue_free()
	else:
		not_visible = 0

func _on_body_entered(body: Node2D) -> void:
	if body is TileMapLayer:
		queue_free()

func _impact_destroy():
	queue_free()
