extends Camera2D

var target: Node2D
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	call_deferred("get.target")
 

# Called every frame. 'delta' is the elapsed time since the previous frame.

func _process(delta: float) -> void:
	if target:
		position = target.position
	
func get_target():
	var nodes = get_tree().get_nodes_in_group("player")
	if nodes.size() ==  0:
		push_error("player não encontrado")
		return
		
	target = nodes[0]
