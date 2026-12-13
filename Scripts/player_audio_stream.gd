extends AudioStreamPlayer2D


@export var cardAttack: AudioStream
@export var jump: AudioStream
@export var dash: AudioStream
@export var kill: AudioStream
@export var boom: AudioStream
@export var hurt: AudioStream

func _process(delta: float) -> void:
	if not playing:
		stream = null


func play_card():
	stream = cardAttack
	play()

func play_jump():
	stream = jump
	play()

func play_dash():
	stream = dash
	play()

func play_kill():
	if stream != boom:
		stream = kill
		play()

func play_boom():
	stream = boom
	play()

func play_hurt():
	stream = hurt
	play()
