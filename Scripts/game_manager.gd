class_name GameManager
extends Node

@onready var level_list: Node = $LevelList
@export var temp_start_level: PackedScene
@export var player_blueprint: PackedScene
@export var ui: IngameUI
@export var audio: AudioStreamPlayer
var level_time: int


signal suit_changed

func _ready() -> void:
	global.audioPlayer = audio
	global.game_manager = self
	global.connect("switch_level", _switch_level)
	#Spawn the player
	if true: 
		var new_player: Player = player_blueprint.instantiate()
		add_child(new_player)
		new_player.suit_changed.connect(_suit_changed)
	
	#Spawn 1st scene
	if true:
		var start_level = load(level_list.levels[1]).instantiate()
		add_child(start_level)
		global.current_level = start_level
	
	global.player.player_death.connect(_show_death_screen)
	ui.timer_end.connect(_show_death_screen)
	ui.time_left = level_time
	ui.start_timer()

func _switch_level(next_level: int):
	global.frozen = true
	await ui.do_fade(1.0,0.5).finished
	var new_level: Level = load(level_list.levels[next_level]).instantiate()
	global.current_level.queue_free()
	add_child.call_deferred(new_level)
	global.current_level = new_level
	await ui.do_fade(0.0, 0.5).finished
	ui.time_left = level_time
	ui.start_timer()
	global.frozen = false
	print("reset")

func _suit_changed(new_suit):
	suit_changed.emit(new_suit)

func _show_death_screen():
	global.audioPlayer.play_die()
	global.frozen = true
	ui.timer_frozen = true
	ui.do_death_screen()

func restart():
	global.player.restart()
	global.switch_level.emit(global.current_level.level_index)
