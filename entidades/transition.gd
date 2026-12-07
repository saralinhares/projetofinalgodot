extends Control

@onready var fade: ColorRect = $CanvasLayer/fade


func change_scene(scene_path: String) -> void:
	fade.visible = true
	fade.modulate.a = 0.0

	var tween = create_tween()
	tween.tween_property(fade, "modulate:a", 1.0, 1.2)
	await tween.finished

	get_tree().change_scene_to_file(scene_path)
	await get_tree().process_frame

	var tween_out = create_tween()
	tween_out.tween_property(fade, "modulate:a", 0.0, 1.2)
	await tween_out.finished

	fade.visible = false
