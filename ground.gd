extends Area2D

signal hit(body)

func _on_body_entered(body):
	if body.name == "Bird1" or body.name == "Bird2":
		hit.emit(body)
