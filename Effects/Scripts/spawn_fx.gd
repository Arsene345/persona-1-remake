# Fourni : effet d'apparition d'un ennemi (terre projetée et onde au sol).
# Il démarre tout seul et se détruit tout seul : instanciez-le, placez-le, ajoutez-le à la scène.
extends Node3D

@export var duration: float = 1.0

@onready var ring: MeshInstance3D = $Ring

func _ready() -> void:
	# L'onde s'élargit en s'effaçant. Chaque effet a son propre matériau, pour s'effacer seul
	var material: StandardMaterial3D = ring.material_override.duplicate()
	ring.material_override = material
	ring.scale = Vector3.ONE * 0.3
	var tween: Tween = create_tween().set_parallel()
	tween.tween_property(ring, "scale", Vector3.ONE * 1.6, 0.4).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.tween_property(material, "albedo_color:a", 0.0, 0.4)
	await get_tree().create_timer(duration, false).timeout
	queue_free()
