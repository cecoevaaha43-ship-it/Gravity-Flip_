extends Area2D

signal collected

var is_collected := false
func _ready():
	# Если этот ключ уже был собран в текущей попытке — сразу удаляем его
	if name in GameData.collected_keys:
		queue_free()

func _on_body_entered(body):
	if body.is_in_group("player") and not is_collected:
		is_collected = true
		if not (name in GameData.collected_keys):
			GameData.collected_keys.append(name)
		var key_sound = body.get_node_or_null("KeySound")
		if key_sound:
			key_sound.play()
		collected.emit()
		queue_free()
