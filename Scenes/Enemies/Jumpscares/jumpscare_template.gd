extends Control
@onready var video_stream_player: VideoStreamPlayer = $VideoStreamPlayer

func play():
	video_stream_player.play()

func _on_video_stream_player_finished() -> void:
	queue_free()
