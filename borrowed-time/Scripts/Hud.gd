extends CanvasLayer

@onready var kill_lable: Label = $kills

func update_kills(current_kills: int) -> void:
	if current_kills > 0:
		kill_lable.text = "Kills: %d" % current_kills
	else:
		kill_lable.text = ""

func _ready() -> void:
	Game.kills_changed.connect(update_kills)
	
	update_kills(Game.enemies_killed)
