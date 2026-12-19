extends Panel

func _ready():
	# Подключаем отслеживание момента, когда панель становится видимой
	visibility_changed.connect(_on_visibility_changed)

func _on_visibility_changed():
	if visible:
		# Начинаем с полной прозрачности и лёгкого уменьшения
		modulate.a = 0.0
		pivot_offset = size / 2 # Центрируем точку масштабирования
		scale = Vector2(0.85, 0.85)
		
		# Запускаем плавную анимацию (Tween) на 0.4 секунды
		var tween = create_tween()
		tween.set_parallel(true) # Обе анимации идут одновременно
		tween.set_ease(Tween.EASE_OUT)
		tween.set_trans(Tween.TRANS_BACK) # Лёгкий эффект упругого «выпрыгивания»
		
		tween.tween_property(self, "modulate:a", 1.0, 0.35)
		tween.tween_property(self, "scale", Vector2(1.0, 1.0), 0.4)

func _on_button_pressed():
	GameData.lives = 3
	get_tree().paused = false
	get_tree().reload_current_scene()
