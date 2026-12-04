extends Control

@onready var coins_counter: Label = $"container/coinscontainer/coins counter" as Label
@onready var timercounter: Label = $container/timercontainer/timercounter as Label
@onready var scorecounter: Label = $container/scorecontainer/scorecounter as Label
@onready var lifecounter: Label = $container/lifecontainer/lifecounter as Label

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	coins_counter.text = str("%04d" % Globals.coins)
	scorecounter.text = str("%06d" % Globals.score)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	coins_counter.text = str("%04d" % Globals.coins)
	scorecounter.text = str("%06d" % Globals.score)
