class_name Orb
extends Area3D

@export var detection_distance: float = 5.0
@export var acceleration: float = 8.0
@export var max_speed: float = 12.0

var player: CharacterBody3D
var current_speed: float = 0.0

func _ready() -> void:
	player = get_tree().get_first_node_in_group("player")

	body_entered.connect(_on_body_entered)


func _physics_process(delta: float) -> void:
	if player == null:
		return

	var direction: Vector3 = player.global_position - global_position
	var distance: float = direction.length()

	# Le joueur est suffisamment proche
	if distance <= detection_distance:
		direction = direction.normalized()

		# L'orbe accélère progressivement
		current_speed = move_toward(
			current_speed,
			max_speed,
			acceleration * delta
		)

		# Déplacement vers le joueur
		global_position += direction * current_speed * delta


func _on_body_entered(body: Node3D) -> void:
	if body.is_in_group("player"):
		GameManager.add_score(1)
		queue_free()
