class_name IngameUI
extends Control

@export var hearts: Array[TextureRect]
@export var card: TextureRect
@export var card_textures: Array[Texture2D]
@export var time_left_text: Label
@export var fade: ColorRect
@export var death_screen: ColorRect
@export var progress_bar: TextureProgressBar
@onready var timer: Timer = $Timer
var hp: int = 4:
	set(value):
		hp = clamp(value, 0, 4)
		for i in hearts.size():
			if i <= hp-1:
				hearts[i].full = true
			else:
				hearts[i].full = false
var time_left: int:
	set(value):
		time_left = clamp(value, 0, 99999)
		var minutes = time_left/60
		var seconds = time_left - (minutes*60)
		if seconds < 10:
			seconds = str("0", seconds)
		if minutes < 10:
			minutes = str("0", minutes)
		time_left_text.text = str(minutes, ":", seconds)
var timer_frozen: bool = true

signal timer_end

func _change_hearts(new_hp:int):
	hp = new_hp

func _process(delta: float) -> void:
	if not global.game_manager.is_connected("suit_changed", _change_suit):
		global.game_manager.suit_changed.connect(_change_suit)
	if not global.player.is_connected("killed_enemy", _update_progress_bar):
		global.player.connect("killed_enemy", _update_progress_bar)

func _ready() -> void:
	hp = 4
	global.connect("player_hp_changed", _change_hearts)
	fade.color.a = 0
	death_screen.color.a = 0
	death_screen.visible = false

func _change_suit(new_suit: Node):
	if new_suit is DiamondsComponent:
		card.texture = card_textures[0]
	if new_suit is ClubsComponent:
		card.texture = card_textures[1]
	if new_suit is HeartsComponent:
		card.texture = card_textures[2]
	if new_suit is NoSuitComponent:
		card.texture = card_textures[3]

func start_timer():
	timer_frozen = false
	timer.start(1)


func _on_timeout() -> void:
	if not timer_frozen:
		time_left -= 1
		if time_left == 0:
			timer_end.emit()
		timer.start(1)

func do_fade(target: float, duration: float = 1.0):
	var tween = create_tween()
	tween.tween_property(fade,"color:a", target, duration)
	return tween

func do_death_screen():
	var tween = create_tween()
	death_screen.visible = true
	tween.tween_property(death_screen, "color:a", 1.0, 0.5)
	return tween


func _on_respawn_button_up() -> void:
	death_screen.visible = false
	global.game_manager.restart()

func _update_progress_bar(kill_count: int):
	progress_bar.value = kill_count
