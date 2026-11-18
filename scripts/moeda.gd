
extends Area2D

@export var valor: int = 1

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	print("moeda pronta!")

func _on_body_entered(body: Node2D) -> void:
	print("algo encostou na moeda: ", body.name)

	if body.is_in_group("player"):
		print("moeda coletada!")
		queue_free()
