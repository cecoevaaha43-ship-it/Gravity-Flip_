extends Area2D
@onready var anim = $AnimatedSprite2D
var is_open := false

func open():
	is_open = true
	anim.play("open")

func _on_body_entered(body):
	if body.is_in_group("player") and is_open:
		get_tree().current_scene.get_node("UI/WinPanel").visible = true
		get_tree().paused = true
