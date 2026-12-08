
class_name Enemy
extends CharacterBody3D

@export var speed: float = 500
@export var max_health: int = 3
@export var orb_scene: PackedScene
var health: int = max_health

var player: CharacterBody3D


func _ready() -> void:
	player = get_tree().get_first_node_in_group("player")
	$Hitbox.body_entered.connect(_on_hitbox_body_entered)
	$Model/KenneyCharacter/AnimationTree.set("parameters/conditions/running", true)



func _physics_process(delta: float) -> void:

	if player == null:
		return
		
	

	# Direction vers le joueur
	var direction:Vector3 = player.global_position - global_position

	direction = direction.normalized()
	
	

	# Déplacement horizontal
	velocity.x = direction.x * speed *delta
	velocity.z = direction.z * speed * delta
	
	$Model.look_at(Vector3(player.global_position.x,0,player.global_position.z))
	$Model.rotate_y(PI)
	# Gravité
	if not is_on_floor():
		velocity += get_gravity() * delta
	else:
		velocity.y = 0

	move_and_slide()


func _on_hitbox_body_entered(body: Node3D) -> void:
	if body.is_in_group("player"):
		body.take_damage(1,global_position)
		queue_free()
		
		
func take_damage(amount: int) -> void:
	health -= amount
	health = max(health, 0)

	print("PV ennemi : ", health)

	if health <= 0:
		spawn_orb()
		queue_free()


func spawn_orb() -> void:
	if orb_scene == null:
		return

	var orb: Node3D = orb_scene.instantiate() as Node3D

	get_tree().current_scene.add_child(orb)
	orb.global_position = global_position + Vector3(0, 1, 0)
