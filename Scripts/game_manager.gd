# Fourni. Autoload (Project Settings > Globals > Autoload), nommé GameManager.
# Pas de class_name ici : Godot refuse une classe qui porte le nom d'un autoload.
extends Node

signal score_changed(score: int)
signal player_life_changed(life: int)

var score: int = 0

func add_score(points: int) -> void:
	score += points
	score_changed.emit(score)

func restart() -> void:
	score = 0
	Engine.time_scale = 1.0
	get_tree().reload_current_scene()
