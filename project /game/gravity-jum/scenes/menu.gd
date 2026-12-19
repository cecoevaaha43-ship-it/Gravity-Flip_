extends Control

func _on_button_pressed():
	GameData.lives = 3
	GameData.collected_keys.clear()
	get_tree().change_scene_to_file("res://level_1/level_1.tscn")

func _on_button_2_pressed():
	get_tree().quit()
