# Fourni : une tache de sang au sol, qui prend une texture au hasard parmi `textures`.
# À vous (juice 1.3) : la faire disparaître en fondu après quelques secondes.
extends Node3D

@export var textures: Array[Texture2D] = []

@onready var mesh: MeshInstance3D = $Mesh

func _ready() -> void:
	# Chaque tache reçoit sa propre copie du matériau
	var material: StandardMaterial3D = mesh.material_override.duplicate()
	if not textures.is_empty():
		material.albedo_texture = textures.pick_random()
	mesh.material_override = material
	# Deux taches qui se chevauchent ne sont jamais à la même hauteur exacte
	mesh.position.y = randf_range(0.015, 0.03)
