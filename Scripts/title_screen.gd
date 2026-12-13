extends Control


@export var mainScene: PackedScene
@onready var title_stuff: Control = $TitleStuff
@onready var comic: TextureRect = $comic

func _ready() -> void:
	title_stuff.visible = true
	comic.visible = false

func _on_button_start() -> void:
	title_stuff.visible = false
	comic.visible = true


func _on_button_begin() -> void:
	get_tree().change_scene_to_packed(mainScene)
