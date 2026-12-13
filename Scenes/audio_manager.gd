extends Node
@onready var menu_music: AudioStreamPlayer = %Menu_Music
@onready var background_music: AudioStreamPlayer = $Background_Music

func menu_music_stop():
	menu_music.stop()

func background_music_stop():
	background_music.stop()

func menu_music_play():
	menu_music.play()

func background_music_play(music):
	background_music.stream = music
	background_music.play()


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
