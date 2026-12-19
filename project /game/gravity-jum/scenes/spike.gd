extends Area2D

func _on_body_entered(body):
	if body.is_in_group("player"):
		if body.has_method("die_from_spikes"):
			body.die_from_spikes()
		elif body.has_method("die"):
			body.die()
