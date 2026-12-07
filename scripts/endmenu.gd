
extends Control

func _ready():
	get_tree().paused = false

# Reiniciar a fase
func _on_reiniciar_pressed():
	get_tree().paused = false
	get_tree().change_scene_to_file("res://static.tscn")

# Voltar ao menu principal
func _on_menu_pressed():
	get_tree().paused = false
	get_tree().change_scene_to_file("res://menu.tscn")

# Sair do jogo
func _on_sair_pressed():
	get_tree().quit()
