extends Node

signal kills_changed(total: int)

var enemies_killed := 0

func add_kill() -> void:
	enemies_killed += 1
	kills_changed.emit(enemies_killed)

func reset_kill() -> void:
	enemies_killed = 0
	kills_changed.emit(enemies_killed)
