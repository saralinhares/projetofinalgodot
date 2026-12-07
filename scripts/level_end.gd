extends Area2D

@export var next_level: String = ""
@export var is_final_level: bool = false

func _on_body_entered(_body: Node2D) -> void:
	call_deferred("load_next_scene")

func load_next_scene() -> void:
	if is_final_level:
		Transition.change_scene("res://scene/end_menu.tscn")
	else:
		Transition.change_scene("res://scene/" + next_level + ".tscn")
