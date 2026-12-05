# Fourni : les particules de l'impact et sa durée de vie.
# À vous (1.3) : blesser les ennemis qui entrent dans la zone.
class_name AttackVfx
extends Area3D

@export var damage_window: float = 0.15  # la zone ne blesse que pendant ce temps
@export var lifetime: float = 1.0

@onready var ring: MeshInstance3D = $Ring
@onready var light: OmniLight3D = $Light
@onready var zone: CollisionShape3D = $CollisionShape3D

func _ready() -> void:
	# Une onde s'élargit au sol jusqu'au bord de la zone, et un éclair de lumière éclaire l'arène
	var zone_shape: SphereShape3D = zone.shape
	var ring_material: StandardMaterial3D = ring.material_override.duplicate()
	ring.material_override = ring_material
	ring.scale = Vector3.ONE * 0.2
	var tween: Tween = create_tween().set_parallel()
	tween.tween_property(ring, "scale", Vector3.ONE * zone_shape.radius, 0.25).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.tween_property(ring_material, "albedo_color:a", 0.0, 0.35).set_delay(0.1)
	light.light_energy = 6.0
	tween.tween_property(light, "light_energy", 0.0, 0.3).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)

	await get_tree().create_timer(damage_window).timeout
	set_deferred("monitoring", false)
	await get_tree().create_timer(lifetime).timeout
	queue_free()
