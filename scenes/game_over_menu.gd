extends CanvasLayer

signal restart


func _on_play_again_pressed() -> void:
	restart.emit()
