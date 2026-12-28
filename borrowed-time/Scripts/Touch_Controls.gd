extends CanvasLayer

@onready var pause_menu: CanvasLayer = $"../Pause_Menu"
@onready var pause: TouchScreenButton = $Pause

func _ready() -> void:
	for button in find_children("*", "TouchScreenButton"):
		button.pressed.connect(_fade.bind(button))
		button.released.connect(_fade.bind(button))

func _fade(button: TouchScreenButton) -> void:
	button.modulate.a = 0.5 if button.is_pressed() else 1.0

func _on_pause_pressed() -> void:
	get_tree().paused = true
	pause_menu.visible = true
