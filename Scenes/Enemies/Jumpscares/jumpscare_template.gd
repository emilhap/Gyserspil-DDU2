extends Control
@onready var video_stream_player: VideoStreamPlayer = $VideoStreamPlayer
@onready var death_ui: Control = $"../Death_UI"

func play():
	video_stream_player.play()
	Input.mouse_mode = Input.MOUSE_MODE_HIDDEN

func _on_video_stream_player_finished() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	death_ui.visible = true
	queue_free()
