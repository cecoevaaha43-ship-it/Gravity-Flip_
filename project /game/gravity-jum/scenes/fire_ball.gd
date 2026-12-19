extends Area2D

func _on_body_entered(body):
	if body.is_in_group("player"):
		if body.has_method("pickup_fire"):
			body.pickup_fire()
		queue_free()
