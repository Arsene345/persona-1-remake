# Fourni : fait apparaître des ennemis dans l'arène, loin du joueur, de plus en plus vite.
# Ajoutez la scène de l'ennemi à la liste `enemy_scenes` (1.2). Avec plusieurs scènes,
# il en tire une au hasard : mettez-en une deux fois pour qu'elle sorte plus souvent.
class_name EnemySpawner
extends Node3D

@export var enemy_scenes: Array[PackedScene] = []
@export var arena_half_size: Vector2 = Vector2(13.0, 7.0)  # x et z
@export var min_distance_to_player: float = 6.0
@export var start_interval: float = 2.0
@export var min_interval: float = 0.6
@export var interval_decrease: float = 0.05  # en secondes, à chaque apparition

@onready var timer: Timer = $Timer

func _ready() -> void:
	timer.wait_time = start_interval
	timer.timeout.connect(_on_timer_timeout)
	timer.start()

func _on_timer_timeout() -> void:
	if enemy_scenes.is_empty():
		return
	var enemy_scene: PackedScene = enemy_scenes.pick_random()
	var enemy: Node3D = enemy_scene.instantiate()
	enemy.position = random_spawn_position()
	get_parent().add_child(enemy)
	timer.wait_time = max(min_interval, timer.wait_time - interval_decrease)

func random_spawn_position() -> Vector3:
	var player: Node3D = get_tree().get_first_node_in_group("player")
	var spawn_position: Vector3 = Vector3.ZERO
	for attempt: int in 10:
		spawn_position = Vector3(randf_range(-arena_half_size.x, arena_half_size.x), 0.0, randf_range(-arena_half_size.y, arena_half_size.y))
		if player == null or spawn_position.distance_to(player.global_position) >= min_distance_to_player:
			break
	return spawn_position
