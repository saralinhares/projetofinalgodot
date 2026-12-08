extends Control

const PRIMEIRA_FASE := "res://scene/world.tscn"
const MENU_PRINCIPAL := "res://entidades/menu_principal.tscn"

func _ready() -> void:
	get_tree().paused = false
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

# Reiniciar o jogo
func _on_reiniciar_pressed() -> void:
	get_tree().paused = false
	Transition.change_scene(PRIMEIRA_FASE)

# Voltar ao menu principal
func _on_menuprincipal_pressed() -> void:
	get_tree().paused = false
	Transition.change_scene(MENU_PRINCIPAL)

# Sair do jogo
func _on_sair_pressed() -> void:
	get_tree().quit()
