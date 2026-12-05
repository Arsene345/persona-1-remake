# Fourni : un personnage Kenney (modèle + animations idle, run et jump).
# Choisissez sa tenue avec `skin` (un matériau du dossier Materials).
class_name KenneyCharacter
extends Node3D

@export var skin: Material

@onready var mesh: MeshInstance3D = $Root/Skeleton3D/characterMedium
@onready var animation_player: AnimationPlayer = $AnimationPlayer

func _ready() -> void:
	if skin:
		mesh.material_override = skin
