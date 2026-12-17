extends Area2D

signal scored
signal hit(body)

func _on_body_entered(body):
	if body.name == "Bird1" or body.name == "Bird2":
		hit.emit(body)

func _on_score_area_body_entered(body: Node2D) -> void:
	scored.emit()
