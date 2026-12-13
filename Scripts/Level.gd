class_name Level
extends Node2D


@export var start_player_pos: Vector2
@export var level_index: int
@export var door: StaticBody2D
@export var enemy_spawners_node: Node
@export var allocated_time: int
@export var waves: int:
	set(value):
		waves = clamp(value, 0, 999)
@export var timer: Timer
var enemies_left: int = 0:
	set(value):
		enemies_left = value
		if enemies_left == 0 :
			if waves > 0:
				timer.start(3)
				waves -= 1
			elif waves == 0:
				door.queue_free()
				global.audioPlayer.play_win()

var spawners: Array[Spawner]
var qscan: bool = false


func _ready():
	if enemy_spawners_node and door and level_index and start_player_pos and allocated_time and timer:
		pass
	else:
		print("ERROR: Something in the levels export variables is missing")
		breakpoint
	
	if start_player_pos:
		global.player.global_position = start_player_pos
	else:
		print("ERROR: No declared player position in the current level.")
		breakpoint
	
	timer.connect("timeout", _on_timeout)
	
	for i in enemy_spawners_node.get_children():
		if i is Spawner:
			spawners.append(i)
	
	get_parent().level_time = allocated_time
	
	if not waves == 0:
		waves -= 1
		print("waves")
		timer.start(0.5)
	else:
		enemies_left = 0


func enemy_killed():
	enemies_left -= 1

func _process(delta: float) -> void:
	if qscan:
		scan_enemies()
		qscan = false
	
	
	if Input.is_action_just_pressed("temp"):
		queue_scan()

func spawn_enemies():
	for i in spawners:
		i.spawn_enemy()
	queue_scan()

func scan_enemies():
	for i in get_children():
		if i is Enemy:
			enemies_left += 1

func queue_scan():
	qscan = true


func _on_timeout() -> void:
	spawn_enemies()
