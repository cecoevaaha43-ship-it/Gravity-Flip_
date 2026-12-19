extends Node2D

@onready var door = $Door
@onready var keys_label = $UI/Label

var keys_total := 0
var keys_collected := 0

func _ready():
	var keys = get_tree().get_nodes_in_group("keys")
	keys_total = keys.size()
	keys_collected = GameData.collected_keys.size()
	keys_label.text = "Keys: 0/" + str(keys_total)
	
	for key in keys:
	
		if not key.collected.is_connected(_on_key_collected):
			
			key.collected.connect(_on_key_collected)

func _on_key_collected():
	keys_collected += 1
	keys_label.text = "Keys: " + str(keys_collected) + "/" + str(keys_total)
	if keys_collected >= keys_total:
		door.open()


func _on_button_pressed() -> void:
	pass # Replace with function body.
