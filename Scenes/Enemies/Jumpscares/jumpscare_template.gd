extends Control

@onready var audio_stream_player_2d: AudioStreamPlayer2D = $AudioStreamPlayer2D
@onready var video_stream_player: VideoStreamPlayer = $VideoStreamPlayer
@onready var death_ui: Control = $"../Death_UI"
@onready var submarine: CharacterBody2D = %Submarine



func _ready() -> void:
	video_stream_player.stream = submarine.video
	audio_stream_player_2d.stream = submarine.audio

func play():
	audio_stream_player_2d.play()
	video_stream_player.volume = 0
	video_stream_player.play()
	Input.mouse_mode = Input.MOUSE_MODE_HIDDEN

func _on_video_stream_player_finished() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	death_ui.visible = true
	queue_free()
