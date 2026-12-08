
class_name AttackVfx
extends Area3D

@export var damage_window: float = 0.15
@export var lifetime: float = 1.0

@onready var ring: MeshInstance3D = $Ring
@onready var light: OmniLight3D = $Light
@onready var zone: CollisionShape3D = $CollisionShape3D


func _ready() -> void:
	# Détection uniquement des ennemis
	collision_layer = 0
	collision_mask = 2

	body_entered.connect(_on_body_entered)

	# Animation de l'impact
	var zone_shape: SphereShape3D = zone.shape
	var ring_material: StandardMaterial3D = ring.material_override.duplicate()
	ring.material_override = ring_material

	ring.scale = Vector3.ONE * 0.2

	var tween: Tween = create_tween().set_parallel()

	tween.tween_property(
		ring,
		"scale",
		Vector3.ONE * zone_shape.radius,
		0.25
	).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)

	tween.tween_property(
		ring_material,
		"albedo_color:a",
		0.0,
		0.35
	).set_delay(0.1)

	light.light_energy = 6.0

	tween.tween_property(
		light,
		"light_energy",
		0.0,
		0.3
	).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)

	# Fenêtre pendant laquelle l'attaque inflige des dégâts
	await get_tree().create_timer(damage_window).timeout

	set_deferred("monitoring", false)

	# Durée de vie de l'effet
	await get_tree().create_timer(lifetime).timeout

	queue_free()


func _on_body_entered(body: Node3D) -> void:
	print("Quelque chose est entré dans la zone : ", body.name)

	if body is Enemy:
		print("ENNEMI TOUCHÉ !")
		var enemy: Enemy = body as Enemy
		enemy.take_damage(1)
