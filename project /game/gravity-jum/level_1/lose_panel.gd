extends Panel

func _ready():
	visibility_changed.connect(_on_visibility_changed)

func _on_visibility_changed():
	if visible:
		modulate.a = 0.0
		pivot_offset = size / 2
		scale = Vector2(0.85, 0.85)
		
		var tween = create_tween()
		tween.set_parallel(true)
		tween.set_ease(Tween.EASE_OUT)
		tween.set_trans(Tween.TRANS_QUAD) # Плавное появление без резкого «подпрыгивания»
		
		tween.tween_property(self, "modulate:a", 1.0, 0.4)
		tween.tween_property(self, "scale", Vector2(1.0, 1.0), 0.45)

func _on_button_pressed():
	GameData.lives = 3
	GameData.collected_keys.clear()
	get_tree().paused = false
	get_tree().reload_current_scene()
