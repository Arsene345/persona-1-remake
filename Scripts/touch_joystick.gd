# Fourni : joystick virtuel pour jouer au doigt (ou à la souris sur PC).
# Lisez sa propriété `direction` : un Vector2 de longueur 0 à 1,
# x vers la droite, y vers le bas de l'écran. (0, 0) quand on ne le touche pas.
class_name TouchJoystick
extends Control

@export var radius: float = 90.0
@export var knob_radius: float = 40.0
@export var dead_zone: float = 0.15

var direction: Vector2 = Vector2.ZERO
var touch_index: int = -1
var knob_offset: Vector2 = Vector2.ZERO

# _input passe avant _unhandled_input : le joystick garde pour lui les doigts posés
# sur sa zone, et le tap d'attaque du Player ne les reçoit jamais.
func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		var touch: InputEventScreenTouch = event
		if touch.pressed and touch_index == -1 and get_global_rect().has_point(touch.position):
			touch_index = touch.index
			update_knob(touch.position)
			get_viewport().set_input_as_handled()
		elif not touch.pressed and touch.index == touch_index:
			touch_index = -1
			knob_offset = Vector2.ZERO
			direction = Vector2.ZERO
			queue_redraw()
			get_viewport().set_input_as_handled()
	elif event is InputEventScreenDrag:
		var drag: InputEventScreenDrag = event
		if drag.index == touch_index:
			update_knob(drag.position)
			get_viewport().set_input_as_handled()

func update_knob(screen_position: Vector2) -> void:
	var center: Vector2 = get_global_rect().get_center()
	knob_offset = (screen_position - center).limit_length(radius)
	direction = knob_offset / radius
	if direction.length() < dead_zone:
		direction = Vector2.ZERO
	queue_redraw()

func _draw() -> void:
	var center: Vector2 = size / 2.0
	draw_circle(center, radius, Color(1, 1, 1, 0.12))
	draw_arc(center, radius, 0.0, TAU, 48, Color(1, 1, 1, 0.5), 3.0, true)
	draw_circle(center + knob_offset, knob_radius, Color(1, 1, 1, 0.6))
