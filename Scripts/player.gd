
extends CharacterBody3D

@onready var joystick: TouchJoystick = $"../HUD/Joystick"
@onready var model: Node3D = $Model
@onready var animation_tree: AnimationTree = $Model/AnimationTree
@export var attack_vfx: PackedScene
@onready var camera: Camera3D = get_viewport().get_camera_3d()

@export var max_health: int = 3

var health: int = max_health

const SPEED: float = 20.0
const JUMP_VELOCITY: float = 4.5


func _physics_process(delta: float) -> void:
	# Gravité
	if not is_on_floor():
		velocity += get_gravity() * delta

	# Saut
	if Input.is_action_just_pressed("ui_accept") and is_on_floor():
		animation_tree.set("parameters/conditions/jump", true)
		velocity.y = JUMP_VELOCITY
	else :
		animation_tree.set("parameters/conditions/jump", true)

	# Direction clavier
	var input_dir: Vector2 = Input.get_vector(
		"move_left",
		"move_right",
		"move_forward",
		"move_back"
	)

	# Le joystick remplace le clavier lorsqu'il est utilisé
	if joystick and joystick.direction != Vector2.ZERO:
		input_dir = joystick.direction

	# Direction du déplacement
	var direction: Vector3 = (
		transform.basis * Vector3(input_dir.x, 0, input_dir.y)
	).normalized()

	if direction:
		
		var target_rotation:float = atan2(direction.x, direction.z)
		model.rotation.y=lerp_angle(model.rotation.y,target_rotation,10*delta)
		velocity.x = direction.x * SPEED
		velocity.z = direction.z * SPEED
		animation_tree.set("parameters/conditions/running", true)
		
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
		velocity.z = move_toward(velocity.z, 0, SPEED)
		animation_tree.set("parameters/conditions/running", false)



	move_and_slide()
	
	
	
func take_damage(amount: int, source_position: Vector3) -> void:

	# Retirer les PV
	health -= amount
	health = max(health, 0)

	# Prévenir le HUD
	GameManager.player_life_changed.emit(health)

	# Vérifier si le joueur est mort
	if health <= 0:
		GameManager.restart.call_deferred()

func die() -> void:
	
	print("Le joueur est mort")
	
func attack() -> void:
	
	if camera == null or attack_vfx == null:
		return
	var mouse_position: Vector2 = get_viewport().get_mouse_position()
	var ray_origin: Vector3 = camera.project_ray_origin(mouse_position)
	var ray_direction: Vector3 = camera.project_ray_normal(mouse_position)
	var ray_end: Vector3 = ray_origin + ray_direction * 1000.0
	var query: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(
		ray_origin,
		ray_end
	)
	query.collision_mask = 1 | 2
	var space_state: PhysicsDirectSpaceState3D = get_world_3d().direct_space_state
	var result: Dictionary = space_state.intersect_ray(query)
	if result.is_empty():
		return
	var hit_position: Vector3 = result["position"]
	var collider: Object = result["collider"]
	if collider is Enemy:
		var enemy: Enemy = collider
		hit_position = enemy.global_position
	var vfx: Node3D = attack_vfx.instantiate() as Node3D
	get_tree().current_scene.add_child(vfx)
	vfx.global_position = hit_position
	
func _unhandled_input(event: InputEvent) -> void:

	if event is InputEventMouseButton:
		var mouse_event: InputEventMouseButton = event
		if mouse_event.button_index == MOUSE_BUTTON_LEFT and mouse_event.pressed:
			attack()
	elif event is InputEventScreenTouch:
		var touch_event: InputEventScreenTouch = event
		if touch_event.pressed:
			attack()
