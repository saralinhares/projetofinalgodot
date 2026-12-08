extends Area2D

@export var next_level: String = ""
@export var is_final_level: bool = false

var ativado := false

func _on_body_entered(body: Node2D) -> void:
	print("level_end disparou. Corpo: ", body.name, " | next_level: ", next_level)
	if ativado or not body.is_in_group("player"):
		return
	ativado = true
	call_deferred("load_next_scene")

func load_next_scene() -> void:
	if is_final_level:
		Transition.change_scene("res://entidades/endmenu.tscn")
	else:
		Transition.change_scene("res://scene/" + next_level + ".tscn")
