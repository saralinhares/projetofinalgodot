extends Control

func _on_iniciarjogo_pressed() -> void:
	Globals.resetar()
	Transition.change_scene("res://scene/world.tscn")

func _on_instrucoes_pressed() -> void:
	Transition.change_scene("res://entidades/instrucoes.tscn")
