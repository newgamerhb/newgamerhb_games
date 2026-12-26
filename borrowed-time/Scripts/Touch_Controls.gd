extends CanvasLayer

func _ready() -> void:
	pass

@onready var pause_menu: CanvasLayer = $"../Pause_Menu"
@onready var pause: TouchScreenButton = $Pause
func _on_pause_pressed() -> void:
	get_tree().paused = true
	pause_menu.visible = true
