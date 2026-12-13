extends AudioStreamPlayer


@export var die: AudioStream
@export var win: AudioStream


func _process(delta: float) -> void:
	if not playing:
		stream = null

func play_die():
	stream = die
	play()

func play_win():
	stream = win
	play()
