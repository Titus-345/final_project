extends Node2D
@onready var button = $Button


func _on_button_pressed() -> void:
	load_level_1()
func load_level_1():
	get_tree().change_scene_to_file("res://Scenes/level_1.tscn")
