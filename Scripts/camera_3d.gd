
class_name GameCamera
extends Camera3D

@export var player: CharacterBody3D

@export var follow_speed: float = 5.0
@export var look_ahead_distance: float = 2.0
@export var look_ahead_speed: float = 3.0

var offset: Vector3
var current_look_ahead: Vector3 = Vector3.ZERO


func _ready() -> void:
	offset = global_position - player.global_position


func _process(delta: float) -> void:

	# Récupérer la direction de déplacement du joueur
	var movement_direction:Vector3 = Vector3(
		player.velocity.x,
		0,
		player.velocity.z
	)

	# Calculer la position anticipée de la caméra
	var target_look_ahead:Vector3 = Vector3.ZERO

	if movement_direction.length() > 0.1:
		target_look_ahead = movement_direction.normalized() * look_ahead_distance

	# Lisser le déplacement de l'anticipation
	current_look_ahead = current_look_ahead.lerp(
		target_look_ahead,
		1.0 - exp(-look_ahead_speed * delta)
	)

	# Calculer la position finale
	var target_position: Vector3 = player.global_position + offset + current_look_ahead

	# Suivre le joueur
	global_position = global_position.lerp(
		target_position,
		1.0 - exp(-follow_speed * delta)
	)
