extends Node

var player_gposition: Vector2
var game_manager: GameManager
var player: Player
var current_level: Level
var audioPlayer: AudioStreamPlayer
var frozen: bool = false


signal switch_level(level_to_switch_to)
signal player_hp_changed
